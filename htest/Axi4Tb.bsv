package Axi4Tb;

import AmbaCfg::*;
import StmtFSM::*;
import FIFOF::*;
import Vector::*;
import MemIf::*;
import Waist::*;
import Axi4::*;

(* synthesize *)
module mkAxi4Tb(Empty);
  Vector#(16, Reg#(Bit#(DW))) mem <- replicateM(mkReg(0));
  Reg#(Bool)     rspV <- mkReg(False);
  Reg#(MemRsp#(DW, 4)) rspR <- mkReg(unpack(0));
  Wire#(Bool)            inV <- mkDWire(False);
  Wire#(MemReq#(AW, DW, 4)) inR <- mkDWire(unpack(0));

  rule mem_step;
    if (inV) begin
      Bit#(AW) idx = inR.addr >> valueOf(TLog#(TDiv#(DW, 8)));
      Bool oob = idx >= 16;
      if (inR.write && !oob) begin
        Bit#(4) widx = truncate(idx);
        mem[widx] <= inR.wdata;
      end
      Bit#(4) idx4 = truncate(idx);
      rspV <= True;
      rspR <= MemRsp {
        rdata: oob ? 0 : mem[idx4],
        err: oob,
        last: inR.last,
        id: inR.id,
        excl: !oob && inR.lock
      };
    end else begin
      rspV <= False;
    end
  endrule

  MemTarget#(AW, DW, 4) rawT = interface MemTarget;
    method Action req(Bool valid, MemReq#(AW, DW, 4) r);
      inV <= valid;
      inR <= r;
    endmethod
    method Bool ready = True;
    method Bool rspValid = rspV;
    method MemRsp#(DW, 4) rsp = rspR;
  endinterface;

  MemTarget#(AW, DW, 4) exclT <- mkExclMonitor(rawT);
  Axi4SlavePins#(AW, DW, 4) sl <- mkAxi4BindT(exclT);
  MemTarget#(AW, DW, 4) bus <- mkAxi4Adopt(sl);

  Reg#(Bool)              reqV <- mkReg(False);
  Reg#(MemReq#(AW, DW, 4)) reqR <- mkReg(unpack(0));
  FIFOF#(MemRsp#(DW, 4))  rspQ <- mkFIFOF;
  Reg#(Bool)              bad  <- mkReg(False);
  Reg#(Bit#(8))           beat <- mkReg(0);
  Reg#(Bit#(DW))          lastData <- mkReg(0);
  Reg#(Bool)              lastErr  <- mkReg(False);
  Reg#(Bool)              lastExcl <- mkReg(False);

  rule drive_bus;
    bus.req(reqV, reqR);
  endrule

  rule cap_rsp (bus.rspValid);
    rspQ.enq(bus.rsp);
  endrule

  Bit#(3) sz = fromInteger(valueOf(TLog#(TDiv#(DW, 8))));
  Bit#(AW) stepBytes = 1 << sz;

  function Stmt sendBeat(Bit#(AW) addr, Bool wr, Bit#(DW) wd, Bit#(8) len, Bit#(2) burst, Bool last, Bool lock);
    return (seq
      action
        reqV <= True;
        reqR <= MemReq {
          addr: addr, write: wr, wdata: wd, wstrb: '1,
          len: len, size: sz, burst: burst, id: 4'h3,
          last: last, lock: lock, amo: 0, prot: 0, cache: 0 };
      endaction
      await(bus.ready);
      action reqV <= False; endaction
    endseq);
  endfunction

  function Stmt waitRsp();
    return (seq action
      let r = rspQ.first;
      rspQ.deq;
      lastData <= r.rdata;
      lastErr  <= r.err;
      lastExcl <= r.excl;
    endaction endseq);
  endfunction

  Stmt test = seq
    // 1. 4-beat INCR burst write + read
    for (beat <= 0; beat < 4; beat <= beat + 1)
      sendBeat(0, True, zeroExtend(beat) + 'hA0, 3, 1, beat == 3, False);
    waitRsp();
    action if (lastErr) begin $display("FAIL burst write err"); bad <= True; end endaction

    sendBeat(0, False, 0, 3, 1, True, False);
    for (beat <= 0; beat < 4; beat <= beat + 1) seq
      waitRsp();
      action
        Bit#(DW) exp = zeroExtend(beat) + 'hA0;
        if (lastData != exp || lastErr) begin
          $display("FAIL burst read beat %0d got %08h want %08h err=%0d", beat, lastData, exp, lastErr);
          bad <= True;
        end
      endaction
    endseq

    // 2. 2-beat FIXED burst write + read at offset 4*stepBytes
    sendBeat(4 * stepBytes, True, 'h11, 1, 0, False, False);
    sendBeat(4 * stepBytes, True, 'h22, 1, 0, True, False);
    waitRsp();
    sendBeat(4 * stepBytes, False, 0, 0, 1, True, False);
    waitRsp();
    action if (lastData != 'h22) begin $display("FAIL fixed burst got %08h want 22", lastData); bad <= True; end endaction

    // 3. Exclusive read + write (EXOKAY), then second exclusive write (OKAY)
    sendBeat(8 * stepBytes, False, 0, 0, 1, True, True);
    waitRsp();
    action if (!lastExcl) begin $display("FAIL excl read did not return EXOKAY"); bad <= True; end endaction

    sendBeat(8 * stepBytes, True, 'h55, 0, 1, True, True);
    waitRsp();
    action if (!lastExcl) begin $display("FAIL first excl write did not return EXOKAY"); bad <= True; end endaction

    sendBeat(8 * stepBytes, True, 'h66, 0, 1, True, True);
    waitRsp();
    action if (lastExcl) begin $display("FAIL second excl write should not return EXOKAY"); bad <= True; end endaction

    // 4. Out-of-range SLVERR
    sendBeat(16 * stepBytes, False, 0, 0, 1, True, False);
    waitRsp();
    action if (!lastErr) begin $display("FAIL OOB read did not return SLVERR"); bad <= True; end endaction

    action
      if (bad) $display("FAILED");
      else $display("PASS axi4: INCR/FIXED bursts, EXOKAY lock monitor, and SLVERR passed");
      $finish(bad ? 1 : 0);
    endaction
  endseq;

  FSM fsm <- mkFSM(test);
  Reg#(Bool) go <- mkReg(False);
  Reg#(UInt#(16)) cyc <- mkReg(0);
  rule start (!go); go <= True; fsm.start; endrule
  rule wdt;
    cyc <= cyc + 1;
    if (cyc > 5000) begin $display("TIMEOUT"); $finish(1); end
  endrule
endmodule

endpackage

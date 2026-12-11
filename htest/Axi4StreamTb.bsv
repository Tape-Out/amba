package Axi4StreamTb;

import AmbaCfg::*;
import StmtFSM::*;
import Stream::*;
import StreamChan::*;
import Axi4Stream::*;

(* synthesize *)
module mkAxi4StreamTb(Empty);
  StreamSkid#(DW, TDiv#(DW, 8))     skid <- mkStreamSkid;
  AxisMasterPins#(DW, TDiv#(DW, 8)) m0   <- mkAxisBind(skid.src);
  AxisSlavePins#(DW, TDiv#(DW, 8))  s0   <- mkAxisAdopt(skid.snk);

  Reg#(UInt#(8)) sent <- mkReg(0);
  Reg#(UInt#(8)) recv <- mkReg(0);
  Reg#(Bool)     stall <- mkReg(False);
  Reg#(Bool)     bad <- mkReg(False);

  rule drive_in;
    Bool v = sent < 6;
    s0.t_in(v, zeroExtend(pack(sent)) + 'h50, '1, sent == 5);
    if (v && s0.tready) sent <= sent + 1;
  endrule

  rule drain_out;
    Bool rdy = !stall;
    m0.tready(rdy);
    if (m0.tvalid && rdy) begin
      Bit#(DW) exp = zeroExtend(pack(recv)) + 'h50;
      if (m0.tdata != exp || m0.tlast != (recv == 5)) begin
        $display("FAIL Axi4StreamTb: got %08h last=%0d, want %08h last=%0d",
                 m0.tdata, m0.tlast, exp, recv == 5);
        bad <= True;
      end
      recv <= recv + 1;
    end
  endrule

  Stmt test = seq
    delay(1);
    action stall <= True; endaction
    delay(2);
    action stall <= False; endaction
    await(recv == 6);
    action
      if (bad) $display("FAILED");
      else $display("PASS axi4stream: mkAxisBind + mkAxisAdopt passed with backpressure and tlast");
      $finish(bad ? 1 : 0);
    endaction
  endseq;

  FSM fsm <- mkFSM(test);
  Reg#(Bool) go <- mkReg(False);
  Reg#(UInt#(12)) cyc <- mkReg(0);
  rule start (!go); go <= True; fsm.start; endrule
  rule wdt;
    cyc <= cyc + 1;
    if (cyc > 1000) begin $display("TIMEOUT"); $finish(1); end
  endrule
endmodule

endpackage

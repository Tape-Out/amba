package Axi4;

import MemIf::*;

typedef struct {
  Bit#(iw) id;
  Bit#(aw) addr;
  Bit#(8)  len;
  Bit#(3)  size;
  Bit#(2)  burst;
  Bit#(1)  lock;
  Bit#(4)  cache;
  Bit#(3)  prot;
} Axi4Ax#(numeric type aw, numeric type iw) deriving (Bits, FShow);

interface Axi4SlavePins#(numeric type aw, numeric type dw, numeric type iw);
  (* always_ready, always_enabled, prefix = "" *)
  method Action aw_in((* port = "awvalid" *) Bool     awvalid,
                      (* port = "awid" *)    Bit#(iw) awid,
                      (* port = "awaddr" *)  Bit#(aw) awaddr,
                      (* port = "awlen" *)   Bit#(8)  awlen,
                      (* port = "awsize" *)  Bit#(3)  awsize,
                      (* port = "awburst" *) Bit#(2)  awburst,
                      (* port = "awlock" *)  Bit#(1)  awlock,
                      (* port = "awcache" *) Bit#(4)  awcache,
                      (* port = "awprot" *)  Bit#(3)  awprot);
  (* always_ready, result = "awready" *) method Bool awready;

  (* always_ready, always_enabled, prefix = "" *)
  method Action w_in((* port = "wvalid" *) Bool               wvalid,
                     (* port = "wdata" *)  Bit#(dw)           wdata,
                     (* port = "wstrb" *)  Bit#(TDiv#(dw, 8)) wstrb,
                     (* port = "wlast" *)  Bool               wlast);
  (* always_ready, result = "wready" *) method Bool wready;

  (* always_ready, result = "bvalid" *) method Bool     bvalid;
  (* always_ready, result = "bid" *)    method Bit#(iw) bid;
  (* always_ready, result = "bresp" *)  method Bit#(2)  bresp;
  (* always_ready, always_enabled, prefix = "" *)
  method Action b_in((* port = "bready" *) Bool bready);

  (* always_ready, always_enabled, prefix = "" *)
  method Action ar_in((* port = "arvalid" *) Bool     arvalid,
                      (* port = "arid" *)    Bit#(iw) arid,
                      (* port = "araddr" *)  Bit#(aw) araddr,
                      (* port = "arlen" *)   Bit#(8)  arlen,
                      (* port = "arsize" *)  Bit#(3)  arsize,
                      (* port = "arburst" *) Bit#(2)  arburst,
                      (* port = "arlock" *)  Bit#(1)  arlock,
                      (* port = "arcache" *) Bit#(4)  arcache,
                      (* port = "arprot" *)  Bit#(3)  arprot);
  (* always_ready, result = "arready" *) method Bool arready;

  (* always_ready, result = "rvalid" *) method Bool     rvalid;
  (* always_ready, result = "rid" *)    method Bit#(iw) rid;
  (* always_ready, result = "rdata" *)  method Bit#(dw) rdata;
  (* always_ready, result = "rresp" *)  method Bit#(2)  rresp;
  (* always_ready, result = "rlast" *)  method Bool     rlast;
  (* always_ready, always_enabled, prefix = "" *)
  method Action r_in((* port = "rready" *) Bool rready);
endinterface

interface Axi4MasterPins#(numeric type aw, numeric type dw, numeric type iw);
  (* always_ready, result = "awvalid" *) method Bool     awvalid;
  (* always_ready, result = "awid" *)    method Bit#(iw) awid;
  (* always_ready, result = "awaddr" *)  method Bit#(aw) awaddr;
  (* always_ready, result = "awlen" *)   method Bit#(8)  awlen;
  (* always_ready, result = "awsize" *)  method Bit#(3)  awsize;
  (* always_ready, result = "awburst" *) method Bit#(2)  awburst;
  (* always_ready, result = "awlock" *)  method Bit#(1)  awlock;
  (* always_ready, result = "awcache" *) method Bit#(4)  awcache;
  (* always_ready, result = "awprot" *)  method Bit#(3)  awprot;
  (* always_ready, always_enabled, prefix = "" *)
  method Action awready((* port = "awready" *) Bool r);

  (* always_ready, result = "wvalid" *) method Bool               wvalid;
  (* always_ready, result = "wdata" *)  method Bit#(dw)           wdata;
  (* always_ready, result = "wstrb" *)  method Bit#(TDiv#(dw, 8)) wstrb;
  (* always_ready, result = "wlast" *)  method Bool               wlast;
  (* always_ready, always_enabled, prefix = "" *)
  method Action wready((* port = "wready" *) Bool r);

  (* always_ready, always_enabled, prefix = "" *)
  method Action b_in((* port = "bvalid" *) Bool     bv,
                     (* port = "bid" *)    Bit#(iw) bid,
                     (* port = "bresp" *)  Bit#(2)  bresp);
  (* always_ready, result = "bready" *) method Bool bready;

  (* always_ready, result = "arvalid" *) method Bool     arvalid;
  (* always_ready, result = "arid" *)    method Bit#(iw) arid;
  (* always_ready, result = "araddr" *)  method Bit#(aw) araddr;
  (* always_ready, result = "arlen" *)   method Bit#(8)  arlen;
  (* always_ready, result = "arsize" *)  method Bit#(3)  arsize;
  (* always_ready, result = "arburst" *) method Bit#(2)  arburst;
  (* always_ready, result = "arlock" *)  method Bit#(1)  arlock;
  (* always_ready, result = "arcache" *) method Bit#(4)  arcache;
  (* always_ready, result = "arprot" *)  method Bit#(3)  arprot;
  (* always_ready, always_enabled, prefix = "" *)
  method Action arready((* port = "arready" *) Bool r);

  (* always_ready, always_enabled, prefix = "" *)
  method Action r_in((* port = "rvalid" *) Bool     rv,
                     (* port = "rid" *)    Bit#(iw) rid,
                     (* port = "rdata" *)  Bit#(dw) rdata,
                     (* port = "rresp" *)  Bit#(2)  rresp,
                     (* port = "rlast" *)  Bool     rlast);
  (* always_ready, result = "rready" *) method Bool rready;
endinterface

function Bit#(aw) axi4BeatAddr(Bit#(aw) base, Bit#(8) beat, Bit#(3) size, Bit#(2) burst)
    provisos (Add#(_a, 8, aw));
  Bit#(aw) off = zeroExtend(beat) << size;
  return (burst == 2'b00) ? base : (base + off);
endfunction

function Bit#(2) axi4Resp(Bool err, Bool excl);
  return err ? 2'b10 : (excl ? 2'b01 : 2'b00);
endfunction

typedef enum { BIdle, BWrBeat, BWrWait, BWrRsp, BRdReq, BRdWait, BRdRsp } BindSt deriving (Bits, Eq);

module mkAxi4BindT#(MemTarget#(aw, dw, iw) t)(Axi4SlavePins#(aw, dw, iw))
    provisos (Add#(_a, 8, aw));
  Wire#(Tuple2#(Bool, Axi4Ax#(aw, iw)))                    awIn <- mkDWire(tuple2(False, unpack(0)));
  Wire#(Tuple4#(Bool, Bit#(dw), Bit#(TDiv#(dw, 8)), Bool)) wIn  <- mkDWire(tuple4(False, 0, 0, False));
  Wire#(Bool)                                              bIn  <- mkDWire(False);
  Wire#(Tuple2#(Bool, Axi4Ax#(aw, iw)))                    arIn <- mkDWire(tuple2(False, unpack(0)));
  Wire#(Bool)                                              rIn  <- mkDWire(False);

  Reg#(Maybe#(Axi4Ax#(aw, iw))) awH <- mkReg(tagged Invalid);
  Reg#(Maybe#(Axi4Ax#(aw, iw))) arH <- mkReg(tagged Invalid);

  Reg#(BindSt)          st     <- mkReg(BIdle);
  Reg#(Axi4Ax#(aw, iw)) cur    <- mkReg(unpack(0));
  Reg#(Bit#(8))         beat   <- mkReg(0);
  Reg#(Bool)            wrErr  <- mkReg(False);
  Reg#(Bool)            wrExcl <- mkReg(True);
  Reg#(Bit#(dw))        rdData <- mkReg(0);
  Reg#(Bit#(2))         rdResp <- mkReg(0);
  Reg#(Bool)            rdLast <- mkReg(False);

  Bool awRdy = !isValid(awH);
  Bool arRdy = !isValid(arH);

  rule drive_t;
    match {.wv, .wd, .ws, .wl} = wIn;
    if (st == BWrBeat && wv) begin
      t.req(True, MemReq {
        addr: axi4BeatAddr(cur.addr, beat, cur.size, cur.burst),
        write: True, wdata: wd, wstrb: ws,
        len: cur.len, size: cur.size, burst: cur.burst, id: cur.id,
        last: (beat == cur.len) || wl,
        lock: cur.lock == 1, amo: 0, prot: cur.prot, cache: cur.cache });
    end else if (st == BRdReq) begin
      t.req(True, MemReq {
        addr: axi4BeatAddr(cur.addr, beat, cur.size, cur.burst),
        write: False, wdata: 0, wstrb: 0,
        len: cur.len, size: cur.size, burst: cur.burst, id: cur.id,
        last: (beat == cur.len),
        lock: cur.lock == 1, amo: 0, prot: cur.prot, cache: cur.cache });
    end else begin
      t.req(False, unpack(0));
    end
  endrule

  rule step;
    match {.awv, .awa} = awIn;
    match {.wv, .wd, .ws, .wl} = wIn;
    match {.arv, .ara} = arIn;

    Maybe#(Axi4Ax#(aw, iw)) nAw = (awv && awRdy) ? tagged Valid awa : awH;
    Maybe#(Axi4Ax#(aw, iw)) nAr = (arv && arRdy) ? tagged Valid ara : arH;

    case (st)
      BIdle: begin
        if (arH matches tagged Valid .a) begin
          cur <= a;
          beat <= 0;
          st <= BRdReq;
          nAr = (arv && arRdy) ? tagged Valid ara : tagged Invalid;
        end else if (awH matches tagged Valid .a) begin
          cur <= a;
          beat <= 0;
          wrErr <= False;
          wrExcl <= True;
          st <= BWrBeat;
          nAw = (awv && awRdy) ? tagged Valid awa : tagged Invalid;
        end
      end
      BWrBeat: begin
        if (wv && t.ready) st <= BWrWait;
      end
      BWrWait: begin
        if (t.rspValid) begin
          if (t.rsp.err) wrErr <= True;
          if (!t.rsp.excl) wrExcl <= False;
          if (beat == cur.len) st <= BWrRsp;
          else begin
            beat <= beat + 1;
            st <= BWrBeat;
          end
        end
      end
      BWrRsp: begin
        if (bIn) st <= BIdle;
      end
      BRdReq: begin
        if (t.ready) st <= BRdWait;
      end
      BRdWait: begin
        if (t.rspValid) begin
          rdData <= t.rsp.rdata;
          rdResp <= axi4Resp(t.rsp.err, (cur.lock == 1) && t.rsp.excl);
          rdLast <= (beat == cur.len);
          st <= BRdRsp;
        end
      end
      BRdRsp: begin
        if (rIn) begin
          if (rdLast) st <= BIdle;
          else begin
            beat <= beat + 1;
            st <= BRdReq;
          end
        end
      end
    endcase

    awH <= nAw;
    arH <= nAr;
  endrule

  method Action aw_in(Bool awvalid, Bit#(iw) awid, Bit#(aw) awaddr, Bit#(8) awlen,
                      Bit#(3) awsize, Bit#(2) awburst, Bit#(1) awlock, Bit#(4) awcache, Bit#(3) awprot);
    awIn <= tuple2(awvalid, Axi4Ax { id: awid, addr: awaddr, len: awlen, size: awsize,
                                     burst: awburst, lock: awlock, cache: awcache, prot: awprot });
  endmethod
  method Bool awready = awRdy;

  method Action w_in(Bool wvalid, Bit#(dw) wdata, Bit#(TDiv#(dw, 8)) wstrb, Bool wlast);
    wIn <= tuple4(wvalid, wdata, wstrb, wlast);
  endmethod
  method Bool wready = (st == BWrBeat) && t.ready;

  method Bool     bvalid = (st == BWrRsp);
  method Bit#(iw) bid    = cur.id;
  method Bit#(2)  bresp  = axi4Resp(wrErr, (cur.lock == 1) && wrExcl);
  method Action b_in(Bool bready); bIn <= bready; endmethod

  method Action ar_in(Bool arvalid, Bit#(iw) arid, Bit#(aw) araddr, Bit#(8) arlen,
                      Bit#(3) arsize, Bit#(2) arburst, Bit#(1) arlock, Bit#(4) arcache, Bit#(3) arprot);
    arIn <= tuple2(arvalid, Axi4Ax { id: arid, addr: araddr, len: arlen, size: arsize,
                                     burst: arburst, lock: arlock, cache: arcache, prot: arprot });
  endmethod
  method Bool arready = arRdy;

  method Bool     rvalid = (st == BRdRsp);
  method Bit#(iw) rid    = cur.id;
  method Bit#(dw) rdata  = rdData;
  method Bit#(2)  rresp  = rdResp;
  method Bool     rlast  = rdLast;
  method Action r_in(Bool rready); rIn <= rready; endmethod
endmodule

module mkAxi4Adopt#(Axi4SlavePins#(aw, dw, iw) sl)(MemTarget#(aw, dw, iw));
  Wire#(Bool)              inV <- mkDWire(False);
  Wire#(MemReq#(aw, dw, iw)) inR <- mkDWire(unpack(0));

  Reg#(Bool) wrActive <- mkReg(False);
  Reg#(Bool) awSent   <- mkReg(False);
  Reg#(Bool) wrWaitB  <- mkReg(False);
  Reg#(Bool) rdActive <- mkReg(False);
  Reg#(Bool) rdWaitR  <- mkReg(False);
  Reg#(Bit#(iw)) curId <- mkReg(0);

  Bool isWr = inV && inR.write && !wrWaitB && !rdActive && !rdWaitR;
  Bool isRd = inV && !inR.write && !wrActive && !wrWaitB && !rdWaitR;

  Bool awV = isWr && !wrActive && !awSent;
  Bool wV  = isWr;
  Bool arV = isRd && !rdActive;

  Bool wrBeatAccepted = isWr && (!awV || sl.awready) && sl.wready;
  Bool rdReqAccepted  = arV && sl.arready;

  rule drive_sl;
    sl.aw_in(awV, inR.id, inR.addr, inR.len, inR.size, inR.burst, pack(inR.lock), inR.cache, inR.prot);
    sl.w_in(wV, inR.wdata, inR.wstrb, inR.last);
    sl.b_in(wrWaitB);
    sl.ar_in(arV, inR.id, inR.addr, inR.len, inR.size, inR.burst, pack(inR.lock), inR.cache, inR.prot);
    sl.r_in(rdWaitR);
  endrule

  rule step;
    if (wrWaitB) begin
      if (sl.bvalid) begin
        wrWaitB <= False;
        wrActive <= False;
        awSent <= False;
      end
    end else if (isWr) begin
      if (awV && sl.awready && !sl.wready) awSent <= True;
      if (wrBeatAccepted) begin
        awSent <= False;
        curId <= inR.id;
        if (inR.last) begin
          wrActive <= False;
          wrWaitB <= True;
        end else begin
          wrActive <= True;
        end
      end
    end

    if (rdWaitR) begin
      if (sl.rvalid && sl.rlast) rdWaitR <= False;
    end else if (rdReqAccepted) begin
      rdWaitR <= True;
      curId <= inR.id;
    end
  endrule

  method Action req(Bool valid, MemReq#(aw, dw, iw) r);
    inV <= valid;
    inR <= r;
  endmethod
  method Bool ready = !wrWaitB && !rdActive && !rdWaitR &&
                    (inR.write ? (((!awSent && !wrActive) ? sl.awready : True) && sl.wready)
                               : (!wrActive && sl.arready));
  method Bool rspValid = (wrWaitB && sl.bvalid) || (rdWaitR && sl.rvalid);
  method MemRsp#(dw, iw) rsp;
    if (wrWaitB)
      return MemRsp { rdata: 0, err: sl.bresp[1] == 1, last: True, id: sl.bid, excl: sl.bresp == 2'b01 };
    else
      return MemRsp { rdata: sl.rdata, err: sl.rresp[1] == 1, last: sl.rlast, id: sl.rid, excl: sl.rresp == 2'b01 };
  endmethod
endmodule

endpackage

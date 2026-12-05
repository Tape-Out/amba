package Axi4Stream;

import Stream::*;

// AMBA AXI4-Stream（ARM IHI 0051）：TVALID/TREADY 握手，TDATA/TKEEP/TLAST 映射到 Stream 契约。
// kw = dw / 8，保持零额外控制信号开销。

interface AxisMasterPins#(numeric type dw, numeric type kw);
  (* always_ready, result = "tvalid" *) method Bool     tvalid;
  (* always_ready, result = "tdata" *)  method Bit#(dw) tdata;
  (* always_ready, result = "tkeep" *)  method Bit#(kw) tkeep;
  (* always_ready, result = "tlast" *)  method Bool     tlast;
  (* always_ready, always_enabled, prefix = "" *)
  method Action tready((* port = "tready" *) Bool r);
endinterface

interface AxisSlavePins#(numeric type dw, numeric type kw);
  (* always_ready, always_enabled, prefix = "" *)
  method Action t_in((* port = "tvalid" *) Bool     v,
                     (* port = "tdata" *)  Bit#(dw) d,
                     (* port = "tkeep" *)  Bit#(kw) k,
                     (* port = "tlast" *)  Bool     l);
  (* always_ready, result = "tready" *) method Bool tready;
endinterface

// 源端绑定到 AXI4-Stream 主端口。
module mkAxisBind#(StreamSrc#(dw, kw) s)(AxisMasterPins#(dw, kw));
  method Bool     tvalid = s.valid;
  method Bit#(dw) tdata  = s.data.data;
  method Bit#(kw) tkeep  = s.data.keep;
  method Bool     tlast  = s.data.last;
  method Action tready(Bool r);
    s.ready(r);
  endmethod
endmodule

// AXI4-Stream 从端口接到宿端。
module mkAxisAdopt#(StreamSnk#(dw, kw) d)(AxisSlavePins#(dw, kw));
  method Action t_in(Bool v, Bit#(dw) d_, Bit#(kw) k, Bool l);
    d.beat(v, Beat { data: d_, keep: k, last: l });
  endmethod
  method Bool tready = d.ready;
endmodule

interface AxisWire#(numeric type dw, numeric type kw);
  interface AxisSlavePins#(dw, kw)  slave;
  interface AxisMasterPins#(dw, kw) master;
endinterface

module mkAxisWire(AxisWire#(dw, kw));
  Wire#(Tuple4#(Bool, Bit#(dw), Bit#(kw), Bool)) beatW <- mkDWire(tuple4(False, 0, 0, False));
  Wire#(Bool)                                    rdyW  <- mkDWire(False);

  interface AxisSlavePins slave;
    method Action t_in(Bool v, Bit#(dw) d, Bit#(kw) k, Bool l);
      beatW <= tuple4(v, d, k, l);
    endmethod
    method Bool tready = rdyW;
  endinterface

  interface AxisMasterPins master;
    method Bool     tvalid = tpl_1(beatW);
    method Bit#(dw) tdata  = tpl_2(beatW);
    method Bit#(kw) tkeep  = tpl_3(beatW);
    method Bool     tlast  = tpl_4(beatW);
    method Action tready(Bool r);
      rdyW <= r;
    endmethod
  endinterface
endmodule

endpackage

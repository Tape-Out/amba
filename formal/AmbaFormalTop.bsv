package AmbaFormalTop;

import RegIf::*;
import Apb4::*;

interface AmbaFormalIfc;
  (* always_ready, always_enabled *)
  method Action apbReq(Bit#(8) paddr, Bit#(3) pprot, Bool psel, Bool penable,
                       Bool pwrite, Bit#(32) pwdata, Bit#(4) pstrb);
  (* always_ready *) method Bool     apbReady;
  (* always_ready *) method Bit#(32) apbRdata;
  (* always_ready *) method Bool     apbSlverr;
endinterface

(* synthesize *)
module mkAmbaFormalTop(AmbaFormalIfc);
  Reg#(Bit#(32)) word <- mkReg(32'hA5A5_5A5A);

  RegIf#(8, 32) rf = interface RegIf;
      method ActionValue#(RegRsp#(32)) access(RegReq#(8, 32) r);
        if (r.addr != 0)
          return regErr;
        else begin
          if (r.write)
            word <= applyStrb(word, r.wdata, r.wstrb);
          return regOk(word);
        end
      endmethod
    endinterface;

  Apb4SlavePins#(8, 32) sl <- mkApb4Bind(rf);

  method Action apbReq(Bit#(8) paddr, Bit#(3) pprot, Bool psel, Bool penable,
                       Bool pwrite, Bit#(32) pwdata, Bit#(4) pstrb) =
    sl.req(paddr, pprot, psel, penable, pwrite, pwdata, pstrb);
  method Bool     apbReady  = sl.pready;
  method Bit#(32) apbRdata  = sl.prdata;
  method Bool     apbSlverr = sl.pslverr;
endmodule

endpackage

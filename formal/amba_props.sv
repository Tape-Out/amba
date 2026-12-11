module amba_props (
  input logic        clk,
  input logic        rst_n,
  input logic [7:0]  paddr,
  input logic [2:0]  pprot,
  input logic        psel,
  input logic        penable,
  input logic        pwrite,
  input logic [31:0] pwdata,
  input logic [3:0]  pstrb
);
  logic        pready, pslverr;
  logic [31:0] prdata;
  logic [2:0]  cyc;
  logic [31:0] shadow_word;

  mkAmbaFormalTop dut (
    .CLK(clk),
    .RST_N(rst_n),
    .apbReq_paddr(paddr),
    .apbReq_pprot(pprot),
    .apbReq_psel(psel),
    .apbReq_penable(penable),
    .apbReq_pwrite(pwrite),
    .apbReq_pwdata(pwdata),
    .apbReq_pstrb(pstrb),
    .apbReady(pready),
    .apbRdata(prdata),
    .apbSlverr(pslverr)
  );

  function automatic logic [31:0] apply_strb(logic [31:0] o, logic [31:0] n, logic [3:0] s);
    apply_strb[7:0]   = s[0] ? n[7:0]   : o[7:0];
    apply_strb[15:8]  = s[1] ? n[15:8]  : o[15:8];
    apply_strb[23:16] = s[2] ? n[23:16] : o[23:16];
    apply_strb[31:24] = s[3] ? n[31:24] : o[31:24];
  endfunction

  initial cyc = 3'd0;
  always @(*) assume (rst_n == (cyc != 3'd0));

  always @(posedge clk) begin
    cyc <= (cyc == 3'd7) ? 3'd7 : (cyc + 3'd1);
    if (!rst_n) begin
      shadow_word <= 32'hA5A5_5A5A;
    end else if (psel && penable && pwrite && paddr == 8'h00) begin
      shadow_word <= apply_strb(shadow_word, pwdata, pstrb);
    end
  end

  always @(posedge clk) if (rst_n) begin
    p_zero_wait_ready: assert (pready == 1'b1);
    if (psel && penable && paddr != 8'h00) begin
      p_unmapped_slverr: assert (pslverr == 1'b1);
    end
    if (psel && penable && !pwrite && paddr == 8'h00) begin
      p_read_no_err: assert (pslverr == 1'b0);
      p_setup_no_write_and_strb: assert (prdata == shadow_word);
    end
  end
endmodule

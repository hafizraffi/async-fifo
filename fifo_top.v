`timescale 1ns / 1ps


module fifo_top#(parameter DEPTH=8, D_WIDTH=8, PTR_WIDTH=3)(
    input w_en,r_en,w_clk,r_clk,wrst_n,rrst_n,
    input [D_WIDTH-1:0]d_in,
    output [D_WIDTH-1:0]d_out,
    output full,empty
    );
    wire [PTR_WIDTH:0] b_rptr,g_rptr;
    wire [PTR_WIDTH:0] b_wptr,g_wptr;
    wire [PTR_WIDTH:0] g_rptr_syn, g_wptr_syn;
    
    flop2syn#(PTR_WIDTH) synr2w(w_clk,wrst_n,g_rptr,g_rptr_syn);
    flop2syn#(PTR_WIDTH) synw2r(r_clk,rrst_n,g_wptr,g_wptr_syn);
    
    w_full#(PTR_WIDTH) write(w_en,w_clk,wrst_n,g_rptr_syn,g_wptr,b_wptr,full);
    r_empty#(PTR_WIDTH) read(r_en,r_clk,rrst_n,g_wptr_syn,g_rptr,b_rptr,empty);
    fifo_mem#(DEPTH,D_WIDTH,PTR_WIDTH) memory(w_en,w_clk,r_en,r_clk,full,empty,b_rptr[PTR_WIDTH-1:0],b_wptr[PTR_WIDTH-1:0],d_in,d_out);
endmodule
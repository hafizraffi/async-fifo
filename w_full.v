`timescale 1ns / 1ps


module w_full #(parameter PTR_WIDTH=3)(
    input w_en,w_clk,wrst_n,
    input [PTR_WIDTH:0] g_rptr,
    output reg [PTR_WIDTH:0] g_wptr, b_wptr,
    output reg full
    );
    wire wfull;
    wire [PTR_WIDTH:0] g_wptr_n,b_wptr_n;
    
    assign b_wptr_n=b_wptr+(w_en&!full);
    assign g_wptr_n=b_wptr_n^(b_wptr_n>>1);
    assign wfull=(g_wptr_n=={~g_rptr[PTR_WIDTH:PTR_WIDTH-1],g_rptr[PTR_WIDTH-2:0]});
    
    always@(posedge w_clk or negedge wrst_n) begin
        if(!wrst_n) begin
            g_wptr<=0;
            b_wptr<=0;
            full<=0;
        end
        else begin
            g_wptr<=g_wptr_n;
            b_wptr<=b_wptr_n;
            full<=wfull;
        end
    end   
endmodule
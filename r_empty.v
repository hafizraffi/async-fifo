`timescale 1ns / 1ps


module r_empty #(parameter PTR_WIDTH=3)(
    input r_en,r_clk,rrst_n,
    input [PTR_WIDTH:0] g_wptr,
    output reg [PTR_WIDTH:0] g_rptr, b_rptr,
    output reg empty
    );
    wire rempty;
    wire [PTR_WIDTH:0] g_rptr_n,b_rptr_n;
    
    assign b_rptr_n=b_rptr+(r_en&!empty);
    assign g_rptr_n=b_rptr_n^(b_rptr_n>>1);
    assign rempty=(g_rptr_n==g_wptr);
    
    always@(posedge r_clk or negedge rrst_n) begin
        if(!rrst_n) begin
            g_rptr<=0;
            b_rptr<=0;
            empty<=1;
        end
        else begin
            g_rptr<=g_rptr_n;
            b_rptr<=b_rptr_n;
            empty<=rempty;
        end
    end   
endmodule
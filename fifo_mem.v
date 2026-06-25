`timescale 1ns / 1ps


module fifo_mem#(parameter DEPTH=8, WIDTH=8, PTR_WIDTH=3)(
    input w_en,w_clk,r_en,r_clk,
    input full,empty,
    input [PTR_WIDTH-1:0]raddr,waddr,
    input [WIDTH-1:0]d_in,
    output reg [WIDTH-1:0]d_out
    );
    reg [WIDTH-1:0]fifo[0:DEPTH-1];
    always@(posedge w_clk)begin
        if(w_en & !full) begin
            fifo[waddr]<=d_in;
        end
    end
    always@(posedge r_clk)begin
        if(r_en & !empty) begin
            d_out<=fifo[raddr];
        end
    end
endmodule    
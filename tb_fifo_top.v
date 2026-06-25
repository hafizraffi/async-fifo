`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.06.2026 22:43:26
// Design Name: 
// Module Name: tb_fifo_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module fifo_top_tb;

parameter DEPTH     = 8;
parameter D_WIDTH   = 8;
parameter PTR_WIDTH = 3;

reg w_clk;
reg r_clk;
reg wrst_n;
reg rrst_n;
reg w_en;
reg r_en;
reg [D_WIDTH-1:0] d_in;

wire [D_WIDTH-1:0] d_out;
wire full;
wire empty;

fifo_top #(
    .DEPTH(DEPTH),
    .D_WIDTH(D_WIDTH),
    .PTR_WIDTH(PTR_WIDTH)
)dut(
    .w_en(w_en),
    .r_en(r_en),
    .w_clk(w_clk),
    .r_clk(r_clk),
    .wrst_n(wrst_n),
    .rrst_n(rrst_n),
    .d_in(d_in),
    .d_out(d_out),
    .full(full),
    .empty(empty)
);

always #5  w_clk = ~w_clk;
always #9  r_clk = ~r_clk;

integer i;
integer seed = 7;

initial begin

    w_clk = 0;
    r_clk = 0;

    w_en = 0;
    r_en = 0;

    d_in = 0;

    wrst_n = 0;
    rrst_n = 0;

    //------------------------
    // Reset
    //------------------------

    #40;

    wrst_n = 1;
    rrst_n = 1;

    #30;

    //------------------------
    // TEST 1
    //------------------------

    $display("\nTEST 1 : Write one word");

    @(posedge w_clk);
    w_en = 1;
    d_in = 8'hAA;

    @(posedge w_clk);
    w_en = 0;

    #80;

    @(posedge r_clk);
    r_en = 1;

    @(posedge r_clk);
    r_en = 0;

    #20;

    //------------------------
    // TEST 2
    //------------------------

    $display("\nTEST 2 : Fill FIFO");

    for(i=0;i<DEPTH;i=i+1)
    begin
        @(posedge w_clk);

        if(!full)
        begin
            w_en = 1;
            d_in = i;
        end

        @(posedge w_clk);
        w_en = 0;
    end

    #80;

    if(full)
        $display("PASS : FULL asserted");
    else
        $display("FAIL : FULL not asserted");

    //------------------------
    // TEST 3
    //------------------------

    $display("\nTEST 3 : Overflow");

    repeat(3)
    begin

        @(posedge w_clk);

        w_en = 1;
        d_in = $random(seed);

    end

    @(posedge w_clk);
    w_en = 0;

    #50;

    //------------------------
    // TEST 4
    //------------------------

    $display("\nTEST 4 : Empty FIFO");

    while(!empty)
    begin

        @(posedge r_clk);

        r_en = 1;

        @(posedge r_clk);

        r_en = 0;

    end

    #40;

    if(empty)
        $display("PASS : EMPTY asserted");
    else
        $display("FAIL : EMPTY not asserted");

    //------------------------
    // TEST 5
    //------------------------

    $display("\nTEST 5 : Underflow");

    repeat(3)
    begin

        @(posedge r_clk);

        r_en = 1;

        @(posedge r_clk);

        r_en = 0;

    end

    //------------------------
    // TEST 6
    //------------------------

    $display("\nTEST 6 : Simultaneous Read/Write");

    fork

    begin
        repeat(20)
        begin

            @(posedge w_clk);

            if(!full)
            begin
                w_en = 1;
                d_in = $random(seed);
            end
            else
                w_en = 0;

        end

        w_en = 0;

    end

    begin
        repeat(20)
        begin

            @(posedge r_clk);

            if(!empty)
                r_en = 1;
            else
                r_en = 0;

        end

        r_en = 0;

    end

    join

    #200;

    $display("\nSimulation Finished");

    $finish;

end

initial
begin

    $monitor(
    "T=%0t WEN=%b REN=%b DIN=%h DOUT=%h FULL=%b EMPTY=%b",
    $time,
    w_en,
    r_en,
    d_in,
    d_out,
    full,
    empty);

end

endmodule


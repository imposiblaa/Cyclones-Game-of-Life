`timescale 1ns / 1ps
module VGA_Controller #(

    parameter int        WIDTH = 1280,
    parameter int       HEIGHT = 720,

    parameter int H_FRONTPORCH = 110,
    parameter int       H_SYNC = 40,
    parameter int  H_BACKPORCH = 220, 

    parameter int V_FRONTPORCH = 5,
    parameter int       V_SYNC = 5,
    parameter int  V_BACKPORCH = 20,

    parameter int   START_ADDR = 16'h100

) (clk_50, reset, VGA_R, VGA_G, VGA_B, VGA_CLK, VGA_SYNC_N, VGA_BLANK_N, VGA_VS, VGA_HS,
   ddr3_address, ddr3_burstcount, ddr3_waitrequest, ddr3_readdata, ddr3_readdatavalid, ddr3_read,
   clk_74, fifo_usedw);

    output logic [7:0] VGA_R, VGA_G, VGA_B;
    output logic VGA_CLK, VGA_SYNC_N, VGA_BLANK_N, VGA_VS, VGA_HS;
    input logic clk_50, reset;

    output logic [27:0]     ddr3_address;
    output logic [7:0]      ddr3_burstcount;
    input  logic            ddr3_waitrequest;
    input  logic [127:0]    ddr3_readdata;
    input  logic            ddr3_readdatavalid;
    output logic            ddr3_read;

    output logic clk_74;

    output logic [7:0] fifo_usedw;

    logic locked;

    logic [$clog2(WIDTH+H_FRONTPORCH+H_SYNC+H_BACKPORCH):0] hcount;
    logic [$clog2(HEIGHT+V_FRONTPORCH+V_SYNC+V_BACKPORCH):0] vcount;
    logic reset_timer;

    CLOCK74_PLL c74_gen(.refclk(clk_50), .rst(reset), .locked, .outclk_0(clk_74));

    assign reset_timer = ~locked | reset;
    VGA_Timing #(
        .WIDTH(WIDTH), .HEIGHT(HEIGHT), .H_FRONTPORCH(H_FRONTPORCH), .H_SYNC(H_SYNC), .H_BACKPORCH(H_BACKPORCH), .V_FRONTPORCH(V_FRONTPORCH), .V_SYNC(V_SYNC), .V_BACKPORCH(V_BACKPORCH)
    ) v_time (
        .clk_74, .reset(reset_timer), .hcount, .vcount, .VGA_CLK, .VGA_SYNC_N, .VGA_BLANK_N, .VGA_VS, .VGA_HS
    );

    Framebuffer_Read #(
        .WIDTH(WIDTH), .HEIGHT(HEIGHT), .H_BLANK_END(WIDTH + H_FRONTPORCH + H_SYNC + H_BACKPORCH), .V_BLANK_END(HEIGHT + V_FRONTPORCH + V_SYNC + V_BACKPORCH), .START_ADDR(START_ADDR)
    ) fbr (
        .clk_74, .reset, .hcount, .vcount, .px_r(VGA_R), .px_g(VGA_G), .px_b(VGA_B), .ddr3_address, .ddr3_burstcount, .ddr3_waitrequest, .ddr3_readdata, .ddr3_readdatavalid, .ddr3_read, .fifo_usedw
    );


endmodule



module VGA_Controller_testbench ();
    logic [7:0] VGA_R, VGA_G, VGA_B;
    logic VGA_CLK, VGA_SYNC_N, VGA_BLANK_N, VGA_VS, VGA_HS;
    logic clk_50, reset;

    parameter CLOCK_50_PERIOD = 20;
    parameter CLOCK_74_PERIOD = 13.47;
    initial begin
        clk_50 <= 0;
        forever #(CLOCK_50_PERIOD/2) clk_50 = ~clk_50;
    end


    logic [1:0] vscount;

    VGA_Controller dut (.clk_50, .reset, .VGA_R, .VGA_G, .VGA_B, .VGA_CLK, .VGA_SYNC_N, .VGA_BLANK_N, .VGA_VS, .VGA_HS);

    initial begin
        reset <= 1; #200;
        reset <=0;
        vscount <= 0;
    end

    always @(negedge VGA_VS) begin
        vscount <= vscount + 1;
        if (vscount == 3)
            $stop;

    end

endmodule
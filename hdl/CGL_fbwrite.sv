`timescale 1ns / 1ps
module CGL_fbwrite #(
    parameter int WIDTH,
    parameter int HEIGHT,
    parameter int BUS_WIDTH = 8,

    parameter int RES_X = 1280,
    parameter int RES_Y = 720,

    parameter int CRIT_ZOOM = (HEIGHT + RES_Y - 1) / RES_Y // Number of zoom levels where each pixel represents more than 1 cell
) (
    input  logic clk,
    input  logic reset,

    input  logic [$clog2(WIDTH)-1:0] cx,
    input  logic [$clog2(HEIGHT)-1:0] cy,

    input  logic [$clog2(WIDTH)-1:0] vx,
    input  logic [$clog2(HEIGHT)-1:0] vy,

    output logic [$clog2(WIDTH)-1:0] rx,
    output logic [$clog2(HEIGHT)-1:0] ry,
    input  logic [BUS_WIDTH-1:0] data_in,

    input  logic [3:0] zoom,

    output logic complete,

	output logic [27:0] 	sdram0_data_address, 
	output logic [7:0] 	    sdram0_data_burstcount, 
	input  logic 			sdram0_data_waitrequest, 
	output logic [127:0] 	sdram0_data_writedata, 
	output logic [15:0] 	sdram0_data_byteenable, 
	output logic 			sdram0_data_write
);

    logic fifo_wrreq;
    logic fifo_empty;
    logic fifo_full;
    logic fifo_sclr;
    logic fifo_rdreq;
    logic [7:0] fifo_usedw;


    logic [$clog2(RES_X)-1:0] px_x;
    logic [$clog2(RES_Y)-1:0] px_y;

    logic [$clog2(RES_X)-1:0] x_offset;
    logic [$clog2(RES_Y)-1:0] y_offset;

    logic [$clog2(RES_Y)-1:0] px_per_cell;

    logic       queue_write;
    logic [7:0] writes_left;

    logic [127:0] px_reg;
    logic [2:0]   px_index;

    FBLINE_FIFO lfifo (.clock(clk), .data(px_reg), .rdreq(fifo_rdreq), .sclr(fifo_sclr), .wrreq(fifo_wrreq),
                       .empty(fifo_empty), .full(fifo_full), .q(sdram0_data_writedata), .usedw(fifo_usedw));

    always_ff @(posedge clk) begin
        if (reset) begin
            px_x <= 0;
            px_y <= 0;
            complete <= 0;
            px_index <= -1;
            fifo_wrreq <= 0;
            queue_write <= 0;
            writes_left <= 0;
            fifo_sclr <= 1;
        end else if (~complete & ~fifo_full) begin
            fifo_sclr <= 0;
            px_x <= px_x + 1;

            if (px_x + 1 >= WIDTH) begin
                px_x <= 0;
                px_y <= px_y + 1;
                if (px_y + 1 >= HEIGHT)
                    complete <= 1;
            end

            px_reg <= px_reg >> 24;
            px_reg[119:96] <= {24{data_in[rx % BUS_WIDTH]}};
            px_index <= px_index + 1;
            fifo_wrreq <= 0;
            if (px_index == 4) begin
                px_index <= 0;
                fifo_wrreq <= 1;
            end

            if (~fifo_empty & writes_left == 0) 
                queue_write <= 1;

            if (queue_write) begin
                queue_write <= 0;
                writes_left <= fifo_usedw;
                sdram0_data_burstcount <= fifo_usedw;
                sdram0_data_address <= px_y * ((RES_X + 5/2)/5) + (px_x/5) - fifo_usedw - 1;
            end

            if (writes_left != 0 & ~sdram0_data_waitrequest)
                writes_left <= writes_left - 1;
        end
    end

    always_comb begin
        sdram0_data_write = writes_left != 0;
        fifo_rdreq = queue_write | (writes_left != 0 & ~sdram0_data_waitrequest);

        sdram0_data_byteenable = '1;

        if (zoom >= CRIT_ZOOM) begin
            px_per_cell = 2**(zoom-CRIT_ZOOM);

            rx = vx + (px_x - (RES_X - px_per_cell)/2) / (px_per_cell);
            ry = vy + (px_y - (RES_Y - px_per_cell)/2) / (px_per_cell);
        end else begin
            px_per_cell = 0;
            rx = 0;
            ry = 0;
        end
    end

endmodule


module CGL_fbwrite_testbench ();
    logic clk;
    logic reset;

    logic [2:0] cx;
    logic [2:0] cy;

    logic [2:0] vx;
    logic [2:0] vy;

    logic [2:0] rx;
    logic [2:0] ry;
    logic data_in;

    logic [3:0] zoom;

    logic complete;

	logic [27:0] 	sdram0_data_address; 
	logic [7:0] 	sdram0_data_burstcount; 
	logic 			sdram0_data_waitrequest; 
	logic [127:0] 	sdram0_data_writedata; 
	logic [15:0] 	sdram0_data_byteenable; 
	logic 			sdram0_data_write;

    CGL_fbwrite #(.WIDTH(8), .HEIGHT(8), .BUS_WIDTH(1), .RES_X(10), .RES_Y(10)) dut 
        (.clk, .reset, .cx, .cy, .vx, .vy, .rx, .ry, .data_in, .zoom, .complete,
        .sdram0_data_address, .sdram0_data_burstcount, .sdram0_data_waitrequest, .sdram0_data_writedata, .sdram0_data_byteenable, .sdram0_data_write);


    initial begin
        clk = 0;
        forever #5 clk <= ~clk;
    end

    initial begin
        @(posedge clk);

        reset <= 1; @(posedge clk);
        zoom <= 1; vx <= 4; vy <= 4; data_in <= 1; sdram0_data_waitrequest <= 0;
        reset <= 0; repeat(64) @(posedge clk);
        reset <= 1; zoom <= 2; @(posedge clk);
        reset <= 0; repeat(16) @(posedge clk);
        reset <= 1; zoom <= 3; @(posedge clk);
        reset <= 0; repeat(16) @(posedge clk);
        $stop; @(posedge clk);
    end
endmodule
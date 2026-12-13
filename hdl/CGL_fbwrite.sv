`timescale 1ns / 1ps
module CGL_fbwrite #(
    parameter int WIDTH,
    parameter int HEIGHT,
    parameter int BUS_WIDTH = 8,

    parameter int RES_X = 1280,
    parameter int RES_Y = 720,

    parameter int CRIT_ZOOM = (HEIGHT + RES_Y - 1) / RES_Y, // Number of zoom levels where each pixel represents more than 1 cell

    parameter int START_ADDR = 16'h100
) (
    input  logic                        clk,
    input  logic                        reset,

    input  logic [$clog2(WIDTH)-1:0]    cx,
    input  logic [$clog2(HEIGHT)-1:0]   cy,
    input  logic [$clog2(WIDTH)-1:0]    vx,
    input  logic [$clog2(HEIGHT)-1:0]   vy,
    output logic [$clog2(WIDTH)-1:0]    rx,
    output logic [$clog2(HEIGHT)-1:0]   ry,

    input  logic [BUS_WIDTH-1:0]        data_in             [2],
    input  logic [3:0]                  zoom,
    output logic                        complete,
    input  logic                        show_colors,
    input  logic                        hide_cursor, 

	output logic [27:0] 	            ddr3_address, 
	output logic [7:0] 	                ddr3_burstcount, 
	input  logic 			            ddr3_waitrequest, 
	output logic [127:0] 	            ddr3_writedata, 
	output logic [15:0] 	            ddr3_byteenable, 
	output logic 			            ddr3_write
);

    logic                       fifo_wrreq;
    logic                       fifo_empty;
    logic                       fifo_full;
    logic                       fifo_sclr;
    logic                       fifo_rdreq;
    logic [7:0]                 fifo_usedw;


    logic [$clog2(RES_X)-1:0]   px_x;
    logic [$clog2(RES_Y)-1:0]   px_y;
    logic [$clog2(RES_X)-1:0]   x_offset;
    logic [$clog2(RES_Y)-1:0]   y_offset;
    logic [$clog2(RES_Y)-1:0]   px_per_cell;

    logic                       queue_write;
    logic [7:0]                 writes_left;
    logic [23:0]                px_newdata;
    logic [127:0]               px_reg;
    logic [2:0]                 px_index;
    logic                       rd_complete;
    logic                       fifo_wr_complete;
    logic                       draw_cursor;

    logic [$clog2(WIDTH)-1:0]   old_rx;
    logic [$clog2(HEIGHT)-1:0]  old_ry;

    FBLINE_FIFO lfifo (.clock(clk), .data(px_reg), .rdreq(fifo_rdreq), .sclr(fifo_sclr), .wrreq(fifo_wrreq),
                       .empty(fifo_empty), .full(fifo_full), .q(ddr3_writedata), .usedw(fifo_usedw));

    always_ff @(posedge clk) begin
        if (reset) begin
            px_x <= 0;
            px_y <= 0;
            rd_complete <= 0;
            fifo_wr_complete <= 0;
            complete <= 0;
            px_index <= -1;
            fifo_wrreq <= 0;
            queue_write <= 0;
            writes_left <= 0;
            fifo_sclr <= 1;
            draw_cursor <= 0;
        end else if (~complete) begin
    
            fifo_sclr <= 0;
            old_rx <= rx;
            old_ry <= ry;

            // =================( READ FROM THE BOARD )========================================================================================

            if (~fifo_full) begin // TODO: Test that pausing all these things at the same time does not cause data to get lost in the aether
                if (~rd_complete) begin
                    // Increment pixel coords from left to right and then top to bottom
                    px_x <= px_x + 1;

                    if (px_x + 1 >= RES_X) begin
                        px_x <= 0;
                        px_y <= px_y + 1;
                        if (px_y + 1 >= RES_Y)
                            rd_complete <= 1; // Announce that reading from the board is complete
                    end

                    draw_cursor <= (rx == cx & ry == cy);
                end

                if (~fifo_wr_complete) begin
                    // Bit shift register and add new value
                    px_reg <= px_reg >> 24;
                    px_reg[119:96] <= px_newdata;

                    // Write px_reg to fifo every 5 clock cycles
                    fifo_wrreq <= 0;
                    px_index <= px_index + 1;
                    if (px_index == 4) begin
                        px_index <= 0;
                        fifo_wrreq <= 1;
                        if (rd_complete)
                            fifo_wr_complete <= 1; // Announce that writing to the fifo is complete

                    end
                end else
                    fifo_wrreq <= 0;
            end


            // ================( WRITE TO THE FRAME BUFFER )====================================================================================

            // If the fifo isn't empty and we aren't currently writing, queue a new write
            if (~fifo_empty & writes_left == 0) 
                queue_write <= 1;

            // when a write is queued, start a burst write to clear whatever is currently 
            // in the fifo (address is that of the earliest value in the fifo)
            if (queue_write) begin
                queue_write <= 0;
                writes_left <= fifo_usedw;
                ddr3_burstcount <= fifo_usedw;
                ddr3_address <= START_ADDR + px_y * ((RES_X + 5/2)/5) + (px_x/5) - fifo_usedw; // TODO: Fix addressing
            end

            // If we are in the middle of a write and the ddr3 is ready to accept a value, we have one less write to perform in this burst
            if (writes_left != 0 & ~ddr3_waitrequest)
                writes_left <= writes_left - 1;

            // If the fifo is empty and we've finished reading the game board into it then we must be done.
            if (fifo_empty & fifo_wr_complete & ~fifo_wrreq)
                complete <= 1;
        end
    end

    always_comb begin
        // Control read and write signals combinationally so they don't lag
        fifo_rdreq = queue_write | (writes_left > 1 & ~ddr3_waitrequest);
        ddr3_write = writes_left != 0 & ~complete;

        // Determine the color of the current cell depending on its new and old states
        casez ({draw_cursor & ~hide_cursor, data_in[1][old_rx % BUS_WIDTH], data_in[~show_colors][old_rx % BUS_WIDTH]})
            3'b1?1: px_newdata = 24'h9aff9a; // alive cell w/ cursor
            3'b1?0: px_newdata = 24'h2a5a2a; // dead cell w/ cursor
            3'b11?: px_newdata = 24'h9aff9a; // alive cell w/ cursor
            3'b10?: px_newdata = 24'h2a5a2a; // dead cell w/ cursor
            3'b000: px_newdata = 24'h000000; // dead cell
            3'b011: px_newdata = 24'hffffff; // alive cell
            3'b001: px_newdata = 24'h0000ff; // new birth
            3'b010: px_newdata = 24'hff0000; // new death
        endcase

        // Hold byteenable at 1 since we always want to write to the entire word
        ddr3_byteenable = '1;

        // Map pixel coordinates to board coordinates based on zoom and viewbox position
        // TODO: Implement zoom levels where there are multiple cells per pixel
        if (zoom >= CRIT_ZOOM) begin
            px_per_cell = 2**(zoom-CRIT_ZOOM);

            rx = vx + ((px_x - (RES_X - px_per_cell)/2) >> (zoom-CRIT_ZOOM));
            ry = vy + ((px_y - (RES_Y - px_per_cell)/2) >> (zoom-CRIT_ZOOM));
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
    logic [3:0] data_in [2];

    logic [3:0] zoom;

    logic complete;

	logic [27:0] 	ddr3_address; 
	logic [7:0] 	ddr3_burstcount; 
	logic 			ddr3_waitrequest; 
	logic [127:0] 	ddr3_writedata; 
	logic [15:0] 	ddr3_byteenable; 
	logic 			ddr3_write;

    logic [27:0]    ddr3_r_address;
    logic [7:0]     ddr3_r_burstcount;
    logic           ddr3_r_waitrequest;
    logic [127:0]   ddr3_r_readdata;
    logic           ddr3_r_readdatavalid;
    logic           ddr3_r_read;

    CGL_fbwrite #(.WIDTH(8), .HEIGHT(8), .BUS_WIDTH(4), .RES_X(10), .RES_Y(10)) dut 
        (.clk, .reset, .cx, .cy, .vx, .vy, .rx, .ry, .data_in, .zoom, .complete,
        .ddr3_address, .ddr3_burstcount, .ddr3_waitrequest, .ddr3_writedata, .ddr3_byteenable, .ddr3_write);

    soc_system hps (
        .hps_0_f2h_sdram0_clock_clk(clk),
        .hps_0_f2h_sdram0_data_address(ddr3_address),
        .hps_0_f2h_sdram0_data_burstcount(ddr3_burstcount),
        .hps_0_f2h_sdram0_data_waitrequest(ddr3_waitrequest),
        .hps_0_f2h_sdram0_data_writedata(ddr3_writedata),
        .hps_0_f2h_sdram0_data_byteenable(ddr3_byteenable),
        .hps_0_f2h_sdram0_data_write(ddr3_write),
        .hps_0_f2h_sdram1_clock_clk(clk),
        .hps_0_f2h_sdram1_data_address(ddr3_r_address),
        .hps_0_f2h_sdram1_data_burstcount(ddr3_r_burstcount),
        .hps_0_f2h_sdram1_data_waitrequest(ddr3_r_waitrequest),
        .hps_0_f2h_sdram1_data_readdata(ddr3_r_readdata),
        .hps_0_f2h_sdram1_data_readdatavalid(ddr3_r_readdatavalid),
        .hps_0_f2h_sdram1_data_read(ddr3_r_read)
    );

    initial begin
        clk = 0;
        forever #5 clk <= ~clk;
    end

    initial begin
        @(posedge clk);

        reset <= 1; @(posedge clk);
        zoom <= 1; vx <= 4; vy <= 4; data_in <= '{4'b0110, 4'b0101};
        cx <= 5; cy <= 5;
        reset <= 0; @(posedge clk);

        // reset <= 1; zoom <= 2; @(posedge clk);
        // reset <= 0; repeat(16) @(posedge clk);
        // reset <= 1; zoom <= 3; @(posedge clk);
        // reset <= 0; repeat(16) @(posedge clk);
    end

    logic [4:0] tb_reads_left = 0;
    logic [2:0] mem [10][10];
    logic [4:0] val;
    always_ff @(posedge clk) begin
        if (complete & ~reset) begin
            if (tb_reads_left == 0) begin
                ddr3_r_address <= 0;
                ddr3_r_burstcount <= 20;
                ddr3_r_read <= 1;
                tb_reads_left <= 21;
            end

            if (ddr3_r_readdatavalid) begin
                tb_reads_left <= tb_reads_left - 1;
                for (int i=0; i<5; i++) begin
                    case (ddr3_r_readdata[i*24+:24])
                        24'h000000: mem[(21-tb_reads_left)/2][i+5*((tb_reads_left+1)%2)] = 0;
                        24'hffffff: mem[(21-tb_reads_left)/2][i+5*((tb_reads_left+1)%2)] = 1;
                        24'h0000ff: mem[(21-tb_reads_left)/2][i+5*((tb_reads_left+1)%2)] = 2;
                        24'hff0000: mem[(21-tb_reads_left)/2][i+5*((tb_reads_left+1)%2)] = 3;
                        24'h9aff9a: mem[(21-tb_reads_left)/2][i+5*((tb_reads_left+1)%2)] = 5;
                        24'h2a5a2a: mem[(21-tb_reads_left)/2][i+5*((tb_reads_left+1)%2)] = 6;
                    endcase
                end
            end

            if (tb_reads_left == 1)
                $stop;
        end


    end
endmodule
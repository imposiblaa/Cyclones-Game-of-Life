`timescale 1ns / 1ps
module CGL_controller #(
    parameter int WIDTH = 1024,
    parameter int HEIGHT = 1024,

    parameter int PARALLELISM = 8,

    parameter int RES_X = 1280,
    parameter int RES_Y = 720,

    parameter SUPPRESS_UPDATES = 0,

    parameter int INITIAL_ZOOM = 6,

    parameter int SPEEDS [15] = '{
        50000000,
        25000000,
        10000000,
        5000000,
        2500000,
        1000000,
        500000,
        0,
        2,
        4,
        8,
        16,
        32,
        64,
        128
    }
) (
    input  logic clk,
    input  logic reset,

    input  logic run_setup,
    input  logic left,
    input  logic right,
    input  logic up,
    input  logic down,
    input  logic cell_toggle,
    input  logic zoom_in,
    input  logic zoom_out,
    input  logic move_screen,
    input  logic pat_read,
    output logic [3:0] pat_avail,
    input  logic [3:0] pat_sel,
    input  logic hide_cursor,
    input  logic show_colors,

	output logic [27:0]  ddr3_address, 
	output logic [7:0]   ddr3_burstcount, 
	input  logic 	     ddr3_waitrequest, 
	output logic [127:0] ddr3_writedata, 
	output logic [15:0]  ddr3_byteenable, 
	output logic 		 ddr3_write,

    output logic [29:0]  sd_address,
    output logic [7:0]   sd_burstcount,
    input  logic         sd_waitrequest,
    input  logic [31:0]  sd_readdata,
    input  logic         sd_readdatavalid,
    output logic         sd_read,

    output logic [15:0]  pointer
);
    typedef enum logic [2:0] {
        SETUP    = 3'b000,
        FB_WRITE = 3'b001,
        UPDATE   = 3'b010,
        CLEAR    = 3'b011,
        LOAD     = 3'b100,
        WAIT     = 3'b101
    } cont_state_t;

    cont_state_t state;
    cont_state_t ns;

    logic                      do_update;
    logic [$clog2(50000000)-1:0]   update_counter;
    logic [3:0]                speed;

    logic [PARALLELISM+1:0]    board_out;
    logic [PARALLELISM-1:0]    board_full_out [2];
    logic [PARALLELISM-1:0]    board_in;
    logic                      board_we;
    logic [$clog2(WIDTH)-1:0]  board_wx;
    logic [$clog2(HEIGHT)-1:0] board_wy;
    logic [$clog2(WIDTH)-1:0]  board_rx;
    logic [$clog2(HEIGHT)-1:0] board_ry;
    logic                      board_sel;

    logic [PARALLELISM-1:0] updater_out;
    logic updater_we;
    logic [$clog2(WIDTH)-1:0] updater_wx;
    logic [$clog2(HEIGHT)-1:0] updater_wy;
    logic [$clog2(WIDTH)-1:0] updater_rx;
    logic [$clog2(HEIGHT)-1:0] updater_ry;
    logic updater_complete;
    logic updater_reset;


    logic setup_reset;
    logic [$clog2(WIDTH)-1:0] cx;
    logic [$clog2(HEIGHT)-1:0] cy;

    logic [PARALLELISM-1:0] setup_out;
    logic                   setup_we;
    logic                   cursor_left;
    logic                   cursor_right;
    logic                   cursor_up;
    logic                   cursor_down;

    logic [$clog2(WIDTH)-1:0]  clear_x;
    logic [$clog2(HEIGHT)-1:0] clear_y;

    logic [$clog2(WIDTH)-1:0]  fbwrite_rx;
    logic [$clog2(HEIGHT)-1:0] fbwrite_ry;
    logic [$clog2(WIDTH)-1:0]  fbwrite_vx;
    logic [$clog2(HEIGHT)-1:0] fbwrite_vy;
    logic [3:0]                fbwrite_zoom;
    logic                      fbwrite_complete;
    logic                      fbwrite_reset;

    logic                      pat_reset;
    logic [$clog2(WIDTH)-1:0]  pat_wx;
    logic [$clog2(HEIGHT)-1:0] pat_wy;
    logic                      pat_we;
    logic [PARALLELISM-1:0]    pat_out;
    logic                      pat_ip;
    logic                      pat_hp;

    CGL_board #(.WIDTH(WIDTH), .HEIGHT(HEIGHT), .BUS_WIDTH(PARALLELISM)) board (
        .clk,
        .out(board_out),
        .full_out(board_full_out),
        .in(board_in),
        .we(board_we),
        .wx(board_wx),
        .wy(board_wy),
        .rx(board_rx),
        .ry(board_ry),
        .sel(board_sel)
    );

    CGL_updater #(.WIDTH(WIDTH), .HEIGHT(HEIGHT), .BUS_WIDTH(PARALLELISM)) updater(
        .clk, 
        .reset(updater_reset), 
        .board_in(updater_out), 
        .board_out, 
        .we(updater_we), 
        .wx(updater_wx), 
        .wy(updater_wy), 
        .rx(updater_rx), 
        .ry(updater_ry), 
        .complete(updater_complete)
    );

    CGL_setup #(.WIDTH(WIDTH), .HEIGHT(HEIGHT), .BUS_WIDTH(PARALLELISM)) setup (
        .clk,
        .reset(setup_reset),
        .left(cursor_left),
        .right(cursor_right),
        .up(cursor_up),
        .down(cursor_down),
        .toggle(cell_toggle),
        .cx,
        .cy,
        .board_out(board_full_out[1]),
        .board_in(setup_out),
        .board_we(setup_we)
    );

    CGL_fbwrite #(.WIDTH(WIDTH), .HEIGHT(HEIGHT), .BUS_WIDTH(PARALLELISM), .RES_X(RES_X), .RES_Y(RES_Y)) fbw (
        .clk,
        .reset(fbwrite_reset),
        .cx,
        .cy,
        .vx(fbwrite_vx),
        .vy(fbwrite_vy),
        .rx(fbwrite_rx),
        .ry(fbwrite_ry),
        .data_in(board_full_out),
        .zoom(fbwrite_zoom),
        .complete(fbwrite_complete),
        .ddr3_address,
        .ddr3_burstcount,
        .ddr3_writedata,
        .ddr3_waitrequest,
        .ddr3_byteenable,
        .ddr3_write,
        .show_colors(show_colors & ~(run_setup)),
        .hide_cursor
    );

    CGL_pattern_read #(.WIDTH(WIDTH), .HEIGHT(HEIGHT), .BUS_WIDTH(PARALLELISM)) patrd (
        .clk,
        .reset(reset),
        .read(pat_read),
        .sel(pat_sel),
        .avail(pat_avail),
        .wx(pat_wx),
        .wy(pat_wy),
        .we(pat_we),
        .data_out(pat_out),
        .read_in_progress(pat_ip),
        .header_processing(pat_hp),
        .ddr3_address(sd_address),
        .ddr3_burstcount(sd_burstcount),
        .ddr3_waitrequest(sd_waitrequest),
        .ddr3_readdata(sd_readdata),
        .ddr3_readdatavalid(sd_readdatavalid),
        .ddr3_read(sd_read),
        .pointer
    );

    assign speed = pat_sel;
    always_ff @(posedge clk) begin
        if (reset) begin
            state <= CLEAR;

            clear_x <= 0;
            clear_y <= 0;

            board_sel <= 0;

            fbwrite_vx <= WIDTH/2;
            fbwrite_vy <= HEIGHT/2;
            fbwrite_zoom <= INITIAL_ZOOM;
        end else begin
            state <= ns;

            if (ns == UPDATE & state != UPDATE) board_sel = ~board_sel;

            fbwrite_zoom <= fbwrite_zoom + zoom_in - zoom_out;

            if (move_screen) begin
                fbwrite_vx <= fbwrite_vx + right - left;
                fbwrite_vy <= fbwrite_vy - up + down;
            end

            if (state == CLEAR) begin
                clear_x <= clear_x + PARALLELISM;
                
                if (clear_x + PARALLELISM >= WIDTH) begin
                    clear_y <= clear_y + 1;
                    clear_x <= 0;

                    if (clear_y + 1 >= HEIGHT) begin
                        clear_y <= 0;
                        clear_x <= 0;
                    end
                end
            end

            if (speed == 0) begin
                do_update <= 0;
            end else if (update_counter < SPEEDS[speed-1]) begin
                if (speed > 8) begin

                    if (state == UPDATE & updater_complete)
                        update_counter <= update_counter + 1;

                    do_update <= 1;
                end else begin
                    update_counter <= update_counter + 1;
                    do_update <= 0;
                end

            end else begin
                update_counter <= 0;
                do_update <= 1;
            end
        end
    end

    always_comb begin
        setup_reset = reset; // Keeping these separate just in case
        updater_reset = reset | state != UPDATE;
        fbwrite_reset = reset | state != FB_WRITE;
        pat_reset = reset | state == CLEAR;

        if (~move_screen) begin
            cursor_left = left;
            cursor_right = right;
            cursor_up = up;
            cursor_down = down;
        end else begin
            cursor_left = 0;
            cursor_right = 0;
            cursor_up = 0;
            cursor_down = 0;
        end

        case (state)
            UPDATE: begin
                board_in = updater_out;
                board_we = updater_we;
                board_wx = updater_wx;
                board_wy = updater_wy;
                board_rx = updater_rx;
                board_ry = updater_ry;
                
                if (updater_complete)
                    if (update_counter == 0 | speed < 9)
                        ns = FB_WRITE;
                    else
                        ns = WAIT;
                else 
                    ns = UPDATE;

                if (run_setup) ns = FB_WRITE;
            end

            SETUP: begin
                board_in = setup_out;
                board_we = setup_we;
                board_wx = cx;
                board_wy = cy;
                board_rx = cx;
                board_ry = cy;

                if ((setup_we | left | right | up | down | zoom_in | zoom_out) & ~SUPPRESS_UPDATES)
                    ns = FB_WRITE;
                else if (pat_read)
                    ns = LOAD;
                else if (run_setup)
                    ns = SETUP;
                else
                    ns = FB_WRITE;
            end

            CLEAR: begin
                board_in = {PARALLELISM{1'b0}};
                board_we = 1;
                board_wx = clear_x;
                board_wy = clear_y;
                board_rx = 0;
                board_ry = 0;

                if (clear_x + PARALLELISM >= WIDTH & clear_y + 1 >= HEIGHT)
                    ns = LOAD;
                else
                    ns = CLEAR;
            end

            FB_WRITE: begin
                board_in = '0;
                board_we = 0;
                board_wx = 0;
                board_wy = 0;
                board_rx = fbwrite_rx;
                board_ry = fbwrite_ry;

                if (fbwrite_complete) begin
                    if (run_setup)
                        ns = SETUP;
                    else
                        ns = WAIT;
                end else
                    ns = FB_WRITE;
            end

            LOAD: begin
                board_in = pat_out;
                board_we = pat_we;
                board_wx = pat_wx;
                board_wy = pat_wy;
                board_rx = '0;
                board_ry = '0;

                if (pat_ip | pat_hp)
                    ns = LOAD;
                else
                    ns = FB_WRITE;
            end

            WAIT: begin
                board_in = 0;
                board_we = 0;
                board_wx = 0;
                board_wy = 0;
                board_rx = 0;
                board_ry = 0;

                if (run_setup)
                    ns = SETUP;
                else if (do_update | cell_toggle)
                    ns = UPDATE;
                else
                    ns = WAIT;
            end

            default: begin
                if (run_setup) 
                    ns = SETUP;
                else
                    ns = UPDATE;

                // temporary
                board_in = updater_out;
                board_we = updater_we;
                board_wx = updater_wx;
                board_wy = updater_wy;
                board_rx = updater_rx;
                board_ry = updater_ry;
            end
        endcase
    end

endmodule


module CGL_controller_testbench ();
    logic clk;
    logic reset;

    logic run_setup;
    logic left;
    logic right;
    logic up;
    logic down;
    logic cell_toggle;
    logic move_screen;
    logic zoom_in;
    logic zoom_out;

    logic setup_suppress_update;

	logic [27:0] 	            ddr3_address; 
	logic [7:0]                 ddr3_burstcount; 
	logic 			            ddr3_waitrequest; 
	logic [127:0] 	            ddr3_writedata; 
	logic [15:0] 	            ddr3_byteenable; 
	logic 			            ddr3_write;

    logic [29:0]  sd_address;
    logic [7:0]   sd_burstcount;
    logic         sd_waitrequest;
    logic [31:0]  sd_readdata;
    logic         sd_readdatavalid;
    logic         sd_read;

    // pulsar in the middle and a blinker in the corners
    logic [31:0] board [0:31] = '{
        32'b00010000000000000000000000000000,
        32'b00001000000000000000000000000000,
        32'b00111000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000,
        32'b00000000000000000000000000000000
    };

    CGL_controller #(.WIDTH(32), .HEIGHT(32), .RES_X(40), .RES_Y(40), .SUPPRESS_UPDATES(1), .INITIAL_ZOOM(3)) dut (
        .clk,
        .reset,
        .run_setup,
        .left,
        .right,
        .up,
        .down,
        .cell_toggle,
        .move_screen,
        .zoom_in,
        .zoom_out,
        .ddr3_address,
        .ddr3_burstcount,
        .ddr3_waitrequest,
        .ddr3_writedata,
        .ddr3_byteenable,
        .ddr3_write,
        .sd_address,
        .sd_burstcount,
        .sd_waitrequest,
        .sd_readdata,
        .sd_readdatavalid,
        .sd_read
        );

    initial begin
        clk = 0;
        forever #5 clk <= ~clk;
    end

    initial begin
        @(posedge clk);
        reset <= 1; run_setup <= 1; @(posedge clk);
        left <= 0; right <= 0; up <= 0; down <= 0; ddr3_waitrequest <= 0; zoom_in <= 0; zoom_out <= 0; move_screen <= 0; sd_waitrequest <= 0; sd_readdatavalid <= 1; sd_readdata <= 2;
        reset <= 0;
        
        // Wait for clear to finish -----------------------------------------------------------
        repeat(150) @(posedge clk);


        // Write initial board state ----------------------------------------------------------
        left <= 1; up <= 1; repeat(16) @(posedge clk);

        cell_toggle <= 0; left <= 0; up <= 0; @(posedge clk);
        for (int j=0; j<16; j++) begin

            for (int i=0; i<32; i++) begin
                right <= 0; @(posedge clk);
                cell_toggle <= board[j*2][31-i]; @(posedge clk);
                right <= 1; cell_toggle <= 0; @(posedge clk);
            end

            right <= 0; down <= 1; cell_toggle <= 0; @(posedge clk);
            down <= 0; @(posedge clk);

            for (int i=32; i>0; i=i-1) begin
                left <= 0; @(posedge clk);
                cell_toggle <= board[(j*2)+1][32-i]; @(posedge clk);
                left <= 1; cell_toggle <= 0; @(posedge clk);
            end

            left <= 0; down <= 1; cell_toggle <= 0; @(posedge clk);
            down <= 0; @(posedge clk);
        end


        // Start simulation ------------------------------------------------------------------
        run_setup <= 0; repeat(204800) @(posedge clk);

        $stop; @(posedge clk);
    end

    logic [2:0] disp [40][40];
    logic [8:0] tb_reads_left;
    always_ff @(posedge clk) begin
        if (CGL_controller_testbench.dut.state != CGL_controller_testbench.dut.ns)
            tb_reads_left <= 0;

        if (CGL_controller_testbench.dut.state == CGL_controller_testbench.dut.FB_WRITE) begin
            if (tb_reads_left == 0) begin
                tb_reads_left <= 321;
            end

            if (ddr3_write) begin
                tb_reads_left <= tb_reads_left - 1;
                for (int i=0; i<5; i++) begin
                    case (ddr3_writedata[i*24+:24])
                        24'h000000: disp[(321-tb_reads_left)/8][i+5*((321-tb_reads_left)%8)] = 0;
                        24'hffffff: disp[(321-tb_reads_left)/8][i+5*((321-tb_reads_left)%8)] = 1;
                        24'h0000ff: disp[(321-tb_reads_left)/8][i+5*((321-tb_reads_left)%8)] = 2;
                        24'hff0000: disp[(321-tb_reads_left)/8][i+5*((321-tb_reads_left)%8)] = 3;
                        24'h9aff9a: disp[(321-tb_reads_left)/8][i+5*((321-tb_reads_left)%8)] = 5;
                        24'h2a5a2a: disp[(321-tb_reads_left)/8][i+5*((321-tb_reads_left)%8)] = 6;
                    endcase
                end
            end
        end


    end

endmodule
module CGL_controller #(
    parameter int WIDTH = 1024,
    parameter int HEIGHT = 1024,

    parameter int PARALLELISM = 8
) (
    input  logic clk,
    input  logic reset,

    input  logic run_setup,
    input  logic cursor_left,
    input  logic cursor_right,
    input  logic cursor_up,
    input  logic cursor_down,
    input  logic cell_toggle
);
    typedef enum logic [1:0] {
        SETUP    = 2'b00,
        FB_WRITE = 2'b01,
        UPDATE   = 2'b10
    } cont_state_t;

    cont_state_t state;
    cont_state_t ns;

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

    logic [PARALLELISM-1:0] setup_in;
    logic [PARALLELISM-1:0] setup_out;
    logic                 setup_we;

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
        .updater_we, 
        .updater_wx, 
        .updater_wy, 
        .updater_rx, 
        .updater_ry, 
        .updater_complete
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
        .board_out(setup_in),
        .board_in(setup_out),
        .board_we(setup_we)
    );

    always_ff @(posedge clk) begin
        if (reset) begin

        end else begin
            state <= ns;

            if (updater_complete) board_sel = ~board_sel;
        end
    end

    always_comb begin
        setup_reset = reset; // Keeping the separate just in case
        updater_reset = reset | state == UPDATE;
        case (state)
            UPDATE: begin
                board_in = updater_out;
                board_we = updater_we;
                board_wx = updater_wx;
                board_wy = updater_wy;
                board_rx = updater_rx;
                board_ry = updater_ry;
                
                if (updater_complete)
                    ns = FB_WRITE;
                else 
                    ns = UPDATE;

                if (run_setup) ns = SETUP;
            end

            SETUP: begin
                board_in = setup_out;
                board_we = setup_we;
                board_wx = cx;
                board_wy = cy;
                board_rx = cx;
                board_ry = cy;

                if (setup_we)
                    ns = FB_WRITE;
                else
                    ns = SETUP;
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
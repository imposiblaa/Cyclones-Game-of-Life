module CGL_controller #(
    parameter int WIDTH = 1024,
    parameter int HEIGHT = 1024,

    parameter int PARALLELISM = 8
) (
    input  logic clk,
    input  logic reset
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

    CGL_board board (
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

    CGL_updater updater(
        .clk, 
        .reset(reset | updater_reset), 
        .board_in(updater_out), 
        .board_out, 
        .updater_we, 
        .updater_wx, 
        .updater_wy, 
        .updater_rx, 
        .updater_ry, 
        .updater_complete
    );

    always_ff @(posedge clk) begin
        if (reset) begin

        end else begin
            state <= ns;

            if (updater_complete) board_sel = ~board_sel;
        end
    end

    always_comb begin
        case (state)
            UPDATE: begin
                updater_reset = 0;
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
            end

            default: begin
                updater_reset = 1;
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
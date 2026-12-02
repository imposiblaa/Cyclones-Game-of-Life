module CGL_setup #(
    parameter int WIDTH,
    parameter int HEIGHT,
    parameter int BUS_WIDTH
) (
    input  logic clk,
    input  logic reset,
    input  logic left,
    input  logic right,
    input  logic up,
    input  logic down,
    input  logic toggle,

    output logic [$clog2(WIDTH)-1:0] cx,
    output logic [$clog2(HEIGHT)-1:0] cy,

    input  logic [BUS_WIDTH-1:0] board_out,
    output logic [BUS_WIDTH-1:0] board_in,
    output logic                 board_we
);

    always_comb begin
        board_in = board_in;
        board_in[cx % BUS_WIDTH] = ~board_out[cx % BUS_WIDTH];
        board_we = toggle;
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            cx <= WIDTH / 2;
            cy <= HEIGHT / 2;
        end else begin
            cx <= cx + (right & cx != WIDTH-1) - (left & cx != 0);
            cy <= cy + (down & cy != HEIGHT-1) - (up & cy != 0);
        end
    end
endmodule
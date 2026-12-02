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
        board_in = board_out;
        board_in[BUS_WIDTH - 1 - cx % BUS_WIDTH] = ~board_out[BUS_WIDTH - 1 - cx % BUS_WIDTH];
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

module CGL_setup_testbench ();
    logic clk;
    logic reset;
    logic left;
    logic right;
    logic up;
    logic down;
    logic toggle;

    logic [3:0] cx;
    logic cy;

    logic [7:0] board_out;
    logic [7:0] board_in;
    logic       board_we;

    CGL_setup #(.WIDTH(16), .HEIGHT(2), .BUS_WIDTH(8)) dut (.clk, .reset, .left, .right, .up, .down, .toggle, .cx, .cy, .board_out, .board_in, .board_we);

    initial begin
        clk = 0;
        forever #5 clk <= ~clk;
    end

    initial begin
        @(posedge clk);
        reset <= 1; left <= 0; right <= 0; up <= 0; down <= 0; toggle <= 0; @(posedge clk);
        board_out <= 8'b11001010; reset <= 0; @(posedge clk);
        left <= 1; up <= 1; repeat(8) @(posedge clk);
        left <= 0; up <= 0; @(posedge clk);

        right <= 1; toggle <= 1; repeat(16) @(posedge clk);
        right <= 0; down <= 1; @(posedge clk);

        left <= 1; down <= 0; repeat(16) @(posedge clk);

        @(posedge clk);
        $stop;
    end
endmodule
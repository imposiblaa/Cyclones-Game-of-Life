module CGL_board #(
    parameter int WIDTH,
    parameter int HEIGHT,
    parameter int X_WIDTH = $clog2(WIDTH),
    parameter int Y_WIDTH = $clog2(HEIGHT),
    parameter int BUS_WIDTH = 8
) (
    output logic [BUS_WIDTH-1:0] out,
    input  logic [BUS_WIDTH-1:0] in,
    input  logic clk, we,
    input  logic [X_WIDTH-1:0] x,
    input  logic [Y_WIDTH-1:0] y
);

    logic [BUS_WIDTH-1:0] mem [((WIDTH * HEIGHT) + BUS_WIDTH - 1) / BUS_WIDTH];

    always_ff @(posedge clk) begin
        if (we) mem[(y*WIDTH + x) / BUS_WIDTH] <= in;

        out <= mem[(y*WIDTH + x) / BUS_WIDTH];
    end
endmodule




module CGL_board_testbench();
    logic clk, we;
    logic [3:0] in, out;
    logic [2:0] x;
    logic y;

    CGL_board #(.WIDTH(8), .HEIGHT(2), .BUS_WIDTH(4)) dut (.out, .clk, .x, .y, .in, .we);

    initial begin
        clk = 0;
        forever #5 clk <= ~clk;
    end

    initial begin
        @(posedge clk);
        we <= 1; in <= 0;
        for (int i = 0; i < 2; i++) begin
            for (int j = 0; j < 2; j++) begin
                x <= j*4; y <= i; @(posedge clk);
            end
        end

        x <= 0; y <= 0; in <= 4'b1100; @(posedge clk);
        x <= 4; y <= 0; in <= 4'b1101; @(posedge clk);
        x <= 0; y <= 1; in <= 4'b1110; @(posedge clk);
        x <= 4; y <= 1; in <= 4'b1111; @(posedge clk);
                        we <= 0; @(posedge clk);
                         
        for (int i = 0; i < 2; i++) begin
            for (int j = 0; j < 8; j++) begin
                x <= j; y <= i; @(posedge clk);
            end
        end

        @(posedge clk);
        $stop;

    end
endmodule
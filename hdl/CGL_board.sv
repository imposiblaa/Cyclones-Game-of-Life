module CGL_board #(
    parameter int WIDTH,
    parameter int HEIGHT,
    parameter int X_WIDTH = $clog2(WIDTH),
    parameter int Y_WIDTH = $clog2(HEIGHT)
) (clk, out, x, y, in, we);
    output logic out;
    input logic clk, in, we;
    input logic [X_WIDTH-1:0] x;
    input logic [Y_WIDTH-1:0] y;

    logic mem [WIDTH * HEIGHT];

    always_ff @(posedge clk) begin
        if (we) mem[y*WIDTH + x] <= in;
        out <= mem[y*WIDTH + x];
    end
endmodule




module CGL_board_testbench();
    logic out, clk, in, we;
    logic [1:0] x;
    logic y;

    CGL_board #(.WIDTH(4), .HEIGHT(2)) dut (.out, .clk, .x, .y, .in, .we);

    initial begin
        clk = 0;
        forever #5 clk <= ~clk;
    end

    initial begin
        @(posedge clk);
        we <= 1; in <= 0;
        for (int i = 0; i < 2; i++) begin
            for (int j = 0; j < 4; j++) begin
                x <= j; y <= i; @(posedge clk);
            end
        end

        x <= 0; y <= 0; in <= 1; @(posedge clk);
        x <= 2; y <= 0; in <= 1; @(posedge clk);
        x <= 1; y <= 1; in <= 1; @(posedge clk);
        x <= 3; y <= 1; in <= 1; @(posedge clk);
                        we <= 0; @(posedge clk);
                         
        for (int i = 0; i < 2; i++) begin
            for (int j = 0; j < 4; j++) begin
                x <= j; y <= i; @(posedge clk);
            end
        end

        @(posedge clk);
        $stop;

    end
endmodule
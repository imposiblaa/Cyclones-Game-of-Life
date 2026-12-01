module edge_cache #(
    parameter int WIDTH, // IN WORDS NOT CELLS
    parameter int HEIGHT
) (
    input  logic clk,
    input  logic [$clog2(WIDTH)-1:0] wx,
    input  logic [$clog2(HEIGHT)-1:0] wy,
    input  logic [$clog2(WIDTH)-1:0] rx,
    input  logic [$clog2(HEIGHT)-1:0] ry,
    input  logic in,
    input  logic sel,
    input  logic we,
    output logic out
);
    logic c0 [WIDTH * HEIGHT];
    logic c1 [WIDTH * HEIGHT];

    always_ff @(posedge clk) begin
        if (sel) begin
            if (we) c0[(wx*HEIGHT) + wy] <= in;

            out <= c1[(rx*HEIGHT) + ry];
        end else begin
            if (we) c1[(wx*HEIGHT) + wy] <= in;

            out <= c0[(rx*HEIGHT) + ry];
        end
    end


endmodule
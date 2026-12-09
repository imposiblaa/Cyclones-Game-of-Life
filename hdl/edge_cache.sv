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
    logic c0_out;
    logic c0_in;
    logic c0_we;

    logic c1 [WIDTH * HEIGHT];
    logic c1_out;
    logic c1_in;
    logic c1_we;

    always_comb begin
        c0_in = in;
        c1_in = in;

        if (sel) begin
            c0_we = we;
            c1_we = 0;
            out = c1_out;
        end else begin
            c0_we = 0;
            c1_we = we;
            out = c0_out;
        end
    end

    always_ff @(posedge clk) begin
        if (c0_we) c0[(wx*HEIGHT) + wy] <= c0_in;

        c0_out <= c0[(rx*HEIGHT) + ry];

        if (c1_we) c1[(wx*HEIGHT) + wy] <= c1_in;

        c1_out <= c1[(rx*HEIGHT) + ry];
    end


endmodule
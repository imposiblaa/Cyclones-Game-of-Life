module CGL_board #(
    parameter int WIDTH,
    parameter int HEIGHT,
    parameter int X_WIDTH = $clog2(WIDTH),
    parameter int Y_WIDTH = $clog2(HEIGHT),
    parameter int BUS_WIDTH = 8
) (
    output logic [BUS_WIDTH+1:0] out,
    output logic [BUS_WIDTH-1:0] full_out [2],
    input  logic [BUS_WIDTH-1:0] in,
    input  logic clk, we,
    input  logic [X_WIDTH-1:0] wx,
    input  logic [Y_WIDTH-1:0] wy,
    input  logic [X_WIDTH-1:0] rx,
    input  logic [Y_WIDTH-1:0] ry,
    input  logic               sel
);
    logic [$clog2(WIDTH/BUS_WIDTH)-1:0]  left_wx;
    logic                                left_in;
    logic                                left_out;

    logic [$clog2(WIDTH/BUS_WIDTH)-1:0]  right_wx;
    logic                                right_in;
    logic                                right_out;

    logic [$clog2(WIDTH/BUS_WIDTH)-1:0]  cache_rx;

    logic [BUS_WIDTH-1:0] mem0 [((WIDTH * HEIGHT) + BUS_WIDTH - 1) / BUS_WIDTH];
    logic [BUS_WIDTH-1:0] mem1 [((WIDTH * HEIGHT) + BUS_WIDTH - 1) / BUS_WIDTH];

    edge_cache #(.WIDTH(WIDTH / BUS_WIDTH), .HEIGHT(HEIGHT)) ec_left (.clk, .wx(left_wx), .wy, .rx(cache_rx), .ry, .we, .sel(sel), .in(left_in), .out(left_out));
    edge_cache #(.WIDTH(WIDTH / BUS_WIDTH), .HEIGHT(HEIGHT)) ec_right (.clk, .wx(right_wx), .wy, .rx(cache_rx), .ry, .we, .sel(sel), .in(right_in), .out(right_out));

    always_comb begin
        left_in = in[0];
        right_in = in[BUS_WIDTH-1];

        out[0] = right_out;
        out[BUS_WIDTH+1] = left_out;

        right_wx = (wx / BUS_WIDTH)-1;
        left_wx = (wx / BUS_WIDTH)+1;
        cache_rx = (rx / BUS_WIDTH);

        full_out[0] = out[BUS_WIDTH:1];
    end

    // TODO: Rewrite so that each memory goes to its own register which are then muxed to the outputs.
    always_ff @(posedge clk) begin
        if (sel) begin
            if (we) mem0[(wx / BUS_WIDTH)*HEIGHT + wy] <= in;

            out[BUS_WIDTH:1] <= mem1[(rx / BUS_WIDTH)*HEIGHT + ry];
            full_out[1] <= mem0[(rx / BUS_WIDTH)*HEIGHT + ry];
        end else begin
            if (we) mem1[(wx / BUS_WIDTH)*HEIGHT + wy] <= in;

            out[BUS_WIDTH:1] <= mem0[(rx / BUS_WIDTH)*HEIGHT + ry];
            full_out[1] <= mem1[(rx / BUS_WIDTH)*HEIGHT + ry];
        end
    end
endmodule




module CGL_board_testbench();
    logic clk, we;
    logic [3:0] in;
    logic [5:0] out;
    logic [3:0] full_out [2];
    logic [2:0] wx, rx;
    logic wy, ry;
    logic sel;

    CGL_board #(.WIDTH(8), .HEIGHT(2), .BUS_WIDTH(4)) dut (.out, .full_out, .clk, .wx, .wy, .rx, .ry, .in, .we, .sel);

    initial begin
        clk = 0;
        forever #5 clk <= ~clk;
    end

    initial begin
        @(posedge clk);
        we <= 1; in <= 0; sel <= 0;
        for (int i = 0; i < 2; i++) begin
            for (int j = 0; j < 2; j++) begin
                wx <= j*4; wy <= i; @(posedge clk);
            end
        end

        wx <= 0; wy <= 0; in <= 4'b1100; @(posedge clk);
        wx <= 4; wy <= 0; in <= 4'b1101; @(posedge clk);
        wx <= 0; wy <= 1; in <= 4'b1110; @(posedge clk);
        wx <= 4; wy <= 1; in <= 4'b1111; @(posedge clk);

        we <= 0; sel <= 1; @(posedge clk);
                         
        for (int i = 0; i < 2; i++) begin
            for (int j = 0; j < 8; j++) begin
                rx <= j; ry <= i; @(posedge clk);
            end
        end

        @(posedge clk);
        $stop;

    end
endmodule
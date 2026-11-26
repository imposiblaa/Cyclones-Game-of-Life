module CGL_updater #(
    parameter int WIDTH,
    parameter int HEIGHT,
    parameter int X_WIDTH = $clog2(WIDTH),
    parameter int Y_WIDTH = $clog2(HEIGHT),
    parameter int BUS_WIDTH = 8
) (
    input  logic clk,
    input  logic reset,
    input  logic [BUS_WIDTH-1:0] board_out,
    output logic [BUS_WIDTH-1:0] board_in,
    output logic we,
    output logic [X_WIDTH-1:0] x,
    output logic [Y_WIDTH-1:0] y
);

    logic [BUS_WIDTH-1:0] cell_buffer [3];



    logic load_index;
    always_ff @(posedge clk) begin

        if (reset) begin
            x <= 1;
            y <= 0;
            load_index <= 0;
        end else begin

            load_index <= ~load_index;
            if (load_index) begin
                cell_buffer[0] <= cell_buffer[1];
                cell_buffer[1] <= cell_buffer[2];
                y <= y+2;
            end else
                y <= y-1;

        end
    end

    assign cell_buffer[2] = board_out;

    // Write when we aren't loading more data and when we aren't at the top or bottom row of the board
    assign we = (load_index) & (y != 0) & (y != HEIGHT-1);


    // Cells at edges of current line cannot be calculated because not all neighbors are in cell_buffer (pass through original values)
    assign board_in[0] = cell_buffer[1][0];
    assign board_in[BUS_WIDTH-1] = cell_buffer[1][BUS_WIDTH-1];

    // Create a new cell state calculator for each calculable cell in current buffer
    genvar i;
    generate
        for (i=1; i<(BUS_WIDTH-1); i++) begin : state_calcs
            cell_next_state cns (
                .out(board_in[i]),
                .cur(cell_buffer[1][i]),
                .neighbors({cell_buffer[0][i+1:i-1], cell_buffer[1][i-1], cell_buffer[1][i+1], cell_buffer[2][i+1:i-1]})
            );
        end
    endgenerate


endmodule


module CGL_updater_testbench ();
    logic clk;
    logic reset;
    logic [7:0] board_out;
    logic [7:0] board_in;
    logic we;
    logic [2:0] x;
    logic [2:0] y;

    logic [14:0] in0;
    logic [14:0] in1;
    logic [14:0] mux_out;
    logic mxctl;

    initial begin
        clk = 0;
        forever #5 clk <= ~clk;
    end

    mux2_1 #(.WIDTH(15)) mx (.out(mux_out), .in0, .in1({x, y, we, board_in}), .control(mxctl));

    CGL_updater #(.WIDTH(8), .HEIGHT(8)) dut (.clk, .reset, .x(in0[14:12]), .y(in0[11:9]), .board_out, .board_in(in0[7:0]), .we(in0[8]));

    CGL_board #(.WIDTH(8), .HEIGHT(8)) board (.clk, .we(mux_out[8]), .out(board_out), .in(mux_out[7:0]), .x(mux_out[14:12]), .y(mux_out[11:9]));

    initial begin
        @(posedge clk);

        reset <= 1; @(posedge clk);

        we <= 1; mxctl <= 1;
        board_in <= 8'b00000000; x <= 0; y <= 0; @(posedge clk);
        board_in <= 8'b01010000; x <= 0; y <= 1; @(posedge clk);
        board_in <= 8'b00100000; x <= 0; y <= 2; @(posedge clk);
        board_in <= 8'b00000000; x <= 0; y <= 3; @(posedge clk);
        board_in <= 8'b00000000; x <= 0; y <= 4; @(posedge clk);
        board_in <= 8'b01100000; x <= 0; y <= 5; @(posedge clk);
        board_in <= 8'b00100100; x <= 0; y <= 6; @(posedge clk);
        board_in <= 8'b00000000; x <= 0; y <= 7; @(posedge clk);

        @(posedge clk);

        reset <= 0; mxctl <= 0; @(posedge clk);
        repeat(16) @(posedge clk);

        $stop;
    end
endmodule
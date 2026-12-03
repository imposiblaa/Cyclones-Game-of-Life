module CGL_updater #(
    parameter int WIDTH,
    parameter int HEIGHT,
    parameter int X_WIDTH = $clog2(WIDTH),
    parameter int Y_WIDTH = $clog2(HEIGHT),
    parameter int BUS_WIDTH = 8
) (
    input  logic clk,
    input  logic reset,
    input  logic [BUS_WIDTH+1:0] board_out,
    output logic [BUS_WIDTH-1:0] board_in,
    output logic we,
    output logic [X_WIDTH-1:0] wx,
    output logic [Y_WIDTH-1:0] wy,
    output logic [X_WIDTH-1:0] rx,
    output logic [Y_WIDTH-1:0] ry,
    output logic               complete
);

    logic [BUS_WIDTH+1:0] cell_buffer [3];
    logic [1:0]           buffer_lev;



    always_ff @(posedge clk) begin

        if (reset) begin
            rx <= 0;
            ry <= -1;
            wx <= 0;
            wy <= -3;
            buffer_lev <= 0;
            complete <= 0;
        end else if (~complete) begin
            if (buffer_lev < 2'b11) buffer_lev <= buffer_lev + 2'b01;

            cell_buffer[0] <= cell_buffer[1];
            cell_buffer[1] <= cell_buffer[2];
            ry <= ry+1;
            wy <= wy+1;

            if (wy >= HEIGHT - 1 & buffer_lev >= 2'b11) begin
                rx <= rx + BUS_WIDTH;
                wx <= wx + BUS_WIDTH;
                ry <= -1;
                wy <= -3;
                buffer_lev <= 0;

                if (rx + BUS_WIDTH >= WIDTH) complete <= 1;
            end
        end
    end

    assign cell_buffer[2] = board_out;

    // Write when we aren't at the top or bottom row of the board
    assign we = (wy >= 0) & (wy <= HEIGHT-1) & (buffer_lev > 2'b10);

    // Create a new cell state calculator for each calculable cell in current buffer
    genvar i;
    generate
        for (i=1; i<(BUS_WIDTH+1); i++) begin : state_calcs
            cell_next_state cns (
                .out(board_in[i-1]),
                .cur(cell_buffer[1][i]),
                .neighbors({cell_buffer[0][i+1:i-1], cell_buffer[1][i-1], cell_buffer[1][i+1], cell_buffer[2][i+1:i-1]})
            );
        end
    endgenerate


endmodule


module CGL_updater_testbench ();
    logic clk;
    logic reset;

    logic [5:0] board_out;
    logic [3:0] board_in;
    logic we;
    logic [2:0] wx;
    logic [2:0] wy;
    logic [2:0] rx;
    logic [2:0] ry;

    logic [3:0] updater_out;
    logic       updater_we;
    logic [2:0] updater_wx;
    logic [2:0] updater_wy;
    logic [2:0] updater_rx;
    logic [2:0] updater_ry;

    logic [3:0] test_out;
    logic       test_we;
    logic [2:0] test_wx;
    logic [2:0] test_wy;
    logic [2:0] test_rx;
    logic [2:0] test_ry;

    logic mxctl;
    logic sel;

    initial begin
        clk = 0;
        forever #5 clk <= ~clk;
    end

    mux2_1 #(.WIDTH(17)) mx (
        .out({board_in, we, wx, wy, rx, ry}), 
        .in0({updater_out, updater_we, updater_wx, updater_wy, updater_rx, updater_ry}), 
        .in1({test_out, test_we, test_wx, test_wy, test_rx, test_ry}),
        .control(mxctl)
    );

    CGL_updater #(.WIDTH(8), .HEIGHT(8), .BUS_WIDTH(4)) dut (.clk, .reset, .we(updater_we), .wx(updater_wx), .wy(updater_wy), .rx(updater_rx), .ry(updater_ry), .board_out, .board_in(updater_out));

    CGL_board #(.WIDTH(8), .HEIGHT(8), .BUS_WIDTH(4)) board (.clk, .we, .out(board_out), .in(board_in), .wx, .wy, .rx, .ry, .sel);

    initial begin
        @(posedge clk);

        reset <= 1; @(posedge clk);

        test_we <= 1; mxctl <= 1; sel <= 1;
        test_out <= 8'b0000; test_wx <= 0; test_wy <= 0; @(posedge clk);
        test_out <= 8'b0101; test_wx <= 0; test_wy <= 1; @(posedge clk);
        test_out <= 8'b0010; test_wx <= 0; test_wy <= 2; @(posedge clk);
        test_out <= 8'b0000; test_wx <= 0; test_wy <= 3; @(posedge clk);
        test_out <= 8'b0000; test_wx <= 0; test_wy <= 4; @(posedge clk);
        test_out <= 8'b0110; test_wx <= 0; test_wy <= 5; @(posedge clk);
        test_out <= 8'b0010; test_wx <= 0; test_wy <= 6; @(posedge clk);
        test_out <= 8'b0000; test_wx <= 0; test_wy <= 7; @(posedge clk);
        test_out <= 8'b0000; test_wx <= 4; test_wy <= 0; @(posedge clk);
        test_out <= 8'b0010; test_wx <= 4; test_wy <= 1; @(posedge clk);
        test_out <= 8'b0010; test_wx <= 4; test_wy <= 2; @(posedge clk);
        test_out <= 8'b0010; test_wx <= 4; test_wy <= 3; @(posedge clk);
        test_out <= 8'b0000; test_wx <= 4; test_wy <= 4; @(posedge clk);
        test_out <= 8'b0000; test_wx <= 4; test_wy <= 5; @(posedge clk);
        test_out <= 8'b0100; test_wx <= 4; test_wy <= 6; @(posedge clk);
        test_out <= 8'b0000; test_wx <= 4; test_wy <= 7; @(posedge clk);

        @(posedge clk);

        reset <= 0; mxctl <= 0; sel <= 0; @(posedge clk);
        repeat(21) @(posedge clk);
        sel <= 1; repeat(24) @(posedge clk);

        $stop;
    end
endmodule
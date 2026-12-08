module input_edge (clk, in, out);
    input logic clk, in;
    output logic out;

    logic [2:0] in_buff;
    logic ps, ns;

    assign out = ~in_buff[2] & in_buff[1];

    always_ff @(posedge clk) begin
        in_buff <= in_buff << 1;
        in_buff[0] <= in;
    end
endmodule




module input_edge_testbench ();
    logic clk, in, out;

    input_edge dut (.clk, .in, .out);

    parameter CLOCK_PERIOD=100;
    initial begin
        clk <= 0;
        forever #(CLOCK_PERIOD/2) clk <= ~clk; // Forever toggle the clock
    end

    initial begin
        @(posedge clk);
        in <= 1; repeat(4) @(posedge clk);
        in <= 0; repeat(4) @(posedge clk);
        in <= 1; repeat(1) @(posedge clk);
        in <= 0; repeat(1) @(posedge clk);
        in <= 1; repeat(2) @(posedge clk);
        in <= 0; repeat(2) @(posedge clk);
        in <= 1; repeat(3) @(posedge clk);
        in <= 0; repeat(8) @(posedge clk);
        $stop;
    end
endmodule
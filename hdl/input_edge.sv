module input_edge #(
    parameter int DEBOUNCE = 500000
) (clk, reset, in, out);
    input logic clk, reset, in;
    output logic out;

    logic [1:0] in_buff;
    logic ps, ns;

    logic [$clog2(DEBOUNCE)-1:0] db_count;
    logic                        db_in;
    logic                        db_out;



    assign out = ~in_buff[1] & in_buff[0];


    always_ff @(posedge clk) begin
        if (reset) begin
            db_count <= '0;
            in_buff <= 3'b000;
        end else begin
            db_in <= in;
            if (db_count < DEBOUNCE-1 & db_in == in)
                    db_count <= db_count + 1;
            else if (db_in != in)
                    db_count <= '0;
            else
                db_out <= in;

                
            in_buff <= in_buff << 1;
            in_buff[0] <= db_out;
        end
    end
endmodule




module input_edge_testbench ();
    logic clk, in, out, reset;

    input_edge #(.DEBOUNCE(2)) dut (.clk, .reset, .in, .out);

    parameter CLOCK_PERIOD=100;
    initial begin
        clk <= 0;
        forever #(CLOCK_PERIOD/2) clk <= ~clk; // Forever toggle the clock
    end

    initial begin
        @(posedge clk);
        reset <= 1; @(posedge clk);
        reset <= 0; @(posedge clk);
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
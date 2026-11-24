module cell_next_state (out, cur, neighbors);
    output logic out;
    input logic cur;
    input logic [7:0] neighbors;

    logic [3:0] num_neighbors;
    assign num_neighbors = $countones(neighbors);

    always_comb begin
        if(cur & (num_neighbors < 2 | num_neighbors > 3))
            out = 0;
        else if(cur | num_neighbors == 3)
            out = 1;
        else
            out = 0;
    end
endmodule



module cell_next_state_testbench ();
    logic out, cur;
    logic [7:0] neighbors;

    logic [3:0] sum_neighbors;
    assign sum_neighbors = $countones(neighbors);

    cell_next_state dut (.out, .cur, .neighbors);

    integer i;
    initial begin
        for (i = 0; i < 512; i++) begin
            {cur, neighbors} = i; #10;
        end
    end
endmodule
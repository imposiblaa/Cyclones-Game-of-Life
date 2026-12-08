module cell_next_state (out, cur, neighbors);
    output logic out;
    input logic cur;
    input logic [7:0] neighbors;

    logic [1:0] s0;
    logic [1:0] s1;
    logic [1:0] s2;
    logic [1:0] s3;
    logic [2:0] s4;
    logic [2:0] s5;
    logic [3:0] num_neighbors;

    assign s0 = neighbors[0] + neighbors[1];
    assign s1 = neighbors[2] + neighbors[3];
    assign s2 = neighbors[4] + neighbors[5];
    assign s3 = neighbors[6] + neighbors[7];
    assign s4 = s0 + s1;
    assign s5 = s2 + s3;
    assign num_neighbors = s4 + s5;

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
module mux2_1 #(
    parameter int WIDTH
) (
    input  logic [WIDTH-1:0] in0,
    input  logic [WIDTH-1:0] in1,
    input  logic             control,
    output logic [WIDTH-1:0] out
);

    always_comb begin
        if (control)
            out = in1;
        else
            out = in0;
    end

endmodule
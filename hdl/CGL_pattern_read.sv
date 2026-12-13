module CGL_pattern_read #(
    parameter int WIDTH,
    parameter int HEIGHT,

    parameter int BUS_WIDTH,
    parameter int START_ADDR = 20'h30000
) (
    input  logic clk,
    input  logic reset,

    input  logic read,
    input  logic [3:0] sel,

    output logic [3:0] avail,
    output logic [$clog2(WIDTH)-1:0] wx,
    output logic [$clog2(HEIGHT)-1:0] wy,
    output logic                      we,
    output logic                      data_out,

    output logic [27:0]     ddr3_address,
    output logic [7:0]      ddr3_burstcount,
    input  logic            ddr3_waitrequest,
    input  logic [31:0]    ddr3_readdata,
    input  logic            ddr3_readdatavalid,
    output logic            ddr3_read
);
    logic [3:0] index;
    logic [31:0] word_buff;
    logic        read_in_progress;

    always_ff @(posedge clk) begin
        if (reset) begin
            index <= 0;
            ddr3_burstcount <= 1;
            wx <= 0;
            wy <= 0;
        end else if (read_in_progress) begin
            word_buff <= word_buff >> 8;

            if (index < 4) begin
                data_out <= word_buff[7:0];
                we <= 1;
                index <= index + 1;
                wx <= wx + BUS_WIDTH;

                if (wx >= WIDTH-BUS_WIDTH) begin
                    wx <= 0;
                    wy <= wy + 1;
                    if (wy >= HEIGHT-1) begin
                        we <= 0;
                        read_in_progress <= 0;
                    end
                end

            end else if (index == 4) begin

                we <= 0;
                ddr3_read <= 1;
                index <= index + 1;
                ddr3_address <= START_ADDR + ((WIDTH * wy) + wx)/32;

            end else begin

                if (~ddr3_waitrequest)
                    ddr3_read <= 0;

                if (ddr3_readdatavalid) begin
                    index <= 0;
                    word_buff <= ddr3_readdata;
                end

            end
        end else begin
            if (read)
                read_in_progress <= 1;
        end
    end
endmodule



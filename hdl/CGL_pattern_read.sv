module CGL_pattern_read #(
    parameter int WIDTH,
    parameter int HEIGHT,

    parameter int BUS_WIDTH,
    parameter int START_ADDR = 20'hc0000
) (
    input  logic clk,
    input  logic reset,

    input  logic read,
    input  logic [3:0] sel,

    output logic [3:0] avail,
    output logic [$clog2(WIDTH)-1:0] wx,
    output logic [$clog2(HEIGHT)-1:0] wy,
    output logic                      we,
    output logic [BUS_WIDTH-1:0]      data_out,
    output logic                      read_in_progress,
    output logic                      header_processing,

    output logic [15:0]               pointer,

    output logic [29:0]     ddr3_address,
    output logic [7:0]      ddr3_burstcount,
    input  logic            ddr3_waitrequest,
    input  logic [31:0]    ddr3_readdata,
    input  logic            ddr3_readdatavalid,
    output logic            ddr3_read
);
    logic [3:0] index;
    logic [31:0] word_buff;

    logic [4:0]  header_index;
    logic [29:0] pointers [16];

    assign we = index < 4;
    assign data_out = word_buff[BUS_WIDTH-1:0];

    assign pointer = pointers[sel][15:0];

    always_ff @(posedge clk) begin
        if (reset) begin
            index <= 4;
            ddr3_burstcount <= 1;
            ddr3_read <= 0;
            wx <= 0;
            wy <= 0;
            header_processing <= 1;
            header_index <= 0;
            avail <= -1;
        end else if (header_processing) begin

            if (header_index == 0) begin
                ddr3_address <= START_ADDR + header_index;
                ddr3_read <= 1;
                header_index <= 1;
            end

            if (ddr3_readdatavalid) begin
                ddr3_address <= START_ADDR + header_index;
                header_index <= header_index + 1;

                if (header_index-1 < avail)
                    ddr3_read <= 1;
                else
                    header_processing <= 0;

                if (header_index == 1) 
                    avail <= ddr3_readdata[3:0];
                else
                    pointers[header_index - 2] <= ddr3_readdata;
            end

            if (ddr3_read & ~ddr3_waitrequest & ~ddr3_readdatavalid)
                ddr3_read <= 0;

        end else if (read_in_progress) begin
            word_buff <= word_buff >> 8;

            if (index < 4) begin
                index <= index + 1;
                wx <= wx + BUS_WIDTH;

                if (wx >= WIDTH-BUS_WIDTH) begin
                    wx <= 0;
                    wy <= wy + 1;
                    if (wy >= HEIGHT-1) begin
                        read_in_progress <= 0;
                    end
                end

            end else if (index == 4) begin

                ddr3_read <= 1;
                index <= index + 1;
                ddr3_address <= START_ADDR + pointers[sel] + ((WIDTH * wy) + $clog2(WIDTH)'(wx + 8))/32;

            end else begin

                if (~ddr3_waitrequest)
                    ddr3_read <= 0;

                if (ddr3_readdatavalid) begin
                    index <= 0;
                    word_buff <= ddr3_readdata;
                end

            end
        end else begin
            wx <= 0;
            wy <= 0;
        end
        if (read)
            read_in_progress <= 1;
    end
endmodule


module CGL_pattern_read_testbench ();

    logic clk;
    logic reset;

    logic read;
    logic [3:0] sel;

    logic [3:0] avail;
    logic [$clog2(64)-1:0] wx;
    logic [$clog2(32)-1:0] wy;
    logic                      we;
    logic [7:0]            data_out;

    logic [29:0]     ddr3_address;
    logic [7:0]      ddr3_burstcount;
    logic            ddr3_waitrequest = 1;
    logic [31:0]    ddr3_readdata;
    logic            ddr3_readdatavalid;
    logic            ddr3_read = 1;


    CGL_pattern_read #(
        .WIDTH(64),
        .HEIGHT(32),
        .BUS_WIDTH(8)
    ) dut (
        .clk,
        .reset,
        .read,
        .sel,
        .avail,
        .wx,
        .wy,
        .we,
        .data_out,
        .ddr3_address,
        .ddr3_burstcount,
        .ddr3_waitrequest,
        .ddr3_readdata,
        .ddr3_readdatavalid,
        .ddr3_read
    );


    initial begin
        clk = 0;
        forever #5 clk <= ~clk;
    end

    initial begin
        @(posedge clk);
        reset <= 1; repeat(4) @(posedge clk);
        reset <= 0; read <= 1; ddr3_readdata <= 2; sel <= 0; @(posedge clk);
        read <= 0; @(posedge clk);
    end

    logic prev_wr = 1;
    always_ff @(posedge clk) begin
        ddr3_waitrequest <= 0 | ~ddr3_read;
        prev_wr <= ddr3_waitrequest;
        ddr3_readdatavalid <= ~ddr3_waitrequest & prev_wr;

        if (~reset & ~read & ~CGL_pattern_read_testbench.dut.read_in_progress)
            $stop;
    end
endmodule
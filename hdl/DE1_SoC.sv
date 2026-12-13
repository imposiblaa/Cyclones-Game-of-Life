module DE1_SoC (
	input  logic 		CLOCK_50,
	output logic [7:0] 	HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
    output logic [7:0] 	VGA_R, VGA_G, VGA_B,
	output logic [9:0] 	LEDR,
    output logic 		VGA_CLK, VGA_SYNC_N, VGA_BLANK_N, VGA_VS, VGA_HS,
	input  logic [3:0] 	KEY,
	input  logic [9:0] 	SW,
	input  logic [35:0] GPIO_0,

	output logic [14:0] HPS_DDR3_ADDR,
	output logic [2:0] 	HPS_DDR3_BA,
	output logic 		HPS_DDR3_CK_P,
	output logic 		HPS_DDR3_CK_N,
	output logic 		HPS_DDR3_CKE,
	output logic 		HPS_DDR3_CS_N,
	output logic 		HPS_DDR3_RAS_N,
	output logic 		HPS_DDR3_CAS_N,
	output logic 		HPS_DDR3_WE_N,
	output logic 		HPS_DDR3_RESET_N,
	inout  wire  [31:0] HPS_DDR3_DQ,
	inout  wire  [3:0] 	HPS_DDR3_DQS_P,
	inout  wire  [3:0] 	HPS_DDR3_DQS_N,
	output logic 		HPS_DDR3_ODT,
	output logic [3:0] 	HPS_DDR3_DM,
	input  logic 		HPS_DDR3_RZQ,

	inout  wire  		HPS_SD_CMD,
	inout  wire  [3:0] 	HPS_SD_DATA,
	output logic 		HPS_SD_CLK,

	inout  wire  [7:0] 	HPS_USB_DATA,
	input  logic 		HPS_USB_CLKOUT,
	output logic 		HPS_USB_STP,
	input  logic 		HPS_USB_DIR,
	input  logic 		HPS_USB_NXT,

	output logic 		HPS_SPIM_CLK,
	output logic 		HPS_SPIM_MOSI,
	input  logic 		HPS_SPIM_MISO,
	output logic 		HPS_SPIM_SS,

	input  logic 		HPS_UART_RX,
	output logic 		HPS_UART_TX
);


	logic           clk_74;
	logic [27:0] 	sdram0_data_address; 
	logic [7:0] 	sdram0_data_burstcount; 
	logic 			sdram0_data_waitrequest; 
	logic [127:0] 	sdram0_data_writedata; 
	logic [15:0] 	sdram0_data_byteenable; 
	logic 			sdram0_data_write; 
	logic [27:0] 	sdram1_data_address;
	logic [7:0] 	sdram1_data_burstcount; 
	logic 			sdram1_data_waitrequest; 
	logic [127:0] 	sdram1_data_readdata; 
	logic 			sdram1_data_readdatavalid; 
	logic 			sdram1_data_read; 
	logic [29:0] 	sdram2_data_address;
	logic [7:0] 	sdram2_data_burstcount; 
	logic 			sdram2_data_waitrequest; 
	logic [31:0] 	sdram2_data_readdata; 
	logic 			sdram2_data_readdatavalid; 
	logic 			sdram2_data_read; 
	logic 			hps_reset;

	logic           cursor_left;
	logic           cursor_right;
	logic           cursor_up;
	logic           cursor_down;
	logic           cell_toggle;
	logic           zoom_in;
	logic           zoom_out;
	logic           move_screen;
	logic           show_colors;
	logic           hide_cursor;
	logic           run_setup;
	logic           pat_rd;
	logic [3:0]     pat_avail;

	logic [7:0]     fifo_usedw;

	logic [15:0]    pointer;
	// Default values, turns off the HEX displays
	assign HEX0[7] = 0;
	assign HEX1[7] = 1;
	assign HEX2[7] = 0;
	assign HEX3[7] = 0;
	assign HEX4[7] = 0;
	assign HEX5[7] = 0;

	assign LEDR[0] = SW[0];
	assign LEDR[9] = sdram1_data_waitrequest;
	assign LEDR[8] = sdram1_data_readdatavalid;
	assign LEDR[7] = sdram1_data_read;
	assign LEDR[6] = hps_reset;

	input_edge cl (.clk(CLOCK_50), .in(~KEY[3]), .out(cursor_left));
	input_edge cr (.clk(CLOCK_50), .in(~KEY[0]), .out(cursor_right));
	input_edge cu (.clk(CLOCK_50), .in(~KEY[1]), .out(cursor_up));
	input_edge cd (.clk(CLOCK_50), .in(~KEY[2]), .out(cursor_down));

	input_edge cellt (.clk(CLOCK_50), .in(~GPIO_0[32]), .out(cell_toggle));
	input_edge zi (.clk(CLOCK_50), .in(~GPIO_0[33]), .out(zoom_in));
	input_edge zo (.clk(CLOCK_50), .in(~GPIO_0[34]), .out(zoom_out));
	safe_input mvsc (.clk(CLOCK_50), .in(~GPIO_0[35]), .out(move_screen));
	input_edge prd (.clk(CLOCK_50), .in(SW[3]), .out(pat_rd));

	safe_input runsetup (.clk(CLOCK_50), .in(SW[0]), .out(run_setup));
	safe_input chide (.clk(CLOCK_50), .in(SW[1]), .out(hide_cursor));
	safe_input colorshow (.clk(CLOCK_50), .in(SW[2]), .out(show_colors));

	seg7_Driver avail (.out(HEX0[6:0]), .num_in(pat_avail));
	seg7_Driver sel (.out(HEX1[6:0]), .num_in(SW[7:4]));

	seg7_Driver d0 (.out(HEX2[6:0]), .num_in(pointer[3:0]));
	seg7_Driver d1 (.out(HEX3[6:0]), .num_in(pointer[7:4]));
	seg7_Driver d2 (.out(HEX4[6:0]), .num_in(pointer[11:8]));
	seg7_Driver d3 (.out(HEX5[6:0]), .num_in(pointer[15:12]));

	soc_system hps (
		.hps_0_f2h_sdram0_clock_clk			(CLOCK_50),	
		.hps_0_f2h_sdram0_data_address		(sdram0_data_address),
		.hps_0_f2h_sdram0_data_burstcount	(sdram0_data_burstcount),
		.hps_0_f2h_sdram0_data_waitrequest	(sdram0_data_waitrequest),
		.hps_0_f2h_sdram0_data_writedata	(sdram0_data_writedata),
		.hps_0_f2h_sdram0_data_byteenable	(sdram0_data_byteenable),
		.hps_0_f2h_sdram0_data_write		(sdram0_data_write),
		.hps_0_f2h_sdram1_clock_clk			(clk_74),
		.hps_0_f2h_sdram1_data_address		(sdram1_data_address),
		.hps_0_f2h_sdram1_data_burstcount	(sdram1_data_burstcount),
		.hps_0_f2h_sdram1_data_waitrequest	(sdram1_data_waitrequest),
		.hps_0_f2h_sdram1_data_readdata		(sdram1_data_readdata),
		.hps_0_f2h_sdram1_data_readdatavalid(sdram1_data_readdatavalid),
		.hps_0_f2h_sdram1_data_read			(sdram1_data_read),
		.hps_0_f2h_sdram2_clock_clk         (CLOCK_50),
		.hps_0_f2h_sdram2_data_address		(sdram2_data_address),
		.hps_0_f2h_sdram2_data_burstcount	(sdram2_data_burstcount),
		.hps_0_f2h_sdram2_data_waitrequest	(sdram2_data_waitrequest),
		.hps_0_f2h_sdram2_data_readdata		(sdram2_data_readdata),
		.hps_0_f2h_sdram2_data_readdatavalid(sdram2_data_readdatavalid),
		.hps_0_f2h_sdram2_data_read			(sdram2_data_read),
		.hps_0_h2f_reset_reset_n			(hps_reset),
		.hps_0_hps_io_hps_io_sdio_inst_CMD	(HPS_SD_CMD),   
		.hps_0_hps_io_hps_io_sdio_inst_D0	(HPS_SD_DATA[0]),    
		.hps_0_hps_io_hps_io_sdio_inst_D1	(HPS_SD_DATA[1]),    
		.hps_0_hps_io_hps_io_sdio_inst_CLK	(HPS_SD_CLK),   
		.hps_0_hps_io_hps_io_sdio_inst_D2	(HPS_SD_DATA[2]),    
		.hps_0_hps_io_hps_io_sdio_inst_D3	(HPS_SD_DATA[3]),    
		.hps_0_hps_io_hps_io_usb1_inst_D0	(HPS_USB_DATA[0]),    
		.hps_0_hps_io_hps_io_usb1_inst_D1	(HPS_USB_DATA[1]), 
		.hps_0_hps_io_hps_io_usb1_inst_D2	(HPS_USB_DATA[2]), 
		.hps_0_hps_io_hps_io_usb1_inst_D3	(HPS_USB_DATA[3]), 
		.hps_0_hps_io_hps_io_usb1_inst_D4	(HPS_USB_DATA[4]), 
		.hps_0_hps_io_hps_io_usb1_inst_D5	(HPS_USB_DATA[5]), 
		.hps_0_hps_io_hps_io_usb1_inst_D6	(HPS_USB_DATA[6]), 
		.hps_0_hps_io_hps_io_usb1_inst_D7	(HPS_USB_DATA[7]), 
		.hps_0_hps_io_hps_io_usb1_inst_CLK	(HPS_USB_CLKOUT), 
		.hps_0_hps_io_hps_io_usb1_inst_STP	(HPS_USB_STP), 
		.hps_0_hps_io_hps_io_usb1_inst_DIR	(HPS_USB_DIR), 
		.hps_0_hps_io_hps_io_usb1_inst_NXT	(HPS_USB_NXT), 
		.hps_0_hps_io_hps_io_spim1_inst_CLK	(HPS_SPIM_CLK),
		.hps_0_hps_io_hps_io_spim1_inst_MOSI(HPS_SPIM_MOSI), 
		.hps_0_hps_io_hps_io_spim1_inst_MISO(HPS_SPIM_MISO), 
		.hps_0_hps_io_hps_io_spim1_inst_SS0	(HPS_SPIM_SS),  
		.hps_0_hps_io_hps_io_uart0_inst_RX	(HPS_UART_RX),
		.hps_0_hps_io_hps_io_uart0_inst_TX	(HPS_UART_TX), 
		.memory_mem_a						(HPS_DDR3_ADDR),                        
		.memory_mem_ba						(HPS_DDR3_BA),              
		.memory_mem_ck						(HPS_DDR3_CK_P),               
		.memory_mem_ck_n					(HPS_DDR3_CK_N),             
		.memory_mem_cke						(HPS_DDR3_CKE),           
		.memory_mem_cs_n					(HPS_DDR3_CS_N),             
		.memory_mem_ras_n					(HPS_DDR3_RAS_N),           
		.memory_mem_cas_n					(HPS_DDR3_CAS_N),         
		.memory_mem_we_n					(HPS_DDR3_WE_N),         
		.memory_mem_reset_n					(HPS_DDR3_RESET_N),           
		.memory_mem_dq						(HPS_DDR3_DQ),     
		.memory_mem_dqs						(HPS_DDR3_DQS_P),               
		.memory_mem_dqs_n					(HPS_DDR3_DQS_N),           
		.memory_mem_odt						(HPS_DDR3_ODT),         
		.memory_mem_dm						(HPS_DDR3_DM),             
		.memory_oct_rzqin					(HPS_DDR3_RZQ)
	);

	VGA_Controller vga_driv (
		.clk_50(CLOCK_50),
        .reset(SW[9]),
        .VGA_R,
        .VGA_G,
        .VGA_B,
        .VGA_CLK,
        .VGA_SYNC_N,
        .VGA_BLANK_N,
        .VGA_VS,
        .VGA_HS,
	    .ddr3_address(sdram1_data_address),
        .ddr3_burstcount(sdram1_data_burstcount),
        .ddr3_waitrequest(sdram1_data_waitrequest), 
		.ddr3_readdata(sdram1_data_readdata),
        .ddr3_readdatavalid(sdram1_data_readdatavalid),
        .ddr3_read(sdram1_data_read), 
		.clk_74
	);

	CGL_controller cgl (
		.clk(CLOCK_50),
		.reset(SW[9]),
		.run_setup,
		.left(cursor_left),
		.right(cursor_right),
		.up(cursor_up),
		.down(cursor_down),
		.cell_toggle,
		.zoom_in,
		.zoom_out,
		.move_screen,
		.pat_avail,
		.pat_sel(SW[7:4]),
		.pat_read(pat_rd),
		.ddr3_address(sdram0_data_address), 
		.ddr3_burstcount(sdram0_data_burstcount), 
		.ddr3_waitrequest(sdram0_data_waitrequest), 
		.ddr3_writedata(sdram0_data_writedata), 
		.ddr3_byteenable(sdram0_data_byteenable), 
		.ddr3_write(sdram0_data_write),
        .sd_address(sdram2_data_address),
        .sd_burstcount(sdram2_data_burstcount),
        .sd_waitrequest(sdram2_data_waitrequest),
        .sd_readdata(sdram2_data_readdata),
        .sd_readdatavalid(sdram2_data_readdatavalid),
        .sd_read(sdram2_data_read),
		.pointer,
		.show_colors,
		.hide_cursor
	);

endmodule


module DE1_SoC_testbench();
	logic 			CLOCK_50;
	logic [6:0] 	HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
    logic [7:0] 	VGA_R, VGA_G, VGA_B;
	logic [9:0] 	LEDR;
    logic 			VGA_CLK, VGA_SYNC_N, VGA_BLANK_N, VGA_VS, VGA_HS;
	logic [3:0] 	KEY;
	logic [9:0] 	SW;

	logic [14:0] 	HPS_DDR3_ADDR;
	logic [2:0] 	HPS_DDR3_BA;
	logic 			HPS_DDR3_CK_P;
	logic 			HPS_DDR3_CK_N;
	logic 			HPS_DDR3_CKE;
	logic 			HPS_DDR3_CS_N;
	logic 			HPS_DDR3_RAS_N;
	logic 			HPS_DDR3_CAS_N;
	logic 			HPS_DDR3_WE_N;
	logic 			HPS_DDR3_RESET_N;
	logic [31:0] 	HPS_DDR3_DQ;
	logic [3:0] 	HPS_DDR3_DQS_P;
	logic [3:0] 	HPS_DDR3_DQS_N;
	logic 			HPS_DDR3_ODT;
	logic [3:0] 	HPS_DDR3_DM;
	logic 			HPS_DDR3_RZQ;

	logic 			HPS_SD_CMD;
	logic [3:0] 	HPS_SD_DATA;
	logic 			HPS_SD_CLK;

	logic [7:0] 	HPS_USB_DATA;
	logic 			HPS_USB_CLKOUT;
	logic 			HPS_USB_STP;
	logic 			HPS_USB_DIR;
	logic 			HPS_USB_NXT;

	logic 			HPS_SPIM_CLK;
	logic 			HPS_SPIM_MOSI;
	logic 			HPS_SPIM_MISO;
	logic 			HPS_SPIM_SS;

	logic 			HPS_UART_RX;
	logic 			HPS_UART_TX;

	DE1_SoC dut (
		.CLOCK_50,
		.HEX0, .HEX1, .HEX2, .HEX3, .HEX4, .HEX5,
		.VGA_R, .VGA_G, .VGA_B,
		.LEDR,
		.VGA_CLK, .VGA_SYNC_N, .VGA_BLANK_N, .VGA_VS, .VGA_HS,
		.KEY,
		.SW,
		.HPS_DDR3_ADDR,
		.HPS_DDR3_BA,
		.HPS_DDR3_CK_P,
		.HPS_DDR3_CK_N,
		.HPS_DDR3_CKE,
		.HPS_DDR3_CS_N,
		.HPS_DDR3_RAS_N,
		.HPS_DDR3_CAS_N,
		.HPS_DDR3_WE_N,
		.HPS_DDR3_RESET_N,
		.HPS_DDR3_DQ,
		.HPS_DDR3_DQS_P,
		.HPS_DDR3_DQS_N,
		.HPS_DDR3_ODT,
		.HPS_DDR3_DM,
		.HPS_DDR3_RZQ,
		.HPS_SD_CMD,
		.HPS_SD_DATA,
		.HPS_SD_CLK,
		.HPS_USB_DATA,
		.HPS_USB_CLKOUT,
		.HPS_USB_STP,
		.HPS_USB_DIR,
		.HPS_USB_NXT,
		.HPS_SPIM_CLK,
		.HPS_SPIM_MOSI,
		.HPS_SPIM_MISO,
		.HPS_SPIM_SS,
		.HPS_UART_RX,
		.HPS_UART_TX
	);
endmodule
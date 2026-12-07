onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /CGL_fbwrite_testbench/clk
add wave -noupdate /CGL_fbwrite_testbench/reset
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/cx
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/cy
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/vx
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/vy
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/rx
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/ry
add wave -noupdate /CGL_fbwrite_testbench/data_in
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/zoom
add wave -noupdate /CGL_fbwrite_testbench/complete
add wave -noupdate /CGL_fbwrite_testbench/dut/rd_complete
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_wr_complete
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/dut/px_x
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/dut/px_y
add wave -noupdate /CGL_fbwrite_testbench/dut/px_per_cell
add wave -noupdate /CGL_fbwrite_testbench/dut/CRIT_ZOOM
add wave -noupdate /CGL_fbwrite_testbench/tb_reads_left
add wave -noupdate -radix hexadecimal /CGL_fbwrite_testbench/dut/px_newdata
add wave -noupdate /CGL_fbwrite_testbench/dut/draw_cursor
add wave -noupdate -radix unsigned -childformat {{{/CGL_fbwrite_testbench/mem[0]} -radix unsigned} {{/CGL_fbwrite_testbench/mem[1]} -radix unsigned} {{/CGL_fbwrite_testbench/mem[2]} -radix unsigned} {{/CGL_fbwrite_testbench/mem[3]} -radix unsigned} {{/CGL_fbwrite_testbench/mem[4]} -radix unsigned} {{/CGL_fbwrite_testbench/mem[5]} -radix unsigned} {{/CGL_fbwrite_testbench/mem[6]} -radix unsigned} {{/CGL_fbwrite_testbench/mem[7]} -radix unsigned} {{/CGL_fbwrite_testbench/mem[8]} -radix unsigned} {{/CGL_fbwrite_testbench/mem[9]} -radix unsigned}} -subitemconfig {{/CGL_fbwrite_testbench/mem[0]} {-height 15 -radix unsigned} {/CGL_fbwrite_testbench/mem[1]} {-height 15 -radix unsigned} {/CGL_fbwrite_testbench/mem[2]} {-height 15 -radix unsigned} {/CGL_fbwrite_testbench/mem[3]} {-height 15 -radix unsigned} {/CGL_fbwrite_testbench/mem[4]} {-height 15 -radix unsigned} {/CGL_fbwrite_testbench/mem[5]} {-height 15 -radix unsigned} {/CGL_fbwrite_testbench/mem[6]} {-height 15 -radix unsigned} {/CGL_fbwrite_testbench/mem[7]} {-height 15 -radix unsigned} {/CGL_fbwrite_testbench/mem[8]} {-height 15 -radix unsigned} {/CGL_fbwrite_testbench/mem[9]} {-height 15 -radix unsigned}} /CGL_fbwrite_testbench/mem
add wave -noupdate -divider fifo
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_wrreq
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_rdreq
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_empty
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_full
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_sclr
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/dut/fifo_usedw
add wave -noupdate /CGL_fbwrite_testbench/dut/queue_write
add wave -noupdate /CGL_fbwrite_testbench/dut/writes_left
add wave -noupdate -radix hexadecimal /CGL_fbwrite_testbench/dut/px_reg
add wave -noupdate /CGL_fbwrite_testbench/dut/px_index
add wave -noupdate -divider {ddr3 write}
add wave -noupdate -radix hexadecimal /CGL_fbwrite_testbench/ddr3_address
add wave -noupdate /CGL_fbwrite_testbench/ddr3_burstcount
add wave -noupdate /CGL_fbwrite_testbench/ddr3_waitrequest
add wave -noupdate -radix hexadecimal /CGL_fbwrite_testbench/ddr3_writedata
add wave -noupdate /CGL_fbwrite_testbench/ddr3_byteenable
add wave -noupdate /CGL_fbwrite_testbench/ddr3_write
add wave -noupdate -divider {ddr3 read}
add wave -noupdate -radix hexadecimal /CGL_fbwrite_testbench/ddr3_r_address
add wave -noupdate /CGL_fbwrite_testbench/ddr3_r_burstcount
add wave -noupdate /CGL_fbwrite_testbench/ddr3_r_waitrequest
add wave -noupdate -radix hexadecimal /CGL_fbwrite_testbench/ddr3_r_readdata
add wave -noupdate /CGL_fbwrite_testbench/ddr3_r_readdatavalid
add wave -noupdate /CGL_fbwrite_testbench/ddr3_r_read
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1486941 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 187
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {28061250 ps}

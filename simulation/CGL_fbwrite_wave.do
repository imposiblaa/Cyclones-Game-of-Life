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
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/dut/px_x
add wave -noupdate -radix unsigned /CGL_fbwrite_testbench/dut/px_y
add wave -noupdate /CGL_fbwrite_testbench/dut/px_per_cell
add wave -noupdate /CGL_fbwrite_testbench/dut/CRIT_ZOOM
add wave -noupdate -divider fifo
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_wrreq
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_rdreq
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_empty
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_full
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_sclr
add wave -noupdate /CGL_fbwrite_testbench/dut/fifo_usedw
add wave -noupdate /CGL_fbwrite_testbench/dut/queue_write
add wave -noupdate /CGL_fbwrite_testbench/dut/writes_left
add wave -noupdate -radix hexadecimal /CGL_fbwrite_testbench/dut/px_reg
add wave -noupdate /CGL_fbwrite_testbench/dut/px_index
add wave -noupdate -divider ddr3
add wave -noupdate -radix hexadecimal /CGL_fbwrite_testbench/dut/sdram0_data_address
add wave -noupdate /CGL_fbwrite_testbench/dut/sdram0_data_burstcount
add wave -noupdate /CGL_fbwrite_testbench/dut/sdram0_data_waitrequest
add wave -noupdate -radix hexadecimal /CGL_fbwrite_testbench/dut/sdram0_data_writedata
add wave -noupdate /CGL_fbwrite_testbench/dut/sdram0_data_byteenable
add wave -noupdate /CGL_fbwrite_testbench/dut/sdram0_data_write
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {74890 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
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
WaveRestoreZoom {0 ps} {540750 ps}

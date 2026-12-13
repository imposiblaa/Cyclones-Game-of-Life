onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider Controller
add wave -noupdate /CGL_controller_testbench/clk
add wave -noupdate /CGL_controller_testbench/reset
add wave -noupdate /CGL_controller_testbench/run_setup
add wave -noupdate /CGL_controller_testbench/cell_toggle
add wave -noupdate -radix unsigned /CGL_controller_testbench/dut/cx
add wave -noupdate -radix unsigned /CGL_controller_testbench/dut/cy
add wave -noupdate /CGL_controller_testbench/dut/state
add wave -noupdate /CGL_controller_testbench/dut/updater_complete
add wave -noupdate -divider Board
add wave -noupdate /CGL_controller_testbench/dut/board_out
add wave -noupdate /CGL_controller_testbench/dut/board_full_out
add wave -noupdate /CGL_controller_testbench/dut/board_in
add wave -noupdate /CGL_controller_testbench/dut/board_we
add wave -noupdate -radix unsigned /CGL_controller_testbench/dut/board_wx
add wave -noupdate -radix unsigned /CGL_controller_testbench/dut/board_wy
add wave -noupdate -radix unsigned /CGL_controller_testbench/dut/board_rx
add wave -noupdate -radix unsigned /CGL_controller_testbench/dut/board_ry
add wave -noupdate /CGL_controller_testbench/dut/board_sel
add wave -noupdate -divider Mem
add wave -noupdate /CGL_controller_testbench/dut/board/mem0
add wave -noupdate /CGL_controller_testbench/dut/board/mem1
add wave -noupdate -divider ddr3
add wave -noupdate -radix unsigned /CGL_controller_testbench/dut/fbw/CRIT_ZOOM
add wave -noupdate -radix hexadecimal /CGL_controller_testbench/ddr3_address
add wave -noupdate -radix unsigned /CGL_controller_testbench/ddr3_burstcount
add wave -noupdate /CGL_controller_testbench/ddr3_waitrequest
add wave -noupdate -radix hexadecimal /CGL_controller_testbench/ddr3_writedata
add wave -noupdate /CGL_controller_testbench/ddr3_write
add wave -noupdate -divider Result
add wave -noupdate -radix unsigned /CGL_controller_testbench/disp
add wave -noupdate -divider Load
add wave -noupdate /CGL_controller_testbench/dut/pat_wy
add wave -noupdate /CGL_controller_testbench/dut/pat_wx
add wave -noupdate /CGL_controller_testbench/dut/pat_we
add wave -noupdate /CGL_controller_testbench/dut/pat_sel
add wave -noupdate /CGL_controller_testbench/dut/pat_reset
add wave -noupdate /CGL_controller_testbench/dut/pat_read
add wave -noupdate /CGL_controller_testbench/dut/pat_out
add wave -noupdate /CGL_controller_testbench/dut/pat_ip
add wave -noupdate /CGL_controller_testbench/dut/pat_hp
add wave -noupdate /CGL_controller_testbench/dut/pat_avail
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1295000 ps} 0}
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
WaveRestoreZoom {0 ps} {1751418 ps}

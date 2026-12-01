onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /CGL_board_testbench/clk
add wave -noupdate /CGL_board_testbench/we
add wave -noupdate /CGL_board_testbench/wx
add wave -noupdate /CGL_board_testbench/wy
add wave -noupdate /CGL_board_testbench/rx
add wave -noupdate /CGL_board_testbench/ry
add wave -noupdate /CGL_board_testbench/in
add wave -noupdate /CGL_board_testbench/out
add wave -noupdate /CGL_board_testbench/cache_sel
add wave -noupdate -divider LCache
add wave -noupdate /CGL_board_testbench/dut/ec_left/c0
add wave -noupdate /CGL_board_testbench/dut/ec_left/c1
add wave -noupdate /CGL_board_testbench/dut/ec_left/wx
add wave -noupdate /CGL_board_testbench/dut/ec_left/wy
add wave -noupdate /CGL_board_testbench/dut/ec_left/rx
add wave -noupdate /CGL_board_testbench/dut/ec_left/ry
add wave -noupdate -divider RCache
add wave -noupdate /CGL_board_testbench/dut/ec_right/c0
add wave -noupdate /CGL_board_testbench/dut/ec_right/c1
add wave -noupdate /CGL_board_testbench/dut/ec_right/wx
add wave -noupdate /CGL_board_testbench/dut/ec_right/wy
add wave -noupdate /CGL_board_testbench/dut/ec_right/rx
add wave -noupdate /CGL_board_testbench/dut/ec_right/ry
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {140 ps} 0}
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
WaveRestoreZoom {0 ps} {278 ps}

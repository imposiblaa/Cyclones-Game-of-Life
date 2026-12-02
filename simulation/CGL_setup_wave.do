onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /CGL_setup_testbench/clk
add wave -noupdate /CGL_setup_testbench/reset
add wave -noupdate /CGL_setup_testbench/left
add wave -noupdate /CGL_setup_testbench/right
add wave -noupdate /CGL_setup_testbench/up
add wave -noupdate /CGL_setup_testbench/down
add wave -noupdate /CGL_setup_testbench/toggle
add wave -noupdate -radix unsigned /CGL_setup_testbench/cx
add wave -noupdate -radix unsigned /CGL_setup_testbench/cy
add wave -noupdate /CGL_setup_testbench/board_out
add wave -noupdate /CGL_setup_testbench/board_in
add wave -noupdate /CGL_setup_testbench/board_we
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 0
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
WaveRestoreZoom {0 ps} {1 ns}

onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /CGL_updater_testbench/clk
add wave -noupdate /CGL_updater_testbench/reset
add wave -noupdate /CGL_updater_testbench/mxctl
add wave -noupdate -divider {Post Mux}
add wave -noupdate /CGL_updater_testbench/board_out
add wave -noupdate /CGL_updater_testbench/board_in
add wave -noupdate /CGL_updater_testbench/we
add wave -noupdate -radix unsigned /CGL_updater_testbench/wx
add wave -noupdate -radix unsigned /CGL_updater_testbench/wy
add wave -noupdate -radix unsigned /CGL_updater_testbench/rx
add wave -noupdate -radix unsigned /CGL_updater_testbench/ry
add wave -noupdate -divider Testbench
add wave -noupdate /CGL_updater_testbench/test_out
add wave -noupdate /CGL_updater_testbench/test_we
add wave -noupdate -radix unsigned /CGL_updater_testbench/test_wx
add wave -noupdate -radix unsigned /CGL_updater_testbench/test_wy
add wave -noupdate -radix unsigned /CGL_updater_testbench/test_rx
add wave -noupdate -radix unsigned /CGL_updater_testbench/test_ry
add wave -noupdate -divider Updater
add wave -noupdate /CGL_updater_testbench/updater_out
add wave -noupdate /CGL_updater_testbench/updater_we
add wave -noupdate -radix unsigned /CGL_updater_testbench/updater_wx
add wave -noupdate -radix unsigned /CGL_updater_testbench/updater_wy
add wave -noupdate -radix unsigned /CGL_updater_testbench/updater_rx
add wave -noupdate -radix unsigned /CGL_updater_testbench/updater_ry
add wave -noupdate -expand /CGL_updater_testbench/dut/cell_buffer
add wave -noupdate -divider Memory
add wave -noupdate -expand /CGL_updater_testbench/board/mem
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {119 ps} 0}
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
WaveRestoreZoom {0 ps} {289 ps}

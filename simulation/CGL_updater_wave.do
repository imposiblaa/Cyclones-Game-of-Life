onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /CGL_updater_testbench/clk
add wave -noupdate /CGL_updater_testbench/reset
add wave -noupdate -divider <NULL>
add wave -noupdate /CGL_updater_testbench/board_out
add wave -noupdate /CGL_updater_testbench/board_in
add wave -noupdate /CGL_updater_testbench/we
add wave -noupdate /CGL_updater_testbench/x
add wave -noupdate /CGL_updater_testbench/y
add wave -noupdate -divider <NULL>
add wave -noupdate /CGL_updater_testbench/dut/we
add wave -noupdate -radix unsigned /CGL_updater_testbench/dut/x
add wave -noupdate -radix unsigned /CGL_updater_testbench/dut/y
add wave -noupdate /CGL_updater_testbench/dut/board_in
add wave -noupdate /CGL_updater_testbench/dut/board_out
add wave -noupdate /CGL_updater_testbench/dut/load_index
add wave -noupdate -expand /CGL_updater_testbench/dut/cell_buffer
add wave -noupdate -divider <NULL>
add wave -noupdate -expand /CGL_updater_testbench/board/mem
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {144 ps} 0}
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
WaveRestoreZoom {0 ps} {373 ps}

onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -radix unsigned /cell_next_state_testbench/sum_neighbors
add wave -noupdate /cell_next_state_testbench/out
add wave -noupdate /cell_next_state_testbench/neighbors
add wave -noupdate /cell_next_state_testbench/i
add wave -noupdate /cell_next_state_testbench/cur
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

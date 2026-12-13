onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /CGL_pattern_read_testbench/clk
add wave -noupdate /CGL_pattern_read_testbench/reset
add wave -noupdate /CGL_pattern_read_testbench/read
add wave -noupdate -divider <NULL>
add wave -noupdate -radix unsigned /CGL_pattern_read_testbench/wy
add wave -noupdate -radix unsigned /CGL_pattern_read_testbench/wx
add wave -noupdate /CGL_pattern_read_testbench/we
add wave -noupdate /CGL_pattern_read_testbench/data_out
add wave -noupdate -radix unsigned /CGL_pattern_read_testbench/dut/index
add wave -noupdate -radix unsigned /CGL_pattern_read_testbench/avail
add wave -noupdate -divider ddr3
add wave -noupdate /CGL_pattern_read_testbench/ddr3_waitrequest
add wave -noupdate /CGL_pattern_read_testbench/ddr3_readdatavalid
add wave -noupdate -radix hexadecimal /CGL_pattern_read_testbench/ddr3_readdata
add wave -noupdate /CGL_pattern_read_testbench/ddr3_read
add wave -noupdate -radix unsigned /CGL_pattern_read_testbench/ddr3_burstcount
add wave -noupdate -radix hexadecimal /CGL_pattern_read_testbench/ddr3_address
add wave -noupdate -childformat {{{/CGL_pattern_read_testbench/dut/pointers[0]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[1]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[2]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[3]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[4]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[5]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[6]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[7]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[8]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[9]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[10]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[11]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[12]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[13]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[14]} -radix hexadecimal} {{/CGL_pattern_read_testbench/dut/pointers[15]} -radix hexadecimal}} -expand -subitemconfig {{/CGL_pattern_read_testbench/dut/pointers[0]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[1]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[2]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[3]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[4]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[5]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[6]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[7]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[8]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[9]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[10]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[11]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[12]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[13]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[14]} {-height 15 -radix hexadecimal} {/CGL_pattern_read_testbench/dut/pointers[15]} {-height 15 -radix hexadecimal}} /CGL_pattern_read_testbench/dut/pointers
add wave -noupdate -divider <NULL>
add wave -noupdate -radix unsigned /CGL_pattern_read_testbench/dut/header_index
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {189 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 199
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
WaveRestoreZoom {0 ps} {266 ps}

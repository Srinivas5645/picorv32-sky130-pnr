read_liberty $::env(SC)/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_db 03_place.odb
read_sdc picorv32.sdc
set_dont_use {sky130_fd_sc_hd__probe* sky130_fd_sc_hd__lpflow*}
set_wire_rc -signal -layer met2
set_wire_rc -clock  -layer met3

# Your decision: which clock buffers to use
set root_buf  sky130_fd_sc_hd__clkbuf_16
set tree_bufs {sky130_fd_sc_hd__clkbuf_8 sky130_fd_sc_hd__clkbuf_4}

# Build the tree, then use real clock arrival times
clock_tree_synthesis -root_buf $root_buf -buf_list $tree_bufs
set_propagated_clock [all_clocks]
estimate_parasitics -placement
repair_clock_nets
detailed_placement
estimate_parasitics -placement

puts "=== BEFORE TIMING REPAIR ==="
report_clock_skew
report_worst_slack -max
report_worst_slack -min

repair_timing -setup
repair_timing -hold
detailed_placement
check_placement -verbose
estimate_parasitics -placement

puts "=== AFTER TIMING REPAIR ==="
report_clock_skew
report_worst_slack -max
report_worst_slack -min
report_design_area

global_connect
write_db 04_cts.odb

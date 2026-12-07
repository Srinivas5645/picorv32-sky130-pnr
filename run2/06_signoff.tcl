set lib $::env(LIB)
set rc  $::env(RC)
read_liberty $::env(SC)/lib/sky130_fd_sc_hd__$lib.lib
read_db 05_route.odb
read_sdc picorv32.sdc
set_propagated_clock [all_clocks]

# Extract the real wires, then use them for timing
define_process_corner -ext_model_index 0 X
extract_parasitics -ext_model_file $::env(RCX)/rules.openrcx.sky130A.$rc.calibre -lef_res
write_spef 06_$rc.spef
read_spef 06_$rc.spef

puts "=== CORNER $lib, wires $rc ==="
report_worst_slack -max
report_worst_slack -min
report_tns
report_checks -path_delay max > 06_setup_$lib.rpt
report_checks -path_delay min > 06_hold_$lib.rpt
report_check_types -max_slew -max_capacitance -violators > 06_drv_$lib.rpt

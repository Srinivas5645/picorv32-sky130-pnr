read_liberty $::env(SC)/lib/sky130_fd_sc_hd__ff_n40C_1v95.lib
read_db 04_cts.odb
read_sdc picorv32.sdc
set_propagated_clock [all_clocks]
set_dont_use {sky130_fd_sc_hd__probe* sky130_fd_sc_hd__lpflow*}
set_wire_rc -signal -layer met2
set_wire_rc -clock  -layer met3
estimate_parasitics -placement
repair_timing -hold -hold_margin 0.05
detailed_placement
check_placement -verbose
estimate_parasitics -placement
report_worst_slack -min
report_design_area
global_connect
write_db 04_cts.odb

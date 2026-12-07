read_liberty $::env(SC)/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_db 02_power_pins.odb
read_sdc picorv32.sdc

# Your decision: how tightly cells may pack
set density 0.60

set_dont_use {sky130_fd_sc_hd__probe* sky130_fd_sc_hd__lpflow*}
set_wire_rc -signal -layer met2
set_wire_rc -clock  -layer met3

# Rough placement, fix slew/cap/fanout, then snap to rows
global_placement -density $density
estimate_parasitics -placement
repair_design
detailed_placement
check_placement -verbose

estimate_parasitics -placement
report_worst_slack -max
report_tns
report_design_area
write_db 03_place.odb

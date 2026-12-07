read_liberty $::env(SC)/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_db 05_route.odb
read_sdc picorv32.sdc
set_propagated_clock [all_clocks]
read_spef 06_nom.spef
report_power

set_pdnsim_net_voltage -net VPWR -voltage 1.8
set_pdnsim_net_voltage -net VGND -voltage 0
foreach net {VPWR VGND} {
  check_power_grid -net $net
  analyze_power_grid -net $net
}

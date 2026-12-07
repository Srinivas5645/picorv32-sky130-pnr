read_liberty $::env(SC)/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_db 04_cts.odb
read_sdc picorv32.sdc
set_propagated_clock [all_clocks]
set_thread_count [exec nproc]

set_routing_layers -signal met1-met5 -clock met1-met5
set_global_routing_layer_adjustment met1-met5 0.3
set diode sky130_fd_sc_hd__diode_2

# Plan the routes, fix predicted antennas, then draw real wires
global_route -guide_file route.guide
repair_antennas $diode
global_connect
detailed_route -output_drc 05_route_drc.rpt

# Fix antennas on the real wires, reroute, and repeat if needed
set pass 1
while {[check_antennas] > 0 && $pass <= 5} {
  puts "=== ANTENNA FIX PASS $pass ==="
  repair_antennas $diode
  global_connect
  detailed_route -output_drc 05_route_drc.rpt
  incr pass
}

# Fill the gaps last
filler_placement {sky130_fd_sc_hd__decap_8 sky130_fd_sc_hd__decap_6
  sky130_fd_sc_hd__decap_4 sky130_fd_sc_hd__decap_3
  sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_1}
global_connect
check_placement -verbose

puts "=== FINAL ==="
check_antennas
report_design_area
write_db 05_route.odb
write_def 05_route.def
write_verilog 05_route.v

# Your decisions
set util   45
set aspect 1.0
set margin 10

# Load technology, cells, timing and netlist
read_lef     $::env(SC)/techlef/sky130_fd_sc_hd__nom.tlef
read_lef     $::env(SC)/lef/sky130_fd_sc_hd.lef
read_liberty $::env(SC)/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_verilog $::env(NL)
link_design  picorv32

# Create the die, core, rows and tracks
initialize_floorplan -utilization $util -aspect_ratio $aspect \
  -core_space $margin -site unithd
make_tracks
report_design_area
write_db 01_floorplan.odb

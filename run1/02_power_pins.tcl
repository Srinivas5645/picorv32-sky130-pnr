read_db 01_floorplan.odb

# Your decisions (microns)
set strap_width 1.6
set strap_pitch 50

# Tap cells prevent latch-up, endcaps close the rows
tapcell -distance 13 -tapcell_master sky130_fd_sc_hd__tapvpwrvgnd_1 \
  -endcap_master sky130_fd_sc_hd__decap_3

# Connect every cell's power pins
add_global_connection -net VPWR -pin_pattern {^VPWR$} -power
add_global_connection -net VPWR -pin_pattern {^VPB$}
add_global_connection -net VGND -pin_pattern {^VGND$} -ground
add_global_connection -net VGND -pin_pattern {^VNB$}
global_connect

# Power grid: met1 rails, met4 vertical, met5 horizontal
set_voltage_domain -name CORE -power VPWR -ground VGND
define_pdn_grid -name grid -voltage_domains CORE -pins {met4 met5}
add_pdn_stripe -grid grid -layer met1 -width 0.48 -followpins
add_pdn_stripe -grid grid -layer met4 -width $strap_width \
  -pitch $strap_pitch -spacing 1.7 -offset 10
add_pdn_stripe -grid grid -layer met5 -width $strap_width \
  -pitch $strap_pitch -spacing 1.7 -offset 10
add_pdn_connect -grid grid -layers {met1 met4}
add_pdn_connect -grid grid -layers {met4 met5}
pdngen

# Pins: memory bus on the right, coprocessor bus on the left
proc pins {pattern} {
  set found {}
  foreach p [[ord::get_db_block] getBTerms] {
    if {[string match $pattern [$p getName]]} { lappend found [$p getName] }
  }
  return $found
}
set_io_pin_constraint -region right:* -pin_names [pins mem_*]
set_io_pin_constraint -region left:*  -pin_names [pins pcpi_*]
place_pins -hor_layers met3 -ver_layers met2

write_db 02_power_pins.odb

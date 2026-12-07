## Run 1: baseline (7 Dec 2026)
- Settings: 25ns clock (40MHz), 40% utilisation, automatic flow
- Result: setup and hold met, DRC 0, LVS 0
- Final utilisation 56%: the flow added buffers and tap cells
## Manual flow: placement (7 Dec 2026)
- 45% utilisation, aspect 1.0, density 0.60, 25ns clock
- Setup slack +14.01ns (typical corner, ideal clock), TNS 0
- 41 buffers added, 25 cells resized, 7 cap violations found
- Average displacement 1.8um, wirelength +9% after legalisation
- Area 89742 um2, 46% utilisation
## Manual flow: routing (7 Dec 2026)
- Global route: 34.77% usage, 0 overflow
- First run: DRC 3354 -> 0, but 15 antenna violations left
- Cause: diodes were based on planned routes, and fillers took the free space
- Fix: route, repair antennas on real wires, reroute, then add fillers
## Run 2: multi-corner repair (7 Dec 2026)
- Run 1 signoff: timing met, but 3233/1365/159 slew+cap violations (ss/tt/ff)
- Cause: overloaded nets, repaired only in typical corner with no margin
- Fix: repair in slow corner, 0.75ns slew target, 40% cap margin
- Result: 0/0/0 violations, slow setup slack 6.32 -> 7.40ns
- Cost: area 94571 -> 109484 um2, mostly 1082 hold buffers for 0.05ns margin
- Next: try lower hold-only uncertainty to remove those buffers

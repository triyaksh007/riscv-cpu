# Cadence Innovus Place & Route Script — RV32I Single-Cycle Core (45nm gsclib045)

set LIBS_DIR /nfsTOOLS/cadence/FOUNDRY/digital/45nm/LIBS
set OUT_DIR  outputs
set RPT_DIR  reports

file mkdir $OUT_DIR
file mkdir $RPT_DIR

# 1. Design Initialization
set init_gnd_net VSS
set init_pwr_net VDD
set init_verilog ../synth/outputs/riscv_core_netlist.v
set init_top_cell riscv_core
set init_lef_file [list $LIBS_DIR/lef/gsclib045.fixed2.lef]
set init_mmmc_file mmmc.tcl

init_design
setDesignMode -process 45

# 2. Floorplan (70% core density, 12 um margin for power ring)
floorPlan -site CoreSite -r 1.0 0.70 12.0 12.0 12.0 12.0

# 3. Power Planning (Rings, Stripes, Followpins)
globalNetConnect VDD -type pgpin -pin VDD -inst *
globalNetConnect VSS -type pgpin -pin VSS -inst *
globalNetConnect VDD -type tiehi -inst *
globalNetConnect VSS -type tielo -inst *

addRing -nets {VDD VSS} -type core_rings -follow core \
    -layer {top Metal8 bottom Metal8 left Metal9 right Metal9} \
    -width {top 2.0 bottom 2.0 left 2.0 right 2.0} \
    -spacing {top 1.2 bottom 1.2 left 1.2 right 1.2} \
    -offset {top 2.5 bottom 2.5 left 2.5 right 2.5} \
    -center 0

addStripe -nets {VDD VSS} -layer Metal9 -direction vertical \
    -width 1.5 -spacing 1.2 -set_to_set_distance 35 -start_offset 15

sroute -connect { corePin } -layerChangeRange { Metal1(1) Metal9(9) } \
    -blockPinTarget { nearestTarget } -corePinTarget { firstAfterRowEnd } \
    -allowJogging 1 -crossoverViaLayerRange { Metal1(1) Metal9(9) } \
    -nets { VDD VSS } -allowLayerChange 1 -targetViaLayerRange { Metal1(1) Metal9(9) }

# 4. Placement & Pre-CTS Optimization
setPlaceMode -fp false
place_opt_design
saveDesign $OUT_DIR/01_placed.enc

# 5. Clock Tree Synthesis (CTS)
create_ccopt_clock_tree_spec -file $OUT_DIR/ccopt.spec
source $OUT_DIR/ccopt.spec
ccopt_design
saveDesign $OUT_DIR/02_cts.enc

# 6. Routing & Post-Route Optimization
setNanoRouteMode -quiet -routeWithTimingDriven 1
setNanoRouteMode -quiet -routeWithSiDriven 1
setNanoRouteMode -quiet -routeTopRoutingLayer 8
routeDesign -globalDetail
saveDesign $OUT_DIR/03_routed.enc

# 7. Post-Route Timing Closure (Setup + Hold) & Filler Insertion
setAnalysisMode -analysisType onChipVariation
setOptMode -holdTargetSlack 0.04
optDesign -postRoute
optDesign -postRoute -hold

addFiller -cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} -prefix FILLER -fitGap

# 8. Signoff Timing, Area, Power, DRC & Connectivity Checks
timeDesign -postRoute -outDir $RPT_DIR/timing_setup
timeDesign -postRoute -hold -outDir $RPT_DIR/timing_hold
summaryReport -noHtml -outfile $RPT_DIR/summary.rpt
report_power -outfile $RPT_DIR/power_postroute.rpt
verify_drc -report $RPT_DIR/drc.rpt
verifyConnectivity -type all -error 1000 -warning 50 -report $RPT_DIR/connectivity.rpt

# 9. Exports (GDSII, Post-Route Netlist, DEF, Final Database)
streamOut $OUT_DIR/riscv_core_routed.gds -libName riscv_core -units 2000 -mode ALL
saveNetlist $OUT_DIR/riscv_core_routed.v
defOut -floorplan -netlist -routing $OUT_DIR/riscv_core_routed.def
saveDesign $OUT_DIR/riscv_core_final.enc

puts "=== INNOVUS PNR COMPLETE ==="
exit

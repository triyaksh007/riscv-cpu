# Cadence Genus Synthesis Script — RV32I Single-Cycle Core (45nm gsclib045)

set LIB_DIR /nfsTOOLS/cadence/FOUNDRY/digital/45nm/dig/lib
set LEF_DIR /nfsTOOLS/cadence/FOUNDRY/digital/45nm/dig/lef
set RTL_DIR ../../src
set OUT_DIR outputs
set RPT_DIR reports

file mkdir $OUT_DIR
file mkdir $RPT_DIR

# 1. Load 45nm standard cell library & LEFs
set_db init_lib_search_path [list $LIB_DIR $LEF_DIR]
set_db library slow.lib
set_db lef_library [list gsclib045_tech.lef gsclib045_macro.lef]

# 2. Read RTL
set_db init_hdl_search_path $RTL_DIR
read_hdl -v2001 {
    pc.v
    control.v
    regfile.v
    immgen.v
    alu_ctrl.v
    alu.v
    riscv_core.v
}

elaborate riscv_core
check_design -unresolved

# 3. Apply SDC timing constraints
read_sdc constraints.sdc

# 4. Synthesize (Preserve module hierarchy for clear schematic & Innovus module-view visuals)
set_db auto_ungroup none
set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort medium

syn_generic
syn_map
syn_opt

# 5. Generate PPA & QoR reports
report_qor    > $RPT_DIR/qor.rpt
report_area   > $RPT_DIR/area.rpt
report_timing > $RPT_DIR/timing.rpt
report_power  > $RPT_DIR/power.rpt
report_gates  > $RPT_DIR/gates.rpt

# 6. Write synthesized netlist, SDC, and Genus DB for Innovus PnR
write_hdl > $OUT_DIR/riscv_core_netlist.v
write_sdc > $OUT_DIR/riscv_core.sdc
write_db  -to_file $OUT_DIR/riscv_core_genus.db

puts "=== GENUS SYNTHESIS COMPLETE ==="
exit

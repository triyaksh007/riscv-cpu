# Multi-Mode Multi-Corner (MMMC) Configuration — 45nm gsclib045 (LIBS RAK)

set LIBS_DIR /nfsTOOLS/cadence/FOUNDRY/digital/45nm/LIBS

create_library_set -name lib_slow -timing [list $LIBS_DIR/lib/max/slow.lib]
create_library_set -name lib_fast -timing [list $LIBS_DIR/lib/min/fast.lib]

create_rc_corner -name rc_worst -T 125 \
    -cap_table $LIBS_DIR/captbl/worst/capTable \
    -qx_tech_file $LIBS_DIR/qx/qrcTechFile
create_rc_corner -name rc_best  -T 0 \
    -cap_table $LIBS_DIR/captbl/best/capTable \
    -qx_tech_file $LIBS_DIR/qx/qrcTechFile

create_delay_corner -name dc_slow -library_set lib_slow -rc_corner rc_worst
create_delay_corner -name dc_fast -library_set lib_fast -rc_corner rc_best

create_constraint_mode -name func_mode -sdc_files [list ../synth/outputs/riscv_core.sdc]

create_analysis_view -name view_setup -constraint_mode func_mode -delay_corner dc_slow
create_analysis_view -name view_hold  -constraint_mode func_mode -delay_corner dc_fast

set_analysis_view -setup [list view_setup] -hold [list view_hold]

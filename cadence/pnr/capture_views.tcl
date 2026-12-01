# Capture Innovus Layout Views into docs/images/
restoreDesign outputs/riscv_core_final.enc.dat riscv_core

# Open Innovus GUI window
win
after 2000
update

catch { wm geometry . 1900x1060+10+10 }
update
after 1500

# 1. Full Physical Placed & Routed Layout (with power rings, stripes, metal layers)
setDrawView place
fit
redraw
update
after 1500
exec import -display $env(DISPLAY) -window root /home/24bec006/RISC_V_PROCESSOR32bit/docs/images/innovus_physical_layout.png

# 2. Amoeba / Module Hierarchy View (REGFILE, ALU, PC, IMMGEN, CTRL, ALUCTRL)
setDrawView ameba
fit
redraw
update
after 1500
exec import -display $env(DISPLAY) -window root /home/24bec006/RISC_V_PROCESSOR32bit/docs/images/innovus_amoeba_modules.png

# 3. Floorplan & Power Grid + Highlighted Clock Tree Nets
setDrawView fplan
fit
deselectAll
catch {
    selectNet clk
    selectNet REGFILE/CTS_*
    selectNet CTS_*
}
redraw
update
after 1500
exec import -display $env(DISPLAY) -window root /home/24bec006/RISC_V_PROCESSOR32bit/docs/images/innovus_floorplan_cts.png

exit

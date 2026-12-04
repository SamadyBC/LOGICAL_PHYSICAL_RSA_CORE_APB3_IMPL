# Cadence Genus(TM) Synthesis Solution, Version 22.18-s061_1, built Apr 25 2025 10:12:05

# Date: Thu Nov 05 14:40:07 2026
# Host: rock8 (x86_64 w/Linux 4.18.0-553.182.1.el8_10.x86_64) (14cores*20cpus*1physical cpu*Intel(R) Core(TM) i5-14500 24576KB)
# OS:   Rocky Linux 8.10 (Green Obsidian)

gui_show
source ../scripts/setup_paths.tcl
set_db init_hdl_search_path ../rtl/rsa_apb
read_mmmc ../constraints/rsa_apb.mmmc.tcl
read_physical -lef [list \
    $LIB_DIR/gsclib045/lef/gsclib045_tech.lef \
    $LIB_DIR/gsclib045/lef/gsclib045_macro.lef ]
read_hdl -sv [lsort [glob ../rtl/rsa_apb/*.sv]]
elaborate rsa_apb
init_design
check_timing_intent
set_db syn_generic_effort medium
set_db syn_map_effort     medium
set_db syn_opt_effort     medium
syn_generic
syn_map
syn_opt
syn_opt
file mkdir reports
foreach v {AV1 AV2 AV3 AV4} {
  report_timing -views $v > reports/timing_$v.rpt
}
report_qor > reports/qor.rpt
exit

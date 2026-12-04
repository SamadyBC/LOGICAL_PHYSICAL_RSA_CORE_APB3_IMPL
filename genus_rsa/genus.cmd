# Cadence Genus(TM) Synthesis Solution, Version 22.18-s061_1, built Apr 25 2025 10:12:05

# Date: Wed Nov 04 13:46:28 2026
# Host: rock8 (x86_64 w/Linux 4.18.0-553.182.1.el8_10.x86_64) (14cores*20cpus*1physical cpu*Intel(R) Core(TM) i5-14500 24576KB)
# OS:   Rocky Linux 8.10 (Green Obsidian)

source ../scripts/setup_paths.tcl
pwd
set_db init_lib_search_path $LIB_DIR/gsclib045/timing
set_db init_hdl_search_path ../rtl/rsa_apb
read_libs slow_vdd1v0_basicCells.lib
read_hdl -sv [lsort [glob ../rtl/rsa_apb/*.sv]]
elaborate rsa_apb
read_sdc ../constraints/rsa_provisorio.sdc
set_db syn_generic_effort medium
syn_generic
report_datapath > dp_generic.rpt
gui_show
set_db syn_map_effort medium
syn_map
set_db syn_opt_effort medium
syn_opt
file mkdir reports
report_qor    > reports/qor_medium.rpt
report_area   > reports/area_medium.rpt
report_timing > reports/timing_medium.rpt
report_power  > reports/power_medium.rpt
report_gates  > reports/gates_medium.rpt

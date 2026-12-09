if {![namespace exists ::IMEX]} { namespace eval ::IMEX {} }
set ::IMEX::dataVar [file dirname [file normalize [info script]]]
set ::IMEX::libVar ${::IMEX::dataVar}/libs

create_library_set -name Slow1.0\
   -timing\
    [list ${::IMEX::libVar}/mmmc/slow_vdd1v0_basicCells.lib]
create_library_set -name Fast1.0\
   -timing\
    [list ${::IMEX::libVar}/mmmc/fast_vdd1v0_basicCells.lib]
create_rc_corner -name QX\
   -preRoute_res 1\
   -postRoute_res {1 1 1}\
   -preRoute_cap 1\
   -postRoute_cap {1 1 1}\
   -postRoute_xcap {1 1 1}\
   -preRoute_clkres 0\
   -preRoute_clkcap 0\
   -postRoute_clkcap {1 1 1}\
   -postRoute_clkres {1 1 1}\
   -postRoute_clkxcap {1 1 1}\
   -qx_tech_file ${::IMEX::libVar}/mmmc/QX/gpdk045.tch
create_delay_corner -name Corner1\
   -rc_corner QX\
   -early_library_set Slow1.0\
   -late_library_set Slow1.0
create_delay_corner -name Corner2\
   -rc_corner QX\
   -early_library_set Fast1.0\
   -late_library_set Fast1.0
create_constraint_mode -name Functional\
   -sdc_files\
    [list ${::IMEX::dataVar}/mmmc/modes/Functional/Functional.sdc.gz]
create_constraint_mode -name Redu_clock\
   -sdc_files\
    [list ${::IMEX::dataVar}/mmmc/modes/Redu_clock/Redu_clock.sdc.gz]
create_analysis_view -name AV2 -constraint_mode Functional -delay_corner Corner2 -latency_file ${::IMEX::dataVar}/mmmc/views/AV2/latency.sdc.gz
create_analysis_view -name AV3 -constraint_mode Redu_clock -delay_corner Corner1 -latency_file ${::IMEX::dataVar}/mmmc/views/AV3/latency.sdc.gz
create_analysis_view -name AV4 -constraint_mode Redu_clock -delay_corner Corner2 -latency_file ${::IMEX::dataVar}/mmmc/views/AV4/latency.sdc.gz
create_analysis_view -name AV1 -constraint_mode Functional -delay_corner Corner1 -latency_file ${::IMEX::dataVar}/mmmc/views/AV1/latency.sdc.gz
set_analysis_view -setup [list AV1 AV2 AV3 AV4] -hold [list AV1 AV2 AV3 AV4]
catch {set_interactive_constraint_mode [list Functional Redu_clock] } 

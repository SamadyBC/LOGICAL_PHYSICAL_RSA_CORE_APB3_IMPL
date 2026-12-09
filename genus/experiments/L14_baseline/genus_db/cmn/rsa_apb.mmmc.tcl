#################################################################################
#
# Created by Genus(TM) Synthesis Solution 22.18-s061_1 on Wed Nov 18 15:22:45 -03 2026
#
#################################################################################

## library_sets
create_library_set -name Slow1.0 \
    -timing { /home/aluno/Labs/implementacao-logica-fisica/ILF-pasta-compartilhada/ILF/gpdk045_workspace/gsclib045_all_v4.4/gsclib045/timing/slow_vdd1v0_basicCells.lib }
create_library_set -name Fast1.0 \
    -timing { /home/aluno/Labs/implementacao-logica-fisica/ILF-pasta-compartilhada/ILF/gpdk045_workspace/gsclib045_all_v4.4/gsclib045/timing/fast_vdd1v0_basicCells.lib }

## rc_corner
create_rc_corner -name QX \
    -qx_tech_file /home/aluno/Labs/implementacao-logica-fisica/ILF-pasta-compartilhada/ILF/gpdk045_workspace/gsclib045_all_v4.4/gsclib045_tech/qrc/qx/gpdk045.tch \
    -preRoute_res 1.0 \
    -preRoute_cap 1.0 \
    -preRoute_clkres 0.0 \
    -preRoute_clkcap 0.0 \
    -postRoute_res {1.0 1.0 1.0} \
    -postRoute_cap {1.0 1.0 1.0} \
    -postRoute_xcap {1.0 1.0 1.0} \
    -postRoute_clkres {1.0 1.0 1.0} \
    -postRoute_clkcap {1.0 1.0 1.0} \
    -postRoute_clkxcap {1.0 1.0 1.0}

## delay_corner
create_delay_corner -name Corner1 \
    -early_library_set { Slow1.0 } \
    -late_library_set { Slow1.0 } \
    -early_rc_corner QX \
    -late_rc_corner QX
create_delay_corner -name Corner2 \
    -early_library_set { Fast1.0 } \
    -late_library_set { Fast1.0 } \
    -early_rc_corner QX \
    -late_rc_corner QX

## constraint_mode
create_constraint_mode -name Functional \
    -sdc_files { ../innovus/genus_db/cmn/rsa_apb.mmmc/modes/Functional/Functional.sdc.gz }
create_constraint_mode -name Redu_clock \
    -sdc_files { ../innovus/genus_db/cmn/rsa_apb.mmmc/modes/Redu_clock/Redu_clock.sdc.gz }

## analysis_view
create_analysis_view -name AV1 \
    -constraint_mode Functional \
    -delay_corner Corner1 \
    -latency_file ../innovus/genus_db/cmn/rsa_apb.mmmc/views/AV1/latency.sdc.gz
create_analysis_view -name AV2 \
    -constraint_mode Functional \
    -delay_corner Corner2 \
    -latency_file ../innovus/genus_db/cmn/rsa_apb.mmmc/views/AV2/latency.sdc.gz
create_analysis_view -name AV3 \
    -constraint_mode Redu_clock \
    -delay_corner Corner1 \
    -latency_file ../innovus/genus_db/cmn/rsa_apb.mmmc/views/AV3/latency.sdc.gz
create_analysis_view -name AV4 \
    -constraint_mode Redu_clock \
    -delay_corner Corner2 \
    -latency_file ../innovus/genus_db/cmn/rsa_apb.mmmc/views/AV4/latency.sdc.gz

## set_analysis_view
set_analysis_view -setup { AV1 AV2 AV3 AV4 } \
                  -hold { AV1 AV2 AV3 AV4 }

## latency

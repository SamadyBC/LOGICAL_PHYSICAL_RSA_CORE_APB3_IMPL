#######################################################
#                                                     
#  Tempus Timing Solution Command Logging File                     
#  Created on Mon Nov 30 14:41:17 2026                
#                                                     
#######################################################

#@(#)CDS: Tempus Timing Solution v23.14-s089_1 (64bit) 03/07/2025 10:32 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: NanoRoute 23.14-s089_1 NR250219-0822/23_14-UB (database version 18.20.661) {superthreading v2.20}
#@(#)CDS: AAE 23.14-s021 (64bit) 03/07/2025 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: CTE 23.14-s037_1 () Mar  5 2025 19:25:03 ( )
#@(#)CDS: SYNTECH 23.14-s011_1 () Mar  4 2025 21:57:26 ( )
#@(#)CDS: CPE v23.14-s083

read_view_definition ../innovus/genus_db/cmn/rsa_apb.mmmc.tcl
read_verilog ../innovus/outputs/rsa_apb_postroute.v
set_top_module rsa_apb
all_rc_corners
read_spef -rc_corner QX ../innovus/outputs/spef/rsa_apb_quantus_typical.spef
all_constraint_modes -active
set_interactive_constraint_modes [all_constraint_modes -active]
set_propagated_clock [all_clocks]
set_interactive_constraint_modes {}
all_setup_analysis_views
all_hold_analysis_views
report_timing -view $v -max_paths 5 > rpt/setup_${v}_semSI.rpt
report_timing -view $v -early -max_paths 5 > rpt/hold_${v}_semSI.rpt
report_timing -view $v -max_paths 5 > rpt/setup_${v}_semSI.rpt
report_timing -view $v -early -max_paths 5 > rpt/hold_${v}_semSI.rpt
report_timing -view $v -max_paths 5 > rpt/setup_${v}_semSI.rpt
report_timing -view $v -early -max_paths 5 > rpt/hold_${v}_semSI.rpt
report_timing -view $v -max_paths 5 > rpt/setup_${v}_semSI.rpt
report_timing -view $v -early -max_paths 5 > rpt/hold_${v}_semSI.rpt
report_analysis_summary > rpt/resumo_semSI.rpt
report_timing -view $v -max_paths 5 > rpt/setup_${v}_SI.rpt
report_timing -view $v -early -max_paths 5 > rpt/hold_${v}_SI.rpt
report_timing -view $v -max_paths 5 > rpt/setup_${v}_SI.rpt
report_timing -view $v -early -max_paths 5 > rpt/hold_${v}_SI.rpt
report_timing -view $v -max_paths 5 > rpt/setup_${v}_SI.rpt
report_timing -view $v -early -max_paths 5 > rpt/hold_${v}_SI.rpt
report_timing -view $v -max_paths 5 > rpt/setup_${v}_SI.rpt
report_timing -view $v -early -max_paths 5 > rpt/hold_${v}_SI.rpt
report_analysis_summary > rpt/resumo_SI.rpt
exit

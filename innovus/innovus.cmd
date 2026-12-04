#######################################################
#                                                     
#  Innovus Command Logging File                     
#  Created on Mon Nov 23 14:57:58 2026                
#                                                     
#######################################################

#@(#)CDS: Innovus v22.18-s118_1 (64bit) 04/28/2025 11:32 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: NanoRoute 22.18-s118_1 NR250220-2048/22_18-UB (database version 18.20.629) {superthreading v2.20}
#@(#)CDS: AAE 22.18-s011 (64bit) 04/28/2025 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: CTE 22.18-s039_1 () Feb 18 2025 04:04:55 ( )
#@(#)CDS: SYNTECH 22.18-s005_1 () Nov 27 2024 22:27:27 ( )
#@(#)CDS: CPE v22.18-s071
#@(#)CDS: IQuantus/TQuantus 21.2.2-s369 (64bit) Tue May 7 14:30:42 PDT 2024 (Linux 3.10.0-693.el7.x86_64)

set_global _enable_mmmc_by_default_flow      $CTE::mmmc_default
suppressMessage ENCEXT-2799
win
set enc_check_rename_command_name 1
restoreDesign db/L06_cts_pos_opt_hold.enc rsa_apb
restoreDesign db/L06_cts_pos_opt_hold.enc.dat rsa_apb
report_timing  -early  -view $v  -max_paths 1  -path_type full_clock  > f_rpt_L06/4_hold_pior_$v.txt
report_timing  -early  -view $v  -max_paths 1  -path_type full_clock  > f_rpt_L06/4_hold_pior_$v.txt
report_timing  -early  -view $v  -max_paths 1  -path_type full_clock  > f_rpt_L06/4_hold_pior_$v.txt
report_timing  -early  -view $v  -max_paths 1  -path_type full_clock  > f_rpt_L06/4_hold_pior_$v.txt
report_timing  -early  -view $v  -from [all_registers]  -to [all_registers]  -max_paths 1  -path_type full_clock  > f_rpt_L06/4_hold_r2r_$v.txt
report_timing  -early  -view $v  -from [all_registers]  -to [all_registers]  -max_paths 1  -path_type full_clock  > f_rpt_L06/4_hold_r2r_$v.txt
report_timing  -early  -view $v  -from [all_registers]  -to [all_registers]  -max_paths 1  -path_type full_clock  > f_rpt_L06/4_hold_r2r_$v.txt
report_timing  -early  -view $v  -from [all_registers]  -to [all_registers]  -max_paths 1  -path_type full_clock  > f_rpt_L06/4_hold_r2r_$v.txt

# Voltus_rail Command File

#Result directory
setvar output_directory_name power_analysis_0

#Distributed processing setting
setvar max_cpu 1
setvar nga_enabled true
nga_dp_hosts max_cpu=1 mode=local time_out=3600

#Layout Files
layout_file /home/aluno/Labs/implementacao-logica-fisica/ILF-pasta-compartilhada/ILF/rsa/innovus/innovus_temp_80445_18f9ee75-d13e-4680-b769-d713c73a6713_rock8_aluno_KCB0Tz/eps_out_80445.def.gz

#Cell Library
cell_library power_analysis_0/era_work/incremental_output1/pgv/techonly.cl 
setvar tesla_accuracy_mode xd
use_cell_view type standard fast
use_cell_view type macro fast
use_cell_view type io fast
use_cell_view type powergate fast
setvar power_up_fast_mode true
setvar report_msmv_format true
setvar compress_powergrid_database false
setvar hierarchy_char /
setvar use_cell_id true
nga_setvar nga_enable_new_transient_analysis true
setvar enable_smx true
setvar extract_oci_flow true
setvar ignore_shorts false
setvar enable_manufacturing_effects false
setvar cluster_via1_ports true
setvar ignore_fillers true
setvar ignore_decaps true
setvar vsrc_search_distance 50
setvar report_via_current_direction false
setvar em_redundancy_via_current_threshold 0.0
setvar gif_zoom_topcell_diearea false
setvar tech_file ../../gpdk045_workspace/gpdk045_v_6_0/qrc/rcworst/qrcTechFile
setvar keep_log false
setvar enable_report_db true
setvar eiv_report_auto true
nga_setvar nga_current_redistribution true
setvar mge_load_static_pti false
setvar halt_on_net_with_no_cell_connections false
setvar enable_scheduler true
net_voltage VDD 0.9 0.885
power_pin_supply_tolerance 0.63 1.17 net=VDD
current_data_file scale=1 power_analysis_0/static_VDD.ptiavg
power_pin VDD file=/home/aluno/Labs/implementacao-logica-fisica/ILF-pasta-compartilhada/ILF/rsa/innovus/../io/rsa_apb.pp
analyze VDD 0.9 avg 0.885 ir tc rc iv rv vc pv pi

# IR drop dinamico do mac_mem, com a biblioteca de power grid (PGV) das celulas e da memoria.
# Com o design roteado aberto no Innovus, de dentro de mac_mem/innovus:
#   source ../scripts/10b_ir_drop_pgv.tcl
source ../scripts/setup_paths.tcl

# A PGV vale para 0,9 V, 25 C e corner ss (view AV1)
set PGV_DIR ../../caract_power
set IR_DIR  ./power_analysis_pgv

setExtractRCMode -engine postRoute -effortLevel medium
extractRC

# Power / Power Analysis / Setup: dinamica, sem vetores (a atividade e estimada)

set_power_analysis_mode -reset
set_power_analysis_mode \
-method dynamic_vectorless \
-analysis_view AV1 \
-corner max \
-create_binary_db true \
-write_static_currents false \
-honor_negative_energy true \
-ignore_control_signals true

# Power / Power Analysis / Run

set_power_output_dir -reset
set_power_output_dir $IR_DIR
set_default_switching_activity -reset
set_default_switching_activity -input_activity 0.2 -period $CLK_PERIOD
read_activity_file -reset
set_power -reset
set_powerup_analysis -reset
set_dynamic_power_simulation -reset
set_dynamic_power_simulation -resolution 20ps

report_power -rail_analysis_format VS -outfile $IR_DIR/${DESIGN}.rpt

# Power / Rail Analysis / Setup Rail Analysis
#   -power_grid_library   tecnologia, celulas e memoria
#   -use_ir_view_list     usa a grade de dentro da memoria, e nao so os pinos da borda
#   -pre_simulation_*     tira o efeito da condicao inicial

set_rail_analysis_mode -reset
set_rail_analysis_mode \
-method dynamic \
-accuracy xd \
-analysis_view AV1 \
-vsrc_search_distance 50 \
-pre_simulation_period 40ns \
-pre_simulation_resolution 20ps \
-power_grid_library [list \
    $PGV_DIR/pgv/tech/techonly.cl \
    $PGV_DIR/pgv/std/stdcells.cl \
    $PGV_DIR/macros/pgv/ilf_ram_256x32/macros_ilf_ram_256x32.cl] \
-use_ir_view_list $PGV_DIR/macros/macros_ir.list

# Power / Rail Analysis / Run Rail Analysis

set_pg_nets -net VDD -voltage 0.9 -threshold 0.855
set_power_data -reset
set_power_data -format current -scale 1 $IR_DIR/dynamic_VDD.ptiavg
set_power_pads -reset
set_power_pads -net VDD -format xy -file ../io/${DESIGN}_4fontes.pp
set_package -reset
set_package -spice {} -mapping {}
set_net_group -reset
set_advanced_rail_options -reset

analyze_rail -type net -results_directory $IR_DIR VDD

# Confira no log: "Current Taps Matched/Total" tem de dar 100%. Menos que isso, falta a vista de alguem.

# Importar o resultado da ultima rodada (cada rodada cria uma pasta VDD_25C_dynamic_<n>)

set IR_RES [lindex [lsort -dictionary [glob $IR_DIR/VDD_*_dynamic_*]] end]
read_power_rail_results -reset -force
read_power_rail_results \
  -power_db $IR_DIR/power.db \
  -rail_directory $IR_RES
report_power_rail_results -plot ir -filename $IR_DIR/ir.rpt -limit 1000000

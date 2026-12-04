# L16: caracterizacao da INVX1 e da NAND2X1 da gsclib045 no Liberate.
# Corner rapido (1,1 V, 0 C, modelos ff), com os mesmos indices de tabela da
# fast_vdd1v0_basicCells.lib, para comparar com o Liberty da biblioteca.
# Uso, de dentro da pasta liberate/ de um projeto (por exemplo, ~/ILF/rsa/liberate):
#   module load liberate spectre
#   liberate --lorder TOKENS char.tcl
# O --lorder TOKENS pede a licenca unificada (Liberate_Unified_Cell).
set W [file normalize ../../gpdk045_workspace]
# Netlists Spectre das celulas: "gsclib045" (esquematico) ou "gsclib045_extracted"
# (com os parasitas do layout). Escolha com a variavel de ambiente LO1_NETLISTS.
set TIPO [expr {[info exists ::env(LO1_NETLISTS)] ? $::env(LO1_NETLISTS) : "gsclib045"}]
set NETLISTS $W/gsclib045_all_v4.4/gsclib045/spectre/$TIPO
set MODELOS  $W/gpdk045_v_6_0/models/spectre/gpdk045.scs
set CELULAS  {INVX1 NAND2X1}
foreach d {LIBRARY} { file mkdir $d }

# Modelos de transistor: a secao ff (fast-fast) do gpdk045
set f [open modelos_ff.scs w]
puts $f "// Modelos do gpdk045, secao ff (a primeira linha precisa ser comentario)"
puts $f "simulator lang=spectre"
puts $f "include \"$MODELOS\" section=ff"
close $f
# O Spectre (simulador externo) inclui os modelos por este arquivo
set_var extsim_model_include [file normalize modelos_ff.scs]

# Limiares de medida: transicao entre 30% e 70%, atraso a 50%
set_var slew_lower_rise 0.3
set_var slew_upper_rise 0.7
set_var slew_lower_fall 0.3
set_var slew_upper_fall 0.7
set_var measure_slew_lower_rise 0.3
set_var measure_slew_upper_rise 0.7
set_var measure_slew_lower_fall 0.3
set_var measure_slew_upper_fall 0.7
set_var delay_inp_rise 0.5
set_var delay_inp_fall 0.5
set_var delay_out_rise 0.5
set_var delay_out_fall 0.5

# Condicao de operacao e alimentacao
set_operating_condition -voltage 1.1 -temp 0
set_vdd -type primary VDD 1.1
set_gnd -type primary VSS 0

# Tabelas 2x2: transicao de entrada (ns) x carga de saida (pF), como na gsclib045
define_template -type delay -index_1 {0.008 0.28} -index_2 {0.01 0.25} delay_2x2
define_template -type power -index_1 {0.008 0.28} -index_2 {0.01 0.25} power_2x2

define_cell -input {A} -output {Y} -pinlist {A Y} -delay delay_2x2 -power power_2x2 INVX1
define_cell -input {A B} -output {Y} -pinlist {A B Y} -delay delay_2x2 -power power_2x2 NAND2X1

# No gpdk045, os transistores sao "inline subckt" (com binning) e nao modelos
# simples: o define_leafcell diz ao Liberate que eles sao transistores, e em
# que ordem estao os pinos (d g s b)
define_leafcell -type nmos -pin_position {0 1 2 3} {g45n1svt}
define_leafcell -type pmos -pin_position {0 1 2 3} {g45p1svt}

# So os netlists das celulas: os modelos vao direto para o Spectre
# (extsim_model_include), porque o Liberate nao interpreta o arquivo do gpdk045
set arquivos {}
foreach c $CELULAS { lappend arquivos $NETLISTS/$c.scs }
read_spice -format spectre $arquivos

char_library -cells $CELULAS
write_library -overwrite LIBRARY/lo1_fast_$TIPO.lib

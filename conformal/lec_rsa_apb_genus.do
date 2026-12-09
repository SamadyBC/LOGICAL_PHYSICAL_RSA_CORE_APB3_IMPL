// Equivalencia logica RTL x netlist sintetizado do RSA_APB (L14).
// Rode em conformal/: lec -nogui -dofile lec_rsa_apb_genus.do

set log file lec_rsa_apb_genus.log -replace

// Biblioteca de celulas tecnologicas
read library -liberty -both ../../gpdk045_workspace/gsclib045_all_v4.4/gsclib045/timing/slow_vdd1v0_basicCells.lib

// Golden: RTL original do RSA_APB
read design -systemverilog -golden \
  ../rtl/rsa_apb/rsa_core.sv \
  ../rtl/rsa_apb/rsa_apb.sv

// Revised: netlist sintetizado pelo Genus
read design -verilog -revised ../genus/outputs/rsa_apb_netlist.v

// Modulo de topo
set root module rsa_apb -both

// Configuracao do modo funcional (DFT desabilitado)
add pin constraints 0 scan_en -revised
add ignored outputs scanout -revised

// Equivalencia logica
set flatten model -seq_constant
set system mode lec
add compared points -all

compare

// Relatorios
report verification
report statistics
report unmapped points
report compare data

exit -force
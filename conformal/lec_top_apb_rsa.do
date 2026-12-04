// Equivalencia logica RTL x netlist pos-layout do RSA_APB (L15).
// Rode em conformal/:   lec -nogui -dofile lec_top_apb_rsa.do
set log file lec_top_apb_rsa.log -replace

read library -liberty -both ../../gpdk045_workspace/gsclib045_all_v4.4/gsclib045/timing/slow_vdd1v0_basicCells.lib

// Golden: o RTL. O pacote vem primeiro.
read design -systemverilog -golden \
  ../rtl/rsa_apb/01_apb_rsa_pkg.sv ../rtl/rsa_apb/02_rsa_core_32b.sv ../rtl/rsa_apb/03_reg_file.sv \
  ../rtl/rsa_apb/04_fsm_reg_file.sv ../rtl/rsa_apb/05_fsm_reg.sv ../rtl/rsa_apb/06_top_apb_rsa.sv
// Revised: o netlist que sai do Innovus (9_write_outputs)
read design -verilog -revised ../innovus/outputs/top_apb_rsa_postroute.v
set root module top_apb_rsa -both

// O netlist tem a cadeia de scan, que o RTL nao tem: em modo funcional, scan_en = 0
add pin constraints 0 scan_en -revised
add ignored outputs scanout -revised

set system mode lec
add compared points -all
compare
report verification
report statistics
exit -force

# Design deste projeto, lido pelos scripts do Genus e do Innovus (scripts/setup_paths.tcl).
#   DESIGN     modulo de topo; da nome aos arquivos (constraints/${DESIGN}.mmmc.tcl,
#              outputs/${DESIGN}_netlist.v, io/${DESIGN}.pp, ...)
#   HDL_DIR    pasta do RTL
#   HDL_FILES  arquivos do RTL, na ordem de leitura (pacotes antes)
#   CLK_PERIOD periodo do modo funcional, em ns (atividade padrao do 10_ir_drop)
# Se os arquivos do seu RSA_APB tiverem outros nomes, ajuste HDL_FILES.

# RSA_APB: o projeto dos labs das tardes
set DESIGN     rsa_apb
set HDL_DIR    ../rtl/rsa_apb
set HDL_FILES  {rsa_core.sv rsa_apb.sv}
set CLK_PERIOD 10.0
set RING_LAYERS  {top Metal5 bottom Metal5 left Metal4 right Metal4}

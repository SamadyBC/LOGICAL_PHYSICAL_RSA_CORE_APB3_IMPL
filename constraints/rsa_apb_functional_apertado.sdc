# =============================================================================
# ARQUIVO DE RESTRICOES TEMPORAIS (SDC) - RSA COM INTERFACE APB
# =============================================================================
# Objetivo:
#   Descrever as condicoes de temporizacao e carga usadas pelo Cadence Genus
#   na analise e sintese do coprocessador RSA com interface APB.
#
# Observacoes:
#   - Os comandos e respectivos valores foram preservados do arquivo original.
#   - As unidades de tempo seguem a configuracao das bibliotecas/ferramenta;
#     neste exercicio, os valores sao interpretados em ns.
#   - As linhas iniciadas por # sao comentarios; nao criam restricoes.
# =============================================================================

# -----------------------------------------------------------------------------
# 1. CLOCK PRIMARIO
# -----------------------------------------------------------------------------
# Cria o clock de referencia PCLK na porta PCLK do modulo de topo.
# Periodo = 10 ns; frequencia nominal = 1 / 10 ns = 100 MHz.
# O clock e usado como referencia para as restricoes de entrada e saida
# e para a verificacao dos caminhos sequenciais associados a PCLK.
create_clock -name PCLK -period 7.6 [get_ports PCLK]

# -----------------------------------------------------------------------------
# 2. ATRASOS DE ENTRADA (INPUT DELAY)
# -----------------------------------------------------------------------------
# Representam o tempo que um sinal externo pode consumir antes de chegar
# a uma porta de entrada do circuito, em relacao ao clock PCLK.
# -max 4.0: atraso maximo considerado, relevante principalmente para setup.
# -min 0.5: atraso minimo considerado, relevante principalmente para hold.
set_input_delay -clock PCLK -max 3.04 [get_ports {PSEL PENABLE PWRITE PADDR PWDATA PRESETn}]
set_input_delay -clock PCLK -min 0.5 [get_ports {PSEL PENABLE PWRITE PADDR PWDATA PRESETn}]

# -----------------------------------------------------------------------------
# 3. ATRASOS DE SAIDA (OUTPUT DELAY)
# -----------------------------------------------------------------------------
# Modelam o tempo reservado aos componentes externos que recebem os sinais
# de saida, em relacao ao clock PCLK.
# -max 3: reserva ate 3 ns para o caminho externo (analise de setup).
# -min 0.5: representa o limite minimo do atraso externo (analise de hold).
# Portas: dados de leitura APB (PRDATA), pronto (PREADY), indicacao de
# erro (PSLVERR) e pedido de interrupcao (irq).
set_output_delay -clock PCLK -max 2.28 [get_ports {PRDATA PREADY PSLVERR irq}]
set_output_delay -clock PCLK -min 0.5 [get_ports {PRDATA PREADY PSLVERR irq}]

# -----------------------------------------------------------------------------
# 4. EXCECOES DE TIMING - APENAS EXEMPLOS, NAO ESTAO ATIVAS
# -----------------------------------------------------------------------------
# Um false path exclui caminhos especificos de determinadas verificacoes
# temporais. So deve ser declarado quando o comportamento do projeto
# justificar a excecao, pois pode ocultar problemas reais de timing.
# set_false_path -from [get_cells register_a] -to [get_cells register_b]
#
# Um multicycle path altera o numero de ciclos considerado na verificacao
# de um caminho sequencial. Uma operacao aritmetica levar varios ciclos
# NAO e, por si so, justificativa suficiente para declarar essa excecao:
# devem ser analisados os registradores, o protocolo e as condicoes de captura.
#set_multicycle_path 2 -from [get_cells mul_stage1_reg] -to [get_cells mul_stage2_reg]

# -----------------------------------------------------------------------------
# 5. INCERTEZA DO CLOCK (CLOCK UNCERTAINTY)
# -----------------------------------------------------------------------------
# Reserva margem para efeitos como jitter e incertezas na distribuicao
# do clock. Essa margem torna a verificacao temporal mais conservadora.
# -setup 0.2: considera 0,2 ns de incerteza na verificacao de setup.
# -hold  0.1: considera 0,1 ns de incerteza na verificacao de hold.
set_clock_uncertainty -setup 0.2 [get_clocks PCLK]
set_clock_uncertainty -hold 0.1 [get_clocks PCLK]

# -----------------------------------------------------------------------------
# 6. ATRASO MAXIMO ENTRE ENTRADAS E SAIDAS
# -----------------------------------------------------------------------------
# Aplica uma restricao explicita de atraso maximo de 8 ns aos caminhos
# combinacionais das entradas selecionadas ate as saidas selecionadas.
# Isso pode tornar um caminho entrada -> saida critico mesmo quando a
# logica aritmetica interna possui operacoes mais complexas.
# A interpretacao exata do orçamento depende das demais restricoes ativas
# e da analise feita pela ferramenta.
#set_max_delay 8.0 -from [get_ports {PSEL PENABLE PWRITE PADDR PWDATA PRESETn}] -to [get_ports {PRDATA PREADY PSLVERR irq}]

# -----------------------------------------------------------------------------
# 7. TRANSICAO DE ENTRADA E CARGA DE SAIDA
# -----------------------------------------------------------------------------
# set_input_transition descreve o tempo de transicao (slew) dos sinais
# recebidos do ambiente externo. Esse valor influencia a estimativa de
# atraso das celulas acionadas pelas entradas.
set_input_transition 1.0 [get_ports {PSEL PENABLE PWRITE PADDR PWDATA PRESETn}]

# set_load atribui carga capacitiva as portas de saida indicadas.
# Essa carga influencia o dimensionamento das celulas, o atraso e a
# potencia estimados. O valor 0.05 usa a unidade capacitiva vigente
# na biblioteca/configuracao da ferramenta; nao se deve assumir pF
# sem confirmar essa unidade.
set_load 0.05 [get_ports {PRDATA PREADY PSLVERR irq}]

# -----------------------------------------------------------------------------
# 8. GRUPOS DE CLOCK - EXEMPLO INATIVO
# -----------------------------------------------------------------------------
# Se existissem dominios de clock realmente assincronos entre si,
# set_clock_groups -asynchronous poderia impedir a analise de caminhos
# entre esses grupos. O exemplo abaixo permanece comentado porque
# este arquivo configura apenas o clock PCLK.
# set_clock_groups -asynchronous -group {PCLK1} -group {PCLK2}

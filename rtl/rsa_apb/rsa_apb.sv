//-----------------------------------------------------------------------------
// RSA_APB - Coprocessador RSA 32 bits com interface AMBA 3 APB (APB3)
//
//   C = M^e mod n
//
// Blocos internos:
//   Implementacao modularizada em arquivo unico; modulos auxiliares abaixo.
//   1. Decodificacao APB  : enderecos, deteccao de escrita/leitura, PSLVERR
//   2. Banco de registros : CTRL, STATUS, IER, MSG, EXP, MOD, RESULT, ID
//   3. Sequenciador       : gera os 3 pulsos de core_load (M, e, n)
//   4. Sincronizador reset: PRESETn -> core_rst (2 flops) + pulso de SRST
//   5. rsa_core           : nucleo de exponenciacao modular (reference design)
//
// Mapa de registros (offset em bytes, PADDR[1:0] ignorado):
//   0x00 CTRL   WO      [1] SRST  [0] START   (auto-limpantes)
//   0x04 STATUS RO/W1C  [2] ERROR [1] DONE    [0] BUSY
//   0x08 IER    RW      [1] ERR_IE [0] DONE_IE
//   0x0C MSG    RW      M
//   0x10 EXP    RW      e
//   0x14 MOD    RW      n
//   0x18 RESULT RO      C
//   0x1C ID     RO      0x5253_0200
//
// Adaptacoes ao rsa_core do reference design (difere da secao 3.2 da spec):
//   - O core precisa de core_load em 0 entre operandos: LOAD_GAP padrao = 1
//     (com 0 o core trava esperando o 2o operando)
//   - Em erro o core pulsa core_done junto com core_err, e core_err fica em 1
//     ate a proxima operacao bem-sucedida. O fim de operacao e detectado por
//     core_done OU pela subida de core_error, e o tipo (erro/sucesso) pelo
//     nivel de core_error nesse ciclo. Funciona tambem com um core que siga a
//     spec a risca (core_error de 1 ciclo, sem core_done)
//   - Apos sair do reset o core gasta 1 ciclo em INIT: o primeiro load so e
//     gerado depois de core_rst ter sido amostrado em 0 (core_rdy_q)
//   - O core precisa de 2 ciclos de core_rst para limpar todos os pulsos
//     internos: o SRST gera core_rst de 2 ciclos (a spec diz 1). Do lado do
//     APB a unica diferenca e 1 ciclo a mais ate o 1o load, se o START vier
//     logo depois do SRST
//-----------------------------------------------------------------------------
`timescale 1ns/1ps

module rsa_apb #(
  parameter int LOAD_GAP = 1           // ciclos ociosos entre os loads (>= 1
                                       // para o rsa_core do reference design)
) (
  // APB3 slave
  input  logic        PCLK,
  input  logic        PRESETn,
  input  logic        PSEL,
  input  logic        PENABLE,
  input  logic        PWRITE,
  input  logic [11:0] PADDR,
  input  logic [31:0] PWDATA,
  output logic [31:0] PRDATA,
  output logic        PREADY,
  output logic        PSLVERR,
  // Interrupcao
  output logic        irq
);

  logic [9:0] word_addr;
  logic read_en, start_go, ctrl_srst, busy, core_ready;
  logic wr_msg, wr_exp, wr_mod, wr_ier, wr_status;
  logic [31:0] msg, exp, modulus, result;
  logic [1:0] ier, load_idx;
  logic done, error, done_evt, error_evt;
  logic core_rst, core_load, core_done, core_error;
  logic [31:0] core_din, core_dout;

  assign PREADY = 1'b1;

  rsa_apb_decode u_decode (
    .PSEL(PSEL), .PENABLE(PENABLE), .PWRITE(PWRITE),
    .PADDR(PADDR), .PWDATA(PWDATA), .busy(busy),
    .word_addr(word_addr), .read_en(read_en),
    .start_go(start_go), .ctrl_srst(ctrl_srst),
    .wr_msg(wr_msg), .wr_exp(wr_exp), .wr_mod(wr_mod),
    .wr_ier(wr_ier), .wr_status(wr_status), .PSLVERR(PSLVERR)
  );

  rsa_apb_regs u_regs (
    .PCLK(PCLK), .PRESETn(PRESETn), .PWDATA(PWDATA),
    .wr_msg(wr_msg), .wr_exp(wr_exp), .wr_mod(wr_mod),
    .wr_ier(wr_ier), .wr_status(wr_status),
    .start_go(start_go), .ctrl_srst(ctrl_srst),
    .done_evt(done_evt), .error_evt(error_evt), .core_dout(core_dout),
    .msg_q(msg), .exp_q(exp), .mod_q(modulus), .result_q(result),
    .ier_q(ier), .done_q(done), .error_q(error)
  );

  rsa_apb_read_mux u_read_mux (
    .word_addr(word_addr), .read_en(read_en), .busy(busy),
    .msg_q(msg), .exp_q(exp), .mod_q(modulus), .result_q(result),
    .ier_q(ier), .done_q(done), .error_q(error), .PRDATA(PRDATA)
  );

  rsa_apb_sequencer #(.LOAD_GAP(LOAD_GAP)) u_sequencer (
    .PCLK(PCLK), .PRESETn(PRESETn), .start_go(start_go),
    .ctrl_srst(ctrl_srst), .core_ready(core_ready),
    .core_done(core_done), .core_error(core_error),
    .busy(busy), .load_idx(load_idx), .core_load(core_load),
    .done_evt(done_evt), .error_evt(error_evt)
  );

  rsa_apb_operand_mux u_operand_mux (
    .msg_q(msg), .exp_q(exp), .mod_q(modulus),
    .load_idx(load_idx), .core_din(core_din)
  );

  rsa_apb_reset_ctrl u_reset_ctrl (
    .PCLK(PCLK), .PRESETn(PRESETn), .ctrl_srst(ctrl_srst),
    .core_rst(core_rst), .core_ready(core_ready)
  );

  rsa_apb_irq u_irq (
    .done_q(done), .error_q(error), .ier_q(ier), .irq(irq)
  );

  rsa_core u_rsa_core (
    .core_clk(PCLK), .core_rst(core_rst), .core_load(core_load),
    .core_din(core_din), .core_done(core_done),
    .core_err(core_error), .core_dout(core_dout), .core_clk_o()
  );
endmodule

//-----------------------------------------------------------------------------
// rsa_apb_decode
//-----------------------------------------------------------------------------
module rsa_apb_decode (
  input logic PSEL, PENABLE, PWRITE,
  input logic [11:0] PADDR,
  input logic [31:0] PWDATA,
  input logic busy,
  output logic [9:0] word_addr,
  output logic read_en, start_go, ctrl_srst,
  output logic wr_msg, wr_exp, wr_mod, wr_ier, wr_status,
  output logic PSLVERR
);
  // Endereco de palavra = PADDR[11:2]
  localparam logic [9:0] ADDR_CTRL   = 10'h000;  // 0x00
  localparam logic [9:0] ADDR_STATUS = 10'h001;  // 0x04
  localparam logic [9:0] ADDR_IER    = 10'h002;  // 0x08
  localparam logic [9:0] ADDR_MSG    = 10'h003;  // 0x0C
  localparam logic [9:0] ADDR_EXP    = 10'h004;  // 0x10
  localparam logic [9:0] ADDR_MOD    = 10'h005;  // 0x14
  localparam logic [9:0] ADDR_RESULT = 10'h006;  // 0x18
  localparam logic [9:0] ADDR_ID     = 10'h007;  // 0x1C

  localparam logic [31:0] ID_VALUE = 32'h5253_0200;  // "RS", v2.0
  logic apb_write;
  logic sel_ctrl, sel_status, sel_ier, sel_msg, sel_exp, sel_mod;
  logic sel_result, sel_id, ctrl_start;
  logic err_start_busy, err_operand_busy, err_read_only, wr_operand_ok;
  assign word_addr = PADDR[11:2];
  assign apb_write = PSEL & PENABLE & PWRITE;
  assign read_en  = PSEL & PENABLE & ~PWRITE;

  assign sel_ctrl   = (word_addr == ADDR_CTRL);
  assign sel_status = (word_addr == ADDR_STATUS);
  assign sel_ier    = (word_addr == ADDR_IER);
  assign sel_msg    = (word_addr == ADDR_MSG);
  assign sel_exp    = (word_addr == ADDR_EXP);
  assign sel_mod    = (word_addr == ADDR_MOD);
  assign sel_result = (word_addr == ADDR_RESULT);
  assign sel_id     = (word_addr == ADDR_ID);

  // CTRL: se SRST e START vierem juntos, SRST tem prioridade e START e ignorado
  assign ctrl_srst  = apb_write & sel_ctrl &  PWDATA[1];
  assign ctrl_start = apb_write & sel_ctrl & ~PWDATA[1] & PWDATA[0];

  assign start_go         = ctrl_start & ~busy;
  assign err_start_busy   = ctrl_start &  busy;
  assign err_operand_busy = apb_write & (sel_msg | sel_exp | sel_mod) &  busy;
  assign wr_operand_ok    = apb_write & ~busy;
  assign err_read_only    = apb_write & (sel_result | sel_id);

  assign wr_msg = wr_operand_ok & sel_msg;
  assign wr_exp = wr_operand_ok & sel_exp;
  assign wr_mod = wr_operand_ok & sel_mod;
  assign wr_ier = apb_write & sel_ier;
  assign wr_status = apb_write & sel_status;
  assign PSLVERR = err_start_busy | err_operand_busy | err_read_only;

endmodule

//-----------------------------------------------------------------------------
// rsa_apb_regs
//-----------------------------------------------------------------------------
module rsa_apb_regs (
  input logic PCLK, PRESETn,
  input logic [31:0] PWDATA,
  input logic wr_msg, wr_exp, wr_mod, wr_ier, wr_status,
  input logic start_go, ctrl_srst, done_evt, error_evt,
  input logic [31:0] core_dout,
  output logic [31:0] msg_q, exp_q, mod_q, result_q,
  output logic [1:0] ier_q,
  output logic done_q, error_q
);
  // Operandos: escrita rejeitada (PSLVERR) com BUSY = 1; SRST nao altera
  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
      msg_q <= '0;
      exp_q <= '0;
      mod_q <= '0;
    end else begin
      if (wr_msg) msg_q <= PWDATA;
      if (wr_exp) exp_q <= PWDATA;
      if (wr_mod) mod_q <= PWDATA;
    end
  end

  // IER: sempre gravavel; SRST nao altera
  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn)
      ier_q <= '0;
    else if (wr_ier)
      ier_q <= PWDATA[1:0];
  end
  // RESULT: capturado em core_done; inalterado em erro e em SRST
  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn)
      result_q <= '0;
    else if (done_evt)
      result_q <= core_dout;
  end

  // STATUS.DONE / STATUS.ERROR: sticky, W1C.
  // Prioridade: SRST / START limpam; evento do core tem prioridade sobre W1C
  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
      done_q  <= 1'b0;
      error_q <= 1'b0;
    end else if (ctrl_srst | start_go) begin
      done_q  <= 1'b0;
      error_q <= 1'b0;
    end else begin
      if (done_evt) // A conclusão tem prioridade sobre a limpeza por W1C.
        done_q <= 1'b1;
      else if (wr_status & PWDATA[1])
        done_q <= 1'b0;

      if (error_evt)
        error_q <= 1'b1;
      else if (wr_status & PWDATA[2])
        error_q <= 1'b0;
    end
  end

endmodule

//-----------------------------------------------------------------------------
// rsa_apb_read_mux
//-----------------------------------------------------------------------------
module rsa_apb_read_mux (
  input logic [9:0] word_addr,
  input logic read_en, busy,
  input logic [31:0] msg_q, exp_q, mod_q, result_q,
  input logic [1:0] ier_q,
  input logic done_q, error_q,
  output logic [31:0] PRDATA
);
  // Endereco de palavra = PADDR[11:2]
  localparam logic [9:0] ADDR_CTRL   = 10'h000;  // 0x00
  localparam logic [9:0] ADDR_STATUS = 10'h001;  // 0x04
  localparam logic [9:0] ADDR_IER    = 10'h002;  // 0x08
  localparam logic [9:0] ADDR_MSG    = 10'h003;  // 0x0C
  localparam logic [9:0] ADDR_EXP    = 10'h004;  // 0x10
  localparam logic [9:0] ADDR_MOD    = 10'h005;  // 0x14
  localparam logic [9:0] ADDR_RESULT = 10'h006;  // 0x18
  localparam logic [9:0] ADDR_ID     = 10'h007;  // 0x1C

  localparam logic [31:0] ID_VALUE = 32'h5253_0200;  // "RS", v2.0
  // Leitura (mux de PRDATA). Bits reservados, CTRL e enderecos
  // reservados leem 0
  always_comb begin
    PRDATA = '0;
    if (read_en) begin
      case (word_addr)
        ADDR_STATUS: PRDATA = {29'b0, error_q, done_q, busy};
        ADDR_IER:    PRDATA = {30'b0, ier_q};
        ADDR_MSG:    PRDATA = msg_q;
        ADDR_EXP:    PRDATA = exp_q;
        ADDR_MOD:    PRDATA = mod_q;
        ADDR_RESULT: PRDATA = result_q;
        ADDR_ID:     PRDATA = ID_VALUE;
        default:     PRDATA = '0;
      endcase
    end
  end

endmodule

//-----------------------------------------------------------------------------
// rsa_apb_sequencer
//-----------------------------------------------------------------------------
module rsa_apb_sequencer #(parameter int LOAD_GAP = 1) (
  input logic PCLK, PRESETn, start_go, ctrl_srst, core_ready,
  input logic core_done, core_error,
  output logic busy,
  output logic [1:0] load_idx,
  output logic core_load, done_evt, error_evt
);
  // Contador do intervalo entre loads (so e usado se LOAD_GAP > 0)
  localparam int              GW       = (LOAD_GAP > 1) ? $clog2(LOAD_GAP) : 1; // largura necessária para representar os valores do contador
  localparam logic [GW-1:0]   GAP_LAST = (LOAD_GAP > 0) ? GW'(LOAD_GAP - 1) : '0; // o último valor que ele deve atingir

  // Estados do sequenciador
  typedef enum logic [1:0] {
    S_IDLE = 2'd0,   // aguardando START
    S_LOAD = 2'd1,   // core_load = 1, core_din = operando[load_idx]
    S_GAP  = 2'd2,   // ciclos ociosos entre loads (LOAD_GAP > 0)
    S_WAIT = 2'd3    // aguardando core_done / core_error
  } state_t;
  state_t state;
  logic [GW-1:0] gap_cnt;
  logic core_error_q, core_fin;
  // Fim de operacao: core_done, ou subida de core_error (core que nao pulsa
  // core_done em erro). core_error em nivel indica o tipo. So e considerado
  // no estado S_WAIT e sem SRST no mesmo ciclo (SRST aborta a operacao)
  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn)
      core_error_q <= 1'b0;
    else
      core_error_q <= core_error;
  end

  assign core_fin  = core_done | (core_error & ~core_error_q);
  assign done_evt  = (state == S_WAIT) & core_fin & ~core_error & ~ctrl_srst;
  assign error_evt = (state == S_WAIT) & core_fin &  core_error & ~ctrl_srst;
  // STATUS.BUSY: 1 do START ate o ciclo seguinte a core_done/core_error
  assign busy = (state != S_IDLE);
  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
      state    <= S_IDLE;
      load_idx <= 2'd0;
      gap_cnt  <= '0;
    end else if (ctrl_srst) begin
      state    <= S_IDLE;
      load_idx <= 2'd0;
      gap_cnt  <= '0;
    end else begin
      case (state)
        S_IDLE: begin
          if (start_go) begin
            state    <= S_LOAD;
            load_idx <= 2'd0;
          end
        end

        S_LOAD: begin
          if (core_ready) begin              // senao, espera o core sair do reset
            if (load_idx == 2'd2) begin
              state <= S_WAIT;
            end else if (LOAD_GAP == 0) begin
              load_idx <= load_idx + 2'd1;
            end else begin
              state   <= S_GAP;
              gap_cnt <= '0;
            end
          end
        end

        S_GAP: begin
          if (gap_cnt == GAP_LAST) begin
            state    <= S_LOAD;
            load_idx <= load_idx + 2'd1;
          end else begin
            gap_cnt  <= gap_cnt + 1'b1;
          end
        end

        S_WAIT: begin
          if (core_fin)
            state <= S_IDLE;
        end

        default: state <= S_IDLE;
      endcase
    end
  end

  assign core_load = (state == S_LOAD) & core_ready;

endmodule

//-----------------------------------------------------------------------------
// rsa_apb_operand_mux
//-----------------------------------------------------------------------------
module rsa_apb_operand_mux (
  input logic [31:0] msg_q, exp_q, mod_q,
  input logic [1:0] load_idx,
  output logic [31:0] core_din
);
  always_comb begin
    case (load_idx)
      2'd0:    core_din = msg_q;
      2'd1:    core_din = exp_q;
      default: core_din = mod_q;
    endcase
  end

endmodule

//-----------------------------------------------------------------------------
// rsa_apb_reset_ctrl
//-----------------------------------------------------------------------------
module rsa_apb_reset_ctrl (
  input logic PCLK, PRESETn, ctrl_srst,
  output logic core_rst, core_ready
);
  logic [1:0] rst_sync;
  logic [1:0] srst_q;                  // pulso de 2 ciclos de reset do core
  // External reset: asynchronous assertion, synchronous release.
  // Software reset: two registered cycles; readiness includes INIT recovery.
  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn)
      rst_sync <= 2'b00;
    else
      rst_sync <= {rst_sync[0], 1'b1};
  end

  // SRST: core_rst por 2 ciclos. Com 1 ciclo, se o reset chega no ciclo em
  // que o core dispara uma multiplicacao interna (start_ff do ctrl ou
  // mult_done), o pulso sobrevive ao reset e uma multiplicacao "fantasma"
  // corrompe a operacao seguinte (encontrado no T18 do testbench)
  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn)
      srst_q <= 2'b00;
    else
      srst_q <= {srst_q[0], ctrl_srst};
  end

  assign core_rst = ~rst_sync[1] | srst_q[0] | srst_q[1];

  // O core so aceita load um ciclo depois de amostrar core_rst = 0
  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn)
      core_ready <= 1'b0;
    else
      core_ready <= ~core_rst;
  end

endmodule

//-----------------------------------------------------------------------------
// rsa_apb_irq
//-----------------------------------------------------------------------------
module rsa_apb_irq (
  input logic done_q, error_q,
  input logic [1:0] ier_q,
  output logic irq
);
  // Interrupcao por nivel
  assign irq = (done_q & ier_q[0]) | (error_q & ier_q[1]);

endmodule

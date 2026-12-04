module l11_x_monitor (
    input logic        pclk,
    input logic        presetn,
    input logic        scan_en,
    input logic        core_rst,
    input logic [2:0]  mod_state,
    input logic [2:0]  mod_state_d,
    input logic [32:0] mod_cnt,
    input logic        mod_cnt_d0,
    input logic        mux_a,
    input logic        mux_b,
    input logic        state_aux,
    input logic        mod_done,
    input logic        irq
);

    timeunit 1ns;
    timeprecision 1ps;

    task automatic show_state;

        $display(
            "[MON_X] t=%0t rstn=%b rst=%b scan=%b",
            $time,
            presetn,
            core_rst,
            scan_en
        );

        $display(
            "  FSM=%b FSM_D=%b aux=%b",
            mod_state,
            mod_state_d,
            state_aux
        );

        $display(
            "  CNT=%b D0=%b MUX_A=%b MUX_B=%b",
            mod_cnt,
            mod_cnt_d0,
            mux_a,
            mux_b
        );

        $display(
            "  FSM_UNKNOWN=%b CNT_UNKNOWN=%b DONE=%b IRQ=%b",
            $isunknown(mod_state),
            $isunknown(mod_cnt),
            mod_done,
            irq
        );

    endtask

    initial begin

        #1ps;
        show_state();

        repeat (100) begin
            @(posedge pclk);
            #2ns;
            show_state();
        end

    end

endmodule


bind top_apb_rsa_tb l11_x_monitor u_l11_x_monitor (

    .pclk          (pclk),
    .presetn       (presetn),
    .scan_en       (scan_en),

    .core_rst      (uut.core_rst),

    .mod_state     (uut.u_rsa_core_rsa_core_mod_blk_state_reg),

    .mod_state_d   ({
        uut.n_1951,
        uut.n_1345,
        uut.n_1952
    }),

    .mod_cnt       (uut.u_rsa_core_rsa_core_mod_blk_a_cnt),

    .mod_cnt_d0    (uut.n_1356),

    .mux_a         (uut.n_658),
    .mux_b         (uut.n_570),

    .state_aux     (uut.n_1948),

    .mod_done      (uut.u_rsa_core_mod_done_sig),

    .irq           (irq)

);

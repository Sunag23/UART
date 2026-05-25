`include "inc.h"
`default_nettype none

module uart(
    input  wire                  sys_clk,
    input  wire                  sys_rst_l,
    input  wire                  xmitH,
    input  wire [`WORD_LEN-1:0]  xmit_dataH,
    input  wire                  uart_REC_dataH,
    output wire                  uart_XMIT_dataH,
    output wire                  xmit_doneH,
    output wire                  xmit_active,
    output wire [`WORD_LEN-1:0]  rec_dataH,
    output wire                  rec_readyH,
    output wire                  rec_busy
);
    wire uart_clk;

    baud_gen u_baud_gen (
        .sys_clk   (sys_clk),
        .sys_rst_l (sys_rst_l),
        .uart_clk  (uart_clk)
    );

    u_xmit u_xmit_inst (
        .uart_clk        (uart_clk),
        .sys_rst_l       (sys_rst_l),
        .xmitH           (xmitH),
        .xmit_dataH      (xmit_dataH),
        .uart_XMIT_dataH (uart_XMIT_dataH),
        .xmit_doneH      (xmit_doneH),
        .xmit_active     (xmit_active)
    );

    u_rec u_rec_inst (
        .uart_clk       (uart_clk),
        .sys_rst_l      (sys_rst_l),
        .uart_REC_dataH (uart_REC_dataH),
        .rec_dataH      (rec_dataH),
        .rec_readyH     (rec_readyH),
        .rec_busy       (rec_busy)
    );

endmodule

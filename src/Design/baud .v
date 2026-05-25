`include "inc.h"
`default_nettype none

module baud(
    input wire sys_clk,
    input wire sys_rst_l,
    output reg uart_clk
);
    localparam CLK_DIV = (`XTAL_CLK / (`BAUD_RATE * 16 * 2));
    reg [`CW - 1 : 0]cnt;

    always @(posedge sys_clk or negedge sys_rst_l) begin
        if(~sys_rst_l) begin
            uart_clk <= 1'b0;
            cnt <= {`CW{1'b0}};
        end
        else begin
            if(cnt == CLK_DIV - 1) begin
                uart_clk <= ~uart_clk;
                cnt <= {`CW{1'b0}};
            end
            else begin
                cnt <= cnt + 1'b1;
            end
        end
    end
endmodule
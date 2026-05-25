`include "inc.h"
`default_nettype none

module u_xmit(
    input  wire                  uart_clk,
    input  wire                  sys_rst_l,
    input  wire                  xmitH,
    input  wire [`WORD_LEN-1:0]  xmit_dataH,
    output reg                   uart_XMIT_dataH,
    output reg                   xmit_doneH,
    output reg                   xmit_active
);
    reg [3:0]                     baud_count,  baud_count_next;
    reg [$clog2(`WORD_LEN)-1:0]   bit_count,   bit_count_next;
    reg [`WORD_LEN-1:0]           shift_reg,   shift_reg_next;
    reg [2:0]                     ps, ns;

    localparam IDLE  = 3'd0;
    localparam START = 3'd1;
    localparam DATA  = 3'd2;
    localparam STOP  = 3'd3;
    localparam DONE  = 3'd4;

    always @(posedge uart_clk or negedge sys_rst_l) begin
        if(!sys_rst_l) begin
            baud_count <= 4'd0;
            bit_count  <= {$clog2(`WORD_LEN){1'b0}};
            shift_reg  <= {`WORD_LEN{1'b0}};
            ps         <= IDLE;
        end
        else begin
            baud_count <= baud_count_next;
            bit_count  <= bit_count_next;
            shift_reg  <= shift_reg_next;
            ps         <= ns;
        end
    end

    always @(*) begin
        ns              = ps;
        baud_count_next = baud_count;
        bit_count_next  = bit_count;
        shift_reg_next  = shift_reg;

        xmit_doneH      = 1'b0;
        xmit_active     = 1'b0;
        uart_XMIT_dataH = 1'b1;

        case(ps)
            IDLE: begin
                baud_count_next = 4'd0;
                bit_count_next  = {$clog2(`WORD_LEN){1'b0}};
                shift_reg_next  = {`WORD_LEN{1'b0}};

                if(xmitH == 1'b1) begin
                    shift_reg_next = xmit_dataH;
                    ns             = START;
                end
                else begin
                    ns = IDLE;
                end
            end
            START: begin
                uart_XMIT_dataH = 1'b0;
                xmit_active     = 1'b1;

                if(baud_count == 4'd15) begin
                    baud_count_next = 4'd0;
                    ns              = DATA;
                end
                else begin
                    baud_count_next = baud_count + 1'b1;
                end
            end
            DATA: begin
                uart_XMIT_dataH = shift_reg[0];
                xmit_active     = 1'b1;

                if(baud_count == 4'd15) begin
                    baud_count_next = 4'd0;
                    shift_reg_next  = shift_reg >> 1;

                    if(bit_count == `WORD_LEN - 1) begin
                        bit_count_next = {$clog2(`WORD_LEN){1'b0}};
                        ns             = STOP;
                    end
                    else begin
                        bit_count_next = bit_count + 1'b1;
                    end
                end
                else begin
                    baud_count_next = baud_count + 1'b1;
                end
            end
            STOP: begin
                xmit_active = 1'b1;

                if(baud_count == 4'd15) begin
                    baud_count_next = 4'd0;
                    ns              = DONE;
                end
                else begin
                    baud_count_next = baud_count + 1'b1;
                end
            end
            DONE: begin
                xmit_doneH = 1'b1;
                ns         = IDLE;
            end
            default: begin
                ns              = IDLE;
                baud_count_next = 4'd0;
                bit_count_next  = {$clog2(`WORD_LEN){1'b0}};
                shift_reg_next  = {`WORD_LEN{1'b0}};
            end
        endcase
    end
endmodule

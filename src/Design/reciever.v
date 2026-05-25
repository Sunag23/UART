`include "inc.h"
`default_nettype none

module u_rec(
    input  wire                  uart_clk,
    input  wire                  sys_rst_l,
    input  wire                  uart_REC_dataH,
    output reg                   rec_readyH,
    output reg  [`WORD_LEN-1:0]  rec_dataH,
    output reg                   rec_busy
);
    reg [2:0]                    ps, ns;
    reg [3:0]                    baud_count,  baud_count_next;
    reg [$clog2(`WORD_LEN)-1:0]  bit_count,   bit_count_next;
    reg [`WORD_LEN-1:0]          shift_reg,   shift_reg_next;
    reg [`WORD_LEN-1:0]          rec_dataH_reg;
    reg                          sync_ff1, sync_ff2;

    localparam IDLE  = 3'd0;
    localparam START = 3'd1;
    localparam DATA  = 3'd2;
    localparam STOP  = 3'd3;
    localparam DONE  = 3'd4;

    always @(posedge uart_clk or negedge sys_rst_l) begin
        if(!sys_rst_l) begin
            baud_count    <= 4'd0;
            bit_count     <= {$clog2(`WORD_LEN){1'b0}};
            shift_reg     <= {`WORD_LEN{1'b0}};
            rec_dataH_reg <= {`WORD_LEN{1'b0}};
            ps            <= IDLE;
        end
        else begin
            baud_count    <= baud_count_next;
            bit_count     <= bit_count_next;
            shift_reg     <= shift_reg_next;
            rec_dataH_reg <= rec_dataH;
            ps            <= ns;
        end
    end

    always @(posedge uart_clk or negedge sys_rst_l) begin
        if(!sys_rst_l) begin
            sync_ff1 <= 1'b1;
            sync_ff2 <= 1'b1;
        end
        else begin
            sync_ff1 <= uart_REC_dataH;
            sync_ff2 <= sync_ff1;
        end
    end

    always @(*) begin
        ns              = ps;
        baud_count_next = baud_count;
        bit_count_next  = bit_count;
        shift_reg_next  = shift_reg;
        rec_dataH       = rec_dataH_reg;

        rec_readyH = 1'b1;
        rec_busy   = 1'b0;

        case(ps)
            IDLE: begin
                baud_count_next = 4'd0;
                bit_count_next  = {$clog2(`WORD_LEN){1'b0}};
                shift_reg_next  = {`WORD_LEN{1'b0}};

                if(sync_ff2 == 1'b0) begin
                    ns = START;
                end
                else begin
                    ns = IDLE;
                end
            end
            START: begin
                rec_busy   = 1'b1;
                rec_readyH = 1'b0;

                if(baud_count == 4'd7) begin
                    baud_count_next = 4'd0;
                    if(sync_ff2 == 1'b0) begin
                        ns = DATA;
                    end
                    else begin
                        ns = IDLE;
                    end
                end
                else begin
                    baud_count_next = baud_count + 1'b1;
                end
            end
            DATA: begin
                rec_busy   = 1'b1;
                rec_readyH = 1'b0;

                if(baud_count == 4'd15) begin
                    baud_count_next = 4'd0;
                    shift_reg_next  = {sync_ff2, shift_reg[`WORD_LEN-1:1]};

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
                rec_busy   = 1'b1;
                rec_readyH = 1'b0;

                if(baud_count == 4'd15) begin
                    baud_count_next = 4'd0;
                    ns              = DONE;
                end
                else begin
                    baud_count_next = baud_count + 1'b1;
                end
            end
            DONE: begin
                ns        = IDLE;
                rec_dataH = shift_reg;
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

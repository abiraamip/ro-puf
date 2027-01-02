// puf_core.v
`timescale 1ns/1ps
module puf_core #(parameter MEAS_CYCLES = 50000) (
    input clk,
    input resetn,
    input start,
    input [2:0] challenge,
    output reg response,
    output reg done
);
    localparam IDLE    = 2'd0;
    localparam CLEAR   = 2'd1;
    localparam COUNT   = 2'd2;
    localparam COMPARE = 2'd3;
    function integer delay_a(input integer i);
        case (i)
            0: delay_a = 500;  1: delay_a = 570;  2: delay_a = 530;  3: delay_a = 610;
            4: delay_a = 590;  5: delay_a = 660;  6: delay_a = 690;  default: delay_a = 640;
        endcase
    endfunction
    function integer delay_b(input integer i);
        case (i)
            0: delay_b = 540;  1: delay_b = 550;  2: delay_b = 580;  3: delay_b = 570;
            4: delay_b = 630;  5: delay_b = 620;  6: delay_b = 650;  default: delay_b = 700;
        endcase
    endfunction
    reg [1:0] state;
    reg [2:0] ch_reg;
    reg [31:0] timer;
    reg ro_en, ro_rst;
    wire [7:0] bank_a, bank_b;
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : g_ro
            ring_osc #(.DELAY_PS(delay_a(i))) ro_a (.en(ro_en), .ro_out(bank_a[i]));
            ring_osc #(.DELAY_PS(delay_b(i))) ro_b (.en(ro_en), .ro_out(bank_b[i]));
        end
    endgenerate
    wire ro_sel_a = bank_a[ch_reg];
    wire ro_sel_b = bank_b[ch_reg];
    wire [15:0] count_a, count_b;
    dual_ro_counter #(.N(16)) u_cnt (
        .ro_a    (ro_sel_a),
        .ro_b    (ro_sel_b),
        .rst     (ro_rst),
        .count_a (count_a),
        .count_b (count_b)
    );
    wire a_faster = ($signed(count_a - count_b) > 0);
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            state    <= IDLE;
            ch_reg   <= 3'd0;
            timer    <= 32'd0;
            ro_en    <= 1'b0;
            ro_rst   <= 1'b1;
            response <= 1'b0;
            done     <= 1'b0;
        end else begin
            done <= 1'b0;
            case (state)
                IDLE: begin
                    ro_rst <= 1'b0;
                    timer  <= 32'd0;
                    if (start) begin
                        ch_reg <= challenge;
                        ro_rst <= 1'b1;
                        state  <= CLEAR;
                    end
                end
                CLEAR: begin
                    if (timer == 3) begin
                        timer  <= 0;
                        ro_rst <= 1'b0;
                        ro_en  <= 1'b1;
                        state  <= COUNT;
                    end else
                        timer <= timer + 1;
                end
                COUNT: begin
                    if (timer == MEAS_CYCLES - 1) begin
                        timer <= 0;
                        ro_en <= 1'b0;
                        state <= COMPARE;
                    end else
                        timer <= timer + 1;
                end
                COMPARE: begin
                    if (timer == 3) begin
                        response <= a_faster;
                        done     <= 1'b1;
                        state    <= IDLE;
                    end else
                        timer <= timer + 1;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
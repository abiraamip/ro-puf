// ring_osc.v
`timescale 1ns/1ps
module ring_osc #(parameter DELAY_PS = 500) (
    input  wire en,
    output wire ro_out
);
    wire [4:0] n /* synthesis keep */;
    assign #(DELAY_PS/1000.0) n[0] = ~(en & n[4]);
    assign #(DELAY_PS/1000.0) n[1] = ~n[0];
    assign #(DELAY_PS/1000.0) n[2] = ~n[1];
    assign #(DELAY_PS/1000.0) n[3] = ~n[2];
    assign #(DELAY_PS/1000.0) n[4] = ~n[3];

    assign ro_out = n[4];
endmodule
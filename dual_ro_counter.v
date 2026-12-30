
module dual_ro_counter #(
    parameter N = 16
)(
    input  wire ro_a,
    input  wire ro_b,
    input  wire rst,

    output wire [N-1:0] count_a,
    output wire [N-1:0] count_b
);

    // Counter instance for RO-A
    ro_counter #(.N(N)) counter_a (
        .ro_clk(ro_a),
        .rst(rst),
        .count(count_a)
    );

    // Counter instance for RO-B
    ro_counter #(.N(N)) counter_b (
        .ro_clk(ro_b),
        .rst(rst),
        .count(count_b)
    );

endmodule

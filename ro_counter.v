
module ro_counter #(
    parameter N = 16
)(
    input  wire ro_clk,
    input  wire rst,
    output reg  [N-1:0] count
);

    // Internal clock from divide-by-2 circuit
    reg div_clk;

    // Divide-by-2 circuit using D flip-flop
    always @(posedge ro_clk or posedge rst) begin
        if (rst)
            div_clk <= 1'b0;
        else
            div_clk <= ~div_clk;
    end

    // N-bit binary up-counter
    always @(posedge div_clk or posedge rst) begin
        if (rst)
            count <= {N{1'b0}};
        else
            count <= count + 1'b1;
    end

endmodule

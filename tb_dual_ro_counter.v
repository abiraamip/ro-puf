
`timescale 1ns / 1ps

module tb_dual_ro_counter;

    reg ro_a;
    reg ro_b;
    reg rst;

    wire [15:0] count_a;
    wire [15:0] count_b;

    // Instantiate dual RO counter
    dual_ro_counter #(.N(16)) DUT (
        .ro_a(ro_a),
        .ro_b(ro_b),
        .rst(rst),
        .count_a(count_a),
        .count_b(count_b)
    );

    // RO-A: 100 MHz (10 ns period)
    initial begin
        ro_a = 1'b0;
        forever #5 ro_a = ~ro_a;
    end

    // RO-B: 50 MHz (20 ns period)
    initial begin
        ro_b = 1'b0;
        forever #10 ro_b = ~ro_b;
    end

    // Main test sequence
    initial begin

        // Test 1: Initial reset
        rst = 1'b1;
        #20;
        rst = 1'b0;

        // Tests 2 and 3: Divider and independent counting
        #80;

        // Test 1: Reset during counting
        rst = 1'b1;
        #13;
        rst = 1'b0;

        // Test 4: Frequency comparison
        #1000;

        // Display final counter values
        $display("================================");
        $display("       FINAL COUNTER RESULTS    ");
        $display("================================");
        $display("RO-A Count = %d (Hex: %h)", count_a, count_a);
        $display("RO-B Count = %d (Hex: %h)", count_b, count_b);

        if (count_a > count_b)
            $display("PASS: Faster RO-A has higher count.");
        else
            $display("FAIL: Frequency comparison incorrect.");

        $display("================================");

        $finish;
    end

endmodule

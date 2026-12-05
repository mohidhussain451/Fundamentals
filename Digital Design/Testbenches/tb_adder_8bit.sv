`timescale 1ns / 1ps // Time unit = 1 ns (#10 = 10 ns delay), time precision = 1 ps

module tb_adder_8bit; // Testbench wrapper module (empty port list; non-synthesizable)
    // Stimulus signals (driven by testbench into DUT inputs)
    logic [7:0] a, b;
    logic       cin;

    // Observed output signals (driven by DUT outputs)
    logic [7:0] sum;
    logic       cout;

    int err_cnt = 0; // Tracks total number of mismatched test vectors

    // Copy of adder_8bit dropped into the testbench and named 'dut' (Device Under Test)
    adder_8bit dut (
        .a    (a),
        .b    (b),
        .cin  (cin),
        .sum  (sum),
        .cout (cout)
    );

    // Helper routine ('automatic' gives each call its own local variables) to apply one input vector and check the output
    task automatic check_add(
        input logic [7:0] t_a,
        input logic [7:0] t_b,
        input logic       t_cin
    );
        logic [8:0] exp; // 9-bit expected result: {expected_cout, expected_sum[7:0]}
        begin
            // Drive inputs onto the DUT
            a   = t_a;
            b   = t_b;
            cin = t_cin;

            // Wait 10 ns so combinational ripple-carry logic settles before sampling outputs
            #10;

            // Golden Reference Model: zero-extend inputs to 9 bits so carry-out is preserved
            exp = {1'b0, t_a} + {1'b0, t_b} + {8'b0, t_cin};

            // Case inequality (!==) checks 4-state values literally (catches X and Z rather than masking them)
            if ({cout, sum} !== exp) begin
                $error("Mismatch a=%0d b=%0d cin=%0b | got {cout,sum}={%b,%h} exp={%b,%h}",
                       t_a, t_b, t_cin, cout, sum, exp[8], exp[7:0]);
                err_cnt++;
            end
        end
    endtask

    // Main simulation stimulus block (runs once starting at time 0)
    initial begin
        // Directed edge cases (zero, carry-in ripple, max unsigned overflow, and sample hex values)
        check_add(8'd0,   8'd0,   1'b0);
        check_add(8'd15,  8'd10,  1'b0);
        check_add(8'd255, 8'd1,   1'b0);
        check_add(8'd255, 8'd255, 1'b1);
        check_add(8'h50,  8'h40,  1'b0);

        // Exhaustive sweep over all 256 * 256 * 2 = 131,072 possible input combinations
        for (int i = 0; i < 256; i++) begin
            for (int j = 0; j < 256; j++) begin
                for (int k = 0; k < 2; k++) begin
                    check_add(i[7:0], j[7:0], k[0]);
                end
            end
        end

        // Final pass/fail summary based on whether any mismatches occurred
        if (err_cnt == 0)
            $display("PASS: All 131,072 vectors matched with 0 errors.");
        else
            $fatal(1, "FAIL: %0d errors found.", err_cnt);

        $finish; // Terminate simulation cleanly
    end
endmodule
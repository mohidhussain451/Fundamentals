`timescale 1ns / 1ps // Time Units, nano and pico, delay in nano and simulation tracked in pico
module tb_generic;

    logic [7:0] stim_a, stim_b;
    logic       stim_ctrl;
    logic [7:0] dut_out_bus;
    logic       dut_out_flag;

    int err_cnt = 0;
    int test_cnt = 0;

    // Copy of the module is dropped into the testbench then named dut (device under test)
    dut_module dut (
        .in_a     (stim_a),
        .in_b     (stim_b),
        .in_ctrl  (stim_ctrl),
        .out_bus  (dut_out_bus),
        .out_flag (dut_out_flag)
    );

    // Helper routine taking one test case's inputs (v_a, v_b, v_ctrl) with its own local variables per call.
    task automatic run_vector(
        input logic [7:0] v_a,
        input logic [7:0] v_b,
        input logic       v_ctrl
    );
        logic [8:0] expected;
        begin
            stim_a    = v_a;
            stim_b    = v_b;
            stim_ctrl = v_ctrl;
            #10;
            expected = {1'b0, v_a} + {1'b0, v_b} + {8'b0, v_ctrl}; // Golden Reference Model, what the expected outcome should be
            test_cnt++;
            // If the output does not match the expected then marked as a fail
            if ({dut_out_flag, dut_out_bus} !== expected) begin
                $error("FAIL [%0d]: a=%0h b=%0h ctrl=%0b got={%b,%h} exp={%b,%h}",
                       test_cnt, v_a, v_b, v_ctrl, dut_out_flag, dut_out_bus, expected[8], expected[7:0]);
                err_cnt++;
            end
        end
    endtask

    initial begin
        // Edge Cases
        run_vector(8'h00, 8'h00, 1'b0);
        run_vector(8'hFF, 8'h00, 1'b1);
        run_vector(8'hFF, 8'hFF, 1'b1);

        // Run all possible input combinations
        for (int i = 0; i < 256; i++) begin
            for (int j = 0; j < 256; j++) begin
                for (int k = 0; k < 2; k++) begin
                    run_vector(i[7:0], j[7:0], k[0]);
                end
            end
        end

        // Simple if statement stating that if no errors were found then output a passing message, if there was then output the fail message then where
        if (err_cnt == 0) begin
            $display("PASS: %0d vectors checked with 0 errors.", test_cnt);
        end else begin
            $fatal(1, "FAIL: %0d / %0d vectors failed.", err_cnt, test_cnt);
        end

        $finish;
    end

endmodule
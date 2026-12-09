`timescale 1ns / 1ps // Delay/Time Precision

module tb_mux_nto1;
    localparam int N     = 4;
    localparam int WIDTH = 8;
    localparam int SEL_W = (N > 1) ? $clog2(N) : 1;

    logic [N-1:0][WIDTH-1:0] d;
    logic [SEL_W-1:0]        sel;
    logic [WIDTH-1:0]        y;

    int err_cnt = 0;

    mux_nto1 #(
        .N     (N),
        .WIDTH (WIDTH)
    ) dut (
        .d   (d),
        .sel (sel),
        .y   (y)
    );

    // Self-checking task to apply inputs, wait for propagation, and verify output
    task automatic check_mux(
        input logic [N-1:0][WIDTH-1:0] t_d,
        input logic [SEL_W-1:0]        t_sel,
        input logic [WIDTH-1:0]        exp_y
    );
        begin
            d   = t_d;
            sel = t_sel;
            #10; // Wait 10ns for combinational logic to settle

            // Use case inequality (!==) to strictly compare 4-state values (0, 1, X, Z)
            if (y !== exp_y) begin
                $error("[MISMATCH] Time=%0t | sel=%0b | Expected y=0x%0h, Got y=0x%0h",
                       $time, t_sel, exp_y, y);
                err_cnt++;
            end
        end
    endtask

    initial begin
        logic [N-1:0][WIDTH-1:0] test_d;

        $display("--- Starting tb_mux_nto1 (N=%0d, WIDTH=%0d) ---", N, WIDTH);

        // 1. Load distinct data patterns across d[0]..d[N-1] and sweep all valid sel values
        for (int i = 0; i < N; i++) begin
            // Generate a unique, non-zero byte pattern for each input channel
            test_d[i] = WIDTH'(8'hA0 + i);
        end

        for (int i = 0; i < N; i++) begin
            check_mux(test_d, SEL_W'(i), test_d[i]);
        end

        // 2. Test unknown ('x) and out-of-range sel values
        // Unknown 'x select line propagates unknown ('x) onto y in 4-state simulation
        check_mux(test_d, 'x, 'x);

        // If N is not a power of 2, test an out-of-range select value (>= N)
        if ((2**SEL_W) > N) begin
            check_mux(test_d, SEL_W'(N), '0);
        end

        // 3. Print PASS/FAIL summary and terminate simulation
        if (err_cnt == 0) begin
            $display("PASS: All test cases completed with 0 errors.");
        end else begin
            $fatal(1, "FAIL: Testbench finished with %0d error(s).", err_cnt);
        end

        $finish;
    end
endmodule

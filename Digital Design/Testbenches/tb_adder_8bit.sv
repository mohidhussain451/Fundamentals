`timescale 1ns / 1ps

module tb_adder_8bit;
    logic [7:0] a, b;
    logic       cin;
    logic [7:0] sum;
    logic       cout;

    int err_cnt = 0;

    adder_8bit dut (
        .a    (a),
        .b    (b),
        .cin  (cin),
        .sum  (sum),
        .cout (cout)
    );

    task automatic check_add(
        input logic [7:0] t_a,
        input logic [7:0] t_b,
        input logic       t_cin
    );
        logic [8:0] exp;
        begin
            a   = t_a;
            b   = t_b;
            cin = t_cin;
            #10;
            exp = {1'b0, t_a} + {1'b0, t_b} + {8'b0, t_cin};

            if ({cout, sum} !== exp) begin
                $error("Mismatch a=%0d b=%0d cin=%0b | got {cout,sum}={%b,%h} exp={%b,%h}",
                       t_a, t_b, t_cin, cout, sum, exp[8], exp[7:0]);
                err_cnt++;
            end
        end
    endtask

    initial begin
        check_add(8'd0,   8'd0,   1'b0);
        check_add(8'd15,  8'd10,  1'b0);
        check_add(8'd255, 8'd1,   1'b0);
        check_add(8'd255, 8'd255, 1'b1);
        check_add(8'h50,  8'h40,  1'b0);

        for (int i = 0; i < 256; i++) begin
            for (int j = 0; j < 256; j++) begin
                for (int k = 0; k < 2; k++) begin
                    check_add(i[7:0], j[7:0], k[0]);
                end
            end
        end

        if (err_cnt == 0)
            $display("PASS: All 131,072 vectors matched with 0 errors.");
        else
            $fatal(1, "FAIL: %0d errors found.", err_cnt);

        $finish;
    end
endmodule

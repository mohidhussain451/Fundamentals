module adder_8bit (
    input  logic [7:0] a, b,
    input  logic       cin,
    output logic [7:0] sum,
    output logic       cout
);
    
    logic [8:0] c;

    assign c[0] = cin; // c[0] is initial carry in
    assign cout = c[8]; 

    // Instantiates 8 full_adder stages (bits 0..7) and chains each stage's
    // carry-out (c[i+1]) into the next stage's carry-in (c[i]).
    genvar i;
    generate
        for (i = 0; i < 8; i++) begin : gen_fa
            full_adder u_fa (
                .a    (a[i]),
                .b    (b[i]),
                .cin  (c[i]),
                .sum  (sum[i]),
                .cout (c[i+1])
            );
        end
    endgenerate

endmodule
`timescale 1ns / 1ps // Delay/Time Precision

module mux_nto1 #(
    parameter int N = 4,      // Number of data inputs
    parameter int WIDTH = 8   // Bit-width of each data input and the output
) (
    input  logic [N-1:0][WIDTH-1:0] d,   // Packed 2D array of N inputs, each WIDTH bits wide
    input  logic [(N > 1 ? $clog2(N) : 1)-1:0] sel, // Select line sized to address N inputs
    output logic [WIDTH-1:0] y           // Selected output
);

    // Local parameter to store the calculated width of the select signal
    localparam int SEL_W = (N > 1) ? $clog2(N) : 1;

    always_comb begin
        // Assign a safe default value (all zeros) to y at the start of the block.
        // This guarantees y is always driven on every execution path, preventing latches.
        y = '0;

if (N == 1) begin
            y = d[0];
        end else if (int'(sel) < N) begin
            // Route the selected input slice to the output
            y = d[sel];
        end
    end

endmodule

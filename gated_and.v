`timescale 1ns/100ps
// Synthetic practice DUT: reset-gated enabled AND.
// y = ~reset & enable & input_a & input_b
// Timing assumption (NOT signed off): 1.0 ns combinational propagation delay.
module gated_and (
    input  wire reset, enable, input_a, input_b,
    output wire y
);
    assign #1.0 y = ~reset & enable & input_a & input_b;
endmodule

`timescale 1ns/100ps
module tb_gated_and;
    reg reset, enable, input_a, input_b;
    wire y;
    reg [4:0] vec [0:15];
    integer i;
    localparam PERIOD = 10.0;   // one vector every 10 ns
    localparam SAMPLE = 9.0;    // sample 9 ns after apply (8 ns margin over 1 ns delay)

    gated_and dut(.reset(reset),.enable(enable),.input_a(input_a),.input_b(input_b),.y(y));

    initial begin
        $dumpfile("sim/waves.vcd"); $dumpvars(0, tb_gated_and);
        $readmemb("sim/vectors.mem", vec);
        {reset,enable,input_a,input_b} = 4'b0000;
        #20; // settle
        // ---- Section 1: all 16 practice vectors (normal) ----
        for (i=0;i<16;i=i+1) begin
            {reset,enable,input_a,input_b} = vec[i][4:1];
            #(SAMPLE);
            $display("NORMAL,T%02d,%b,%b,%b,%b,%b,%b", i+1, reset,enable,input_a,input_b, vec[i][0], y);
            #(PERIOD-SAMPLE);
        end
        // ---- Section 2: missing input (input_b = X), reset=0 enable=1 a=1 ----
        {reset,enable,input_a,input_b} = 4'b0111; #10;      // known-good baseline (y=1)
        input_b = 1'bx; #(SAMPLE);
        $display("MISSING,M01,%b,%b,%b,%b,x,%b", reset,enable,input_a,input_b, y);
        #(PERIOD-SAMPLE);
        // ---- Section 3: constraint violation: sample 0.5 ns after change (< 1 ns delay) ----
        {reset,enable,input_a,input_b} = 4'b0110; #10;      // y=0 baseline
        input_b = 1'b1; #0.5;                                // y should become 1 after 1.0 ns
        $display("VIOLATION,V01,%b,%b,%b,%b,1,%b", reset,enable,input_a,input_b, y);
        #(PERIOD);
        $display("VIOLATION_SETTLED,V01b,%b,%b,%b,%b,1,%b", reset,enable,input_a,input_b, y);
        $finish;
    end
endmodule

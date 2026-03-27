`timescale 1ns/1ps
`default_nettype none

module testbench;
reg [1:0] mode_tb;
reg left_shift_tb, right_shift_tb, ClkGen, reset;
wire [15:0] out;

universal_shift_reg DUT(
    .right_shift(right_shift_tb),
    .left_shift(left_shift_tb),
    .mode(mode_tb),
    .num_out(out),
    .clkin(ClkGen),
    .reset(reset)
);
initial begin 
    $dumpfile("sim_shift.vcd");
    $dumpvars(0,testbench);
end

initial begin 
    ClkGen = 1'b0;
    reset = 1'b1;
    #5 reset = 1'b0;
    #5 reset = 1'b1;
end

always #5 ClkGen =~ ClkGen;

initial begin 
    mode_tb = 2'd3;
    right_shift_tb = 1'b1;
    left_shift_tb = 1'b1;
    #160;
    mode_tb = 2'd0;
    reset = 1'b0;
    #5 reset = 1'b1;
    #160;
    $finish;
end

initial begin 
    $monitor($time, "the reg state is %b, ", out);
end

endmodule

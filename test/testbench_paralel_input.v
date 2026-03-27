`timescale 1ns/1ps
`default_nettype none

module testbench;

reg [15:0] p_gen;
reg [1:0] sel_mux;
reg ClkGen;
reg reset;
wire [15:0] out_num;
integer i;

universal_shift_reg DUT(
    .clkin(ClkGen),
    .mode(sel_mux),
    .reset(reset),
    .p_in(p_gen),
    .num_out(out_num)
);
initial begin 
    $dumpfile("sim_paralel.vcd");
    $dumpvars(0,testbench);
end
initial begin
    ClkGen = 1'b0;
    sel_mux = 2'd1;
    reset = 1'b1;
    p_gen = 16'b0;
    #5 reset = 1'b0;
    #5 reset = 1'b1;
end

always #5 ClkGen=~ClkGen;

always #10 p_gen = $urandom_range(0,65535);

initial begin 
    #5000;
    $finish;
end

initial begin 
    $monitor($time," at this time the output of the register is %b while the paralel input was %b", out_num, p_gen);
end
endmodule
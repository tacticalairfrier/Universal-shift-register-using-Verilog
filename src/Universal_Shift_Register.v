`timescale 1ns/1ps
`default_nettype none

module D_flipflop(
    input wire clkin, reset, D,
    output reg Q
);
always@(posedge clkin, negedge reset) begin
    if(!reset) Q<=0;
    else Q<=D;
end
endmodule

module MUX_4_1(
    input wire [1:0] sel,
    input wire [3:0] d_in,
    output reg out_mux
);
always@(*)begin
case(sel)
    2'd0: out_mux = d_in[0];
    2'd1: out_mux = d_in[1];
    2'd2: out_mux = d_in[2];
    2'd3: out_mux = d_in[3];
endcase
end
endmodule 


module universal_shift_reg(
    input wire [15:0] p_in,
    input wire [1:0] mode,
    input wire left_shift, right_shift, clkin, reset,
    output [15:0] num_out
);
wire [15:0] internal_conn_mux;
D_flipflop LSB(
    .clkin(clkin),
    .reset(reset),
    .D(internal_conn_mux[0]),
    .Q(num_out[0])
);
MUX_4_1 LSB_mux(
    .d_in({right_shift, num_out[0], p_in[0], num_out[1]}),
    .out_mux(internal_conn_mux[0]),
    .sel(mode)
);
genvar i;
    generate 
        for(i=1;i<15;i=i+1)begin:BitGen
            D_flipflop Bit_Mid(
                .clkin(clkin),
                .reset(reset),
                .D(internal_conn_mux[i]),
                .Q(num_out[i])
            );
            MUX_4_1 Bit_Mid_mux(
                .d_in({num_out[i-1], num_out[i], p_in[i], num_out[i+1]}),
                .out_mux(internal_conn_mux[i]),
                .sel(mode)
            );
        end
    endgenerate
D_flipflop MSB(
    .clkin(clkin),
    .reset(reset),
    .D(internal_conn_mux[15]),
    .Q(num_out[15])
);
MUX_4_1 MSB_mux(
    .d_in({num_out[14], num_out[15], p_in[15], left_shift}),
    .out_mux(internal_conn_mux[15]),
    .sel(mode)
);
endmodule 
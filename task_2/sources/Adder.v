`timescale 1ns / 1ps

module Adder(
input reset,
input [63:0] a, b,
output reg [63:0] out
    );
    
    always @ (*) begin
    if (reset)
        out <= b;
    else
        out <= a + b;
   end
    
endmodule

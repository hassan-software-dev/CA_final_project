`timescale 1ns / 1ps
module Instruction_Fetch (
    input clk,
    input [63:0] PC_out,
    input reset,
    output reg [31:0] Instruction
);

    wire [31:0] Inst;
    Instruction_Memory IM (.Inst_Address(PC_Out),.Instruction(Inst));

    always @(posedge clk ) begin 
        if (reset) begin
                Instruction <= 0;
            end
            else begin
                Instruction <= Inst;
            end
    end

endmodule

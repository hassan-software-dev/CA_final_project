`timescale 1ns / 1ps
module MEM_WB(
    input clk, reset,
    input EX_MEM_RegWrite, EX_MEM_MemToReg,
    input [4:0] EX_MEM_RD,
    input [63:0] ReadData, EX_MEM_ALU_Result,
    output reg MEM_WB_RegWrite, MEM_WB_MemToReg, 
    output reg [4:0] MEM_WB_RD, 
    output reg [63:0] MEM_WB_ReadData, MEM_WB_ALU_Result 
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            MEM_WB_RegWrite <= 0;
            MEM_WB_MemToReg <= 0;       
            MEM_WB_ReadData <= 64'b0;
            MEM_WB_ALU_Result <= 64'b0;            
            MEM_WB_RD <= 5'b0;
        end
        else begin
            MEM_WB_RegWrite <= EX_MEM_RegWrite;
            MEM_WB_MemToReg <= EX_MEM_MemToReg;
            MEM_WB_ReadData <= ReadData;
            MEM_WB_ALU_Result <= EX_MEM_ALU_Result;
            MEM_WB_RD <= EX_MEM_RD;
        end
    end
endmodule

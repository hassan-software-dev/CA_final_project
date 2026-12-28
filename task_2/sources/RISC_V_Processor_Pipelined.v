`timescale 1ns / 1ps

module RISC_V_Processor_Pipelined(
input clk,
input reset
);

// -------------------
// Wires
// -------------------
wire [63:0] PC_in, PC_out, ReadData, ReadData1, ReadData2, WriteData, ImmData, ALU_Result; 
wire [63:0] shifted_data, Data_Out, PC_plus4, BranchTarget, Adder_out;
wire [31:0] Instruction;
wire [6:0] opcode, func7; 
wire [2:0] func3;  
wire [4:0] RS1, RS2, RD;
wire [3:0] Operation, Funct;
wire [1:0] ALUOp;
wire RegWrite, MemRead, MemWrite, MemtoReg, ALUSrc, Zero, Branch, BranchSelect; 

// IF_ID wires
wire [63:0] IF_ID_PC_out;
wire [31:0] IF_ID_Instruction;

// ID_EX wires
wire ID_EX_RegWrite, ID_EX_MemRead, ID_EX_MemtoReg, ID_EX_MemWrite, ID_EX_Branch, ID_EX_ALUSrc; 
wire [1:0] ID_EX_ALUOp; 
wire [63:0] ID_EX_PC_out, ID_EX_ReadData1, ID_EX_ReadData2, ID_EX_ImmData; 
wire [3:0] ID_EX_Funct; 
wire [4:0] ID_EX_RS1, ID_EX_RS2, ID_EX_RD; 

// EX_MEM wires
wire EX_MEM_RegWrite, EX_MEM_MemRead, EX_MEM_MemtoReg, EX_MEM_MemWrite, EX_MEM_Branch, EX_MEM_Zero; 
wire [4:0] EX_MEM_RD; 
wire [63:0] EX_MEM_Adder_out, EX_MEM_ALU_Result, EX_MEM_ReadData2; 

// MEM_WB wires
wire MEM_WB_RegWrite, MEM_WB_MemtoReg; 
wire [4:0] MEM_WB_RD; 
wire [63:0] MEM_WB_ReadData, MEM_WB_ALU_Result; 

wire [63:0] w0, w1, w2, w3, w4, w5, w6;

// -------------------
// IF Stage
// -------------------
Adder FOURADDER(reset, 64'd4, PC_out, PC_plus4);         // PC + 4
Adder BRANCHADDER(reset, ID_EX_PC_out, shifted_data, BranchTarget); // Branch target in EX

assign PCSrc = Branch & BranchSelect; // EX-stage branch decision

mux branch_mux(
    PC_plus4,        // next sequential PC
    BranchTarget,    // branch target from EX stage
    PCSrc,           // branch taken signal
    PC_in            // next PC
);

Program_Counter Program_count(clk, reset, PC_in, PC_out);
Instruction_Memory i(PC_out, Instruction);

// IF/ID pipeline
IF_ID IF_ID_reg(clk, reset, Instruction, PC_out, IF_ID_Instruction, IF_ID_PC_out);

// -------------------
// ID Stage
// -------------------
assign Funct = {IF_ID_Instruction[30], IF_ID_Instruction[14:12]};
instruction_parser Instr_pars(IF_ID_Instruction, opcode, RD, func3, RS1, RS2, func7);
immediate_data_extractor Imm_gen(IF_ID_Instruction, ImmData);
control_unit conrol_unit(opcode, Branch, MemRead, MemtoReg, ALUOp, MemWrite, ALUSrc, RegWrite);
registerFile Registers(WriteData, RS1, RS2, MEM_WB_RD, MEM_WB_RegWrite, clk, reset, ReadData1, ReadData2);

assign shifted_data = ID_EX_ImmData << 1;

ID_EX ID_EX_reg(
    clk, reset,
    RegWrite, MemtoReg, Branch, MemWrite, MemRead, ALUSrc, ALUOp,
    IF_ID_PC_out, ReadData1, ReadData2, ImmData, Funct, RD,
    ID_EX_RegWrite, ID_EX_MemtoReg, ID_EX_Branch, ID_EX_MemWrite, ID_EX_MemRead,
    ID_EX_ALUSrc, ID_EX_ALUOp, ID_EX_PC_out, ID_EX_ReadData1, ID_EX_ReadData2,
    ID_EX_ImmData, ID_EX_Funct, ID_EX_RD
);

// -------------------
// EX Stage
// -------------------
mux MuxALUSrc(ID_EX_ReadData2, ID_EX_ImmData, ID_EX_ALUSrc, Data_Out);
ALU_control ALUC(ID_EX_ALUOp, ID_EX_Funct, Operation);
ALU_64_bit ALU(ID_EX_ReadData1, Data_Out, Operation, ALU_Result, Zero);
Branch_unit Branch_decision(ID_EX_Funct[2:0], ID_EX_ReadData1, ID_EX_ReadData2, BranchSelect);
Adder EX_Adder(ID_EX_PC_out, shifted_data, Adder_out);

// EX/MEM pipeline
EX_MEM EX_MEM_reg(
    clk, reset,
    ID_EX_RegWrite, ID_EX_MemRead, ID_EX_MemtoReg, ID_EX_MemWrite,
    ID_EX_Branch, BranchSelect, ID_EX_RD,
    Adder_out, ALU_Result, ID_EX_ReadData2,
    EX_MEM_RegWrite, EX_MEM_MemRead, EX_MEM_MemtoReg, EX_MEM_MemWrite,
    EX_MEM_Branch, EX_MEM_Zero, EX_MEM_RD, EX_MEM_Adder_out,
    EX_MEM_ALU_Result, EX_MEM_ReadData2
);

// -------------------
// MEM Stage
// -------------------
Data_Memory DM(EX_MEM_ALU_Result, EX_MEM_ReadData2, clk, EX_MEM_MemWrite, EX_MEM_MemRead, ReadData,
               w0, w1, w2, w3, w4, w5, w6);

// MEM/WB pipeline
MEM_WB MEM_WB_reg(
    clk, reset,
    EX_MEM_RegWrite, EX_MEM_MemtoReg, EX_MEM_RD,
    ReadData, EX_MEM_ALU_Result,
    MEM_WB_RegWrite, MEM_WB_MemtoReg, MEM_WB_RD,
    MEM_WB_ReadData, MEM_WB_ALU_Result
);

// -------------------
// WB Stage
// -------------------
mux WB_mux(MEM_WB_ALU_Result, MEM_WB_ReadData, MEM_WB_MemtoReg, WriteData);


endmodule

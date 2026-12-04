`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2026 05:58:46 PM
// Design Name: 
// Module Name: TopLevelProcessor
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module TopLevelProcessor #(
    parameter PROGRAM_FILE = "task1_fsm.mem"
)(
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] dmem_read_data,
    output wire [31:0] imem_addr,
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_write_data,
    output wire        dmem_we
);
    wire [31:0] inst;
    wire [31:0] pc_current;
    wire [31:0] pc_plus_4;
    wire [31:0] pc_branch_target;
    wire [31:0] pc_jump_target; // 2a: Target address for JAL and JALR
    wire [31:0] pc_next;

    wire [6:0]  opcode   = inst[6:0];
    wire [2:0]  funct3   = inst[14:12];
    wire        funct7_5 = inst[30];
    wire [4:0]  rs1      = inst[19:15];
    wire [4:0]  rs2      = inst[24:20];
    wire [4:0]  rd       = inst[11:7];

    wire        reg_write;
    wire        alu_src;
    wire        mem_write;
    wire        mem_to_reg;
    wire        branch;
    wire [1:0]  alu_op;
    wire        jump;           // 2a
    wire        jalr;           // 2a
    wire [3:0]  alu_ctrl;

    wire [31:0] imm_ext;
    wire [31:0] reg_read_data1;
    wire [31:0] reg_read_data2;
    wire [31:0] alu_src_b;
    wire [31:0] alu_result;
    wire        zero;
    wire        lt;             // 2a: ALU signed less-than flag for BLT
    wire [31:0] alu_or_mem_data; // 2a
    wire [31:0] reg_write_data;

    wire        branch_taken;   // 2a: Now decided by BranchControl instead of inside this module
    wire        pc_src;

    assign imem_addr       = pc_current;
    assign dmem_addr       = alu_result;
    assign dmem_write_data = reg_read_data2;
    assign dmem_we         = mem_write;
    assign alu_src_b       = alu_src ? imm_ext : reg_read_data2;
    assign alu_or_mem_data = mem_to_reg ? dmem_read_data : alu_result;
    assign reg_write_data  = jump ? pc_plus_4 : alu_or_mem_data; // 2a: Link PC+4 on JAL/JALR

    // 2a: JALR jumps to (rs1 + imm) & ~1; JAL jumps to pc_branch_target
    assign pc_jump_target = jalr ? ((reg_read_data1 + imm_ext) & ~32'd1) : pc_branch_target;
    assign pc_src         = branch_taken;
    assign pc_next        = jump ? pc_jump_target : (pc_src ? pc_branch_target : pc_plus_4);

    ProgramCounter u_pc (
        .clk(clk),
        .rst(reset),
        .PCNext(pc_next),
        .PC(pc_current)
    );

    pcAdder u_pc4 (
        .PC(pc_current),
        .PCPlus4(pc_plus_4)
    );

    branchAdder u_bra (
        .PC(pc_current),
        .imm(imm_ext),
        .PCBranch(pc_branch_target)
    );

    instructionMemory #(
        .PROGRAM_FILE(PROGRAM_FILE)
    ) u_imem (
        .instAddress(pc_current),
        .instruction(inst)
    );

    MainControl u_ctrl (
        .opcode(opcode),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .alu_op(alu_op),
        .jump(jump),
        .jalr(jalr)
    );

    immGen u_imm (
        .inst(inst),
        .imm_out(imm_ext)
    );

    RegisterFile u_rf (
        .clk(clk),
        .rst(reset),
        .WriteEnable(reg_write),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .WriteData(reg_write_data),
        .ReadData1(reg_read_data1),
        .ReadData2(reg_read_data2)
    );

    ALUControl u_aluctrl (
        .alu_op(alu_op),
        .funct3(funct3),
        .funct7_5(funct7_5),
        .alu_ctrl(alu_ctrl)
    );

    ALU u_alu (
        .src_a(reg_read_data1),
        .src_b(alu_src_b),
        .alu_ctrl(alu_ctrl),
        .alu_result(alu_result),
        .zero(zero),
        .lt(lt)
    );

    // 2a: Branch decision (BEQ uses zero, BLT uses lt)
    BranchControl u_brctrl (
        .branch(branch),
        .funct3(funct3),
        .zero(zero),
        .lt(lt),
        .branch_taken(branch_taken)
    );
endmodule
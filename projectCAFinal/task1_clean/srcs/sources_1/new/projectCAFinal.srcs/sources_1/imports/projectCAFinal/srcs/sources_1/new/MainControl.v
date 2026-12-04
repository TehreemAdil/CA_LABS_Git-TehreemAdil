`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2026 05:58:46 PM
// Design Name: 
// Module Name: MainControl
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

module MainControl (
    input  wire [6:0] opcode,
    output reg        reg_write,
    output reg        alu_src,
    output reg        mem_write,
    output reg        mem_to_reg,
    output reg        branch,
    output reg  [1:0] alu_op,
    output reg        jump,       // 2a: Asserted for JAL and JALR
    output reg        jalr        // 2a: Asserted specifically for JALR
);
    always @(*) begin
        reg_write  = 1'b0;
        alu_src    = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;
        branch     = 1'b0;
        alu_op     = 2'b00;
        jump       = 1'b0; // 2a
        jalr       = 1'b0; // 2a

        case (opcode)
            // R-type (ADD, SUB, AND, OR)
            7'b0110011: begin
                reg_write  = 1'b1;
                alu_src    = 1'b0;
                mem_write  = 1'b0;
                mem_to_reg = 1'b0;
                branch     = 1'b0;
                alu_op     = 2'b10;
            end

            // I-type ALU (ADDI, ORI, ANDI)
            7'b0010011: begin
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                mem_write  = 1'b0;
                mem_to_reg = 1'b0;
                branch     = 1'b0;
                alu_op     = 2'b11;
            end

            // Load (LW)
            7'b0000011: begin
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                mem_write  = 1'b0;
                mem_to_reg = 1'b1;
                branch     = 1'b0;
                alu_op     = 2'b00;
            end

            // Store (SW)
            7'b0100011: begin
                reg_write  = 1'b0;
                alu_src    = 1'b1;
                mem_write  = 1'b1;
                mem_to_reg = 1'b0;
                branch     = 1'b0;
                alu_op     = 2'b00;
            end

            // Branch (BLT, BEQ)
            7'b1100011: begin
                reg_write  = 1'b0;
                alu_src    = 1'b0;
                mem_write  = 1'b0;
                mem_to_reg = 1'b0;
                branch     = 1'b1;
                alu_op     = 2'b01;
            end

            // JAL (jal x1, sum_to_n)
            7'b1101111: begin // 2a: Jump and link
                reg_write  = 1'b1; // 2a: Save PC+4 in rd (x1)
                alu_src    = 1'b0; // 2a
                mem_write  = 1'b0; // 2a
                mem_to_reg = 1'b0; // 2a
                branch     = 1'b0; // 2a
                alu_op     = 2'b00; // 2a
                jump       = 1'b1; // 2a
                jalr       = 1'b0; // 2a
            end

            // JALR (jalr x0, 0(x1))
            7'b1100111: begin // 2a: Jump and link register
                reg_write  = 1'b1; // 2a: Save PC+4 in rd
                alu_src    = 1'b1; // 2a: Use immediate offset
                mem_write  = 1'b0; // 2a
                mem_to_reg = 1'b0; // 2a
                branch     = 1'b0; // 2a
                alu_op     = 2'b00; // 2a: ADD rs1 + imm
                jump       = 1'b1; // 2a
                jalr       = 1'b1; // 2a
            end

            default: begin
            end
        endcase
    end
endmodule
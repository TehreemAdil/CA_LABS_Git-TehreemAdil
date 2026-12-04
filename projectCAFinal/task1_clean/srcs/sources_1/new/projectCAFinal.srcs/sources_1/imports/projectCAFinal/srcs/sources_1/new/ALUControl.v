`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2026 05:58:46 PM
// Design Name: 
// Module Name: ALUControl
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

module ALUControl (
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire       funct7_5,
    output reg  [3:0] alu_ctrl
);
    always @(*) begin
        alu_ctrl = 4'b0000;
        case (alu_op)
            2'b00: alu_ctrl = 4'b0000; // LW, SW, JAL, JALR -> ADD
            2'b01: alu_ctrl = 4'b0001; // BEQ, BLT -> SUB (zero & signed lt flags)
            2'b10: begin               // R-type
                case (funct3)
                    3'b000:  alu_ctrl = funct7_5 ? 4'b0001 : 4'b0000; // SUB / ADD
                    3'b110:  alu_ctrl = 4'b0011; // OR
                    3'b111:  alu_ctrl = 4'b0010; // AND
                    default: alu_ctrl = 4'b0000;
                endcase
            end
            2'b11: begin               // I-type ALU (ADDI, ORI, ANDI)
                case (funct3)
                    3'b000:  alu_ctrl = 4'b0000; // ADDI
                    3'b110:  alu_ctrl = 4'b0011; // ORI
                    3'b111:  alu_ctrl = 4'b0010; // ANDI
                    default: alu_ctrl = 4'b0000;
                endcase
            end
            default: alu_ctrl = 4'b0000;
        endcase
    end
endmodule
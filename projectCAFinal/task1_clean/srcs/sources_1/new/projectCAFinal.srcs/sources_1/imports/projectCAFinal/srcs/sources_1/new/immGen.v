`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2026 05:58:46 PM
// Design Name: 
// Module Name: immGen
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

module immGen (
    input  wire [31:0] inst,
    output reg  [31:0] imm_out
);
    wire [6:0] opcode = inst[6:0];

    always @(*) begin
        case (opcode)
            // I-type: ADDI, ORI, ANDI, LW, JALR
            7'b0010011, // 2a: I-type immediate support for ORI and ANDI
            7'b0000011,
            7'b1100111: begin
                imm_out = {{20{inst[31]}}, inst[31:20]}; // 2a
            end

            // S-type: SW
            7'b0100011: begin
                imm_out = {{20{inst[31]}}, inst[31:25], inst[11:7]};
            end

            // B-type: BLT, BEQ, BNE (bit 0 is always 0)
            7'b1100011: begin // 2a: B-type immediate support for BLT
                imm_out = {{19{inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0}; // 2a
            end

            // J-type: JAL
            7'b1101111: begin
                imm_out = {{11{inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'b0};
            end

            default: begin
                imm_out = 32'b0;
            end
        endcase
    end
endmodule

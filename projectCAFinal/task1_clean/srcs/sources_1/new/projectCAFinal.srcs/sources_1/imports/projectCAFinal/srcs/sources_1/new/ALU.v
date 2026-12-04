`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2026 05:58:46 PM
// Design Name: 
// Module Name: ALU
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

module ALU (
    input  wire [31:0] src_a,
    input  wire [31:0] src_b,
    input  wire [3:0]  alu_ctrl,
    output reg  [31:0] alu_result,
    output wire        zero,
    output wire        lt          // 2a: Signed src_a < src_b, used by BLT
);
    always @(*) begin
        case (alu_ctrl)
            4'b0000: alu_result = src_a + src_b; // ADD
            4'b0001: alu_result = src_a - src_b; // SUB
            4'b0010: alu_result = src_a & src_b; // AND
            4'b0011: alu_result = src_a | src_b; // OR
            default: alu_result = 32'd0;
        endcase
    end

    assign zero = (alu_result == 32'd0);
    assign lt   = ($signed(src_a) < $signed(src_b)); // 2a: BLT comparison
endmodule
`timescale 1ns / 1ps                                                              
//////////////////////////////////////////////////////////////////////////////////
// Company:                                                                       
// Engineer:                                                                      
//                                                                                
// Create Date: 11/27/2026 05:58:46 PM                                            
// Design Name:                                                                   
// Module Name: instructionMemory                                                      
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

module instructionMemory #(
    parameter integer OPERAND_LENGTH = 31,
    parameter         PROGRAM_FILE   = "task1_fsm.mem"
)(
    input  wire [OPERAND_LENGTH:0] instAddress,
    output reg  [31:0]             instruction
);
    reg [31:0] memory [0:63];
    integer i;

    initial begin
        for (i = 0; i < 64; i = i + 1) begin
            memory[i] = 32'h0000_0013; // NOP (addi x0, x0, 0)
        end
        $readmemh(PROGRAM_FILE, memory);
    end

    always @(*) begin
        instruction = memory[instAddress[7:2]];
    end
endmodule
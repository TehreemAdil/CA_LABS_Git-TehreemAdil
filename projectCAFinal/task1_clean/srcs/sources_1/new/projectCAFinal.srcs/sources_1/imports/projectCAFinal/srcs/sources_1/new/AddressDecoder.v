`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2026 05:58:46 PM
// Design Name: 
// Module Name: AddressDecoder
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

module AddressDecoder (
    input  wire [31:0] addr,
    input  wire        mem_write,
    input  wire        mem_read,
    output reg         dmem_we,
    output reg         dmem_re,
    output reg         led_we,
    output reg         sw_re
);
    always @(*) begin
        dmem_we = 1'b0;
        dmem_re = 1'b0;
        led_we  = 1'b0;
        sw_re   = 1'b0;

        case (addr[9:8])
            2'b00, 2'b01: begin // 0-511 (0x000-0x1FF): Data Memory + Stack
                dmem_we = mem_write;
                dmem_re = mem_read;
            end
            2'b10: begin        // 512-767 (0x200-0x2FF): LEDs (write-only)
                led_we  = mem_write;
            end
            2'b11: begin        // 768-1023 (0x300-0x3FF): Switches (read-only)
                sw_re   = mem_read;
            end
            default: begin
            end
        endcase
    end
endmodule

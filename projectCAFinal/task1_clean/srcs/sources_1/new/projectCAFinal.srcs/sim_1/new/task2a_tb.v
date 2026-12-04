`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 11/27/2026 08:07:03 PM
// Design Name:
// Module Name: task1_tb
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

module Task2a_tb;
    reg         clk100;
    reg         btnReset;
    reg  [15:0] sw;
    wire [15:0] led;

    FPGATop #(.PROGRAM_FILE("task2a_sum.mem")) uut (
        .clk100  (clk100),
        .btnReset(btnReset),
        .sw      (sw),
        .led     (led)
    );

    always #5 clk100 = ~clk100;

    initial begin
        clk100   = 1'b0;
        btnReset = 1'b1;
        sw       = 16'h0000;

        #10000;                       // hold reset 10 us, then release
        btnReset = 1'b0;

        #5000;
        sw = 16'h0000;                // N = 0: program keeps waiting
        #200000;
        $display("sw = %h: led = %h (Expected 0000, waiting)", sw, led);

        sw = 16'h0010;                // 0x10 & 0xF = 0 (andi mask): still waiting
        #200000;
        $display("sw = %h: led = %h (Expected 0000, waiting)", sw, led);

        sw = 16'h0001;                // N = 1: sum = 1
        #200000;
        $display("sw = %h: led = %h (Expected 0101)", sw, led);

        sw = 16'h0003;                // N = 3: sum = 6
        #200000;
        $display("sw = %h: led = %h (Expected 0106)", sw, led);

        sw = 16'h00F4;                // upper bits masked, N = 4: sum = 10
        #200000;
        $display("sw = %h: led = %h (Expected 010A)", sw, led);

        sw = 16'h000F;                // N = 15: sum = 120
        #200000;
        $display("sw = %h: led = %h (Expected 0178)", sw, led);

        $display("reset pressed, switches still 000F");
        btnReset = 1'b1;
        #10000;
        $display("during reset: led = %h (Expected 0000)", led);

        btnReset = 1'b0;              // release reset: program restarts
        #200000;
        $display("after reset: led = %h (Expected 0178)", led);

        $finish;
    end
endmodule
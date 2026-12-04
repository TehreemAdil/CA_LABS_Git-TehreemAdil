`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2026 05:58:46 PM
// Design Name: 
// Module Name: FPGATop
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

module FPGATop #(
    parameter PROGRAM_FILE = "task2_sum.mem"
)(
    input  wire        clk100,
    input  wire        btnReset,
    input  wire [15:0] sw,
    output wire [15:0] led
);
    reg [6:0] cnt     = 7'd0;
    reg       clk_cpu = 1'b0;

    // 100 MHz / 100 = 1 MHz processor clock (matches XDC clk_cpu_reg/Q)
    always @(posedge clk100) begin
        if (cnt == 7'd49) begin
            cnt     <= 7'd0;
            clk_cpu <= ~clk_cpu;
        end else begin
            cnt     <= cnt + 7'd1;
        end
    end

    reg r1 = 1'b0, r2 = 1'b0;
    always @(posedge clk_cpu) begin
        r1 <= btnReset;
        r2 <= r1;
    end

    wire [31:0] imem_addr, dmem_addr, dmem_write_data;
    wire        dmem_we_req;
    wire        dmem_we, dmem_re, led_we, sw_re;
    wire [31:0] dmem_read_data, sw_read_data;
    reg  [31:0] mmio_read_data;

    TopLevelProcessor #(
        .PROGRAM_FILE(PROGRAM_FILE)
    ) cpu (
        .clk             (clk_cpu),
        .reset           (r2),
        .dmem_read_data  (mmio_read_data),
        .imem_addr       (imem_addr),
        .dmem_addr       (dmem_addr),
        .dmem_write_data (dmem_write_data),
        .dmem_we         (dmem_we_req)
    );

    AddressDecoder u_dec (
        .addr      (dmem_addr),
        .mem_write (dmem_we_req),
        .mem_read  (1'b1),
        .dmem_we   (dmem_we),
        .dmem_re   (dmem_re),
        .led_we    (led_we),
        .sw_re     (sw_re)
    );

    DataMemory u_dmem (
        .clk        (clk_cpu),
        .MemWrite   (dmem_we),
        .MemRead    (dmem_re),
        .address    (dmem_addr),
        .write_data (dmem_write_data),
        .read_data  (dmem_read_data)
    );

    LedPeripheral u_led (
        .clk         (clk_cpu),
        .rst         (r2),
        .writeEnable (led_we),
        .writeData   (dmem_write_data),
        .leds        (led)
    );

    SwitchPeripheral u_sw (
        .readEnable (sw_re),
        .switches   (sw),
        .readData   (sw_read_data)
    );

    always @(*) begin
        case (dmem_addr[9:8])
            2'b00, 2'b01: mmio_read_data = dmem_read_data;
            2'b11:        mmio_read_data = sw_read_data;
            default:      mmio_read_data = 32'd0;
        endcase
    end
endmodule
.text
.globl main

main:
    addi x2, x0, 496            # 0x00: sp = 0x1F0 (stack top in DataMemory)
    addi x5, x0, 768            # 0x04: x5 = 0x300 (Switches MMIO address)
    addi x6, x0, 512            # 0x08: x6 = 0x200 (LEDs MMIO address)

poll_sw:
    lw   x10, 0(x5)             # 0x0C: Read switch input into a0 (x10)
    andi x10, x10, 15           # 0x10: [NEW INSTR 1: ANDI] Mask lower 4 bits (N = 0..15)
    beq  x10, x0, poll_sw       # 0x14: Wait while N == 0

    jal  x1, sum_to_n           # 0x18: Call sum_to_n(N), result in x10
    ori  x10, x10, 256          # 0x1C: [NEW INSTR 2: ORI]  Set bit 8 (0x100 / LD8) valid flag
    sw   x10, 0(x6)             # 0x20: Write result to LEDs
    beq  x0, x0, poll_sw        # 0x24: Loop back to poll switches

sum_to_n:
    addi x2, x2, -16            # 0x28: Allocate 16-byte stack frame
    sw   x1, 12(x2)             # 0x2C: Save ra (x1)
    sw   x8, 8(x2)              # 0x30: Save s0 (x8)
    addi x8, x0, 0              # 0x34: sum = 0
    addi x7, x0, 1              # 0x38: i = 1
    addi x11, x10, 1            # 0x3C: limit = N + 1

sum_loop:
    blt  x7, x11, sum_body      # 0x40: [NEW INSTR 3: BLT] If i < N + 1, continue loop
    beq  x0, x0, sum_done       # 0x44: Else exit loop

sum_body:
    add  x8, x8, x7             # 0x48: sum += i
    addi x7, x7, 1              # 0x4C: i++
    beq  x0, x0, sum_loop       # 0x50: Repeat loop

sum_done:
    addi x10, x8, 0             # 0x54: Return sum in a0 (x10)
    lw   x8, 8(x2)              # 0x58: Restore s0 (x8)
    lw   x1, 12(x2)             # 0x5C: Restore ra (x1)
    addi x2, x2, 16             # 0x60: Pop stack frame
    jalr x0, 0(x1)              # 0x64: Return to caller

module instruction_memory (
    input wire [31:0] addr,
    output wire [31:0] instr
);

    reg [31:0] imem [0:255];
    
    assign instr = imem[addr[9:2]];
    
    initial begin
        // Test program
        imem[0]  = 32'h00500093; // addi x1, x0, 5
        imem[1]  = 32'h00a00113; // addi x2, x0, 10
        imem[2]  = 32'h002081b3; // add x3, x1, x2       (x3 = 15)
        imem[3]  = 32'h40208233; // sub x4, x1, x2       (x4 = -5)
        imem[4]  = 32'h0020e2b3; // or x5, x1, x2        (x5 = 15)
        imem[5]  = 32'h0020f333; // and x6, x1, x2       (x6 = 0)
        imem[6]  = 32'h002093b3; // sll x7, x1, x2       (x7 = 5120)
        imem[7]  = 32'h0020c433; // xor x8, x1, x2       (x8 = 15)
        imem[8]  = 32'h00208463; // beq x1, x2, 8        (not taken)
        imem[9]  = 32'h00209463; // bne x1, x2, 8        (taken, skip to imem[11])
        imem[10] = 32'h00100493; // addi x9, x0, 1       (skipped)
        imem[11] = 32'h01000513; // addi x10, x0, 16
        imem[12] = 32'h00a02023; // sw x10, 0(x0)        (store to dmem[0])
        imem[13] = 32'h00002583; // lw x11, 0(x0)        (load from dmem[0])
        imem[14] = 32'h008000ef; // jal x1, 8            (jump to imem[16])
        imem[15] = 32'h00200613; // addi x12, x0, 2      (skipped)
        imem[16] = 32'h00300693; // addi x13, x0, 3
        
        // Fill rest with NOPs
        for (integer i = 17; i < 256; i = i + 1) begin
            imem[i] = 32'h00000013; // NOP
        end
    end

endmodule



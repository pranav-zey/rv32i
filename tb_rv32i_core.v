`timescale 1ns/1ps

module tb_rv32i_core;

    reg clk;
    reg rst;
    wire [31:0] pc;
    wire [31:0] instr;
    
    // Instantiate the processor
    rv32i_core dut (
        .clk(clk),
        .rst(rst),
        .pc_out(pc),
        .instr_out(instr)
    );
    
    // Clock generation (10ns period = 100MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    // Test stimulus
    initial begin
        // Initialize waveform dump
        $dumpfile("rv32i_core.vcd");
        $dumpvars(0, tb_rv32i_core);
        
        // Dump register file contents
        for (integer i = 0; i < 32; i = i + 1) begin
            $dumpvars(1, dut.regfile.regs[i]);
        end
        
        // Dump first few data memory locations
        for (integer i = 0; i < 16; i = i + 1) begin
            $dumpvars(1, dut.dmem.dmem[i]);
        end
        
        // Reset sequence
        rst = 1;
        #20;
        rst = 0;
        
        // Run simulation
        #500;
        
        // Display results
        $display("\n========== Simulation Results ==========");
        $display("Final PC: 0x%h", pc);
        $display("\nRegister File Contents:");
        for (integer i = 0; i < 14; i = i + 1) begin
            $display("x%0d = 0x%h (%0d)", i, dut.regfile.regs[i], $signed(dut.regfile.regs[i]));
        end
        
        $display("\nData Memory Contents:");
        $display("dmem[0] = 0x%h", dut.dmem.dmem[0]);
        
        $display("\n========================================");
        $finish;
    end
    
    // Monitor for debugging
    initial begin
        $display("\nTime\tPC\t\tInstruction\tOperation");
        $display("----\t--\t\t-----------\t---------");
        $monitor("%0t\t0x%h\t0x%h", $time, pc, instr);
    end

endmodule


`include "rv32i_defines.vh"

module rv32i_core (
    input wire clk,
    input wire rst,
    output wire [31:0] pc_out,
    output wire [31:0] instr_out
);

    // Program Counter
    reg [31:0] pc;
    wire [31:0] pc_next;
    wire [31:0] pc_plus_4 = pc + 4;
    
    // Instruction
    wire [31:0] instr;
    
    // Instruction fields
    wire [6:0] opcode = instr[6:0];
    wire [4:0] rd = instr[11:7];
    wire [2:0] funct3 = instr[14:12];
    wire [4:0] rs1 = instr[19:15];
    wire [4:0] rs2 = instr[24:20];
    wire [6:0] funct7 = instr[31:25];
    
    // Control signals
    wire reg_write, mem_read, mem_write, alu_src;
    wire [1:0] alu_op, wb_sel;
    wire is_branch, is_jal, is_jalr, branch_taken;
    
    // Data paths
    wire [31:0] rs1_data, rs2_data, imm;
    wire [31:0] alu_op1, alu_op2, alu_result;
    wire [3:0] alu_ctrl;
    wire [31:0] mem_data, wb_data;
    
    // Instruction Memory
    instruction_memory imem (
        .addr(pc),
        .instr(instr)
    );
    
    // Control Unit
    control_unit ctrl (
        .opcode(opcode),
        .funct7(funct7),
        .funct3(funct3),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_op(alu_op),
        .alu_src(alu_src),
        .wb_sel(wb_sel),
        .is_branch(is_branch),
        .is_jal(is_jal),
        .is_jalr(is_jalr)
    );
    
    // Register File
    register_file regfile (
        .clk(clk),
        .rst(rst),
        .we(reg_write),
        .rs1_addr(rs1),
        .rs2_addr(rs2),
        .rd_addr(rd),
        .rd_data(wb_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );
    
    // Immediate Generator
    immediate_gen immgen (
        .instr(instr),
        .opcode(opcode),
        .imm(imm)
    );
    
    // ALU control
    assign alu_ctrl = (alu_op == 2'b10) ? {funct7[5] & opcode[5], funct3} : 
                      (alu_op == 2'b00) ? 4'b0000 : 4'b0000;
    
    // ALU operands
    assign alu_op1 = (opcode == `OPCODE_AUIPC) ? pc : rs1_data;
    assign alu_op2 = alu_src ? imm : rs2_data;
    
    // ALU
    alu alu_unit (
        .op1(alu_op1),
        .op2(alu_op2),
        .alu_ctrl(alu_ctrl),
        .result(alu_result),
        .zero()
    );
    
    // Branch Unit
    branch_unit branch (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .funct3(funct3),
        .is_branch(is_branch),
        .branch_taken(branch_taken)
    );
    
    // Data Memory
    data_memory dmem (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .addr(alu_result),
        .write_data(rs2_data),
        .funct3(funct3),
        .read_data(mem_data)
    );
    
    // Write-back multiplexer
    assign wb_data = (wb_sel == 2'b00) ? alu_result :
                     (wb_sel == 2'b01) ? mem_data :
                     (wb_sel == 2'b10) ? pc_plus_4 :
                     imm; // wb_sel == 2'b11 for LUI
    
    // PC update logic
    assign pc_next = (is_jal) ? (pc + imm) :
                     (is_jalr) ? ((rs1_data + imm) & ~32'b1) :
                     (is_branch && branch_taken) ? (pc + imm) :
                     pc_plus_4;
    
    // PC register
    always @(posedge clk or posedge rst) begin
        if (rst)
            pc <= 32'b0;
        else
            pc <= pc_next;
    end
    
    assign pc_out = pc;
    assign instr_out = instr;

endmodule


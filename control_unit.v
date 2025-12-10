module control_unit (
    input wire [6:0] opcode,
    input wire [6:0] funct7,
    input wire [2:0] funct3,
    output reg reg_write,
    output reg mem_read,
    output reg mem_write,
    output reg [1:0] alu_op,
    output reg alu_src,
    output reg [1:0] wb_sel,
    output reg is_branch,
    output reg is_jal,
    output reg is_jalr
);

    always @(*) begin
        // Default values
        reg_write = 0;
        mem_read = 0;
        mem_write = 0;
        alu_op = 2'b00;
        alu_src = 0;
        wb_sel = 2'b00;
        is_branch = 0;
        is_jal = 0;
        is_jalr = 0;
        
        case (opcode)
            `OPCODE_RTYPE: begin
                reg_write = 1;
                alu_op = 2'b10;
                wb_sel = 2'b00; // ALU result
            end
            `OPCODE_ITYPE: begin
                reg_write = 1;
                alu_src = 1; // Immediate
                alu_op = 2'b10;
                wb_sel = 2'b00; // ALU result
            end
            `OPCODE_LOAD: begin
                reg_write = 1;
                mem_read = 1;
                alu_src = 1; // Immediate
                alu_op = 2'b00; // ADD
                wb_sel = 2'b01; // Memory data
            end
            `OPCODE_STORE: begin
                mem_write = 1;
                alu_src = 1; // Immediate
                alu_op = 2'b00; // ADD
            end
            `OPCODE_BRANCH: begin
                is_branch = 1;
                alu_op = 2'b01; // Branch
            end
            `OPCODE_JAL: begin
                reg_write = 1;
                is_jal = 1;
                wb_sel = 2'b10; // PC+4
            end
            `OPCODE_JALR: begin
                reg_write = 1;
                is_jalr = 1;
                alu_src = 1; // Immediate
                wb_sel = 2'b10; // PC+4
            end
            `OPCODE_LUI: begin
                reg_write = 1;
                wb_sel = 2'b11; // Immediate (U-type)
            end
            `OPCODE_AUIPC: begin
                reg_write = 1;
                wb_sel = 2'b00; // ALU result (PC + imm)
            end
        endcase
    end

endmodule


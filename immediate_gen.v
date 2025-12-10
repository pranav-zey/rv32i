module immediate_gen (
    input wire [31:0] instr,
    input wire [6:0] opcode,
    output reg [31:0] imm
);

    always @(*) begin
        case (opcode)
            `OPCODE_ITYPE, `OPCODE_LOAD, `OPCODE_JALR:
                imm = {{20{instr[31]}}, instr[31:20]}; // I-type
            `OPCODE_STORE:
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]}; // S-type
            `OPCODE_BRANCH:
                imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0}; // B-type
            `OPCODE_LUI, `OPCODE_AUIPC:
                imm = {instr[31:12], 12'b0}; // U-type
            `OPCODE_JAL:
                imm = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0}; // J-type
            default:
                imm = 32'b0;
        endcase
    end

endmodule


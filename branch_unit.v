module branch_unit (
    input wire [31:0] rs1_data,
    input wire [31:0] rs2_data,
    input wire [2:0] funct3,
    input wire is_branch,
    output reg branch_taken
);

    always @(*) begin
        if (is_branch) begin
            case (funct3)
                `FUNCT3_BEQ:  branch_taken = (rs1_data == rs2_data);
                `FUNCT3_BNE:  branch_taken = (rs1_data != rs2_data);
                `FUNCT3_BLT:  branch_taken = ($signed(rs1_data) < $signed(rs2_data));
                `FUNCT3_BGE:  branch_taken = ($signed(rs1_data) >= $signed(rs2_data));
                `FUNCT3_BLTU: branch_taken = (rs1_data < rs2_data);
                `FUNCT3_BGEU: branch_taken = (rs1_data >= rs2_data);
                default: branch_taken = 0;
            endcase
        end else begin
            branch_taken = 0;
        end
    end

endmodule



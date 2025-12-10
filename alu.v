module alu (
    input wire [31:0] op1,
    input wire [31:0] op2,
    input wire [3:0] alu_ctrl,
    output reg [31:0] result,
    output wire zero
);

    wire [31:0] add_sub_result = alu_ctrl[3] ? (op1 - op2) : (op1 + op2);
    
    always @(*) begin
        case (alu_ctrl[2:0])
            3'b000: result = add_sub_result;              // ADD/SUB
            3'b001: result = op1 << op2[4:0];             // SLL
            3'b010: result = ($signed(op1) < $signed(op2)) ? 1 : 0; // SLT
            3'b011: result = (op1 < op2) ? 1 : 0;         // SLTU
            3'b100: result = op1 ^ op2;                   // XOR
            3'b101: result = alu_ctrl[3] ? ($signed(op1) >>> op2[4:0]) : (op1 >> op2[4:0]); // SRL/SRA
            3'b110: result = op1 | op2;                   // OR
            3'b111: result = op1 & op2;                   // AND
        endcase
    end
    
    assign zero = (result == 0);

endmodule












































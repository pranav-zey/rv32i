module data_memory (
    input wire clk,
    input wire mem_read,
    input wire mem_write,
    input wire [31:0] addr,
    input wire [31:0] write_data,
    input wire [2:0] funct3,
    output reg [31:0] read_data
);

    reg [31:0] dmem [0:255];
    wire [31:0] mem_addr = addr[9:2];
    wire [31:0] raw_data = dmem[mem_addr];
    
    // Load operations
    always @(*) begin
        if (mem_read) begin
            case (funct3)
                `FUNCT3_LB:  read_data = {{24{raw_data[7]}}, raw_data[7:0]};
                `FUNCT3_LH:  read_data = {{16{raw_data[15]}}, raw_data[15:0]};
                `FUNCT3_LW:  read_data = raw_data;
                `FUNCT3_LBU: read_data = {24'b0, raw_data[7:0]};
                `FUNCT3_LHU: read_data = {16'b0, raw_data[15:0]};
                default:     read_data = raw_data;
            endcase
        end else begin
            read_data = 32'b0;
        end
    end
    
    // Store operations
    always @(posedge clk) begin
        if (mem_write) begin
            case (funct3)
                `FUNCT3_SB: dmem[mem_addr][7:0]  <= write_data[7:0];
                `FUNCT3_SH: dmem[mem_addr][15:0] <= write_data[15:0];
                `FUNCT3_SW: dmem[mem_addr]       <= write_data;
            endcase
        end
    end
    
    initial begin
        for (integer i = 0; i < 256; i = i + 1) begin
            dmem[i] = 32'b0;
        end
    end

endmodule


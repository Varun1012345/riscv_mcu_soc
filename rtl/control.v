module control(
    input [6:0] opcode,
    input [2:0] funct3,
    input bit30,
    output reg reg_write,
    output reg alu_src,
    output reg [3:0] alu_op
);
always @(*) begin
    case(opcode)
        7'b0110011: begin // R-type
            reg_write = 1;
            alu_src = 0;
            alu_op = {bit30, funct3}; // ALU operation determined by funct3 and bit30
        end
        7'b0010011: begin // I-type (immediate)
            reg_write = 1;
            alu_src = 1;
            alu_op = (funct3 == 3'b101) ? {bit30, funct3} : {1'b0, funct3}; // ALU operation determined by funct3
        end
        default: begin
            reg_write = 0;
            alu_src = 0;
            alu_op = 4'b0000; // Default ALU operation
        end
endcase
end
endmodule
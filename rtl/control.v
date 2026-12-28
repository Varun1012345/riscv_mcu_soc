module control (
    input      [6:0] opcode,
    input      [2:0] funct3,
    input            bit30,
    output reg       reg_write,
    output reg       alu_src,
    output reg [3:0] alu_op,
    output reg       mem_write,
    output reg       mem_to_reg
);
    always @(*) begin
        // safe values first
        reg_write  = 0;
        alu_src    = 0;
        alu_op     = 4'b0000;
        mem_write  = 0;
        mem_to_reg = 0;

        case (opcode)
            7'b0110011: begin               // R-type
                reg_write = 1;
                alu_op    = {bit30, funct3};
            end
            7'b0010011: begin               // I-type ALU
                reg_write = 1;
                alu_src   = 1;
                alu_op    = (funct3 == 3'b101) ? {bit30, funct3} : {1'b0, funct3};
            end
            7'b0000011: begin               // lw: rd = memory[rs1 + imm]
                reg_write  = 1;
                alu_src    = 1;             // ALU adds rs1 + imm
                mem_to_reg = 1;             // write the memory value, not the ALU result
            end
            7'b0100011: begin               // sw: memory[rs1 + imm] = rs2
                alu_src   = 1;
                mem_write = 1;              // no register write
            end
        endcase
    end
endmodule
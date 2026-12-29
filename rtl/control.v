module control (
    input      [6:0] opcode,
    input      [2:0] funct3,
    input            bit30,
    output reg       reg_write,
    output reg       alu_src,     // ALU b: 0 = rs2, 1 = imm
    output reg       alu_a_src,   // ALU a: 0 = rs1, 1 = PC (auipc)
    output reg [3:0] alu_op,
    output reg       mem_write,
    output reg [1:0] wb_sel,      // rd gets: 00 ALU, 01 memory, 10 PC+4, 11 imm
    output reg       branch,
    output reg       jump,        // jal
    output reg       jalr
);
    always @(*) begin
        // safe values first
        reg_write = 0; alu_src = 0; alu_a_src = 0; alu_op = 4'b0000;
        mem_write = 0; wb_sel = 2'b00; branch = 0; jump = 0; jalr = 0;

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
            7'b0000011: begin               // loads: rd = mem[rs1 + imm]
                reg_write = 1;
                alu_src   = 1;
                wb_sel    = 2'b01;
            end
            7'b0100011: begin               // stores: mem[rs1 + imm] = rs2
                alu_src   = 1;
                mem_write = 1;
            end
            7'b1100011: begin               // branches: compare rs1, rs2
                branch    = 1;
            end
            7'b1101111: begin               // jal: rd = PC+4, PC = PC + imm
                reg_write = 1;
                jump      = 1;
                wb_sel    = 2'b10;
            end
            7'b1100111: begin               // jalr: rd = PC+4, PC = (rs1 + imm) & ~1
                reg_write = 1;
                jalr      = 1;
                alu_src   = 1;              // ALU computes rs1 + imm
                wb_sel    = 2'b10;
            end
            7'b0110111: begin               // lui: rd = imm
                reg_write = 1;
                wb_sel    = 2'b11;
            end
            7'b0010111: begin               // auipc: rd = PC + imm
                reg_write = 1;
                alu_a_src = 1;
                alu_src   = 1;
            end
        endcase
    end
endmodule
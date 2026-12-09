`default_nettype none
module cpu(
    input wire clk,
    input wire rst
    );

    wire [31:0] pc_out;
    wire [31:0] pc_plus4;
    wire [31:0] instr;
    wire [31:0] rd1;
    wire [31:0] rd2;
    wire [31:0] alu_result;
    wire [31:0] imm;
    wire [31:0] alu_b;
    wire reg_write;
    wire alu_src;
    wire [3:0]alu_op;

    
    assign pc_plus4 = pc_out + 4;
    assign alu_b = alu_src ? imm : rd2;
    pc u_pc(
        .clk(clk),
        .reset(rst),
        .next_pc(pc_plus4),
        .pc_out(pc_out)
    );

    imem u_imem(
        .addr(pc_out),
        .instr(instr)
    );

        imm_gen u_imm(
        .instr(instr),
        .imm(imm)
    );

    control u_ctrl(
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .bit30(instr[30]),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .alu_op(alu_op)
    );

    regfile u_regfile(
        .clk(clk),
        .we(reg_write), 
        .rs1(instr[19:15]),
        .rs2(instr[24:20]),
        .rd(instr[11:7]),
        .wd(alu_result), 
        .rd1(rd1),
        .rd2(rd2)
    );

    alu u_alu(
        .a(rd1),
        .b(alu_b),
        .alu_op(alu_op), 
        .result(alu_result)
    );
endmodule
`default_nettype wire
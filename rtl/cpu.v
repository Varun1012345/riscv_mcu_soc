`default_nettype none
module cpu (
    input wire clk,
    input wire rst
);
    wire [31:0] pc_out, pc_plus4, pc_target, next_pc, instr;
    wire [31:0] rd1, rd2, imm, alu_a, alu_b, alu_result, mem_rd;
    reg  [31:0] wb_data;
    wire        reg_write, alu_src, alu_a_src, mem_write;
    wire        branch, jump, jalr, take;
    wire [1:0]  wb_sel;
    wire [3:0]  alu_op;

    // ---------------- next PC ----------------
    assign pc_plus4  = pc_out + 4;
    assign pc_target = pc_out + imm;              // branches and jal
    assign next_pc   = jalr                      ? {alu_result[31:1], 1'b0} :  // (rs1 + imm) & ~1
                       (jump | (branch & take))  ? pc_target :
                                                   pc_plus4;

    // ---------------- ALU inputs ----------------
    assign alu_a = alu_a_src ? pc_out : rd1;      // PC for auipc
    assign alu_b = alu_src   ? imm    : rd2;

    // ---------------- write-back ----------------
    always @(*) begin
        case (wb_sel)
            2'b01:   wb_data = mem_rd;            // loads
            2'b10:   wb_data = pc_plus4;          // jal, jalr (return address)
            2'b11:   wb_data = imm;               // lui
            default: wb_data = alu_result;
        endcase
    end

    pc u_pc (
        .clk(clk), .reset(rst), .next_pc(next_pc), .pc_out(pc_out)
    );

    imem u_imem (
        .addr(pc_out), .instr(instr)
    );

    imm_gen u_imm (
        .instr(instr), .imm(imm)
    );

    control u_ctrl (
        .opcode(instr[6:0]), .funct3(instr[14:12]), .bit30(instr[30]),
        .reg_write(reg_write), .alu_src(alu_src), .alu_a_src(alu_a_src),
        .alu_op(alu_op), .mem_write(mem_write), .wb_sel(wb_sel),
        .branch(branch), .jump(jump), .jalr(jalr)
    );

    regfile u_regfile (
        .clk(clk), .we(reg_write),
        .rs1(instr[19:15]), .rs2(instr[24:20]), .rd(instr[11:7]),
        .wd(wb_data), .rd1(rd1), .rd2(rd2)
    );

    alu u_alu (
        .a(alu_a), .b(alu_b), .alu_op(alu_op), .result(alu_result)
    );

    branch_cmp u_br (
        .a(rd1), .b(rd2), .funct3(instr[14:12]), .take(take)
    );

    dmem u_dmem (
        .clk(clk), .we(mem_write), .funct3(instr[14:12]),
        .addr(alu_result), .wd(rd2), .rd(mem_rd)
    );
endmodule
`default_nettype wire
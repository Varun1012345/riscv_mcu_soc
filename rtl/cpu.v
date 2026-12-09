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
    
    assign pc_plus4 = pc_out + 4;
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

    regfile u_regfile(
        .clk(clk),
        .we(1'b1), 
        .rs1(instr[19:15]),
        .rs2(instr[24:20]),
        .rd(instr[11:7]),
        .wd(alu_result), 
        .rd1(rd1),
        .rd2(rd2)
    );

    alu u_alu(
        .a(rd1),
        .b(rd2),
        .alu_op({instr[30], instr[14:12]}), 
        .result(alu_result)
    );
endmodule
`default_nettype none
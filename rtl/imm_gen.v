module imm_gen (
    input      [31:0] instr,
    output reg [31:0] imm
);
    always @(*) begin
        case (instr[6:0])
            // S-type (sw): offset is split into bits 31:25 and 11:7
            7'b0100011: imm = { {20{instr[31]}}, instr[31:25], instr[11:7] };
            // I-type (addi, lw, ...): offset is bits 31:20
            default:    imm = { {20{instr[31]}}, instr[31:20] };
        endcase
    end
endmodule
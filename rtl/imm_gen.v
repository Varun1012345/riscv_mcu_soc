module imm_gen (
    input      [31:0] instr,
    output reg [31:0] imm
);
    always @(*) begin
        case (instr[6:0])
            7'b0100011: // S-type (stores)
                imm = { {20{instr[31]}}, instr[31:25], instr[11:7] };
            7'b1100011: // B-type (branches): offset in multiples of 2
                imm = { {19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0 };
            7'b0110111, 7'b0010111: // U-type (lui, auipc): upper 20 bits
                imm = { instr[31:12], 12'b0 };
            7'b1101111: // J-type (jal): offset in multiples of 2
                imm = { {11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0 };
            default:    // I-type (ALU immediates, loads, jalr)
                imm = { {20{instr[31]}}, instr[31:20] };
        endcase
    end
endmodule
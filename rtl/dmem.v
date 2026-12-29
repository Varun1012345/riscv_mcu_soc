module dmem (
    input             clk,
    input             we,
    input      [2:0]  funct3,   // size: 000 byte, 001 half, 010 word, 100 byte unsigned, 101 half unsigned
    input      [31:0] addr,
    input      [31:0] wd,
    output reg [31:0] rd
);
    reg [31:0] mem [0:255];

    wire [7:0] word = addr[9:2];   // which 32-bit word
    wire [1:0] off  = addr[1:0];   // which byte inside that word

    // ---------------- store ----------------
    // Copy the data into every lane it could go to...
    wire [31:0] wdata = (funct3[1:0] == 2'b00) ? {4{wd[7:0]}}  :   // sb
                        (funct3[1:0] == 2'b01) ? {2{wd[15:0]}} :   // sh
                                                  wd;               // sw

    // ...and enable only the bytes that should change (byte enables)
    reg [3:0] be;
    always @(*) begin
        case (funct3[1:0])
            2'b00:   be = 4'b0001 << off;                 // sb: one byte
            2'b01:   be = off[1] ? 4'b1100 : 4'b0011;     // sh: lower or upper half
            default: be = 4'b1111;                        // sw: all four bytes
        endcase
    end

    always @(posedge clk) begin
        if (we) begin
            if (be[0]) mem[word][7:0]   <= wdata[7:0];
            if (be[1]) mem[word][15:8]  <= wdata[15:8];
            if (be[2]) mem[word][23:16] <= wdata[23:16];
            if (be[3]) mem[word][31:24] <= wdata[31:24];
        end
    end

    // ---------------- load ----------------
    // Move the wanted byte or halfword down to bits [7:0] / [15:0]...
    wire [31:0] shifted = mem[word] >> {off, 3'b000};     // shift by 8 * off

    // ...then sign-extend or zero-fill
    always @(*) begin
        case (funct3)
            3'b000:  rd = { {24{shifted[7]}},  shifted[7:0]  };   // lb
            3'b100:  rd = { 24'b0,             shifted[7:0]  };   // lbu
            3'b001:  rd = { {16{shifted[15]}}, shifted[15:0] };   // lh
            3'b101:  rd = { 16'b0,             shifted[15:0] };   // lhu
            default: rd = mem[word];                              // lw
        endcase
    end
    // Note: misaligned accesses (lw not at a multiple of 4, lh at an odd
    // address) are not supported. Compilers don't generate them normally.
endmodule
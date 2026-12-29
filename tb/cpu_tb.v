`timescale 1ns/1ps
module cpu_tb;
    reg clk, rst;
    integer errors;

    cpu dut (.clk(clk), .rst(rst));

    initial clk = 0;
    always #5 clk = ~clk;

    task check(input [4:0] r, input [31:0] expected);
        begin
            if (dut.u_regfile.regs[r] !== expected) begin
                $display("FAIL x%0d = %h, expected %h", r, dut.u_regfile.regs[r], expected);
                errors = errors + 1;
            end else
                $display("ok   x%0d = %h", r, dut.u_regfile.regs[r]);
        end
    endtask

    task check_mem(input [7:0] word, input [31:0] expected);
        begin
            if (dut.u_dmem.mem[word] !== expected) begin
                $display("FAIL mem[%0d] = %h, expected %h", word, dut.u_dmem.mem[word], expected);
                errors = errors + 1;
            end else
                $display("ok   mem[%0d] = %h", word, dut.u_dmem.mem[word]);
        end
    endtask

    initial begin
        errors = 0;
        rst = 1;
        @(posedge clk); #1 rst = 0;

        // ---------- Part 1: the first 44 instructions (steps 1-4) ----------
        repeat (44) @(posedge clk);
        #1;
        $display("--- steps 1-4 ---");
        check(1,  32'd10);         check(2,  32'd3);
        check(3,  32'd13);         check(4,  32'd7);
        check(5,  32'hFFFFFFFD);   check(6,  32'd1);
        check(7,  32'hFFFFFFFE);   check(8,  32'd15);
        check(9,  32'd2);          check(10, 32'd1024);
        check(11, 32'd0);          check(12, 32'd100);
        check(13, 32'd10);         check(14, 32'd7);
        check(15, 32'hFFFFFFFD);   check(16, 32'd13);
        check(17, 32'd1024);       check(18, 32'hFFFFFF81);
        check(19, 32'h00000052);   check(20, 32'hFFFFFFFF);
        check(21, 32'h00000234);   check(22, 32'hFFFFFF81);
        check(23, 32'h00000081);   check(24, 32'h00000052);
        check(25, 32'h00000052);   check(26, 32'hFFFFFF81);
        check(27, 32'hFFFFFFFF);   check(28, 32'h0000FFFF);
        check(29, 32'h00000234);   check(30, 32'h52815281);
        check(31, 32'h00005207);
        check_mem(0,  32'h0000000A);  check_mem(1,  32'h00005207);
        check_mem(24, 32'hFFFFFFFD);  check_mem(10, 32'h0000000D);
        check_mem(27, 32'h00000400);  check_mem(50, 32'h52815281);
        check_mem(51, 32'h0234FFFF);

        // ---------- Part 2: branches, jumps, lui, auipc (steps 5-6) ----------
        repeat (60) @(posedge clk);      // enough to reach the DONE loop
        #1;
        $display("--- steps 5-6 ---");
        check(1,  32'd5);
        check(2,  32'hFFFFFFFD);
        check(3,  32'd15);           // loop: 5+4+3+2+1
        check(4,  32'd0);            // no branch went the wrong way
        check(5,  32'd0);            // loop counter ended at 0
        check(6,  32'h000000F8);     // jal return address
        check(7,  32'd42);           // FUNC ran
        check(8,  32'd77);           // jalr returned
        check(9,  32'h12345000);     // lui
        check(10, 32'h00001100);     // auipc at 0x100: 0x100 + 0x1000
        check(11, 32'hDEADBEEF);     // lui + addi
        check(12, 32'h0000010C);     // auipc x12, 0
        check(13, 32'h00000114);     // jalr return address
        if (dut.pc_out !== 32'h0000012C) begin
            $display("FAIL pc = %h, expected 0000012c (DONE)", dut.pc_out);
            errors = errors + 1;
        end else
            $display("ok   pc = %h (stopped at DONE)", dut.pc_out);

        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
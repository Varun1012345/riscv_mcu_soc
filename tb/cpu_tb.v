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
        repeat (23) @(posedge clk);
        #1;

        // step 1-2 results
        check(1,  32'd10);
        check(2,  32'd3);
        check(3,  32'd13);
        check(4,  32'd7);
        check(5,  32'hFFFFFFFD);
        check(6,  32'd1);
        check(7,  32'hFFFFFFFE);
        check(8,  32'd15);        // also proves sw did not write x8
        check(9,  32'd2);
        check(10, 32'd1024);
        check(11, 32'd0);
        check(12, 32'd100);

        // stores landed at the right addresses (word = address / 4)
        check_mem(0,  32'd10);           // address 0
        check_mem(1,  32'd7);            // address 4
        check_mem(24, 32'hFFFFFFFD);     // address 96 = 100 - 4
        check_mem(10, 32'd13);           // address 40
        check_mem(27, 32'd1024);         // address 108 = 100 + 8

        // loads read them back
        check(13, 32'd10);
        check(14, 32'd7);
        check(15, 32'hFFFFFFFD);
        check(16, 32'd13);
        check(17, 32'd1024);

        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
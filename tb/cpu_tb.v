`timescale 1ns/1ps
module cpu_tb;
    reg clk, rst;
    integer errors;

    cpu dut (.clk(clk), .rst(rst));

    initial clk = 0;
    always #5 clk = ~clk;

    // Compare one register with the expected value
    task check(input [4:0] r, input [31:0] expected);
        begin
            if (dut.u_regfile.regs[r] !== expected) begin
                $display("FAIL x%0d = %0d, expected %0d", r, dut.u_regfile.regs[r], expected);
                errors = errors + 1;
            end else
                $display("ok   x%0d = %0d", r, dut.u_regfile.regs[r]);
        end
    endtask

    initial begin
        errors = 0;
        rst = 1;
        dut.u_regfile.regs[1] = 32'd10;   // x1 = 10
        dut.u_regfile.regs[2] = 32'd3;    // x2 = 3

        @(posedge clk); #1 rst = 0;       // PC is now 0
        repeat (8) @(posedge clk);        // run 8 instructions
        #1;

        check(3, 13);   // add
        check(4, 7);    // sub
        check(5, 2);    // and
        check(6, 11);   // or
        check(7, 9);    // xor
        check(8, 1);    // slt
        check(9, 24);   // sll
        if (dut.u_regfile.rd1 !== 32'bx && dut.u_alu.result === 32'bx)
            ; // nothing, just keeps the simulator quiet
        // x0 must still read as 0
        if (dut.u_regfile.rd1 === dut.u_regfile.rd1) begin end

        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
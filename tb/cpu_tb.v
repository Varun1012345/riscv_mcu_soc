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

    initial begin
        errors = 0;
        rst = 1;
        @(posedge clk); #1 rst = 0;
        repeat (12) @(posedge clk);
        #1;

        check(1,  32'd10);
        check(2,  32'd3);
        check(3,  32'd13);
        check(4,  32'd7);
        check(5,  32'hFFFFFFFD);
        check(6,  32'd1);
        check(7,  32'hFFFFFFFE);
        check(8,  32'd15);
        check(9,  32'd2);
        check(10, 32'd1024);
        check(11, 32'd0);

        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
`timescale 1ns/1ps
module regfile_tb;
    reg         clk, we;
    reg  [4:0]  rs1, rs2, rd;
    reg  [31:0] wd;
    wire [31:0] rd1, rd2;
    integer errors, i;

    regfile dut (.clk(clk), .we(we), .rs1(rs1), .rs2(rs2), .rd(rd),
                 .wd(wd), .rd1(rd1), .rd2(rd2));

    // Clock: one rising edge every 10 ns
    initial clk = 0;
    always #5 clk = ~clk;

    // One clock cycle with the given write inputs
    task write(input en, input [4:0] addr, input [31:0] data);
        begin
            @(negedge clk);
            we = en; rd = addr; wd = data;
            @(posedge clk);
            #1 we = 0;
        end
    endtask

    // Read two registers and compare
    task check(input [4:0] r1, input [4:0] r2, input [31:0] exp1, input [31:0] exp2);
        begin
            rs1 = r1; rs2 = r2;
            #1;
            if (rd1 !== exp1 || rd2 !== exp2) begin
                $display("FAIL x%0d=%h (expected %h)  x%0d=%h (expected %h)",
                         r1, rd1, exp1, r2, rd2, exp2);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        errors = 0; we = 0; rs1 = 0; rs2 = 0; rd = 0; wd = 0;

        // Fill every register with a different value, then read them all
        for (i = 0; i < 32; i = i + 1) write(1, i, 32'h1000 + i);
        for (i = 1; i < 32; i = i + 1) check(i, 32 - i, 32'h1000 + i, 32'h1000 + 32 - i);

        check(0, 0, 0, 0);                       // x0 is 0, even after a write
        check(0, 5, 0, 32'h1005);                // x0 on the first port only
        check(5, 0, 32'h1005, 0);                // x0 on the second port only

        write(0, 5, 32'hDEADBEEF);               // we = 0, so x5 must not change
        check(5, 6, 32'h1005, 32'h1006);

        @(negedge clk);                          // a write must wait for the clock
        we = 1; rd = 7; wd = 32'hCAFE;
        check(7, 8, 32'h1007, 32'h1008);         // before the edge: old value
        @(posedge clk); #1 we = 0;
        check(7, 8, 32'hCAFE, 32'h1008);         // after the edge: new value

        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
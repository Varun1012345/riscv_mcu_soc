`timescale 1ns/1ps
module alu_simple_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_op;
    wire [31:0] result;
    integer errors;

    // Connect the ALU
    alu dut (.a(a), .b(b), .alu_op(alu_op), .result(result));

    // Set the inputs, wait, compare with the expected answer
    task check(input [3:0] op, input [31:0] x, input [31:0] y, input [31:0] expected);
        begin
            alu_op = op;
            a = x;
            b = y;
            #10;
            if (result === expected)
                $display("ok   op=%b a=%h b=%h result=%h", op, x, y, result);
            else begin
                $display("FAIL op=%b a=%h b=%h got=%h expected=%h", op, x, y, result, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        errors = 0;

        //    op       a             b             expected
        check(4'b0000, 32'd5,        32'd3,        32'd8);         // ADD
        check(4'b0000, 32'hFFFFFFFF, 32'd1,        32'd0);         // ADD wraps to 0
        check(4'b1000, 32'd5,        32'd3,        32'd2);         // SUB
        check(4'b1000, 32'd3,        32'd5,        32'hFFFFFFFE);  // SUB gives -2
        check(4'b0111, 32'hC,        32'hA,        32'h8);         // AND
        check(4'b0110, 32'hC,        32'hA,        32'hE);         // OR
        check(4'b0100, 32'hC,        32'hA,        32'h6);         // XOR
        check(4'b0001, 32'd3,        32'd2,        32'd12);        // SLL
        check(4'b0001, 32'd1,        32'd33,       32'd2);         // SLL uses only b[4:0]
        check(4'b0101, 32'h80000000, 32'd8,        32'h00800000);  // SRL fills with 0
        check(4'b1101, 32'h80000000, 32'd8,        32'hFF800000);  // SRA copies the sign
        check(4'b0010, 32'hFFFFFFFE, 32'd5,        32'd1);         // SLT:  -2 < 5 is true
        check(4'b0010, 32'd5,        32'hFFFFFFFE, 32'd0);         // SLT:  5 < -2 is false
        check(4'b0011, 32'hFFFFFFFE, 32'd5,        32'd0);         // SLTU: huge < 5 is false
        check(4'b0011, 32'd1,        32'd2,        32'd1);         // SLTU: 1 < 2 is true

        if (errors == 0)
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
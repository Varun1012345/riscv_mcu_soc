`timescale 1ns/1ps
module pc_tb;
    reg         clk, reset;
    reg  [31:0] next_pc;
    wire [31:0] pc_out;
    integer errors;

    pc dut (.clk(clk), .reset(reset), .next_pc(next_pc), .pc_out(pc_out));

    initial clk = 0;
    always #5 clk = ~clk;          // rising edge every 10 ns

    // Set the inputs, wait for one rising edge, then compare
    task step(input rst, input [31:0] nxt, input [31:0] expected);
        begin
            @(negedge clk);
            reset = rst; next_pc = nxt;
            @(posedge clk); #1;
            if (pc_out !== expected) begin
                $display("FAIL reset=%b next_pc=%h got=%h expected=%h",
                         rst, nxt, pc_out, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        errors = 0;
        step(1, 32'h1234, 32'h0);         // reset wins over next_pc
        step(0, 32'h4,    32'h4);         // normal step
        step(0, 32'h8,    32'h8);
        step(0, 32'h100,  32'h100);       // a jump to another address
        step(1, 32'h104,  32'h0);         // reset in the middle of a program
        step(0, 32'hFFFFFFFC, 32'hFFFFFFFC);  // full 32-bit value

        // The PC must not change between clock edges
        @(negedge clk);
        next_pc = 32'hABCD;
        #2;
        if (pc_out !== 32'hFFFFFFFC) begin
            $display("FAIL pc_out changed before the clock edge");
            errors = errors + 1;
        end

        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
`timescale 1ns/1ps

module tb_alu;

    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    alu uut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    initial begin
        $dumpfile("sim/alu.vcd");
        $dumpvars(0, tb_alu);
    end

    task check;
        input [31:0] got, expected;
        input [7:0]  label;
        begin
            if (got !== expected)
                $display("FAIL test%0d: got %0d, expected %0d", label, got, expected);
            else
                $display("PASS test%0d", label);
        end
    endtask

    initial begin
        // ADD
        a=32'd10;  b=32'd5;   alu_ctrl=4'b0000; #10; check(result, 32'd15,  1);
        // SUB
        a=32'd10;  b=32'd5;   alu_ctrl=4'b0001; #10; check(result, 32'd5,   2);
        // AND
        a=32'hFF;  b=32'h0F;  alu_ctrl=4'b0010; #10; check(result, 32'h0F,  3);
        // OR
        a=32'hF0;  b=32'h0F;  alu_ctrl=4'b0011; #10; check(result, 32'hFF,  4);
        // XOR
        a=32'hFF;  b=32'hFF;  alu_ctrl=4'b0100; #10; check(result, 32'h00,  5);
        // SLL
        a=32'd1;   b=32'd4;   alu_ctrl=4'b0101; #10; check(result, 32'd16,  6);
        // SRL
        a=32'd16;  b=32'd2;   alu_ctrl=4'b0110; #10; check(result, 32'd4,   7);
        // SLT — true case
        a=32'd3;   b=32'd7;   alu_ctrl=4'b0111; #10; check(result, 32'd1,   8);
        // SLT — false case
        a=32'd7;   b=32'd3;   alu_ctrl=4'b0111; #10; check(result, 32'd0,   9);
        // SLT — signed: -1 < 1
        a=32'hFFFFFFFF; b=32'd1; alu_ctrl=4'b0111; #10; check(result, 32'd1, 10);
        // zero flag: SUB equal values
        a=32'd5;   b=32'd5;   alu_ctrl=4'b0001; #10;
        if (zero !== 1) $display("FAIL test11: zero flag not set");
        else            $display("PASS test11");
        // zero flag: SUB unequal
        a=32'd5;   b=32'd3;   alu_ctrl=4'b0001; #10;
        if (zero !== 0) $display("FAIL test12: zero flag wrongly set");
        else            $display("PASS test12");
        // LUI passthrough
        a=32'd0; b=32'hABCD0000; alu_ctrl=4'b1000; #10; check(result, 32'hABCD0000, 13);

        $display("--- ALU tests done ---");
        $finish;
    end

endmodule
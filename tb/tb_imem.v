`timescale 1ns/1ps

module tb_imem;

    reg  [31:0] addr;
    wire [31:0] instr;

    imem uut (.addr(addr), .instr(instr));

    initial begin
        $dumpfile("sim/imem.vcd");
        $dumpvars(0, tb_imem);
    end

    task check;
        input [31:0] got, expected;
        input [7:0]  label;
        begin
            if (got !== expected)
                $display("FAIL test%0d: got %h, expected %h", label, got, expected);
            else
                $display("PASS test%0d", label);
        end
    endtask

    initial begin
        // word 0 — addi x1, x0, 5
        addr = 32'h0; #10;
        check(instr, 32'h00500093, 1);

        // word 1 — addi x2, x0, 6
        addr = 32'h4; #10;
        check(instr, 32'h00600113, 2);

        // word 2 — add x3, x1, x2
        addr = 32'h8; #10;
        check(instr, 32'h002081B3, 3);

        // word 3 — sw x3, 4(x2)
        addr = 32'hC; #10;
        check(instr, 32'h00312223, 4);

        // word 4 — lw x5, 4(x2)
        addr = 32'h10; #10;
        check(instr, 32'h00412283, 5);

        $display("--- imem tests done ---");
        $finish;
    end

endmodule
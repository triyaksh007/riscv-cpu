`timescale 1ns/1ps

module tb_immgen;

    reg  [31:0] instr;
    wire [31:0] imm;

    immgen uut (.instr(instr), .imm(imm));

    initial begin
        $dumpfile("sim/immgen.vcd");
        $dumpvars(0, tb_immgen);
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
        // I-type: addi x1, x0, 5 → imm = 5
        instr = 32'h00500093; #10;
        check(imm, 32'd5, 1);

        // I-type: addi x2, x0, -1 → imm = -1 (sign extended)
        instr = 32'hFFF00113; #10;
        check(imm, 32'hFFFFFFFF, 2);

        // I-type: lw x5, 4(x2) → imm = 4
        instr = 32'h00412283; #10;
        check(imm, 32'd4, 3);

        // S-type: sw x3, 4(x2) → imm = 4
        instr = 32'h00312223; #10;
        check(imm, 32'd4, 4);

        // B-type: beq x1, x2, 8 → imm = 8
        instr = 32'h00208463; #10;
        check(imm, 32'd8, 5);

        // U-type: lui x1, 1 → imm = 0x00001000
        instr = 32'h000010B7; #10;
        check(imm, 32'h00001000, 6);

        // J-type: jal x1, 8 → imm = 8
        instr = 32'h008000EF; #10;
        check(imm, 32'd8, 7);

        $display("--- immgen tests done ---");
        $finish;
    end

endmodule
`timescale 1ns/1ps

module tb_alu_ctrl;

    reg  [1:0] alu_op;
    reg  [2:0] funct3;
    reg        funct7_5;
    wire [3:0] alu_ctrl;

    alu_ctrl uut (.alu_op(alu_op), .funct3(funct3),
                  .funct7_5(funct7_5), .alu_ctrl(alu_ctrl));

    task check;
        input [3:0] got, expected;
        input [7:0] label;
        begin
            if (got !== expected)
                $display("FAIL test%0d: got %b, expected %b", label, got, expected);
            else
                $display("PASS test%0d", label);
        end
    endtask

    initial begin
        $dumpfile("sim/alu_ctrl.vcd");
        $dumpvars(0, tb_alu_ctrl);

        // load/store → ADD
        alu_op=2'b00; funct3=3'b000; funct7_5=0; #10;
        check(alu_ctrl, 4'b0000, 1);

        // branch → SUB
        alu_op=2'b01; funct3=3'b000; funct7_5=0; #10;
        check(alu_ctrl, 4'b0001, 2);

        // lui → passthrough
        alu_op=2'b11; funct3=3'b000; funct7_5=0; #10;
        check(alu_ctrl, 4'b1000, 3);

        // R-type ADD (funct7_5=0)
        alu_op=2'b10; funct3=3'b000; funct7_5=0; #10;
        check(alu_ctrl, 4'b0000, 4);

        // R-type SUB (funct7_5=1)
        alu_op=2'b10; funct3=3'b000; funct7_5=1; #10;
        check(alu_ctrl, 4'b0001, 5);

        // AND
        alu_op=2'b10; funct3=3'b111; funct7_5=0; #10;
        check(alu_ctrl, 4'b0010, 6);

        // OR
        alu_op=2'b10; funct3=3'b110; funct7_5=0; #10;
        check(alu_ctrl, 4'b0011, 7);

        // XOR
        alu_op=2'b10; funct3=3'b100; funct7_5=0; #10;
        check(alu_ctrl, 4'b0100, 8);

        // SLL
        alu_op=2'b10; funct3=3'b001; funct7_5=0; #10;
        check(alu_ctrl, 4'b0101, 9);

        // SRL
        alu_op=2'b10; funct3=3'b101; funct7_5=0; #10;
        check(alu_ctrl, 4'b0110, 10);

        // SLT
        alu_op=2'b10; funct3=3'b010; funct7_5=0; #10;
        check(alu_ctrl, 4'b0111, 11);

        $display("--- alu_ctrl tests done ---");
        $finish;
    end

endmodule
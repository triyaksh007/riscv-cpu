`timescale 1ns/1ps

module tb_control;

    reg  [6:0] opcode;
    wire       reg_write, alu_src, mem_read, mem_write, mem_to_reg, branch, jump;
    wire [1:0] alu_op;

    control uut (
        .opcode(opcode),
        .reg_write(reg_write), .alu_src(alu_src),
        .mem_read(mem_read),   .mem_write(mem_write),
        .mem_to_reg(mem_to_reg), .branch(branch),
        .jump(jump),           .alu_op(alu_op)
    );

    initial begin
        $dumpfile("sim/control.vcd");
        $dumpvars(0, tb_control);
    end

    task check_signals;
        input rw, as, mr, mw, m2r, br, jmp;
        input [1:0] aop;
        input [7:0] label;
        begin
            if (reg_write!==rw || alu_src!==as || mem_read!==mr ||
                mem_write!==mw || mem_to_reg!==m2r || branch!==br ||
                jump!==jmp || alu_op!==aop)
                $display("FAIL test%0d: rw=%b as=%b mr=%b mw=%b m2r=%b br=%b jmp=%b aop=%b",
                         label, reg_write, alu_src, mem_read, mem_write,
                         mem_to_reg, branch, jump, alu_op);
            else
                $display("PASS test%0d", label);
        end
    endtask

    initial begin
        // R-type
        opcode = 7'b0110011; #10;
        check_signals(1,0,0,0,0,0,0, 2'b10, 1);

        // addi
        opcode = 7'b0010011; #10;
        check_signals(1,1,0,0,0,0,0, 2'b10, 2);

        // lw
        opcode = 7'b0000011; #10;
        check_signals(1,1,1,0,1,0,0, 2'b00, 3);

        // sw
        opcode = 7'b0100011; #10;
        check_signals(0,1,0,1,0,0,0, 2'b00, 4);

        // beq/bne
        opcode = 7'b1100011; #10;
        check_signals(0,0,0,0,0,1,0, 2'b01, 5);

        // lui
        opcode = 7'b0110111; #10;
        check_signals(1,1,0,0,0,0,0, 2'b11, 6);

        // jal
        opcode = 7'b1101111; #10;
        check_signals(1,0,0,0,0,0,1, 2'b00, 7);

        // jalr
        opcode = 7'b1100111; #10;
        check_signals(1,1,0,0,0,0,1, 2'b00, 8);

        $display("--- control tests done ---");
        $finish;
    end

endmodule
`timescale 1ns/1ps

module tb_riscv_core;

    reg         clk, rst;
    wire [31:0] imem_addr, instr;
    wire [31:0] dmem_addr, dmem_wdata, dmem_rdata;
    wire        dmem_we, dmem_re;

    riscv_core uut (
        .clk(clk),
        .rst(rst),
        .imem_addr(imem_addr),
        .instr(instr),
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .dmem_we(dmem_we),
        .dmem_re(dmem_re),
        .dmem_rdata(dmem_rdata)
    );

    // Behavioral instruction & data memories outside the synthesizable core
    reg [31:0] imem_mem [0:63];
    reg [31:0] dmem_mem [0:63];
    integer i, errors;

    assign instr      = imem_mem[imem_addr[7:2]];
    assign dmem_rdata = dmem_re ? dmem_mem[dmem_addr[7:2]] : 32'b0;

    always @(posedge clk) begin
        if (dmem_we)
            dmem_mem[dmem_addr[7:2]] <= dmem_wdata;
    end

    initial clk = 0;
    always #5 clk = ~clk;

    task check_reg;
        input [4:0]  reg_idx;
        input [31:0] expected;
        begin
            if (uut.REGFILE.registers[reg_idx] !== expected) begin
                $display("FAIL x%0d: got 0x%08h (%0d), expected 0x%08h (%0d)",
                         reg_idx, uut.REGFILE.registers[reg_idx], uut.REGFILE.registers[reg_idx],
                         expected, expected);
                errors = errors + 1;
            end else begin
                $display("PASS x%0d = 0x%08h (%0d)", reg_idx, expected, expected);
            end
        end
    endtask

    initial begin
        $dumpfile("sim/riscv_core.vcd");
        $dumpvars(0, tb_riscv_core);

        errors = 0;
        for (i = 0; i < 64; i = i + 1) begin
            imem_mem[i] = 32'h00000013; // nop (addi x0, x0, 0)
            dmem_mem[i] = 32'b0;
        end

        // Full RV32I verification program: loop sum(1..5), ALU, LUI, SW/LW, BEQ/BNE, JAL/JALR
        imem_mem[ 0] = 32'h00500093; // addi x1, x0, 5
        imem_mem[ 1] = 32'h00000113; // addi x2, x0, 0
        imem_mem[ 2] = 32'h00100193; // addi x3, x0, 1
        imem_mem[ 3] = 32'h00600213; // addi x4, x0, 6
        imem_mem[ 4] = 32'h00310133; // add  x2, x2, x3
        imem_mem[ 5] = 32'h00118193; // addi x3, x3, 1
        imem_mem[ 6] = 32'hfe419ce3; // bne  x3, x4, -8
        imem_mem[ 7] = 32'h401102b3; // sub  x5, x2, x1
        imem_mem[ 8] = 32'h00117333; // and  x6, x2, x1
        imem_mem[ 9] = 32'h0012e3b3; // or   x7, x5, x1
        imem_mem[10] = 32'h00114433; // xor  x8, x2, x1
        imem_mem[11] = 32'h003094b3; // sll  x9, x1, x3
        imem_mem[12] = 32'h0014d533; // srl  x10, x9, x1
        imem_mem[13] = 32'h0020a5b3; // slt  x11, x1, x2
        imem_mem[14] = 32'h12345637; // lui  x12, 0x12345
        imem_mem[15] = 32'h00202423; // sw   x2, 8(x0)
        imem_mem[16] = 32'h00802683; // lw   x13, 8(x0)
        imem_mem[17] = 32'h00268463; // beq  x13, x2, +8
        imem_mem[18] = 32'h06300713; // addi x14, x0, 99  (skipped)
        imem_mem[19] = 32'h008007ef; // jal  x15, +8
        imem_mem[20] = 32'h05800713; // addi x14, x0, 88  (skipped)
        imem_mem[21] = 32'h00c78813; // addi x16, x15, 12
        imem_mem[22] = 32'h000808e7; // jalr x17, 0(x16)
        imem_mem[23] = 32'h02a00913; // addi x18, x0, 42
        imem_mem[24] = 32'h00000063; // beq  x0, x0, 0    (halt)

        rst = 1;
        @(posedge clk); @(posedge clk); #1;
        rst = 0;

        repeat(45) @(posedge clk);
        #1;

        check_reg(5'd1,  32'd5);
        check_reg(5'd2,  32'd15);
        check_reg(5'd3,  32'd6);
        check_reg(5'd5,  32'd10);
        check_reg(5'd6,  32'd5);
        check_reg(5'd7,  32'd15);
        check_reg(5'd8,  32'd10);
        check_reg(5'd9,  32'd320);
        check_reg(5'd10, 32'd10);
        check_reg(5'd11, 32'd1);
        check_reg(5'd12, 32'h12345000);
        check_reg(5'd13, 32'd15);
        check_reg(5'd14, 32'd0);
        check_reg(5'd15, 32'h00000050);
        check_reg(5'd16, 32'h0000005c);
        check_reg(5'd17, 32'h0000005c);
        check_reg(5'd18, 32'd42);

        if (errors == 0)
            $display("ALL RV32I CORE TESTS PASSED (0 errors)");
        else
            $display("FAILED with %0d error(s)", errors);
        $finish;
    end

endmodule

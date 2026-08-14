`timescale 1ns/1ps

module tb_top;

    reg clk, rst;

    top uut (.clk(clk), .rst(rst));

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/top.vcd");
        $dumpvars(0, tb_top);

        // reset for 2 cycles
        rst = 1;
        @(posedge clk); @(posedge clk); #1;
        rst = 0;

        // run for 20 cycles — enough for 5 instructions
        repeat(20) @(posedge clk);
        #1;

        // check register results
        // x1 = 5, x2 = 6, x3 = 11, x5 = 11
        if (uut.REGFILE.registers[1] === 32'd5)
            $display("PASS x1 = 5");
        else
            $display("FAIL x1: got %0d", uut.REGFILE.registers[1]);

        if (uut.REGFILE.registers[2] === 32'd6)
            $display("PASS x2 = 6");
        else
            $display("FAIL x2: got %0d", uut.REGFILE.registers[2]);

        if (uut.REGFILE.registers[3] === 32'd11)
            $display("PASS x3 = 11");
        else
            $display("FAIL x3: got %0d", uut.REGFILE.registers[3]);

        if (uut.REGFILE.registers[5] === 32'd11)
            $display("PASS x5 = 11");
        else
            $display("FAIL x5: got %0d", uut.REGFILE.registers[5]);

        $display("--- top level test done ---");
        $finish;
    end

endmodule
`timescale 1ns/1ps

module tb_dmem;

    reg         clk, mem_read, mem_write;
    reg  [31:0] addr, write_data;
    wire [31:0] read_data;

    dmem uut (.clk(clk), .mem_read(mem_read), .mem_write(mem_write),
              .addr(addr), .write_data(write_data), .read_data(read_data));

    initial clk = 0;
    always #5 clk = ~clk;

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
        $dumpfile("sim/dmem.vcd");
        $dumpvars(0, tb_dmem);

        mem_read = 0; mem_write = 0;
        addr = 0; write_data = 0;

        // test 1: write 42 to addr 0, read it back
        addr = 32'd0; write_data = 32'd42; mem_write = 1;
        @(posedge clk); #1;
        mem_write = 0; mem_read = 1;
        #1; check(read_data, 32'd42, 1);

        // test 2: write 99 to addr 4, read it back
        addr = 32'd4; write_data = 32'd99; mem_write = 1; mem_read = 0;
        @(posedge clk); #1;
        mem_write = 0; mem_read = 1;
        #1; check(read_data, 32'd99, 2);

        // test 3: read addr 0 still holds 42
        addr = 32'd0; mem_read = 1; mem_write = 0;
        #1; check(read_data, 32'd42, 3);

        // test 4: mem_read=0 should return 0
        addr = 32'd0; mem_read = 0;
        #1; check(read_data, 32'd0, 4);

        // test 5: write disabled — value should not change
        addr = 32'd0; write_data = 32'd999; mem_write = 0;
        @(posedge clk); #1;
        mem_read = 1;
        #1; check(read_data, 32'd42, 5);

        $display("--- dmem tests done ---");
        $finish;
    end

endmodule
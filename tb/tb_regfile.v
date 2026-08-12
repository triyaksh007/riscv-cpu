`timescale 1ns/1ps

module tb_regfile;

    reg         clk, rst, reg_write;
    reg  [4:0]  rs1, rs2, rd;
    reg  [31:0] write_data;
    wire [31:0] read_data1, read_data2;

    // instantiate
    regfile uut (
        .clk(clk), .rst(rst),
        .rs1(rs1), .rs2(rs2), .rd(rd),
        .write_data(write_data),
        .reg_write(reg_write),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // clock: 10ns period
    initial clk = 0;
    always #5 clk = ~clk;

    // waveform dump
    initial begin
        $dumpfile("sim/regfile.vcd");
        $dumpvars(0, tb_regfile);
    end

    task check;
        input [31:0] got, expected;
        input [63:0] label;  // just a number tag
        begin
            if (got !== expected)
                $display("FAIL test%0d: got %0d, expected %0d", label, got, expected);
            else
                $display("PASS test%0d", label);
        end
    endtask

    initial begin
        // reset
        rst = 1; reg_write = 0; rs1 = 0; rs2 = 0; rd = 0; write_data = 0;
        @(posedge clk); #1;
        rst = 0;

        // test 1: write 42 to x1, read it back
        rd = 5'd1; write_data = 32'd42; reg_write = 1;
        @(posedge clk); #1;
        reg_write = 0;
        rs1 = 5'd1;
        #1; check(read_data1, 32'd42, 1);

        // test 2: write 99 to x15, read it back
        rd = 5'd15; write_data = 32'd99; reg_write = 1;
        @(posedge clk); #1;
        reg_write = 0;
        rs1 = 5'd15;
        #1; check(read_data1, 32'd99, 2);

        // test 3: x0 always reads 0 even after write attempt
        rd = 5'd0; write_data = 32'd999; reg_write = 1;
        @(posedge clk); #1;
        reg_write = 0;
        rs1 = 5'd0;
        #1; check(read_data1, 32'd0, 3);

        // test 4: simultaneous read of two registers
        rd = 5'd2; write_data = 32'd7; reg_write = 1;
        @(posedge clk); #1;
        reg_write = 0;
        rs1 = 5'd1; rs2 = 5'd2;
        #1;
        check(read_data1, 32'd42, 4);
        check(read_data2, 32'd7,  5);

        // test 5: reg_write=0 should not overwrite
        rd = 5'd1; write_data = 32'd1000; reg_write = 0;
        @(posedge clk); #1;
        rs1 = 5'd1;
        #1; check(read_data1, 32'd42, 6);

        $display("--- regfile tests done ---");
        $finish;
    end

endmodule
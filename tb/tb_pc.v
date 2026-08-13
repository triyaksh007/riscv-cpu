`timescale 1ns/1ps

module tb_pc;

    reg         clk, rst;
    reg  [31:0] next_pc;
    wire [31:0] pc_out;

    pc uut (.clk(clk), .rst(rst), .next_pc(next_pc), .pc_out(pc_out));

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/pc.vcd");
        $dumpvars(0, tb_pc);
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
        // reset — PC should be 0
        rst = 1; next_pc = 32'h0;
        @(posedge clk); #1;
        check(pc_out, 32'h0, 1);

        // release reset, load first address
        rst = 0; next_pc = 32'h4;
        @(posedge clk); #1;
        check(pc_out, 32'h4, 2);

        // sequential increment
        next_pc = 32'h8;
        @(posedge clk); #1;
        check(pc_out, 32'h8, 3);

        // jump to arbitrary address
        next_pc = 32'h100;
        @(posedge clk); #1;
        check(pc_out, 32'h100, 4);

        // reset mid-execution — should go back to 0
        rst = 1;
        @(posedge clk); #1;
        check(pc_out, 32'h0, 5);

        $display("--- PC tests done ---");
        $finish;
    end

endmodule
module imem (
    input  [31:0] addr,
    output [31:0] instr
);

    reg [31:0] mem [0:255];  // 256 words = 1KB of instruction memory

    initial begin
        $readmemh("program.mem", mem);  // load program from hex file
    end

    // word-addressed read — divide byte address by 4
    assign instr = mem[addr[31:2]];

endmodule
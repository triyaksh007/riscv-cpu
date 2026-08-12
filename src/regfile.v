module regfile (
    input         clk,
    input         rst,
    input  [4:0]  rs1,       // read port 1 address
    input  [4:0]  rs2,       // read port 2 address
    input  [4:0]  rd,        // write port address
    input  [31:0] write_data,
    input         reg_write,
    output [31:0] read_data1,
    output [31:0] read_data2
);

    reg [31:0] registers [0:31];
    integer i;

    // synchronous reset + write
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'b0;
        end else if (reg_write && rd != 5'b0) begin
            registers[rd] <= write_data;  // x0 never written
        end
    end

    // asynchronous read — reads are combinational
    assign read_data1 = (rs1 == 5'b0) ? 32'b0 : registers[rs1];
    assign read_data2 = (rs2 == 5'b0) ? 32'b0 : registers[rs2];

endmodule
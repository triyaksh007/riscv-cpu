// Synthesizable 32-bit RISC-V (RV32I) Single-Cycle Processor Core
// Exposes Harvard instruction/data memory bus interfaces for ASIC synthesis (Genus)
// and Place & Route (Innovus), keeping behavioral memories outside the core boundary.

module riscv_core (
    input         clk,
    input         rst,
    // Instruction memory interface
    output [31:0] imem_addr,
    input  [31:0] instr,
    // Data memory interface
    output [31:0] dmem_addr,
    output [31:0] dmem_wdata,
    output        dmem_we,
    output        dmem_re,
    input  [31:0] dmem_rdata
);

    // PC & next-PC logic
    wire [31:0] pc_out, next_pc, pc_plus4, branch_target, jump_target;

    pc PC (
        .clk(clk),
        .rst(rst),
        .next_pc(next_pc),
        .pc_out(pc_out)
    );

    assign imem_addr = pc_out;
    assign pc_plus4  = pc_out + 32'd4;

    // Instruction fields
    wire [6:0] opcode   = instr[6:0];
    wire [4:0] rd       = instr[11:7];
    wire [2:0] funct3   = instr[14:12];
    wire [4:0] rs1      = instr[19:15];
    wire [4:0] rs2      = instr[24:20];
    wire       funct7_5 = instr[30];

    // Control unit
    wire       reg_write, alu_src, mem_read, mem_write, mem_to_reg, branch, jump;
    wire [1:0] alu_op;

    control CTRL (
        .opcode(opcode),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .jump(jump),
        .alu_op(alu_op)
    );

    // Register file
    wire [31:0] read_data1, read_data2, write_back;

    regfile REGFILE (
        .clk(clk),
        .rst(rst),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(write_back),
        .reg_write(reg_write),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // Immediate generator
    wire [31:0] imm;

    immgen IMMGEN (
        .instr(instr),
        .imm(imm)
    );

    // ALU control
    wire [3:0] alu_ctrl;

    alu_ctrl ALUCTRL (
        .alu_op(alu_op),
        .funct3(funct3),
        .funct7_5(funct7_5),
        .alu_ctrl(alu_ctrl)
    );

    // ALU
    wire [31:0] alu_result;
    wire        zero;
    wire [31:0] alu_b = alu_src ? imm : read_data2;

    alu ALU (
        .a(read_data1),
        .b(alu_b),
        .alu_ctrl(alu_ctrl),
        .result(alu_result),
        .zero(zero)
    );

    // External data memory bus
    assign dmem_addr  = alu_result;
    assign dmem_wdata = read_data2;
    assign dmem_we    = mem_write;
    assign dmem_re    = mem_read;

    // Write-back mux (jal/jalr store PC + 4; loads store dmem_rdata; others store ALU result)
    assign write_back = jump       ? pc_plus4   :
                        mem_to_reg ? dmem_rdata :
                                     alu_result;

    // Branch & jump PC calculation
    assign branch_target = pc_out + imm;
    assign jump_target   = (opcode == 7'b1100111) ?
                           (read_data1 + imm) & ~32'b1 :  // jalr
                           pc_out + imm;                   // jal

    wire branch_cond  = (funct3 == 3'b001) ? ~zero : zero; // bne vs beq
    wire branch_taken = branch & branch_cond;

    assign next_pc = jump         ? jump_target   :
                     branch_taken ? branch_target :
                                    pc_plus4;

endmodule

module top (
    input clk,
    input rst
);

    // ── PC ──────────────────────────────────────────
    wire [31:0] pc_out, next_pc, pc_plus4, branch_target, jump_target;

    pc PC (
        .clk(clk), .rst(rst),
        .next_pc(next_pc),
        .pc_out(pc_out)
    );

    assign pc_plus4 = pc_out + 32'd4;

    // ── Instruction Memory ───────────────────────────
    wire [31:0] instr;

    imem IMEM (
        .addr(pc_out),
        .instr(instr)
    );

    // ── Instruction fields ───────────────────────────
    wire [6:0] opcode  = instr[6:0];
    wire [4:0] rd      = instr[11:7];
    wire [2:0] funct3  = instr[14:12];
    wire [4:0] rs1     = instr[19:15];
    wire [4:0] rs2     = instr[24:20];
    wire       funct7_5 = instr[30];

    // ── Control Unit ─────────────────────────────────
    wire reg_write, alu_src, mem_read, mem_write, mem_to_reg, branch, jump;
    wire [1:0] alu_op;

    control CTRL (
        .opcode(opcode),
        .reg_write(reg_write), .alu_src(alu_src),
        .mem_read(mem_read),   .mem_write(mem_write),
        .mem_to_reg(mem_to_reg), .branch(branch),
        .jump(jump),           .alu_op(alu_op)
    );

    // ── Register File ────────────────────────────────
    wire [31:0] read_data1, read_data2, write_back;

    regfile REGFILE (
        .clk(clk), .rst(rst),
        .rs1(rs1), .rs2(rs2), .rd(rd),
        .write_data(write_back),
        .reg_write(reg_write),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // ── Immediate Generator ──────────────────────────
    wire [31:0] imm;

    immgen IMMGEN (
        .instr(instr),
        .imm(imm)
    );

    // ── ALU Control ──────────────────────────────────
    wire [3:0] alu_ctrl;

    alu_ctrl ALUCTRL (
        .alu_op(alu_op),
        .funct3(funct3),
        .funct7_5(funct7_5),
        .alu_ctrl(alu_ctrl)
    );

    // ── ALU ──────────────────────────────────────────
    wire [31:0] alu_result;
    wire        zero;
    wire [31:0] alu_b = alu_src ? imm : read_data2;  // ALUSrc mux

    alu ALU (
        .a(read_data1),
        .b(alu_b),
        .alu_ctrl(alu_ctrl),
        .result(alu_result),
        .zero(zero)
    );

    // ── Data Memory ──────────────────────────────────
    wire [31:0] mem_read_data;

    dmem DMEM (
        .clk(clk),
        .mem_read(mem_read), .mem_write(mem_write),
        .addr(alu_result),
        .write_data(read_data2),
        .read_data(mem_read_data)
    );

    // ── Write-back mux (MemtoReg / JAL-JALR link) ────
    assign write_back = jump       ? pc_plus4      :
                        mem_to_reg ? mem_read_data :
                                     alu_result;

    // ── PC logic ─────────────────────────────────────
    assign branch_target = pc_out + imm;
    assign jump_target   = (opcode == 7'b1100111) ?
                           (read_data1 + imm) & ~32'b1 :  // jalr
                           pc_out + imm;                   // jal

    wire branch_cond  = (funct3 == 3'b001) ? ~zero : zero; // bne vs beq
    wire branch_taken = branch & branch_cond;

    assign next_pc = jump         ? jump_target   :
                     branch_taken ? branch_target  :
                                    pc_plus4;

endmodule
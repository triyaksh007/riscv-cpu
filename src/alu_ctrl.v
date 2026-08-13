module alu_ctrl (
    input  [1:0] alu_op,
    input  [2:0] funct3,
    input        funct7_5,   // instr[30]
    output reg [3:0] alu_ctrl
);
    // alu_op encoding:
    // 00 = load/store  → always ADD
    // 01 = branch      → always SUB (for comparison)
    // 10 = R-type/I-type → decode using funct3/funct7
    // 11 = lui         → passthrough

    always @(*) begin
        case (alu_op)
            2'b00: alu_ctrl = 4'b0000;  // ADD (lw/sw)
            2'b01: alu_ctrl = 4'b0001;  // SUB (beq/bne)
            2'b11: alu_ctrl = 4'b1000;  // LUI passthrough
            2'b10: begin
                case (funct3)
                    3'b000: alu_ctrl = funct7_5 ? 4'b0001 : 4'b0000; // SUB : ADD
                    3'b111: alu_ctrl = 4'b0010;  // AND
                    3'b110: alu_ctrl = 4'b0011;  // OR
                    3'b100: alu_ctrl = 4'b0100;  // XOR
                    3'b001: alu_ctrl = 4'b0101;  // SLL
                    3'b101: alu_ctrl = 4'b0110;  // SRL
                    3'b010: alu_ctrl = 4'b0111;  // SLT
                    default: alu_ctrl = 4'b0000;
                endcase
            end
            default: alu_ctrl = 4'b0000;
        endcase
    end

endmodule
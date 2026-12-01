module control (
    input  [6:0] opcode,
    output reg        reg_write,
    output reg        alu_src,
    output reg        mem_read,
    output reg        mem_write,
    output reg        mem_to_reg,
    output reg        branch,
    output reg        jump,
    output reg [1:0]  alu_op
);

    always @(*) begin
        // defaults — prevents latch inference
        reg_write  = 0;
        alu_src    = 0;
        mem_read   = 0;
        mem_write  = 0;
        mem_to_reg = 0;
        branch     = 0;
        jump       = 0;
        alu_op     = 2'b00;

        case (opcode)
            // R-type: add, sub, and, or, xor, sll, srl, slt
            7'b0110011: begin
                reg_write = 1;
                alu_op    = 2'b10;
            end

            // I-type ALU: addi
            7'b0010011: begin
                reg_write = 1;
                alu_src   = 1;
                alu_op    = 2'b10;
            end

            // I-type load: lw
            7'b0000011: begin
                reg_write  = 1;
                alu_src    = 1;
                mem_read   = 1;
                mem_to_reg = 1;
            end

            // S-type: sw
            7'b0100011: begin
                alu_src   = 1;
                mem_write = 1;
            end

            // B-type: beq, bne
            7'b1100011: begin
                branch = 1;
                alu_op = 2'b01;
            end

            // U-type: lui
            7'b0110111: begin
                reg_write = 1;
                alu_src   = 1;
                alu_op    = 2'b11;
            end

            // J-type: jal
            7'b1101111: begin
                reg_write = 1;
                jump      = 1;
            end

            // I-type: jalr
            7'b1100111: begin
                reg_write = 1;
                alu_src   = 1;
                jump      = 1;
            end

            default: ; // defaults already assigned above
        endcase
    end

endmodule
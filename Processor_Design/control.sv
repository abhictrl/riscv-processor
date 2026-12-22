// Control Unit
// Decodes the division-program subset: ld, sd, add, addi, sub, beq, blt.
// Any other encoding writes nothing and does not branch.
// Author: Abhishek Rana

module control (
    input  logic [6:0]  opcode,
    input  logic [2:0]  funct3,
    input  logic [6:0]  funct7,
    output logic        reg_write,
    output logic        mem_read,
    output logic        mem_write,
    output logic        alu_src,
    output logic        mem_to_reg,
    output logic        alu_sub,
    output logic        branch_eq,
    output logic        branch_lt,
    output logic [1:0]  imm_sel
);

    localparam logic [1:0] IMM_I = 2'b00;
    localparam logic [1:0] IMM_S = 2'b01;
    localparam logic [1:0] IMM_B = 2'b10;

    always_comb begin
        reg_write  = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        alu_src    = 1'b0;
        mem_to_reg = 1'b0;
        alu_sub    = 1'b0;
        branch_eq  = 1'b0;
        branch_lt  = 1'b0;
        imm_sel    = IMM_I;

        case (opcode)
            7'b0000011: begin
                // ld. Only the 64-bit width (funct3 == 011) is supported.
                if (funct3 == 3'b011) begin
                    reg_write  = 1'b1;
                    mem_read   = 1'b1;
                    alu_src    = 1'b1;
                    mem_to_reg = 1'b1;
                    imm_sel    = IMM_I;
                end
            end
            7'b0100011: begin
                // sd. Only the 64-bit width (funct3 == 011) is supported.
                if (funct3 == 3'b011) begin
                    mem_write = 1'b1;
                    alu_src   = 1'b1;
                    imm_sel   = IMM_S;
                end
            end
            7'b0110011: begin
                // add / sub
                if (funct3 == 3'b000 && funct7 == 7'b0000000) begin
                    reg_write = 1'b1;
                end else if (funct3 == 3'b000 && funct7 == 7'b0100000) begin
                    reg_write = 1'b1;
                    alu_sub   = 1'b1;
                end
            end
            7'b0010011: begin
                // addi
                if (funct3 == 3'b000) begin
                    reg_write = 1'b1;
                    alu_src   = 1'b1;
                    imm_sel   = IMM_I;
                end
            end
            7'b1100011: begin
                // beq / blt. The immediate is the branch offset, not an ALU input.
                imm_sel = IMM_B;
                if (funct3 == 3'b000)
                    branch_eq = 1'b1;
                else if (funct3 == 3'b100)
                    branch_lt = 1'b1;
            end
            default: begin
            end
        endcase
    end

endmodule

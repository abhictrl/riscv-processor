// Immediate Generator
// Sign-extends I, S, and B immediates to 64 bits.
// The B immediate already includes the zero in bit 0.
// Author: Abhishek Rana

module immediate (
    input  logic [31:0] instruction,
    input  logic [1:0]  imm_sel,
    output logic [63:0] imm
);

    localparam logic [1:0] IMM_I = 2'b00;
    localparam logic [1:0] IMM_S = 2'b01;
    localparam logic [1:0] IMM_B = 2'b10;

    logic [63:0] imm_i;
    logic [63:0] imm_s;
    logic [63:0] imm_b;

    // rs1, funct3, and opcode are not immediate bits. Reading them here
    // records that the rest of the instruction word is intentionally unused.
    wire unused_fields = |{instruction[19:12], instruction[6:0]};

    assign imm_i = {{52{instruction[31]}}, instruction[31:20]};
    assign imm_s = {{52{instruction[31]}}, instruction[31:25], instruction[11:7]};
    assign imm_b = {{51{instruction[31]}}, instruction[31], instruction[7],
                    instruction[30:25], instruction[11:8], 1'b0};

    always_comb begin
        case (imm_sel)
            IMM_I:   imm = imm_i;
            IMM_S:   imm = imm_s;
            IMM_B:   imm = imm_b;
            default: imm = 64'h0;
        endcase
    end

endmodule

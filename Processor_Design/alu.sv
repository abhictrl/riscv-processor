// RV64 ALU
// Author: Abhishek Rana

module alu (
    input  logic [3:0]  alu_op,
    input  logic [63:0] a,
    input  logic [63:0] b,
    output logic [63:0] result,
    output logic        eq,
    output logic        lt
);

    // Branch comparisons are independent of the selected result.
    assign eq = (a == b);
    assign lt = ($signed(a) < $signed(b));

    always_comb begin
        case (alu_op)
            4'b0000: result = a + b;        // ADD
            4'b0010: result = a - b;        // SUB
            4'b0100: result = a & b;        // AND
            4'b0101: result = a | b;        // OR
            4'b0110: result = a ^ b;        // XOR
            4'b0111: result = ~(a | b);     // NOR (ALU only)
            4'b1010: result = {63'b0, lt};  // SLT
            default: result = '0;
        endcase
    end

endmodule

// ALU
// add for arithmetic and load/store addresses, sub for sub.
// eq and lt compare the two operands directly and are used only by branches.
// Author: Abhishek Rana

module alu (
    input  logic [63:0] a,
    input  logic [63:0] b,
    input  logic        sub,
    output logic [63:0] result,
    output logic        eq,
    output logic        lt
);

    assign result = sub ? (a - b) : (a + b);
    assign eq     = (a == b);
    assign lt     = ($signed(a) < $signed(b));

endmodule

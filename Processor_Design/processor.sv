// Single-Cycle Processor
// RV64 subset that runs the division program:
// ld, sd, add, addi, sub, and, or, xor, slt, beq, blt.
// Author: Abhishek Rana

module processor (
    input  logic        clk,
    input  logic        reset,
    output logic [63:0] pc_out
);

    logic [63:0] pc_current;
    logic [63:0] pc_plus4;
    logic [63:0] pc_branch;
    logic [63:0] pc_next;
    logic [31:0] instruction;
    logic [63:0] rs1_data;
    logic [63:0] rs2_data;
    logic [63:0] imm;
    logic [63:0] alu_b;
    logic [63:0] alu_result;
    logic [63:0] mem_data;
    logic [63:0] rd_data;
    logic        reg_write;
    logic        mem_read;
    logic        mem_write;
    logic        alu_src;
    logic        mem_to_reg;
    logic [3:0]  alu_op;
    logic        branch_eq;
    logic        branch_lt;
    logic        eq;
    logic        lt;
    logic        take_branch;
    logic [1:0]  imm_sel;

    assign pc_out    = pc_current;
    assign pc_plus4  = pc_current + 64'd4;
    assign pc_branch = pc_current + imm;
    assign take_branch = (branch_eq && eq) || (branch_lt && lt);
    assign pc_next   = take_branch ? pc_branch : pc_plus4;
    assign alu_b     = alu_src ? imm : rs2_data;
    assign rd_data   = mem_to_reg ? mem_data : alu_result;

    pc pc_inst (
        .clk        (clk),
        .reset      (reset),
        .pc_next    (pc_next),
        .pc_current (pc_current)
    );

    instruction_memory imem (
        .addr        (pc_current),
        .instruction (instruction)
    );

    control ctrl (
        .opcode      (instruction[6:0]),
        .funct3      (instruction[14:12]),
        .funct7      (instruction[31:25]),
        .reg_write   (reg_write),
        .mem_read    (mem_read),
        .mem_write   (mem_write),
        .alu_src     (alu_src),
        .mem_to_reg  (mem_to_reg),
        .alu_op      (alu_op),
        .branch_eq   (branch_eq),
        .branch_lt   (branch_lt),
        .imm_sel     (imm_sel)
    );

    register_file rf (
        .clk        (clk),
        .write_en   (reg_write),
        .rs1        (instruction[19:15]),
        .rs2        (instruction[24:20]),
        .rd         (instruction[11:7]),
        .write_data (rd_data),
        .read_data1 (rs1_data),
        .read_data2 (rs2_data)
    );

    immediate imm_gen (
        .instruction (instruction),
        .imm_sel     (imm_sel),
        .imm         (imm)
    );

    alu alu_inst (
        .a      (rs1_data),
        .b      (alu_b),
        .alu_op (alu_op),
        .result (alu_result),
        .eq     (eq),
        .lt     (lt)
    );

    data_memory dmem (
        .clk        (clk),
        .addr       (alu_result),
        .write_data (rs2_data),
        .write_en   (mem_write),
        .read_en    (mem_read),
        .read_data  (mem_data)
    );

endmodule

// 32 x 64 Register File
// Two asynchronous reads, one synchronous write. x0 stays zero.
// Author: Abhishek Rana

module register_file (
    input  logic        clk,
    input  logic        write_en,
    input  logic [4:0]  rs1,
    input  logic [4:0]  rs2,
    input  logic [4:0]  rd,
    input  logic [63:0] write_data,
    output logic [63:0] read_data1,
    output logic [63:0] read_data2
);

    logic [63:0] regs [0:31];

    initial begin
        for (int i = 0; i < 32; i++)
            regs[i] = 64'h0;
    end

    // x0 is hardwired to zero on the read ports.
    assign read_data1 = (rs1 == 5'd0) ? 64'h0 : regs[rs1];
    assign read_data2 = (rs2 == 5'd0) ? 64'h0 : regs[rs2];

    always_ff @(posedge clk) begin
        if (write_en && (rd != 5'd0))
            regs[rd] <= write_data;
    end

endmodule

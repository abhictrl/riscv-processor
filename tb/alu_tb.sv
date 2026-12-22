module alu_tb;
    logic [3:0] alu_op;
    logic [63:0] a, b, result;
    logic eq, lt;

    alu dut (.*);

    task automatic check(input logic [3:0] op,
                         input logic [63:0] x, y, expected);
        alu_op = op;
        a = x;
        b = y;
        #1;
        if (result !== expected || eq !== (x == y) ||
            lt !== ($signed(x) < $signed(y)))
            $fatal(1, "op=%b a=%h b=%h got=%h expected=%h eq=%b lt=%b",
                   op, x, y, result, expected, eq, lt);
    endtask

    localparam logic [63:0] MIN_INT = 64'h8000_0000_0000_0000;
    localparam logic [63:0] MAX_INT = 64'h7fff_ffff_ffff_ffff;

    initial begin
        check(4'b0000, '1, 1, 0);
        check(4'b0010, 0, 1, '1);
        check(4'b0100, 12, 10, 8);
        check(4'b0101, 12, 10, 14);
        check(4'b0110, 12, 10, 6);
        check(4'b0111, 12, 10, ~64'd14);
        check(4'b1010, MIN_INT, MAX_INT, 1);
        check(4'b1010, MAX_INT, MIN_INT, 0);
        check(4'b1010, 7, 7, 0);
        check(4'b1111, 1, 2, 0);
        $display("All 10 ALU cases passed");
        $finish;
    end
endmodule

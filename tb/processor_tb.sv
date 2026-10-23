`timescale 1ns/1ps

// Self-checking bench for the single-cycle division core.
// x13 is preloaded with 0x1000. Data lives at the division memory map:
// dividend 0x1000, divisor 0x1008, quotient 0x1010, remainder 0x1018.

module processor_tb;
    logic        clk;
    logic        reset;
    logic [63:0] pc_out;

    processor dut (
        .clk    (clk),
        .reset  (reset),
        .pc_out (pc_out)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    int errors;

    task automatic store64(input logic [63:0] addr, input logic [63:0] value);
        logic [12:0] base;
        base = (addr[63:13] == '0) ? addr[12:0] : 13'h0;
        dut.dmem.mem[base]         = value[7:0];
        dut.dmem.mem[base + 13'd1] = value[15:8];
        dut.dmem.mem[base + 13'd2] = value[23:16];
        dut.dmem.mem[base + 13'd3] = value[31:24];
        dut.dmem.mem[base + 13'd4] = value[39:32];
        dut.dmem.mem[base + 13'd5] = value[47:40];
        dut.dmem.mem[base + 13'd6] = value[55:48];
        dut.dmem.mem[base + 13'd7] = value[63:56];
    endtask

    function automatic logic [63:0] load64(input logic [63:0] addr);
        logic [12:0] base;
        base = (addr[63:13] == '0) ? addr[12:0] : 13'h0;
        return {dut.dmem.mem[base + 13'd7], dut.dmem.mem[base + 13'd6],
                dut.dmem.mem[base + 13'd5], dut.dmem.mem[base + 13'd4],
                dut.dmem.mem[base + 13'd3], dut.dmem.mem[base + 13'd2],
                dut.dmem.mem[base + 13'd1], dut.dmem.mem[base]};
    endfunction

    task automatic run_case(
        input logic [63:0] dividend,
        input logic [63:0] divisor,
        input logic [63:0] exp_q,
        input logic [63:0] exp_r
    );
        logic [63:0] got_q;
        logic [63:0] got_r;
        int cycles;

        reset = 1'b1;
        store64(64'h1000, dividend);
        store64(64'h1008, divisor);
        store64(64'h1010, 64'h0);
        store64(64'h1018, 64'h0);
        dut.rf.regs[13] = 64'h1000;

        // One reset edge leaves the PC at 0. Release on the following
        // negedge so the instruction at 0 actually executes.
        @(posedge clk);
        @(negedge clk);
        reset = 1'b0;

        cycles = 0;
        do begin
            @(negedge clk);
            cycles++;
        end while (pc_out !== 64'h24 && cycles < 200);

        got_q = load64(64'h1010);
        got_r = load64(64'h1018);

        if (pc_out !== 64'h24 || got_q !== exp_q || got_r !== exp_r) begin
            errors++;
            $display("FAIL %0d / %0d  pc=%h  quotient=%0d (expected %0d)  remainder=%0d (expected %0d)  cycles=%0d",
                     dividend, divisor, pc_out, got_q, exp_q, got_r, exp_r, cycles);
        end else begin
            $display("PASS %0d / %0d  quotient=%0d  remainder=%0d  cycles=%0d",
                     dividend, divisor, got_q, got_r, cycles);
        end
    endtask

    initial begin
        errors = 0;
        reset  = 1'b1;

        // Let the design initials finish before the first preload.
        #1;

        run_case(64'd15, 64'd4, 64'd3, 64'd3);
        run_case(64'd20, 64'd5, 64'd4, 64'd0);
        run_case(64'd3,  64'd4, 64'd0, 64'd3);

        if (errors != 0) begin
            $display("%0d test(s) failed", errors);
            $finish(1);
        end
        $display("All division cases passed");
        $finish(0);
    end

endmodule

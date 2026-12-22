// Instruction ROM
// Combinational read. Words are loaded from program.hex at simulation start.
// Author: Abhishek Rana

module instruction_memory (
    input  logic [63:0] addr,
    output logic [31:0] instruction
);

    // 256 words. The fetch index is pc[9:2], so this covers the first 1 KiB.
    logic [31:0] mem [0:255];

    initial begin
        for (int i = 0; i < 256; i++)
            mem[i] = 32'h0;
        $readmemh("02_Processor_Design/program.hex", mem);
    end

    // Word-aligned fetches inside the first 1 KiB. Anything else reads as 0,
    // which keeps every address bit in use and turns a bad PC into a nop.
    assign instruction = (addr[63:10] == '0 && addr[1:0] == 2'b00)
                         ? mem[addr[9:2]] : 32'h0;

endmodule

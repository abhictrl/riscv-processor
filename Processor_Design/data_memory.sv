// Byte-Addressable Data Memory
// Asynchronous read, synchronous write. 8 KiB so the division
// data block at 0x1000 is inside the array.
// Author: Abhishek Rana

module data_memory (
    input  logic        clk,
    input  logic [63:0] addr,
    input  logic [63:0] write_data,
    input  logic        write_en,
    input  logic        read_en,
    output logic [63:0] read_data
);

    // 8192 bytes. A legal sd/ld needs eight bytes, so the last
    // accepted address is 0x1FF8.
    logic [7:0] mem [0:8191];

    logic [12:0] ea;
    logic        in_range;

    assign ea       = addr[12:0];
    assign in_range = (addr[63:13] == '0) && (ea <= 13'(8192 - 8));

    initial begin
        for (int i = 0; i < 8192; i++)
            mem[i] = 8'h0;
    end

    // Synchronous write. Eight consecutive bytes, little-endian.
    // Addresses outside the 8 KiB window are ignored.
    always_ff @(posedge clk) begin
        if (write_en && in_range) begin
            mem[ea]          <= write_data[7:0];
            mem[ea + 13'd1]  <= write_data[15:8];
            mem[ea + 13'd2]  <= write_data[23:16];
            mem[ea + 13'd3]  <= write_data[31:24];
            mem[ea + 13'd4]  <= write_data[39:32];
            mem[ea + 13'd5]  <= write_data[47:40];
            mem[ea + 13'd6]  <= write_data[55:48];
            mem[ea + 13'd7]  <= write_data[63:56];
        end
    end

    // Combinational read. Same little-endian reconstruction.
    assign read_data = (read_en && in_range) ? {mem[ea + 13'd7], mem[ea + 13'd6],
                                                mem[ea + 13'd5], mem[ea + 13'd4],
                                                mem[ea + 13'd3], mem[ea + 13'd2],
                                                mem[ea + 13'd1], mem[ea]}
                                             : 64'h0;

endmodule

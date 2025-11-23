// rtl/memory.v
`timescale 1ns/1ps

module memory #(
    parameter MEM_INIT_FILE = "" // Default is empty
) (
    input clk,
    input write_enable,
    input [9:0] addr,
    input [31:0] write_data,
    output [31:0] read_data
);

    // 1K words of 32-bit memory
    reg [31:0] mem[0:1023];

    // Combinational read
    assign read_data = mem[addr];

    // Synchronous write
    always @(posedge clk) begin
        if (write_enable) begin
            mem[addr] <= write_data;
        end
    end

    // Initialization: Load hex file if provided
    initial begin
        if (MEM_INIT_FILE != "") begin
            $readmemh(MEM_INIT_FILE, mem);
        end
    end

endmodule
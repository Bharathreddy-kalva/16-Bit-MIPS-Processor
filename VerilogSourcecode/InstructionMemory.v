`timescale 1ns / 1ps

module InstructionMemory (
    input wire [15:0] address_in,
    output reg [15:0] fetched_instruction
);

    reg [15:0] rom_data [0:63];
    initial begin
        $readmemh("instructions.mem", rom_data);
    end

    always @(*) begin
        fetched_instruction = rom_data[address_in[7:1]];
        $display("[IMEM] Time=%t | PC=0x%04h | Instruction=0x%04h",
         $time, address_in, fetched_instruction);
 
    end

endmodule

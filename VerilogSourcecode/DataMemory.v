`timescale 1ns/1ps
module DataMemory (
    input  wire        clk,
    input  wire        memRead,
    input  wire        memWrite,
    input  wire [15:0] address,
    input  wire [15:0] writeData,
    output reg  [15:0] readData
);
    reg [7:0] memory [0:63];
    integer k;
    initial for (k = 0; k < 64; k = k + 1) memory[k] = 8'd0;

    always @(posedge clk)
        if (memWrite) begin
            memory[address[5:0]]     <= writeData[15:8];
            memory[address[5:0] + 1] <= writeData[7:0];
        end
    always @(*)
        readData = memRead ? {memory[address[5:0]], memory[address[5:0] + 1]}
                           : 16'd0;
endmodule

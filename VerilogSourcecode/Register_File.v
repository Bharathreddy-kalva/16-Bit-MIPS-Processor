`timescale 1ns/1ps
module RegisterFile (
    input  wire        clk,
    input  wire        writeEnable,
    input  wire  [3:0] writeAddress,
    input  wire [15:0] writeData,
    input  wire  [3:0] readAddress1,
    input  wire  [3:0] readAddress2,
    output reg  [15:0] readData1,
    output reg  [15:0] readData2
);
    reg [15:0] regs [0:15];
    integer i;
    initial for (i = 0; i < 16; i = i + 1) regs[i] = 16'd0;
    always @(posedge clk) begin
        if (writeEnable) begin
            regs[writeAddress] <= writeData;
            $display("[RF WRITE] Time=%t | Reg[%0d] <= %0d (0x%04h)",
                     $time, writeAddress, writeData, writeData);
        end
    end

    always @(*) begin
        readData1 = regs[readAddress1];
        readData2 = regs[readAddress2];

        $display("[RF READ] Time=%t | r%0d = %0d (0x%04h) | r%0d = %0d (0x%04h)",
                 $time, readAddress1, readData1, readData1,
                        readAddress2, readData2, readData2);
    end
endmodule

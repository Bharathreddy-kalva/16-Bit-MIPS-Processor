`timescale 1ns/1ps
module ALU (
    input  wire [15:0] A,
    input  wire [15:0] B,
    input  wire [2:0]  ALU_Sel,
    output reg  [15:0] ALU_Result
);
    localparam ADD = 3'b000,
               SUB = 3'b001,
               AND = 3'b010,
               OR  = 3'b011,
               SLL = 3'b100;

    always @(*) begin
        case (ALU_Sel)
            ADD: ALU_Result = A + B;
            SUB: ALU_Result = A - B;
            AND: ALU_Result = A & B;
            OR : ALU_Result = A | B;
            SLL: ALU_Result = B << A;
            default: ALU_Result = 16'h0000;
        endcase
        $display("[ALU] Time=%t | A=%0d (0x%04h) | B=%0d (0x%04h) | ALU_Sel=%03b | Result=%0d (0x%04h)",
         $time, A, A, B, B, ALU_Sel, ALU_Result, ALU_Result);
    end
endmodule

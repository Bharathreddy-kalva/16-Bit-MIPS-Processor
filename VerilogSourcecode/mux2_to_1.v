`timescale 1ns/1ps
module mux2_to_1 (
    input  wire [15:0] input_a,
    input  wire [15:0] input_b,
    input  wire        select_line,
    output reg  [15:0] mux_output
);
    always @(*) begin
        case (select_line)
            1'b0: mux_output = input_a;
            1'b1: mux_output = input_b;
        endcase
        $display("[MUX] Time=%t | sel=%b | in0=%0d (0x%04h) | in1=%0d (0x%04h) | out=%0d (0x%04h)",
         $time, select_line, input_a, input_a, input_b, input_b, mux_output, mux_output);
    end
endmodule

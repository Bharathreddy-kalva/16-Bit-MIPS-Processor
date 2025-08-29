`timescale 1ns/1ps
module ProgramCounter (
    input  wire        clk_signal,
    input  wire        rst_trigger,
    input  wire [15:0] next_pc_value,
    output reg  [15:0] current_pc
);
    always @(posedge clk_signal or posedge rst_trigger) begin
        if (rst_trigger) begin
            current_pc <= 16'd0;
            $display("[PC RESET] Time=%t | PC <= 0x0000", $time);
        end else begin
            current_pc <= next_pc_value;
            $display("[PC UPDATE] Time=%t | PC <= 0x%04h", $time, next_pc_value);
        end
    end
endmodule

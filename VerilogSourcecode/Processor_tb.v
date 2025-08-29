`timescale 1ns/1ps
module Processor_tb;

    reg clk, reset;
    wire [15:0] pc, instruction;
    wire [15:0] rs_data, rd_data, alu_out, write_data;
    wire rf_we;

    Processor uut (
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .instruction(instruction),
        .reg_rs_data_out(rs_data),
        .reg_rd_data_out(rd_data),
        .alu_result_out(alu_out),
        .rf_write_data_out(write_data),
        .rf_we_out(rf_we)
    );

    reg [8*50:1] instr_asm;
    reg [8*30:1] expected_result;
    integer i;

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $display("----- Starting Processor Simulation -----");
        reset = 1; #10;
        reset = 0;

        for (i = 0; i < 20; i = i + 1) begin
            #10;
            case (i)
                0: begin instr_asm = "addi $s1, $zero, 5";  expected_result = "$s1 = 5"; end
                1: begin instr_asm = "addi $s2, $zero, 5";  expected_result = "$s2 = 5"; end
                2: begin instr_asm = "beq $s1, $s2, +1";    expected_result = "branch taken"; end
                3: begin instr_asm = "addi $s3, $zero, 7";  expected_result = "skipped"; end
                4: begin instr_asm = "addi $s3, $s3, 2";    expected_result = "$s3 = 2"; end
                5: begin instr_asm = "addi $s4, $zero, 7";  expected_result = "$s4 = 7"; end
                6: begin instr_asm = "bne $s1, $s4, +1";    expected_result = "branch taken"; end
                7: begin instr_asm = "addi $s5, $zero, 7";  expected_result = "skipped"; end
                8: begin instr_asm = "addi $s5, $s5, 4";    expected_result = "$s5 = 4"; end
                9: begin instr_asm = "addi $s6, $zero, 7";  expected_result = "$s6 = 7"; end
               10: begin instr_asm = "addi $s6, $s6, 1";    expected_result = "$s6 = 8"; end
               11: begin instr_asm = "beq $s1, $s4, +1";    expected_result = "branch not taken"; end
               12: begin instr_asm = "addi $s7, $zero, 3";  expected_result = "$s7 = 3"; end
               13: begin instr_asm = "bne $s1, $s2, +1";    expected_result = "branch not taken"; end
               14: begin instr_asm = "addi $s8, $zero, 2";  expected_result = "$s8 = 2"; end
               15: begin instr_asm = "add $s9, $s1, $s9";   expected_result = "$s9 = 5"; end
               16: begin instr_asm = "sub $s10, $s1, $s10"; expected_result = "$s10 = 5"; end
               17: begin instr_asm = "sll $s9, $s1";        expected_result = "$s9 = ???"; end
               18: begin instr_asm = "and $s12, $s1, $s12"; expected_result = "$s12 = 0"; end
               19: begin instr_asm = "addi $s12, $zero, 7"; expected_result = "$s12 = 7"; end
                default: begin instr_asm = "unknown"; expected_result = "-"; end
            endcase

            $display("Instruction %0d | PC=0x%04h | Binary=0x%04h", i+1, pc, instruction);
            $display("  ASM: %s", instr_asm);
            $display("  rs=r%0d = %0d | rd=r%0d = %0d", instruction[11:8], rs_data, instruction[7:4], rd_data);
            $display("  ALU Result = %0d (0x%04h)", alu_out, alu_out);

            if (rf_we)
                $display("  Register Write: r%0d <= %0d (0x%04h)", instruction[7:4], write_data, write_data);
            else
                $display("  No register write this cycle.");

            $display("  Expected Output: %s", expected_result);
            $display("------------------------------------------------");
        end

        $display("----- Simulation Complete -----");
        $finish;
    end

endmodule

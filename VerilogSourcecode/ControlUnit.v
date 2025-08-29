`timescale 1ns/1ps
module ControlUnit (
    input  wire [3:0] opcode_bits,
    input  wire [3:0] funct_bits,

    output reg       reg_write_en,
    output reg       mem_read_en,
    output reg       mem_write_en,
    output reg       alu_src_select,
    output reg       mem_to_reg,
    output reg       branch_on_equal,
    output reg       branch_on_not_equal,
    output reg       jump_flag,
    output reg [2:0] alu_opcode,
    output reg       reg_dest_select
);
    always @(*) begin
        reg_write_en        = 0; mem_read_en = 0; mem_write_en = 0;
        alu_src_select      = 0; mem_to_reg  = 0;
        branch_on_equal     = 0; branch_on_not_equal = 0; jump_flag = 0;
        alu_opcode          = 3'b000; reg_dest_select = 0;

        case (opcode_bits)
            4'b0000: begin                
                reg_write_en    = 1;
                reg_dest_select = 1;
                case (funct_bits)
                    4'b0000: alu_opcode = 3'b000; 
                    4'b0001: alu_opcode = 3'b001; 
                    4'b0010: alu_opcode = 3'b100; 
                    4'b0011: alu_opcode = 3'b010; 
                    4'b0100: alu_opcode = 3'b011; 
                endcase
            end
            4'b0011: begin 
                reg_write_en   = 1; alu_src_select = 1; alu_opcode = 3'b000;
            end
            4'b0010: begin  
                reg_write_en   = 1; mem_read_en = 1;
                alu_src_select = 1; mem_to_reg  = 1; alu_opcode = 3'b000;
            end
            4'b0001: begin  
                mem_write_en   = 1; alu_src_select = 1; alu_opcode = 3'b000;
            end
            4'b0101: begin  
                branch_on_equal = 1; alu_opcode = 3'b001;
            end
            4'b0100: begin 
                branch_on_not_equal = 1; alu_opcode = 3'b001;
            end
            4'b0110: jump_flag = 1; 
        endcase
        $display("[CU] Time=%t | opcode=%04b | funct=%04b | reg_write=%b | alu_sel=%03b | jump=%b | branch_eq=%b | branch_neq=%b",
         $time, opcode_bits, funct_bits, reg_write_en, alu_opcode, jump_flag, branch_on_equal, branch_on_not_equal);

    end
    
endmodule

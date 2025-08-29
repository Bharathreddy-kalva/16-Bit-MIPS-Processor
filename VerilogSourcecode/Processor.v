`timescale 1ns/1ps
module Processor (
    input  wire        clk,
    input  wire        reset,
    output wire [15:0] pc,
    output wire [15:0] instruction,
    output wire [15:0] reg_rs_data_out,
    output wire [15:0] reg_rd_data_out,
    output wire [15:0] alu_result_out,
    output wire [15:0] rf_write_data_out,
    output wire        rf_we_out
);
    wire [15:0] pc_curr, pc_plus_2, branch_pc, jump_pc, pc_next;

    ProgramCounter PCreg (
        .clk_signal (clk),
        .rst_trigger(reset),
        .next_pc_value(pc_next),
        .current_pc (pc_curr)
    );
    assign pc_plus_2 = pc_curr + 16'd2;
    assign pc        = pc_curr;

    InstructionMemory IMEM (
        .address_in         (pc_curr),
        .fetched_instruction(instruction)
    );
    wire [3:0] opcode = instruction[15:12];
    wire [3:0] rs     = instruction[11:8];
    wire [3:0] rd     = instruction[7:4];
    wire [3:0] funct  = instruction[3:0];

    wire        reg_write_en, mem_read_en, mem_write_en;
    wire        alu_src_select, mem_to_reg;
    wire        branch_on_equal, branch_on_not_equal, jump_flag;
    wire [2:0]  alu_opcode;

    ControlUnit CU (
        .opcode_bits         (opcode),
        .funct_bits          (funct),
        .reg_write_en        (reg_write_en),
        .mem_read_en         (mem_read_en),
        .mem_write_en        (mem_write_en),
        .alu_src_select      (alu_src_select),
        .mem_to_reg          (mem_to_reg),
        .branch_on_equal     (branch_on_equal),
        .branch_on_not_equal (branch_on_not_equal),
        .jump_flag           (jump_flag),
        .alu_opcode          (alu_opcode),
        .reg_dest_select     ()          // unused
    );
    wire [15:0] reg_rs_data, reg_rd_data;

    RegisterFile RF (
        .clk         (clk),
        .writeEnable (reg_write_en),
        .writeAddress(rd),
        .writeData   (rf_write_data_out),
        .readAddress1(rs),
        .readAddress2(rd),
        .readData1   (reg_rs_data),
        .readData2   (reg_rd_data)
    );

    wire [15:0] signImm;
    SignExtension SE (.in(instruction[3:0]), .out(signImm));

    wire [15:0] alu_operandB;
    mux2_to_1 aluSrcMux (
        .input_a    (reg_rd_data),
        .input_b    (signImm),
        .select_line(alu_src_select),
        .mux_output (alu_operandB)
    );

    ALU ALUu (
        .A         (reg_rs_data),
        .B         (alu_operandB),
        .ALU_Sel   (alu_opcode),
        .ALU_Result(alu_result_out)
    );
    wire [15:0] dmem_out;
    DataMemory DMEM (
        .clk      (clk),
        .memRead  (mem_read_en),
        .memWrite (mem_write_en),
        .address  (alu_result_out),
        .writeData(reg_rd_data),
        .readData (dmem_out)
    );

    mux2_to_1 wbMux (
        .input_a    (alu_result_out),
        .input_b    (dmem_out),
        .select_line(mem_to_reg),
        .mux_output (rf_write_data_out)
    );
    assign rf_we_out = reg_write_en;

    wire branch_taken =
           (branch_on_equal     && (reg_rs_data == reg_rd_data)) ||
           (branch_on_not_equal && (reg_rs_data != reg_rd_data));

    assign branch_pc = pc_plus_2 + (signImm << 1);          

    wire [15:0] signAddr = {{4{instruction[11]}}, instruction[11:0]}; 
    assign jump_pc = pc_plus_2 + (signAddr << 1);           

    assign pc_next = jump_flag    ? jump_pc   :
                     branch_taken ? branch_pc :
                                    pc_plus_2 ;
    assign reg_rs_data_out = reg_rs_data;
    assign reg_rd_data_out = reg_rd_data;
endmodule

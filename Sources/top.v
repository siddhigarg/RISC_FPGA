module top(input clk,input reset);

    wire [31:0] instruction_input;
    wire [31:0] data_input;
    wire [31:0] pc_out;
    wire [31:0] Datamem_address;
    wire [31:0] Datamem_data;
    wire MemReadOut;
    wire MemWriteOut;

    cpu_core cpu_core_inst(clk, reset, instruction_input, data_input, pc_out, Datamem_address, Datamem_data, MemReadOut, MemWriteOut);
    
    instruction_mem instruction_mem_inst(pc_out, clk, instruction_input);

    DataMemory data_mem_inst(Datamem_address, clk, Datamem_data, data_input, MemReadOut, MemWriteOut);

    endmodule
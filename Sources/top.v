module top(input clk,input reset, output tx_data_UART_OUT);

    wire [31:0] instruction_input;
    wire [31:0] data_input;
    wire [31:0] pc_out;
    wire [31:0] Datamem_address;
    wire [31:0] Datamem_data;
    wire MemReadOut;
    wire MemWriteOut;
    wire [31:0] tx_data;
    wire tx_rd_en;
    wire fifo_empty;
    wire write_en_fifo;


    cpu_core cpu_core_inst(clk, reset, instruction_input, data_input, pc_out, Datamem_address, Datamem_data, MemReadOut, MemWriteOut);

    assign write_en_fifo = (~&Datamem_address) & MemReadOut;
    
    inst_mem instruction_mem_inst(pc_out, clk, instruction_input);

    data_mem data_mem_inst(Datamem_address, clk, Datamem_data, data_input, MemReadOut, MemWriteOut);

    transmitter transmitter_inst(clk, reset, (~fifo_empty), tx_data, tx_data_UART_OUT, tx_rd_en);

    fifo fifo_inst(clk, reset, write_en_fifo, tx_rd_en, data_input, tx_data, fifo_empty);


    endmodule
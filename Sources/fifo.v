module FIFO(
    input             clk,
    input             reset,
    input             wr_en,
    input             rd_en,
    input      [31:0] data_in,
    output reg [31:0] data_out,
    output            empty
);
    reg [31:0] mem [0:63];
    reg [5:0]  rd_ptr = 6'd0;
    reg [5:0]  wr_ptr = 6'd0;
    wire [5:0] wr_next = wr_ptr + 6'd1;   // 6 bits, so it wraps correctly

    assign empty = (rd_ptr == wr_ptr);
   
    always @(posedge clk) begin
        if (reset) begin
            rd_ptr <= 6'd0;
            wr_ptr <= 6'd0;
        end else begin
            if (wr_en) begin     // a write when full is dropped
                mem[wr_ptr] <= data_in;
                wr_ptr      <= wr_next;
            end
            if (rd_en && !empty) begin    // independent of the write
                data_out <= mem[rd_ptr];
                rd_ptr   <= rd_ptr + 6'd1;
            end
        end
    end
endmodule
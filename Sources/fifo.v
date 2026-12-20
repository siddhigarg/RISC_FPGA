module FIFO(input clk, input reset ,input wr_en, input rd_en ,input [31:0] data_in, output reg [31:0] data_out, output  empty);
    reg [31:0] mem [0:63];
    reg [5:0] rd_ptr;
    reg [5:0] wr_ptr;

    always @(posedge clk) begin
        if(reset) begin
            rd_ptr <= 6'b000000;
            wr_ptr <= 6'b000000;
        end
        else begin
            if(wr_en && (rd_ptr!=((wr_ptr+1)))) begin
                mem[wr_ptr]<=data_in;
                wr_ptr<=wr_ptr + 1'b1;
            end
            else if (rd_en && (rd_ptr!=wr_ptr)) begin
                data_out<=mem[rd_ptr];
                rd_ptr<=rd_ptr+1;
            end
            else begin
                rd_ptr<=rd_ptr;
                wr_ptr<=wr_ptr;
            end
        end
    end
    assign full = (rd_ptr==((wr_ptr+1)));
    assign empty = (rd_ptr==wr_ptr);
endmodule
// UART transmitter, 8N1. Sends each 32-bit FIFO word as 4 bytes, LSB byte first.
//   tx_en    : FIFO has data (connect ~fifo_empty)
//   data_in  : FIFO data_out (NOT the data memory output)
//   tx_rd_en : one-clock pop request to the FIFO
//   tx_data  : serial line to the board's UART TX pin
module transmitter #(
    parameter CLKS_PER_BIT = 868          // 100 MHz / 115200 baud
)(
    input             clk,
    input             reset,              // synchronous, active high
    input             tx_en,
    input      [31:0] data_in,
    output reg        tx_data,
    output reg        tx_rd_en
);
    localparam IDLE  = 3'd0,
               WAIT  = 3'd1,              // FIFO sees tx_rd_en
               LOAD  = 3'd2,              // FIFO data_out is now valid
               START = 3'd3,
               DATA  = 3'd4,
               STOP  = 3'd5;

    reg [2:0]  state     = IDLE;
    reg [31:0] word      = 32'b0;
    reg [15:0] clk_count = 16'd0;         // supports CLKS_PER_BIT up to 65535
    reg [2:0]  bit_index = 3'd0;
    reg [1:0]  byte_index = 2'd0;

    wire bit_done = (clk_count == CLKS_PER_BIT - 1);

    initial begin
        tx_data  = 1'b1;
        tx_rd_en = 1'b0;
    end

    always @(posedge clk) begin
        if (reset) begin
            state      <= IDLE;
            tx_data    <= 1'b1;
            tx_rd_en   <= 1'b0;
            clk_count  <= 16'd0;
            bit_index  <= 3'd0;
            byte_index <= 2'd0;
        end else begin
            tx_rd_en <= 1'b0;

            // bit-period counter, runs only while a frame is on the line
            if (state == START || state == DATA || state == STOP)
                clk_count <= bit_done ? 16'd0 : clk_count + 16'd1;
            else
                clk_count <= 16'd0;

            case (state)
                IDLE: begin
                    tx_data <= 1'b1;
                    if (tx_en) begin      // pop only when there is data
                        tx_rd_en <= 1'b1;
                        state    <= WAIT;
                    end
                end
                WAIT: state <= LOAD;
                LOAD: begin
                    word       <= data_in;
                    byte_index <= 2'd0;
                    tx_data    <= 1'b0;   // start bit
                    state      <= START;
                end
                START: if (bit_done) begin
                    tx_data   <= word[0];
                    bit_index <= 3'd0;
                    state     <= DATA;
                end
                DATA: if (bit_done) begin
                    word <= word >> 1;    // LSB first
                    if (bit_index == 3'd7) begin
                        tx_data <= 1'b1;  // stop bit
                        state   <= STOP;
                    end else begin
                        tx_data   <= word[1];
                        bit_index <= bit_index + 3'd1;
                    end
                end
                STOP: if (bit_done) begin
                    if (byte_index == 2'd3)
                        state <= IDLE;
                    else begin
                        byte_index <= byte_index + 2'd1;
                        tx_data    <= 1'b0;
                        state      <= START;
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
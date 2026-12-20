module transmitter(input clk, input reset, input tx_en, input [31:0]data_in, output reg tx_data, output reg tx_rd_en);
    
    parameter idle_state = 2'b00 ;
    parameter start_state = 2'b01;
    parameter data_state = 2'b10;
    parameter exit_state = 2'b11;
    
    reg [1:0] state = idle_state;
    reg [7:0] data;
    reg [2:0] count_index = 3'b000; 

    always @(posedge clk) begin
        if(reset) begin
            tx_data <= 1'b1;
            state <= idle_state;
            tx_rd_en <= 1'b0;
            count_index <= 3'b000;
        end
        else begin
                tx_rd_en <= 1'b0; // Default state is low
                case (state)
                    idle_state : begin
                        tx_data <= 1'b1;
                         // Changed condition to check if data is available
                        state<=start_state;
                        data<=data_in;
                        tx_rd_en <= 1'b1; // Pulse high for exactly 1 cycle to pop the FIFO
                        count_index<=3'b000;
                    end
                    start_state : begin
                        if(tx_en) begin
                            state<=data_state;
                            tx_data<=1'b0;
                        end
                        else begin
                            state<=start_state;
                        end
                    end
                    data_state : begin
                        if(tx_en) begin
                            tx_data<=data[count_index];
                            if(count_index==3'b111) begin
                                state<=exit_state;
                            end
                            else begin
                                count_index <= count_index +3'b001;
                            end
                        end
                        else begin
                            state<=data_state;
                        end
                    end
                    exit_state : begin
                        if(tx_en) begin
                            tx_data <= 1'b1;
                            state<=idle_state;
                            count_index<=3'b000;
                        end
                        else begin 
                            state<=exit_state;
                        end
                    end
                    default: begin
                        state<=idle_state;
                        count_index<=3'b000;
                    end 
                endcase
        end
    end
    

endmodule
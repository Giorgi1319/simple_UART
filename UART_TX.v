module UART_TX #(
    parameter BAUD = 9600,
    parameter CLK_FREQ = 50_000_000
) (
    input  wire       clk,
    input  wire       rst,       
    input  wire [7:0]  data,
    input  wire       start,
    output reg        tx,
    output reg        busy
);


localparam BAUD_TICK = CLK_FREQ/BAUD;

localparam [1:0] IDLE = 2'b00,
                 LOAD = 2'b01,
                 TRANSMIT = 2'b10;

reg [1:0] state;

reg [9:0] tx_data;

reg [9:0] cnt_data;

reg [13:0] count_boud = 0;

always @(posedge clk) begin
    if (!rst) begin
            tx    <= 1'b1;           
            tx_data <= 10'h3FF;
            state <= IDLE;
            count_boud <= 0;
            cnt_data <= 0;
            busy <= 0;
    end else begin
    case(state)
    IDLE: begin
       if (start == 1) begin
            busy <= 1;
            state <= LOAD;
       end 
    end
    LOAD: begin
        tx_data <= {1'b1, data, 1'b0};
        state <= TRANSMIT;
    end
    TRANSMIT: begin
        if (count_boud == BAUD_TICK - 1) begin
                
            tx <= tx_data[cnt_data];
            cnt_data <= cnt_data + 1;
            if (cnt_data == 9) begin
                cnt_data <= 0;
                busy <= 0;
                state <= IDLE;
            end
            count_boud <= 0;
        
        end else begin
            count_boud <= count_boud + 1;
        end
    end
    endcase
    end
end






endmodule



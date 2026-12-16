module UART_RX #(
    parameter BAUD = 9600,
    parameter CLK_FREQ = 50_000_000
) (
    input wire           rst,
    input wire           rx,
    input wire           clk,
    output reg [7:0]     data,
    output reg           busy
);


localparam BOUD_TICK = ((CLK_FREQ/BAUD) - 1);

localparam IDLE = 2'b01,
           START = 2'b10,
           DATA = 2'b11;


reg [7:0] rx_data;

reg [13:0] wait_count;

reg [13:0] count;

reg [2:0] state = IDLE;

reg [4:0] bit_count = 0;

always @(posedge clk) begin
    if (!rst) begin
        count <= 0;
        wait_count <= 0;
        bit_count <= 0;
        rx_data <= 0;
        data <= 0;
        busy <= 0;
        state <= IDLE;
    end else begin

    case (state)
    IDLE: begin

        if (rx == 1'b0) begin
            if (wait_count == (BOUD_TICK / 2)) begin
                wait_count <= 0;
                busy <= 1;
                state <= START;
            end else begin
                wait_count <= wait_count + 1;
            end
        end else begin
            wait_count <= 0;          
        end
    end


    START: begin
        if (count == BOUD_TICK) begin
            rx_data[bit_count] <= rx;
            bit_count <= bit_count + 1; 
            count <= 0;
        end else begin
            count <= count + 1;
        end
        if (bit_count > 7) begin
            bit_count <= 0;
            state <= DATA;
        end
    end
    DATA: begin                             
        if (count == BOUD_TICK) begin
            count <= 0;
            if (rx == 1'b1) begin          
                data <= rx_data;
            end
            busy  <= 1'b0;                 
            state <= IDLE;
        end else begin
            count <= count + 1;
        end
    end

    endcase

    end
end

endmodule
`timescale 1ns/1ps
module UART_TX_tb;              

    
    reg        clk, rst, start;
    reg  [7:0] data;
    wire       tx, busy;

    
    UART_TX #(.CLK_FREQ(40), .BAUD(10)) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data(data),
        .tx(tx),
        .busy(busy)
    );

   
    initial clk = 0;
    always #5 clk = ~clk;


    initial begin
        rst = 0; start = 0; data = 0;   // hold reset (active-low)
        #20 rst = 1;                    // release reset


        @(posedge clk);
        data  <= 8'b1100_0101;
        start <= 1;
        @(posedge clk);
        start <= 0;

        wait (busy == 1);               // frame started
        wait (busy == 0);               // frame finished
        #100 $finish;
    end

endmodule
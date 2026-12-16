`timescale 1ns/1ps
module UART_RX_tb;

    localparam CLK_FREQ = 40;
    localparam BAUD     = 10;
    localparam CLK_PER  = 10;
    localparam BIT      = (CLK_FREQ / BAUD) * CLK_PER;   // 40 ns per bit

    reg        clk, rst, rx;
    wire [7:0] data;
    wire       busy;

    integer errors = 0;
    reg     busy_seen;

    UART_RX #(.CLK_FREQ(CLK_FREQ), .BAUD(BAUD)) dut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .data(data),
        .busy(busy)
    );

    initial clk = 0;
    always #(CLK_PER/2) clk = ~clk;

    always @(posedge busy) busy_seen = 1;

    task send_byte(input [7:0] b);
        integer i;
        begin
            rx = 1'b0;
            #(BIT);
            for (i = 0; i < 8; i = i + 1) begin
                rx = b[i];
                #(BIT);
            end
            rx = 1'b1;
            #(BIT);
        end
    endtask

    task check_byte(input [7:0] b);
        begin
            send_byte(b);
            if (data !== b) begin
                $display("FAIL: sent %b, received %b  (t=%0t)", b, data, $time);
                errors = errors + 1;
            end else begin
                $display("PASS: received %b", data);
            end
        end
    endtask

    initial begin
        rst = 0;
        rx  = 1;
        #(4*CLK_PER) rst = 1;
        #(4*BIT);

        @(negedge clk);

        // single bytes
        check_byte(8'b1100_0101);
        #(2*BIT);
        check_byte(8'h00);
        #(2*BIT);
        check_byte(8'hFF);
        #(2*BIT);

        // back-to-back bytes
        check_byte(8'hA5);
        check_byte(8'h3C);
        #(2*BIT);

        // glitch
        busy_seen = 0;
        rx = 1'b0;
        #(CLK_PER);
        rx = 1'b1;
        #(4*BIT);
        if (busy_seen) begin
            $display("FAIL: glitch was taken as a start bit");
            errors = errors + 1;
        end else begin
            $display("PASS: glitch ignored");
        end

        if (errors == 0) $display("=== ALL TESTS PASSED ===");
        else             $display("=== %0d TEST(S) FAILED ===", errors);
        $finish;
    end

endmodule

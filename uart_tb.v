`timescale 1ns/1ps

module uart_tb;

reg clk, rst, tx_start;
reg [7:0] data_in;
wire tx_line, tx_busy;
wire [7:0] data_out;
wire data_ready, parity_error;

// Instantiate Transmitter
uart_tx TX (
    .clk(clk),
    .rst(rst),
    .tx_start(tx_start),
    .data_in(data_in),
    .tx_line(tx_line),
    .tx_busy(tx_busy)
);

// Instantiate Receiver - connected directly to TX output
uart_rx RX (
    .clk(clk),
    .rst(rst),
    .rx_line(tx_line),
    .data_out(data_out),
    .data_ready(data_ready),
    .parity_error(parity_error)
);

// Clock generation: 10ns period
always #5 clk = ~clk;

// Task to send a byte and check it was received correctly
task send_byte(input [7:0] byte_to_send);
    begin
        @(posedge clk);
        data_in = byte_to_send;
        tx_start = 1;
        @(posedge clk);
        tx_start = 0;

        // Wait for data_ready pulse from receiver
        wait(data_ready == 1);

        if (data_out === byte_to_send && parity_error === 0)
            $display("PASS: Sent 8'h%0h | Received 8'h%0h | Parity OK", byte_to_send, data_out);
        else
            $display("FAIL: Sent 8'h%0h | Received 8'h%0h | Parity Error=%b", byte_to_send, data_out, parity_error);

        wait(data_ready == 0);
        #50;
    end
endtask

initial begin
    $dumpfile("uart.vcd");
    $dumpvars(0, uart_tb);

    clk = 0; rst = 1; tx_start = 0; data_in = 0;
    #20 rst = 0;
    #20;

    // Test multiple bytes
    send_byte(8'hA5);  // 10100101
    send_byte(8'h3C);  // 00111100
    send_byte(8'hFF);  // 11111111
    send_byte(8'h00);  // 00000000
    send_byte(8'h7E);  // 01111110

    #100;
    $finish;
end

endmodule
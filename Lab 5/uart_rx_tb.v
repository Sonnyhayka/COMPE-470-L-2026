`timescale 1ns / 1ps
module uart_rx_tb;
    reg clk = 0;
    reg rst = 0;
    reg rx = 1;
    wire tx;
    real bit_time = 1e9 / 9600.0;
    integer nsent = 20;
    integer got = 0;
    integer errors = 0;
    integer i, j, k;
    reg [7:0] b;
    reg [7:0] r;
    uart_rx uut (
        .clk(clk),
        .rst(rst),
        .data_rx(rx),
        .data_tx(tx)
    );
    always #5 clk = ~clk;
    initial begin
        #1000;
        for (i = 0; i < nsent; i = i + 1) begin
            b = 8'h41 + i;
            rx = 0;
            #(bit_time);
            for (j = 0; j < 8; j = j + 1) begin
                rx = b[j];
                #(bit_time);
            end
            rx = 1;
            #(bit_time);
        end
        #(bit_time * 30);
        if (got != nsent || errors != 0) $fatal(1, "uart_rx_tb: sent %0d, echoed %0d, %0d wrong", nsent, got, errors);
        $display("uart_rx_tb: PASS (%0d bytes echoed)", got);
        $finish;
    end
    always begin
        @(negedge tx);
        #(bit_time * 1.5);
        for (k = 0; k < 8; k = k + 1) begin
            r[k] = tx;
            #(bit_time);
        end
        if (tx !== 1'b1 || r !== 8'h41 + got) begin
            $display("FAIL byte %0d: got %h", got, r);
            errors = errors + 1;
        end
        got = got + 1;
    end
endmodule

`timescale 1ns / 1ps
module uart_rx (
    input clk,
    input rst,
    input data_rx,
    output data_tx
);
    localparam [1:0] IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;
    localparam [13:0] BAUD_MAX = 14'd10416;
    localparam [13:0] BAUD_HALF = 14'd5208;
    reg [1:0] state = IDLE;
    reg [13:0] baud = 14'd0;
    reg [2:0] index = 3'd0;
    reg [7:0] data_in = 8'd0;
    reg rx_done = 1'b0;
    reg rx_sync_1 = 1'b1;
    reg rx_sync_2 = 1'b1;
    always @(posedge clk) begin
        rx_sync_1 <= data_rx;
        rx_sync_2 <= rx_sync_1;
    end
    uart_tx transmitter (
        .clk(clk),
        .rst(rst),
        .tx_start(rx_done),
        .data_in(data_in),
        .data_out(data_tx),
        .done()
    );
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            rx_done <= 1'b0;
            baud <= 14'd0;
            index <= 3'd0;
            data_in <= 8'd0;
        end else begin
            case (state)
                IDLE: begin
                    rx_done <= 1'b0;
                    baud <= 14'd0;
                    index <= 3'd0;
                    if (rx_sync_2 == 1'b0) begin
                        state <= START;
                    end
                end
                START: begin
                    if (baud < BAUD_HALF) begin
                        baud <= baud + 14'd1;
                    end else begin
                        baud <= 14'd0;
                        if (rx_sync_2 == 1'b0) begin
                            state <= DATA;
                        end else begin
                            state <= IDLE;
                        end
                    end
                end
                DATA: begin
                    if (baud < BAUD_MAX) begin
                        baud <= baud + 14'd1;
                    end else begin
                        baud <= 14'd0;
                        data_in[index] <= rx_sync_2;
                        if (index < 3'd7) begin
                            index <= index + 3'd1;
                        end else begin
                            index <= 3'd0;
                            state <= STOP;
                        end
                    end
                end
                STOP: begin
                    if (baud < BAUD_MAX) begin
                        baud <= baud + 14'd1;
                    end else begin
                        baud <= 14'd0;
                        if (rx_sync_2 == 1'b1) begin
                            rx_done <= 1'b1;
                        end
                        state <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule

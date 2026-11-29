`timescale 1ns / 1ps
module uart_tx (
    input clk,
    input rst,
    input tx_start,
    input [7:0] data_in,
    output reg data_out = 1'b1,
    output reg done = 1'b0
);
    localparam [1:0] IDLE = 2'd0, START = 2'd1, SEND = 2'd2, STOP = 2'd3;
    localparam [13:0] BAUD_MAX = 14'd10415;
    reg [1:0] state = IDLE;
    reg [13:0] baud = 14'd0;
    reg [2:0] index = 3'd0;
    reg [7:0] data_buff = 8'd0;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            data_out <= 1'b1;
            done <= 1'b0;
            baud <= 14'd0;
            index <= 3'd0;
            data_buff <= 8'd0;
        end else begin
            case (state)
                IDLE: begin
                    data_out <= 1'b1;
                    done <= 1'b0;
                    baud <= 14'd0;
                    index <= 3'd0;
                    if (tx_start) begin
                        data_buff <= data_in;
                        state <= START;
                    end
                end
                START: begin
                    data_out <= 1'b0;
                    if (baud < BAUD_MAX) begin
                        baud <= baud + 14'd1;
                    end else begin
                        baud <= 14'd0;
                        state <= SEND;
                    end
                end
                SEND: begin
                    data_out <= data_buff[index];
                    if (baud < BAUD_MAX) begin
                        baud <= baud + 14'd1;
                    end else begin
                        baud <= 14'd0;
                        if (index < 3'd7) begin
                            index <= index + 3'd1;
                        end else begin
                            index <= 3'd0;
                            state <= STOP;
                        end
                    end
                end
                STOP: begin
                    data_out <= 1'b1;
                    if (baud < BAUD_MAX) begin
                        baud <= baud + 14'd1;
                    end else begin
                        baud <= 14'd0;
                        done <= 1'b1;
                        state <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule

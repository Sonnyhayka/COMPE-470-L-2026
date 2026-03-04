`timescale 1ns / 1ps
module UART(
    input clk, rst, tx_start,
    input [7:0] data_in,
    output reg data_out,
    output reg done
);
    reg [2:0] state;
    reg [13:0] baud;
    reg [3:0] index;
    reg [7:0] data_buff;
    // State encoding
    localparam [2:0] IDLE = 3'd0, START = 3'd1, SEND = 3'd2, STOP = 3'd3;
    // Baud rate calculation: 100MHz / 9600 baud = 10416.67 clock cycles per bit
    localparam [13:0] BAUD_MAX = 14'd10416;
    // State machine for UART transmission
    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            state <= IDLE;
            data_out <= 1'b1;
            done <= 1'b0;
            baud <= 14'd0;
            index <= 4'd0;
            data_buff <= 8'd0;
        end else begin
            case (state)
                IDLE: begin
                    data_out <= 1'b1;
                    baud <= 14'd0;
                    index <= 4'd0;
                    done <= 1'b0;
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
                        if (index < 4'd7) begin
                            index <= index + 4'd1;
                        end else begin
                            index <= 4'd0;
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
                default: begin
                    data_out <= 1'b1;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule
`timescale 1ns / 1ps


module UART_RX(
    input clk,rst,data_rx,
    output data_tx // Send back to PC
    );
reg rx_done = 1'b0;
reg [2:0] state = 3'd0;
reg [3:0] index = 4'd0;
reg [7:0] data_in = 8'd0;
reg [13:0] baud = 14'd0;

// Synchonize 
reg rx_sync_1 = 1'b1;
reg rx_sync_2 = 1'b1;
always @(posedge clk) begin
    rx_sync_1 <= data_rx;
    rx_sync_2 <= rx_sync_1;
end

// Standard and 1/2 baud rates for 9600 at 100MHz
localparam [13:0] BAUD_MAX = 14'd10416;
localparam [13:0] BAUD_HALF = 14'd5208;

// State encoding for the receiver state machine
localparam [2:0] IDLE = 3'd0, START_RX = 3'd1, STORE_RX = 3'd2, STOP_RX = 3'd3;

// Instantiate the UART transmitter to send data back to PC
UART transmitter (
    .clk(clk), 
    .rst(rst),
    .tx_start(rx_done),
    .data_in(data_in), 
    .data_out(data_tx)
);

// State machine for UART reception
always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            rx_done <= 1'b0;
            baud <= 14'd0;
            index <= 4'd0;
            data_in <= 8'd0;
        end else begin
            case (state)
                // In the IDLE state, we wait for a potential start bit (data_rx goes low)
                IDLE: begin
                    rx_done <= 1'b0;
                    baud <= 14'd0;
                    index <= 4'd0;
                    // Detect potential start bit
                    if (rx_sync_2 == 1'b0) begin
                        state <= START_RX;
                    end
                end
                // In the START_RX state, we wait for half a bit period to sample the middle of the start bit
                START_RX: begin
                    if (baud < BAUD_HALF) begin
                        baud <= baud + 14'd1;
                    end else begin
                        baud <= 14'd0;
                        // Verify the start bit is still 0
                        if (rx_sync_2 == 1'b0) begin 
                            state <= STORE_RX;
                        end else begin
                            state <= IDLE; // False start bit, return to IDLE
                        end
                    end
                end

                // In the STORE_RX state, we wait a full bit period to sample each data bit
                STORE_RX: begin
                    // Wait a full bit period to sample the middle of the next data bit
                    if (baud < BAUD_MAX) begin
                        baud <= baud + 14'd1;
                    end else begin
                        baud <= 14'd0;
                        data_in[index] <= rx_sync_2; // Sample the synchronized data
                        // Move to the next bit or stop if we've received all 8 bits
                        if (index < 4'd7) begin
                            index <= index + 4'd1;
                        end else begin
                            index <= 4'd0;
                            state <= STOP_RX;
                        end
                    end
                end
                // In the STOP_RX state, we wait a full bit period to sample the stop bit
                STOP_RX: begin
                    // Wait a full bit period to reach the middle of the STOP bit
                    if (baud < BAUD_MAX) begin
                        baud <= baud + 14'd1;
                    end else begin
                        if (rx_sync_2 == 1'b1) begin
                            rx_done <= 1'b1; // Trigger the transmitter
                        end
                        state <= IDLE;
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end
endmodule

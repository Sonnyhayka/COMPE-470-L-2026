`timescale 1ns / 1ps
module time_counter (
    input CLK,
    input RST,
    input clk_1hz,
    input enable,
    input minup_pulse,
    input hourup_pulse,
    output reg [3:0] hourten,
    output reg [3:0] hour,
    output reg [3:0] minten,
    output reg [3:0] min
);
    reg clk_1hz_prev;
    reg minup_hold;
    reg hourup_hold;
    wire tick = clk_1hz & ~clk_1hz_prev;
    wire min_inc = (enable & tick) | minup_pulse | minup_hold;
    wire hour_inc = (hourup_pulse | hourup_hold) & ~min_inc;
    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            clk_1hz_prev <= 1'b0;
            minup_hold <= 1'b0;
            hourup_hold <= 1'b0;
        end else begin
            clk_1hz_prev <= clk_1hz;
            minup_hold <= (minup_pulse | minup_hold) & enable & tick;
            hourup_hold <= (hourup_pulse | hourup_hold) & min_inc;
        end
    end
    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            hourten <= 4'd1;
            hour <= 4'd2;
            minten <= 4'd0;
            min <= 4'd0;
        end else begin
            if (min_inc) begin
                if (min == 4'd9) begin
                    min <= 4'd0;
                    if (minten == 4'd5) begin
                        minten <= 4'd0;
                        if (hourten == 4'd1 && hour == 4'd2) begin
                            hourten <= 4'd0;
                            hour <= 4'd1;
                        end else if (hourten == 4'd0 && hour == 4'd9) begin
                            hourten <= 4'd1;
                            hour <= 4'd0;
                        end else begin
                            hour <= hour + 4'd1;
                        end
                    end else begin
                        minten <= minten + 4'd1;
                    end
                end else begin
                    min <= min + 4'd1;
                end
            end
            if (hour_inc) begin
                if (hourten == 4'd1 && hour == 4'd2) begin
                    hourten <= 4'd0;
                    hour <= 4'd1;
                end else if (hourten == 4'd0 && hour == 4'd9) begin
                    hourten <= 4'd1;
                    hour <= 4'd0;
                end else begin
                    hour <= hour + 4'd1;
                end
            end
        end
    end
endmodule

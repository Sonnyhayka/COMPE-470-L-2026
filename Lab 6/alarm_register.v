`timescale 1ns / 1ps
module alarm_register (
    input CLK,
    input RST,
    input minup_pulse,
    input hourup_pulse,
    output reg [3:0] alarm_hourten,
    output reg [3:0] alarm_hour,
    output reg [3:0] alarm_minten,
    output reg [3:0] alarm_min
);
    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            alarm_hourten <= 4'd1;
            alarm_hour <= 4'd2;
            alarm_minten <= 4'd0;
            alarm_min <= 4'd0;
        end else begin
            if (minup_pulse) begin
                if (alarm_min == 4'd9) begin
                    alarm_min <= 4'd0;
                    if (alarm_minten == 4'd5) begin
                        alarm_minten <= 4'd0;
                        if (alarm_hourten == 4'd1 && alarm_hour == 4'd2) begin
                            alarm_hourten <= 4'd0;
                            alarm_hour <= 4'd1;
                        end else if (alarm_hourten == 4'd0 && alarm_hour == 4'd9) begin
                            alarm_hourten <= 4'd1;
                            alarm_hour <= 4'd0;
                        end else begin
                            alarm_hour <= alarm_hour + 4'd1;
                        end
                    end else begin
                        alarm_minten <= alarm_minten + 4'd1;
                    end
                end else begin
                    alarm_min <= alarm_min + 4'd1;
                end
            end
            if (hourup_pulse) begin
                if (alarm_hourten == 4'd1 && alarm_hour == 4'd2) begin
                    alarm_hourten <= 4'd0;
                    alarm_hour <= 4'd1;
                end else if (alarm_hourten == 4'd0 && alarm_hour == 4'd9) begin
                    alarm_hourten <= 4'd1;
                    alarm_hour <= 4'd0;
                end else begin
                    alarm_hour <= alarm_hour + 4'd1;
                end
            end
        end
    end
endmodule

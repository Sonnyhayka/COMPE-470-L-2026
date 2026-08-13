`timescale 1ns / 1ps
module clock_divider (
    input CLK,
    input RST,
    output reg clk_1hz,
    output reg clk_fast
);
    parameter ONE_HZ_MAX = 26'd49_999_999;
    parameter FAST_CLK_MAX = 17'd99_999;
    reg [25:0] cnt_1hz;
    reg [16:0] cnt_fast;
    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            cnt_1hz <= 26'd0;
            clk_1hz <= 1'b0;
        end else if (cnt_1hz == ONE_HZ_MAX) begin
            cnt_1hz <= 26'd0;
            clk_1hz <= ~clk_1hz;
        end else begin
            cnt_1hz <= cnt_1hz + 26'd1;
        end
    end
    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            cnt_fast <= 17'd0;
            clk_fast <= 1'b0;
        end else if (cnt_fast == FAST_CLK_MAX) begin
            cnt_fast <= 17'd0;
            clk_fast <= ~clk_fast;
        end else begin
            cnt_fast <= cnt_fast + 17'd1;
        end
    end
endmodule

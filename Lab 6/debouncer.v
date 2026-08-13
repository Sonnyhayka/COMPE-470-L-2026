`timescale 1ns / 1ps
module debouncer (
    input CLK,
    input RST,
    input btn_in,
    output reg btn_pulse
);
    parameter DEBOUNCE_MAX = 20'd999_999;
    reg [19:0] counter;
    reg btn_stable;
    reg btn_prev;
    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            counter <= 20'd0;
            btn_stable <= 1'b0;
        end else if (btn_in != btn_stable) begin
            if (counter == DEBOUNCE_MAX) begin
                btn_stable <= btn_in;
                counter <= 20'd0;
            end else begin
                counter <= counter + 20'd1;
            end
        end else begin
            counter <= 20'd0;
        end
    end
    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            btn_prev <= 1'b0;
            btn_pulse <= 1'b0;
        end else begin
            btn_prev <= btn_stable;
            btn_pulse <= btn_stable & ~btn_prev;
        end
    end
endmodule

`timescale 1ns / 1ps
module digital_clock_top (
    input CLK,
    input [1:0] sw,
    input btnC,
    input btnU,
    input btnR,
    output [6:0] seg,
    output [3:0] an,
    output dp,
    output [2:0] led
);
    wire RST = btnC;
    wire [1:0] mode = sw;
    wire clk_1hz;
    wire clk_fast;
    wire hourup_pulse;
    wire minup_pulse;
    wire [3:0] clk_hourten, clk_hour, clk_minten, clk_min;
    wire [3:0] alarm_hourten, alarm_hour, alarm_minten, alarm_min;
    reg [3:0] disp_digit3, disp_digit2, disp_digit1, disp_digit0;
    reg alarm_active;
    reg alarm_armed;
    reg [2:0] alarm_timer;
    reg clk_1hz_prev_top;
    clock_divider u_clk_div (
        .CLK(CLK),
        .RST(RST),
        .clk_1hz(clk_1hz),
        .clk_fast(clk_fast)
    );
    debouncer u_debounce_hourup (
        .CLK(CLK),
        .RST(RST),
        .btn_in(btnU),
        .btn_pulse(hourup_pulse)
    );
    debouncer u_debounce_minup (
        .CLK(CLK),
        .RST(RST),
        .btn_in(btnR),
        .btn_pulse(minup_pulse)
    );
    wire clk_count_enable = (mode == 2'b00) || (mode == 2'b10);
    wire clk_minup = (mode != 2'b01) ? minup_pulse : 1'b0;
    wire clk_hourup = (mode != 2'b01) ? hourup_pulse : 1'b0;
    time_counter u_time_counter (
        .CLK(CLK),
        .RST(RST),
        .clk_1hz(clk_1hz),
        .enable(clk_count_enable),
        .minup_pulse(clk_minup),
        .hourup_pulse(clk_hourup),
        .hourten(clk_hourten),
        .hour(clk_hour),
        .minten(clk_minten),
        .min(clk_min)
    );
    wire alarm_minup = (mode == 2'b01) ? minup_pulse : 1'b0;
    wire alarm_hourup = (mode == 2'b01) ? hourup_pulse : 1'b0;
    alarm_register u_alarm_reg (
        .CLK(CLK),
        .RST(RST),
        .minup_pulse(alarm_minup),
        .hourup_pulse(alarm_hourup),
        .alarm_hourten(alarm_hourten),
        .alarm_hour(alarm_hour),
        .alarm_minten(alarm_minten),
        .alarm_min(alarm_min)
    );
    always @(*) begin
        if (mode == 2'b01) begin
            disp_digit3 = alarm_hourten;
            disp_digit2 = alarm_hour;
            disp_digit1 = alarm_minten;
            disp_digit0 = alarm_min;
        end else begin
            disp_digit3 = clk_hourten;
            disp_digit2 = clk_hour;
            disp_digit1 = clk_minten;
            disp_digit0 = clk_min;
        end
    end
    display_mux u_display (
        .clk_fast(clk_fast),
        .RST(RST),
        .digit3(disp_digit3),
        .digit2(disp_digit2),
        .digit1(disp_digit1),
        .digit0(disp_digit0),
        .anode(an),
        .seg(seg)
    );
    assign dp = 1'b1;
    wire alarm_match = (clk_hourten == alarm_hourten) && (clk_hour == alarm_hour) && (clk_minten == alarm_minten) && (clk_min == alarm_min);
    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            clk_1hz_prev_top <= 1'b0;
        end else begin
            clk_1hz_prev_top <= clk_1hz;
        end
    end
    wire tick_top = clk_1hz & ~clk_1hz_prev_top;
    always @(posedge CLK or posedge RST) begin
        if (RST) begin
            alarm_active <= 1'b0;
            alarm_timer <= 3'd0;
            alarm_armed <= 1'b0;
        end else if (mode == 2'b10) begin
            if (!alarm_match) begin
                alarm_armed <= 1'b1;
            end
            if (alarm_match && alarm_armed && !alarm_active) begin
                alarm_active <= 1'b1;
                alarm_timer <= 3'd0;
            end else if (alarm_active && tick_top) begin
                if (alarm_timer == 3'd4) begin
                    alarm_active <= 1'b0;
                    alarm_timer <= 3'd0;
                    alarm_armed <= 1'b0;
                end else begin
                    alarm_timer <= alarm_timer + 3'd1;
                end
            end
        end else begin
            alarm_active <= 1'b0;
            alarm_timer <= 3'd0;
            alarm_armed <= 1'b0;
        end
    end
    assign led[0] = alarm_active;
    assign led[1] = (mode == 2'b01);
    assign led[2] = (mode == 2'b10);
endmodule

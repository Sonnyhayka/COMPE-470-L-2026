`timescale 1ns / 1ps
module digital_clock_tb;
    reg CLK;
    reg [1:0] sw;
    reg btnC;
    reg btnU;
    reg btnR;
    wire [6:0] seg;
    wire [3:0] an;
    wire dp;
    wire [2:0] led;
    digital_clock_top uut (
        .CLK(CLK),
        .sw(sw),
        .btnC(btnC),
        .btnU(btnU),
        .btnR(btnR),
        .seg(seg),
        .an(an),
        .dp(dp),
        .led(led)
    );
    defparam uut.u_clk_div.ONE_HZ_MAX = 4;
    defparam uut.u_clk_div.FAST_CLK_MAX = 1;
    defparam uut.u_debounce_hourup.DEBOUNCE_MAX = 3;
    defparam uut.u_debounce_minup.DEBOUNCE_MAX = 3;
    initial CLK = 0;
    always #5 CLK = ~CLK;
    task press_button;
        input integer btn_select;
        begin
            if (btn_select == 0) begin
                btnU = 1;
                #200;
                btnU = 0;
                #200;
            end else begin
                btnR = 1;
                #200;
                btnR = 0;
                #200;
            end
        end
    endtask
    task wait_ticks;
        input integer n;
        integer i;
        begin
            for (i = 0; i < n; i = i + 1) begin
                #100;
            end
        end
    endtask
    integer ref_m = 0;
    integer alarm_m = 0;
    integer quiet = 0;
    integer errors = 0;
    integer alarm_rises = 0;
    integer alarm_on_cycles = 0;
    integer target;
    integer h12;
    reg led0_prev = 0;
    reg checking = 0;
    always @(posedge CLK) begin
        if (btnC) begin
            ref_m = 0;
            alarm_m = 0;
            quiet = 0;
        end else begin
            if ((uut.clk_count_enable & uut.u_time_counter.tick) | uut.clk_minup | uut.clk_hourup | uut.alarm_minup | uut.alarm_hourup)
                quiet = 0;
            else
                quiet = quiet + 1;
            ref_m = (ref_m + ((uut.clk_count_enable & uut.u_time_counter.tick) ? 1 : 0) + (uut.clk_minup ? 1 : 0) + (uut.clk_hourup ? 60 : 0)) % 720;
            alarm_m = (alarm_m + (uut.alarm_minup ? 1 : 0) + (uut.alarm_hourup ? 60 : 0)) % 720;
        end
        #1;
        if (checking && quiet >= 2) begin
            h12 = (ref_m / 60 == 0) ? 12 : ref_m / 60;
            if (uut.clk_hourten !== h12 / 10 || uut.clk_hour !== h12 % 10 || uut.clk_minten !== (ref_m % 60) / 10 || uut.clk_min !== ref_m % 10) begin
                $display("FAIL clock %0d%0d:%0d%0d expected %0d:%0d%0d", uut.clk_hourten, uut.clk_hour, uut.clk_minten, uut.clk_min, h12, (ref_m % 60) / 10, ref_m % 10);
                errors = errors + 1;
            end
            h12 = (alarm_m / 60 == 0) ? 12 : alarm_m / 60;
            if (uut.alarm_hourten !== h12 / 10 || uut.alarm_hour !== h12 % 10 || uut.alarm_minten !== (alarm_m % 60) / 10 || uut.alarm_min !== alarm_m % 10) begin
                $display("FAIL alarm %0d%0d:%0d%0d expected %0d:%0d%0d", uut.alarm_hourten, uut.alarm_hour, uut.alarm_minten, uut.alarm_min, h12, (alarm_m % 60) / 10, alarm_m % 10);
                errors = errors + 1;
            end
        end
        if (checking && led[0] && sw != 2'b10) begin
            $display("FAIL alarm LED on outside mode 2");
            errors = errors + 1;
        end
        if (checking && led[0] && !led0_prev) begin
            alarm_rises = alarm_rises + 1;
            if (!uut.alarm_match) begin
                $display("FAIL alarm LED turned on when clock does not match alarm");
                errors = errors + 1;
            end
        end
        if (checking && led[0]) alarm_on_cycles = alarm_on_cycles + 1;
        if (led[1] !== (sw == 2'b01) || led[2] !== (sw == 2'b10)) begin
            $display("FAIL mode LEDs %b%b for mode %b", led[2], led[1], sw);
            errors = errors + 1;
        end
        led0_prev = led[0];
    end
    initial begin
        $monitor("Time=%0t | Mode=%b | Clock=%d%d:%d%d | Alarm=%d%d:%d%d | AlarmLED=%b",
            $time, sw,
            uut.clk_hourten, uut.clk_hour, uut.clk_minten, uut.clk_min,
            uut.alarm_hourten, uut.alarm_hour, uut.alarm_minten, uut.alarm_min,
            led[0]);
    end
    initial begin
        sw = 2'b00;
        btnC = 0;
        btnU = 0;
        btnR = 0;
        $display("TEST 1: Reset");
        #20;
        btnC = 1;
        #100;
        btnC = 0;
        #100;
        checking = 1;
        $display("TEST 2: Mode 0 Clock Counting Alarm Off");
        sw = 2'b00;
        wait_ticks(10);
        $display("TEST 3: Mode 0 Manual Time Adjustment");
        press_button(0);
        press_button(0);
        press_button(0);
        press_button(1);
        press_button(1);
        press_button(1);
        press_button(1);
        press_button(1);
        #500;
        $display("TEST 4: Mode 1 Alarm Setting");
        sw = 2'b01;
        #200;
        target = (ref_m + 3) % 720;
        while (alarm_m % 60 != target % 60) press_button(1);
        while (alarm_m != target) press_button(0);
        #500;
        $display("TEST 5: Mode 2 Clock Counting Alarm On");
        sw = 2'b10;
        #200;
        wait_ticks(80);
        if (alarm_rises != 1 || alarm_on_cycles < 40 || alarm_on_cycles > 60) begin
            $display("FAIL alarm rang %0d times for %0d cycles", alarm_rises, alarm_on_cycles);
            errors = errors + 1;
        end
        $display("TEST 6: Rollover Test");
        btnC = 1;
        #100;
        btnC = 0;
        #100;
        sw = 2'b00;
        wait_ticks(120);
        $display("TEST 7: Simulation Complete");
        #1000;
        if (uut.clk_hourten !== 4'd0 || uut.clk_hour !== 4'd2) begin
            $display("FAIL rollover: clock %0d%0d:%0d%0d, expected 02:xx", uut.clk_hourten, uut.clk_hour, uut.clk_minten, uut.clk_min);
            errors = errors + 1;
        end
        if (errors != 0) $fatal(1, "digital_clock_tb: %0d errors", errors);
        $display("digital_clock_tb: PASS");
        $finish;
    end
    initial begin
        $dumpfile("digital_clock_tb.vcd");
        $dumpvars(0, digital_clock_tb);
    end
endmodule

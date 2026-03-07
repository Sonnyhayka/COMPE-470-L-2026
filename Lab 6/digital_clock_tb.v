`timescale 1ns / 1ps

module digital_clock_tb;

    reg CLK;
    reg  [1:0]  sw;
    reg btnC;
    reg btnU;
    reg btnR;
    wire [6:0] seg;
    wire [3:0] an;
    wire dp;
    wire [2:0] led;

    digital_clock_top uut (
        .CLK  (CLK),
        .sw   (sw),
        .btnC (btnC),
        .btnU (btnU),
        .btnR (btnR),
        .seg  (seg),
        .an   (an),
        .dp   (dp),
        .led  (led)
    );

    defparam uut.u_clk_div.ONE_HZ_MAX  = 4;
    defparam uut.u_clk_div.FAST_CLK_MAX = 1;

    defparam uut.u_debounce_hourup.DEBOUNCE_MAX = 3;
    defparam uut.u_debounce_minup.DEBOUNCE_MAX  = 3;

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

    initial begin
        $monitor("Time=%0t | Mode=%b | Clock=%d%d:%d%d | Alarm=%d%d:%d%d | AlarmLED=%b",
            $time, sw,
            uut.clk_hourten, uut.clk_hour, uut.clk_minten, uut.clk_min,
            uut.alarm_hourten, uut.alarm_hour, uut.alarm_minten, uut.alarm_min,
            led[0]);
    end

    initial begin
        sw   = 2'b00;
        btnC = 0;
        btnU = 0;
        btnR = 0;

        $display("\n=== TEST 1: Reset ===");
        #20;
        btnC = 1;
        #100;
        btnC = 0;
        #100;

        $display("\n=== TEST 2: Mode 0 - Clock Counting (Alarm Off) ===");
        sw = 2'b00;
        wait_ticks(10);

        $display("\n=== TEST 3: Mode 0 - Manual Time Adjustment ===");
        press_button(0);
        press_button(0);
        press_button(0);
        press_button(1);
        press_button(1);
        press_button(1);
        press_button(1);
        press_button(1);
        #500;

        $display("\nTEST 4: Mode 1 - Alarm Setting");
        sw = 2'b01;
        #200;

        press_button(0);
        press_button(0);
        press_button(1);
        press_button(1);
        press_button(1);
        #500;

        $display("\nTEST 5: Mode 2 - Clock Counting (Alarm On)");
        sw = 2'b10;
        #200;

        wait_ticks(80);

        $display("\nTEST 6: Rollover Test");
        btnC = 1;
        #100;
        btnC = 0;
        #100;

        sw = 2'b00;
        wait_ticks(120);

        $display("\nTEST 7: Simulation Complete");
        #1000;
        $finish;
    end

    initial begin
        $dumpfile("digital_clock_tb.vcd");
        $dumpvars(0, digital_clock_tb);
    end

endmodule
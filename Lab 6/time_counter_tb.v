`timescale 1ns / 1ps
module time_counter_tb;
    reg CLK;
    reg RST;
    reg clk_1hz;
    reg enable;
    reg minup_pulse;
    reg hourup_pulse;
    wire [3:0] hourten, hour, minten, min;
    integer ref_m;
    integer errors;
    integer i;
    integer h12;
    reg t, m, h;
    time_counter uut (
        .CLK(CLK),
        .RST(RST),
        .clk_1hz(clk_1hz),
        .enable(enable),
        .minup_pulse(minup_pulse),
        .hourup_pulse(hourup_pulse),
        .hourten(hourten),
        .hour(hour),
        .minten(minten),
        .min(min)
    );
    initial CLK = 0;
    always #5 CLK = ~CLK;
    task step;
        input tk;
        input mu;
        input hu;
        begin
            clk_1hz = tk;
            minup_pulse = mu;
            hourup_pulse = hu;
            @(posedge CLK);
            #1;
            clk_1hz = 0;
            minup_pulse = 0;
            hourup_pulse = 0;
            repeat (4) @(posedge CLK);
            #1;
            ref_m = (ref_m + ((tk & enable) ? 1 : 0) + (mu ? 1 : 0) + (hu ? 60 : 0)) % 720;
        end
    endtask
    task check;
        begin
            h12 = (ref_m / 60 == 0) ? 12 : ref_m / 60;
            if (hourten !== h12 / 10 || hour !== h12 % 10 || minten !== (ref_m % 60) / 10 || min !== ref_m % 10) begin
                $display("FAIL got %0d%0d:%0d%0d expected %0d:%0d%0d", hourten, hour, minten, min, h12, (ref_m % 60) / 10, ref_m % 10);
                errors = errors + 1;
            end
        end
    endtask
    initial begin
        RST = 1;
        clk_1hz = 0;
        enable = 1;
        minup_pulse = 0;
        hourup_pulse = 0;
        errors = 0;
        ref_m = 0;
        repeat (2) @(posedge CLK);
        #1 RST = 0;
        @(posedge CLK);
        #1;
        check;
        step(0, 1, 0); check;
        step(1, 0, 0); check;
        step(1, 1, 0); check;
        step(0, 0, 1); check;
        for (i = 0; i < 55; i = i + 1) step(0, 1, 0);
        check;
        step(1, 0, 1); check;
        step(0, 1, 1); check;
        step(1, 1, 1); check;
        enable = 0;
        step(1, 0, 0); check;
        step(1, 1, 1); check;
        for (i = 0; i < 3000; i = i + 1) begin
            enable = $random;
            t = $random;
            m = $random;
            h = $random;
            step(t, m, h);
            check;
        end
        if (errors != 0) $fatal(1, "time_counter_tb: %0d errors", errors);
        $display("time_counter_tb: PASS");
        $finish;
    end
endmodule

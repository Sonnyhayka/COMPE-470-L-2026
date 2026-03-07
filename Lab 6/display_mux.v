module display_mux (
    input clk_fast,
    input RST,
    input  [3:0] digit3,
    input  [3:0] digit2,
    input  [3:0] digit1,
    input  [3:0] digit0,
    output reg  [3:0] anode,
    output [6:0] seg
);

    reg [1:0] sel;
    reg [3:0] current_bcd;

    always @(posedge clk_fast or posedge RST) begin
        if (RST)
            sel <= 2'b00;
        else
            sel <= sel + 1'b1;
    end

    always @(*) begin
        case (sel)
            2'b00: begin
                anode = 4'b1110;
                current_bcd = digit0;
            end
            2'b01: begin
                anode = 4'b1101;
                current_bcd = digit1;
            end
            2'b10: begin
                anode = 4'b1011;
                current_bcd = digit2;
            end
            2'b11: begin
                anode = 4'b0111;
                current_bcd = digit3;
            end
            default: begin
                anode = 4'b1111;
                current_bcd = 4'd0;
            end
        endcase
    end

    bcd_to_7seg decoder (
        .bcd(current_bcd),
        .seg(seg)
    );

endmodule
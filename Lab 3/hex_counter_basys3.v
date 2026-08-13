`timescale 1ns / 1ps
module hex_counter_basys3 (
    input clk,
    output reg [6:0] seg,
    output [3:0] an
);
    reg [26:0] clk_div = 27'd0;
    reg [3:0] count = 4'hF;
    assign an = 4'b1110;
    always @(posedge clk) begin
        if (clk_div == 27'd99_999_999) begin
            clk_div <= 27'd0;
            if (count == 4'h0) count <= 4'hF;
            else count <= count - 4'd1;
        end else begin
            clk_div <= clk_div + 27'd1;
        end
    end
    always @(*) begin
        case (count)
            4'h0: seg = 7'b1000000;
            4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100;
            4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001;
            4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010;
            4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0010000;
            4'hA: seg = 7'b0001000;
            4'hB: seg = 7'b0000011;
            4'hC: seg = 7'b1000110;
            4'hD: seg = 7'b0100001;
            4'hE: seg = 7'b0000110;
            4'hF: seg = 7'b0001110;
            default: seg = 7'b1111111;
        endcase
    end
endmodule

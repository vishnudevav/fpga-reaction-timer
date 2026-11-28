//Digital tube display module: convert the input 4-digit value into 7-segment digital tube segment code signal.
module seg_display(
    input [15:0] value,//Enter a value, and display a decimal number (0~9) with the lower 4 digits (value[3:0]).
    output reg [6:0] seg//Output segment selection signal and control 7 segments of digital tubes (a~g).
);
    //When the input value changes, update the display segment code of the digital tube.
	 always @(*) begin
        case (value[3:0])
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase

    end
endmodule
//Image ROM module: loading image fragments from the ready.mif file, and outputting pixel values after address offset.
module rom_ready (
    input wire clk,//input clock signal
    input wire [16:0] addr,//Global pixel address input (320x240 total 76800 addresses)
    output reg [7   :0] pixel// 8-bit pixel data output
);

    //Declare ROM memory (only part of the image is saved), with a total of 11,280 pixels (= 46,800-35,520).
//use the ready.mif file to initialize the content.
	 (* ram_init_file = "ready.mif" *)  reg [7:0] memory [0:11280-1];  //Store the pixel data of the intercepted image.

//At the rising edge of each clock, it is judged whether the address falls in the image display area.
    always @(posedge clk) begin
        if(addr<'d35520 || addr >= 'd46800)
            //If the current address is not in the valid image area (outside cropping), the output pixel value is 0 (black or transparent).
				pixel <= 'd0                    ;
        else//Otherwise, take out the image data of the offset address from the memory.
//Note that the memory index is addr minus the starting offset of 35520 (indicating that the image is only displayed in a certain line segment).
            pixel <= memory[addr - 'd35520] ;
    end
endmodule

//Image ROM module: load the image pixel data from win1.mif file and output the corresponding pixel value according to the address.
module rom_win1 (
    input wire clk,//Input clock signal to drive ROM to read.
    input wire [16:0] addr,// 17-bit address input, addressable from 0 to 131071 (for image pixel index)
    output reg [7   :0] pixel// 8-bit pixel data output (such as gray value or color channel value)
);

    //Declare a read-only memory (ROM) with a size of 76800(320x240).
//Initialize it as image data in an external. mif file using Quartus instruction.
	 (* ram_init_file = "win1.mif" *)  reg [7:0] memory [0:76800-1];  //Store image pixels, one byte per pixel (8 bits)
    

//Whenever the rising edge of the clock clk arrives, the pixel value of the corresponding address is fetched from the memory and assigned to the output pixel.
    always @(posedge clk) begin
        pixel <= memory[addr];//Synchronous reading: pixel outputs the image data at the corresponding address.
    end
endmodule

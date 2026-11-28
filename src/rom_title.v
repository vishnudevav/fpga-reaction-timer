//Image ROM module: load the image data of the "TITLE" interface from the title.mif file and output the corresponding color value according to the pixel address.
module rom_title (
    input wire clk,//Input a clock signal to synchronously read ROM data.
    input wire [16:0] addr,// 17-bit address input, corresponding to the position of pixels in the image (up to 131072 is supported).
    output reg [7   :0] pixel//Output image pixel value, 8 bits (can represent gray scale or color channel)
);
//Declare read-only memory:
//-Use Quartus' ram_init_file attribute to load the image data in the title.mif file.
//-There are 76,800 pixels (320 × 240 resolution)
    (* ram_init_file = "title.mif" *)  reg [7:0] memory [0:76800-1]; //Image pixel memory, which stores the 8-bit value of each pixel.

//Whenever the rising edge of the clock is triggered, the corresponding pixel value is fetched from the memory according to the input address and output.


    always @(posedge clk) begin
        pixel <= memory[addr];//Read the current pixel data synchronously and output it.
    end
endmodule

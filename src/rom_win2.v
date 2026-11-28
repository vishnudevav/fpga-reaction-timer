// ROM module: output pixel values from the predefined image memory according to the address.
module rom_win2 (
    input wire clk,//clock signal
    input wire [16:0] addr,// 17-bit address input, corresponding to the image pixel address (131072 bits at most)
    output reg [7   :0] pixel// 8-bit pixel data output (usually gray scale or color index)
);

    //Define a memory (ROM) with a width of 8 bits and a depth of 76,800, corresponding to the number of pixels in an image of 320x240.
//use MIF file "win2.mif" to initialize the image content.
	 (* ram_init_file = "win2.mif" *)  reg [7:0] memory [0:76800-1];  //Image pixel memory
    

//At the rising edge of each clock, the corresponding pixel value is output according to the address.
    always @(posedge clk) begin
        pixel <= memory[addr];//Assign the pixel value of the corresponding address to the output.
    end
endmodule

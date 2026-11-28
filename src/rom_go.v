//Image ROM module: Load "GO!" from the go.mif file. Interface, and output pixel values according to the address.
module rom_go (
    input wire clk,//Input a clock signal (used to synchronously read pixel data)
    input wire [16:0] addr,//Image pixel address input (maximum addressable 2 17 = 131072 locations)
    output reg [7   :0] pixel// 8-bit pixel value output (can represent gray value or a part of color channel)
);
//Define a ROM memory:
//-Initialized with Quartus instruction, with data from go.mif file.
//-The capacity is 76800(= 320 × 240), representing a standard full-screen image.
    (* ram_init_file = "go.mif" *)  reg [7:0] memory [0:76800-1]; //Store image pixel data, with 8 bits per pixel.
    
//At the rising edge of each clock, read the corresponding pixel value according to the address and assign it to the output pixel.

    always @(posedge clk) begin
        pixel <= memory[addr];//Output the pixel value corresponding to the current address.
    end
endmodule

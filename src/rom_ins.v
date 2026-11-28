//Image ROM module: Load the complete image (Instruction screen) from ins.mif file and output the color value according to the pixel address.
module rom_ins (
    input wire clk,//input clock signal
    input wire [16:0] addr,// 17-bit address input (addressable from 0 to 131071), where only 76800 is used at most.
    output reg [7   :0] pixel//Output image pixel value (8 bits, usually representing gray scale or color index)
);

//declare a ROM memory:
//-Initialize with. mif file (file name is ins.mif).
//-Designated as distributed memory (suitable for small images or comprehensive optimization)   
	(* ram_init_file = "ins.mif" *)  (* rom_style = "distributed" *) reg [7:0] memory [0:76800-1]; //Allocate 76,800 pixel positions (corresponding to a 320x240 image)
    

//At every rising edge of the clock, read the corresponding pixel value from the memory according to the input address and output it.
    always @(posedge clk) begin
        pixel <= memory[addr];//Output the image pixel at the corresponding address.
    end
endmodule

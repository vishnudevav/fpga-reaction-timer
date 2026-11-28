`timescale 1ns / 1ns
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/05/07 23:11:30
// Design Name: 
// Module Name: tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tb();

reg         clk             ;//clock signal
reg         rst             ;//reset signal
reg         btn_start       ;//Start button
reg         btn_restart     ;//Restart button
reg         btn_p1          ;//Player 1 press the key
reg         btn_p2          ;//Player 2 press the key
//Player 2 presses the key//Clock signal: the period is 20ns(50MHz), and it turns every 10ns.
always #10 clk = !clk   ;
//Initial simulation process
initial begin
//Initial default values of all signals (the key is not pressed and reset to high)
    clk             = 'd0           ;   
    rst             = 'd1           ;   
    btn_start       = 'd1           ;   
    btn_restart     = 'd1           ;   
    btn_p1          = 'd1           ;   
    btn_p2          = 'd1           ;  
	//Wait for 100 time units (ns), and then release the reset on the next rising edge of the clock. 
    #100 @(posedge clk) rst <= 0    ;
//simulate pressing the start key btn_start (for 5,000ns)
    #1000 @(posedge clk) btn_start <= 0    ;
    #5000 @(posedge clk) btn_start <= 1    ;
//Press BTN _ start for a short time again (200 ns).
    #1000 @(posedge clk) btn_start <= 0    ;
    #200 @(posedge clk) btn_start <= 1    ;
//Simulate player 1' s key press (after a certain time)
    #300000 @(posedge clk) btn_p1 <= 0    ;
    #200 @(posedge clk) btn_p1 <= 1    ;
    //Wait for a while and press the restart key.
	 #30000
    #100 @(posedge clk) btn_restart <= 0    ;
    #200 @(posedge clk) btn_restart <= 1    ;
end


//Instantiate the top module TOP, and set the debounce count and timing parameters.
top #(
    .P_DEBOUNCE_CNT ('h5),//Short de-jitter period (accelerating simulation)
    .P_SECOND       (10)// 1 second corresponds to 10 cycles (to speed up the simulation)
)top(
    .clk            (clk            ), //Connect the clock
    .rst            (rst            ),//Connection reset
    .btn_start      (btn_start      ), //Start key input
    .btn_restart    (btn_restart    ), //Restart key input
    .btn_p1         (btn_p1         ), //Player 1 press the key
    .btn_p2         (btn_p2         ),//Player 2 press the key
    .seg            (),//Digital tube display output (not connected)
    .LT24Wr_n	    (),//The following is the LCD interface signal (no simulation is connected)
	.LT24Rd_n	    (),
	.LT24CS_n	    (),
	.LT24RS		    (),
	.LT24Reset_n	(),
	.LT24Data	    (),
	.LT24LCDOn	    ()
);


	endmodule

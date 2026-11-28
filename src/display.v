// Module: display
module display (
	input				i_clk		,//input clock
	input				i_rst		,//asynchronous reset signal

	input	[2: 0]		i_state		,//The current state of the game
    input   [1:0]       winner      ,//Winner logo (01 means P1 wins, 10 means P2 wins)

	output             	LT24Wr_n	,// LCD write enable (active low)
	output             	LT24Rd_n	,// LCD read enable (active low)
	output             	LT24CS_n	,// LCD chip selection (low effective)
	output             	LT24RS		,// LCD register selection (high indicates data)
	output             	LT24Reset_n	,// LCD reset signal (active low)
	output [     15:0] 	LT24Data	,//Data output to LCD (RGB565)
	output             	LT24LCDOn	//Backlight control (high indicates on)
);

//Game status coding
localparam TITLE 		= 3'd0	,
           INSTRUCTION 	= 3'd1	,
           READY 		= 3'd2	,
           GO 			= 3'd3	,
           WIN_STATE 	= 3'd4	;

localparam LCD_WIDTH  = 240;// LCD width (pixels)
localparam LCD_HEIGHT = 320;// LCD height (pixels)

reg 	[15:0]	pixel_data		;//Current pixel color data (RGB565)
reg				r_lcd_rst		;// LCD soft reset signal
reg 	[2: 0]	r_state			;//Register the current state value for state change detection.
reg     [16:0]  r_addr          ;//Pixel-by-pixel address counter (up to 76800 pixels)
reg     [ 7:0]  xAddr           ;//The x coordinate of the current pixel
reg     [ 8:0]  yAddr           ;//Y coordinate of the current pixel
wire            ready           ;//The LCD module is ready to write the flag of the next pixel.
//Image data output by each ROM
wire    [7:0]   w_title_data    ;
wire    [7:0]   w_ins_data      ;
wire    [7:0]   w_ready_data    ;
wire    [7:0]   w_go_data       ;
wire    [7:0]   w_win1_data     ;
wire    [7:0]   w_win2_data     ;
// X coordinate update logic
always @(posedge i_clk or posedge i_rst) begin
    if(i_rst)
        xAddr <= 'd0    ;//At the end of the line, reset.
    // else if(r_state != i_state)
    //     xAddr <= 'd0    ;
    else if(ready && xAddr == LCD_WIDTH - 1)
        xAddr <= 'd0    ;
    else if(ready)
        xAddr <= xAddr + 'd1    ;//Update one pixel every time ready is valid.
    else
        xAddr <= xAddr  ;
end
// Y coordinate update logic
always @(posedge i_clk or posedge i_rst) begin
    if(i_rst)
        yAddr <= 'd0    ;
    // else if(r_state != i_state)
    //     yAddr <= 'd0    ;
    else if(ready && xAddr == LCD_WIDTH - 1 && yAddr == LCD_HEIGHT - 1)
        yAddr <= 'd0    ;//At the end of the screen, reset.
    else if(ready && xAddr == LCD_WIDTH - 1)
        yAddr <= yAddr + 'd1    ;//At the end of the line, the number of lines +1.
    else
        yAddr <= yAddr  ;
end
//Select different image pixel values according to the state, and convert the format to RGB565 for output.
always @(posedge i_clk or posedge i_rst) begin
    if(i_rst)
        pixel_data <= {w_title_data[7:6], 3'b0, w_title_data[5:3],3'b0, w_title_data[2:0],    2'b0};
    else begin
        case (r_state)
            TITLE 		: pixel_data <= {w_title_data[7:6], 3'b0, w_title_data[5:3],3'b0, w_title_data[2:0],    2'b0};  // Instructions: white
            INSTRUCTION : pixel_data <= {w_ins_data[7:6],   3'b0, w_ins_data[5:3],  3'b0, w_ins_data[2:0],      2'b0};  // Ready: Green
            READY 		: pixel_data <= {w_ready_data[7:6], 3'b0, w_ready_data[5:3],3'b0, w_ready_data[2:0],    2'b0};  // Go: Blue
            GO 			: pixel_data <= {w_go_data[7:6],    3'b0, w_go_data[5:3],   3'b0, w_go_data[2:0],       2'b0};  // Score: Red
            WIN_STATE 	: pixel_data <= (winner == 2'd1) ? {w_win1_data[7:6], 3'b0, w_win1_data[5:3],3'b0, w_win1_data[2:0], 2'b0} 
                                                    : {w_win2_data[7:6], 3'b0, w_win2_data[5:3],3'b0, w_win2_data[2:0], 2'b0}; // Win: Yellow/carmine
            default: pixel_data <= 16'h0000; // black
        endcase
    end
end
//state register, which saves the state value of the last cycle and is used to detect the state change.
always @(posedge i_clk or posedge i_rst) begin
	if(i_rst)
		r_state <= TITLE	;
	else
		r_state <= i_state	;
end
//Control the soft reset of LCD, and pull it high when the state is switched.
always @(posedge i_clk or posedge i_rst) begin
	if(i_rst)
		r_lcd_rst <= 'd1	;
	else if(r_state != i_state)
		r_lcd_rst <= 'd1	;//state changes, triggering LCD reset.
	else
		r_lcd_rst <= 'd0	;
end
//pixel address increment logic
always @(posedge i_clk or posedge i_rst) begin
	if(i_rst)
		r_addr <= 'd0	        ;
	// else if(r_state != i_state)
	// 	r_addr <= 'd0	        ;
    else if(r_addr == 'd76800 - 'd1 && ready)
        r_addr <= 'd0           ;//After all the pixels are painted, start again.
	else if(ready)
		r_addr <= r_addr + 'd1	;//Address +1 every time ready
    else
        r_addr <= r_addr        ;
end
//Instantiate the image ROM module corresponding to each state.
rom_title rom_title(
    .clk            (i_clk          ),
    .addr           (r_addr         ),
    .pixel          (w_title_data   )
);

rom_ins rom_ins(
    .clk            (i_clk          ),
    .addr           (r_addr         ),
    .pixel          (w_ins_data   )
);

rom_ready rom_ready(
    .clk            (i_clk          ),
    .addr           (r_addr         ),
    .pixel          (w_ready_data   )
);

rom_go rom_go(
    .clk            (i_clk          ),
    .addr           (r_addr         ),
    .pixel          (w_go_data   )
);

rom_win1 rom_win1(
    .clk            (i_clk          ),
    .addr           (r_addr         ),
    .pixel          (w_win1_data   )
);

rom_win2 rom_win2(
    .clk            (i_clk          ),
    .addr           (r_addr         ),
    .pixel          (w_win2_data   )
);

// LT24Top LT24Top(
//     .clock			(i_clk			),
//     .globalReset	(r_lcd_rst		),
//     .resetApp		(),
//     .ready    		(ready          ),
// 	.data			(pixel_data		),
//     .LT24Wr_n		(LT24Wr_n		),
//     .LT24Rd_n		(LT24Rd_n		),
//     .LT24CS_n		(LT24CS_n		),
//     .LT24RS			(LT24RS			),
//     .LT24Reset_n	(LT24Reset_n	),
//     .LT24Data		(LT24Data		),
//     .LT24LCDOn		(LT24LCDOn		)
// );

LT24Display #(
    .WIDTH       (LCD_WIDTH  ),//Screen width (pixels)
    .HEIGHT      (LCD_HEIGHT ),//Screen height (pixels)
    .CLOCK_FREQ  (50000000   )//Clock frequency (Hz)
) Display (
    //Clock and Reset In
    .clock       (i_clk      ),
    .globalReset (i_rst     ),//User logic reset (not used)
    //Reset for User Logic
    .resetApp    (),
    //Pixel Interface
    .xAddr       (xAddr      ),//X coordinate of current pixel
    .yAddr       (yAddr      ),//Y coordinate of current pixel
    .pixelData   (pixel_data ),//RGB data of current pixel
    .pixelWrite  (1          ),//Enable every write.
    .pixelReady  (ready      ),//Are you ready to write the next pixel?
    //Use pixel addressing mode
    .pixelRawMode(1'b0       ),
    //Unused Command Interface
    .cmdData     (8'b0       ),
    .cmdWrite    (1'b0       ),
    .cmdDone     (1'b0       ),
    .cmdReady    (           ),
    //Display Connections
    .LT24Wr_n    (LT24Wr_n   ),
    .LT24Rd_n    (LT24Rd_n   ),
    .LT24CS_n    (LT24CS_n   ),
    .LT24RS      (LT24RS     ),
    .LT24Reset_n (LT24Reset_n),
    .LT24Data    (LT24Data   ),
    .LT24LCDOn   (LT24LCDOn  )
);


endmodule

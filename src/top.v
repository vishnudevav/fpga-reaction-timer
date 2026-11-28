module top#(
    parameter P_DEBOUNCE_CNT = 16'hffff   ,
    parameter P_SECOND       = 'd1000     
)(
    input clk, rst,
    input btn_start, btn_restart, btn_p1, btn_p2,
    output [6:0]        seg         ,
    output [2:0]        o_state     ,
	output             	LT24Wr_n	,
	output             	LT24Rd_n	,
	output             	LT24CS_n	,
	output             	LT24RS		,
	output             	LT24Reset_n	,
	output [     15:0] 	LT24Data	,
	output             	LT24LCDOn	
);
    wire [2:0] state;
    wire lcd_trig, seg_trig, timer_start, score_update, game_reset;
    wire timer_done;
    wire [15:0] count;
    wire p1_valid, p2_valid, btn_start_valid, btn_restart_valid;
    wire [1:0] winner;
    
    // Pixel coordinates
    wire [9:0] pixel_x_internal;
    wire [9:0] pixel_y_internal;

    reg [2:0]   r_state ;

    assign o_state = r_state    ;
    
    always @(posedge clk or posedge rst) begin
        if(rst)
            r_state <= 'd0  ;
        else
            r_state <= state;
    end


    // FSM Controller
    fsm_controller fsm (
        .clk(clk), .rst(rst),
        .start_btn(btn_start_valid), .restart_btn(btn_restart_valid),
        .timer_done(timer_done),
        .p1_valid_press(p1_valid), .p2_valid_press(p2_valid),
        .state(state),
        .lcd_trigger(lcd_trig),
        .seg_trigger(seg_trig),
        .timer_start(timer_start),
        .score_update(score_update),
        .game_reset(game_reset),
        .winner(winner)
    );

    // Button Input Modules, the P_DEBOUNCE_CNT parameter is set shorter during simulation.
    button_input  #(.P_DEBOUNCE_CNT (P_DEBOUNCE_CNT)) bi1 (.clk(clk), .rst(rst), .btn(btn_p1), .valid_press(p1_valid));
    button_input  #(.P_DEBOUNCE_CNT (P_DEBOUNCE_CNT)) bi2 (.clk(clk), .rst(rst), .btn(btn_p2), .valid_press(p2_valid));
    button_input  #(.P_DEBOUNCE_CNT (P_DEBOUNCE_CNT)) bi3 (.clk(clk), .rst(rst), .btn(btn_start), .valid_press(btn_start_valid));
    button_input  #(.P_DEBOUNCE_CNT (P_DEBOUNCE_CNT)) bi4 (.clk(clk), .rst(rst), .btn(btn_restart), .valid_press(btn_restart_valid));



    // Timer Module
    timer_module #(
        .P_SECOND   (P_SECOND)
    )timer (
        .clk(clk),
        .rst(rst),
        .start(timer_start),
        .duration(16'd500),
        .done(timer_done),
        .count(count)
    );

    // 7-Segment Display Module
    seg_display segd (.value(count), .seg(seg));

    // // LCD Control Module
    // lcd_driver lcd_drv (
    //     .clk(clk),
    //     .rst(rst),
    //     .pixel_data(pixel_data),
    //     .lcd_data(lcd_data),
    //     .pixel_x(pixel_x_internal),
    //     .pixel_y(pixel_y_internal),
    //     .lcd_clk(lcd_clk),
    //     .lcd_hs(lcd_hs),
    //     .lcd_vs(lcd_vs),
    //     .lcd_de(lcd_de),
    //     .lcd_reset(lcd_reset),
    //     .lcd_en(lcd_en)
    // );

    // LCD Display Module
    // lcd_display lcd (
    //     .clk(clk),
    //     .state(state),
    //     .x(pixel_x_internal),
    //     .y(pixel_y_internal),
    //     .winner(winner),
    //     .pixel_data(pixel_data)
    // );

    // // Connect internal pixel coordinates to outputs
    // assign pixel_x = pixel_x_internal;
    // assign pixel_y = pixel_y_internal;
display display(
	.i_clk		    (clk            ),
	.i_rst		    (rst            ),
	.i_state		(state          ),
    .winner         (winner         ),
	.LT24Wr_n	    (LT24Wr_n	    ),
	.LT24Rd_n	    (LT24Rd_n	    ),
	.LT24CS_n	    (LT24CS_n	    ),
	.LT24RS		    (LT24RS		    ),
	.LT24Reset_n	(LT24Reset_n	),
	.LT24Data	    (LT24Data	    ),
	.LT24LCDOn	    (LT24LCDOn	    )
);

endmodule
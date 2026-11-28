//Game master state machine module: control LCD switching, timer start, winner judgment and other logic.
module fsm_controller(
    input clk, rst,//Input clock and reset signal
    input start_btn, restart_btn,//Start and restart buttons
    input timer_done,//Timing completion flag (from timer)
    input p1_valid_press, p2_valid_press,//Player 1 legally pressed the key.Player 2 legally pressed the key.
    output reg [2:0] state,//Current game state
    output reg lcd_trigger, seg_trigger, timer_start,//Flag to control LCD update,Control the signs displayed by the digital tube,Flag to start timer
    output reg score_update, game_reset,//Update the mark of the score and control the game logic to reset.
    output reg [1:0] winner//Winner logo: 01 means P1, and 10 means P2.
);
//Game status coding
    localparam TITLE = 3'd0,//Title interface
               INSTRUCTION = 3'd1,//game description interface
               READY = 3'd2,//preparation stage
               GO = 3'd3,//Wait for the player's response
               WIN_STATE = 3'd4;//Winner display interface
//State master logic (triggered on rising edge of clock or asynchronous reset)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            //Initialize all outputs and states at reset.
				state <= TITLE;
            lcd_trigger <= 0; seg_trigger <= 0; timer_start <= 0;
            score_update <= 0; game_reset <= 1;//Initially, the game logic is in the reset state.
            winner <= 2'b00;
        end else begin
            //By default, clear the control signal first every cycle (only activated when the state requires it)
				lcd_trigger <= 0; seg_trigger <= 0; timer_start <= 0;
            score_update <= 0; game_reset <= 0;
//state transition logic
            case (state)
                //Initial state: display the title screen, and press any key to enter the description page.
					 TITLE: begin
                    lcd_trigger <= 1;
                    if (start_btn || restart_btn || p1_valid_press|| p2_valid_press) state <= INSTRUCTION;
                end
                //Display the game description interface, and press the Start key to enter the preparation stage.
					 INSTRUCTION: begin
                    lcd_trigger <= 1;
                    if (start_btn) state <= READY;
                end
                //Preparation stage: Start the timer and trigger the update of LCD and digital tube at the same time.
					 READY: begin
                    lcd_trigger <= 1;
                    seg_trigger <= 1;
                    timer_start <= 1;
                    if (timer_done) state <= GO;//Enter the "GO" stage after the timer ends.
                end
                //Wait for the player to press the key, and the first player to press it wins.
					 GO: begin
                    lcd_trigger <= 1;
                    if (p1_valid_press) begin
                        score_update <= 1;//Record the score
                        winner <= 2'b01;//Set the winner as P1.
                        state <= WIN_STATE;//Go to the victory interface.
                    end else if (p2_valid_press) begin
                        score_update <= 1;
                        winner <= 2'b10;//Set the winner as P2
                        state <= WIN_STATE;
                    end
                end
					 //The winner shows the status, and press any key to return to the description interface.
                WIN_STATE: begin
                    lcd_trigger <= 1;
                    if (start_btn || restart_btn || p1_valid_press|| p2_valid_press) state <= INSTRUCTION;
                end
                //Default situation (preventing state error): Return to the initial state.
					 default: begin
                    lcd_trigger <= 1;
                    state <= TITLE;
                end
            endcase
        end
    end
endmodule
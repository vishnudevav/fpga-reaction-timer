
// button input module：button_input.v
module button_input#(
    parameter   P_DEBOUNCE_CNT = 16'hffff
)(
    input clk,
    input btn,  
    input rst,
    output reg valid_press//Output a valid key flag (high only when the debounce passes and the press is confirmed)
);


reg [15:0] counter  ;
reg btn_sync        ;
//First-stage synchronization: prevent metastability (synchronize asynchronous key signals to clock domain)
always @(posedge clk or posedge rst) begin
    if(rst)
        btn_sync <= 'd1     ;
    else 
        btn_sync <= btn     ;
end
//De-jitter counting logic
always @(posedge clk or posedge rst) begin
    if(rst)
        counter <= 'd0              ;
    else if(btn_sync && (!btn))
        counter <=  'd1             ;
    else if(counter == P_DEBOUNCE_CNT && !btn_sync && !btn)
        counter <= 'd0              ;
    else if(counter && !btn_sync && !btn)
        counter <= counter + 'd1    ;
    else
        counter <= 'd0              ;
end
//Effective key output logic (only when the stability meter is full once)
always @(posedge clk or posedge rst) begin
    if(rst)
        valid_press <= 'd0      ;
    else if(counter == P_DEBOUNCE_CNT)
        valid_press <= 'd1      ;
    else
        valid_press <= 'd0      ;
end

endmodule


module timer_module#(
    parameter P_SECOND = 'd1000
)(
    input clk,
    input   rst   ,
    input start,
    input [15:0] duration,
    output reg done,
    output [15:0] count
);
    
    
    reg running;
    reg r_start ;
    reg [15:0]  r_cnt_1     ;
    reg [15:0]  r_cnt_2     ;
    reg [15:0]  r_cnt_3     ;
    
    assign count = r_cnt_3  ;

    always @(posedge clk or posedge rst) begin
        if(rst)
            r_cnt_1 <= 'd0  ;
        else if(!r_start && start)
            r_cnt_1 <= 'd0  ;
        else if(r_cnt_1 == (P_SECOND * 10 - 'd1))
            r_cnt_1 <= 'd0  ;
        else if(running)
            r_cnt_1 <= r_cnt_1 + 'd1;
        else
            r_cnt_1 <= 'd0  ;
    end
    
    always @(posedge clk or posedge rst) begin
        if(rst)
            r_cnt_2 <= 'd0  ;
        else if(!r_start && start)
            r_cnt_2 <= 'd0  ;
        else if(r_cnt_1 == (P_SECOND * 10 - 'd1) && r_cnt_2 == (5 * P_SECOND - 'd1))
            r_cnt_2 <= 'd0;
        else if(r_cnt_1 == (P_SECOND * 10 - 'd1))
            r_cnt_2 <= r_cnt_2 + 'd1  ;
        else
            r_cnt_2 <= r_cnt_2  ;
    end

    always @(posedge clk) begin
        if(rst)
            r_cnt_3 <= 'd0  ;
        else if(!r_start && start)
            r_cnt_3 <= 'd5              ;
        else if(r_cnt_1 == (P_SECOND * 10 - 'd1) && (r_cnt_2 == (5 * P_SECOND - 'd1)))
            r_cnt_3 <= r_cnt_3 -'d1     ;
        else
            r_cnt_3 <= r_cnt_3  ;
    end

    always @(posedge clk) begin
        if(rst)
            r_start <= 'd0      ;
        else
            r_start <= start    ;
    end


    always @(posedge clk) begin
        if(rst)
            done <= 'd0     ;
        else if(!r_start && start)
            done <= 'd0     ;
        else if(running && r_cnt_3 == 'd1 && (r_cnt_1 == P_SECOND * 10 - 'd1) && (r_cnt_2 == (5 * P_SECOND - 'd1)))
            done <= 'd1     ;
        else
            done <= 'd0     ;
    end

    always @(posedge clk) begin
        if(rst)
            running <= 'd0     ;
        else if(!r_start && start)
            running <= 'd1     ;
        else if(running && r_cnt_3 == 'd1 && (r_cnt_1 == P_SECOND * 10 - 'd1) && (r_cnt_2 == (5 * P_SECOND - 'd1)))
            running <= 'd0     ;
        else
            running <= running ;
    end
endmodule

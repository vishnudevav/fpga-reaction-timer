// Self-checking testbench for the game logic.
// Run: iverilog -g2005 -o sim testbenches/tb_selfcheck.v testbenches/display_stub.v src/top.v src/fsm_controller.v src/timer_module.v src/button_input.v src/seg_display.v && vvp sim
`timescale 1ns/1ns
module tb_check;
reg clk=0, rst=1; reg [3:0] btn=4'hF; // {p2,p1,restart,start}, active low
wire [6:0] seg; wire [2:0] st;
always #10 clk=~clk;
top #(.P_DEBOUNCE_CNT(5),.P_SECOND(10)) dut(.clk(clk),.rst(rst),.btn_start(btn[0]),.btn_restart(btn[1]),.btn_p1(btn[2]),.btn_p2(btn[3]),
 .seg(seg),.o_state(st),.LT24Wr_n(),.LT24Rd_n(),.LT24CS_n(),.LT24RS(),.LT24Reset_n(),.LT24Data(),.LT24LCDOn());
task press(input [3:0] m); begin @(posedge clk) btn=btn&~m; repeat(20) @(posedge clk); btn=4'hF; repeat(20) @(posedge clk); end endtask
integer t0;
always @(dut.state) $display("%0t ns: state=%0d winner=%b count=%0d", $time, dut.state, dut.winner, dut.count);
initial #5_000_000 begin $display("TIMEOUT"); $finish; end
initial begin
 repeat(5) @(posedge clk); rst=0; repeat(5) @(posedge clk);
 press(4'b0001); press(4'b0001);
 t0=$time;
 press(4'b0100);           // P1 presses during READY (false start)
 wait(dut.state==3); $display("READY lasted %0d clk cycles (1 'second' = 5000 here)", ($time-t0)/20);
 press(4'b1000);           // P2 first after GO
 #2000 $display("%s: winner=%b after P1 false-started and P2 pressed", dut.winner==(2'b10) ? "P2 WINS":"??", dut.winner);
 press(4'b0010); press(4'b0001); wait(dut.state==3);
 press(4'b1100);           // both same cycle
 #2000 $display("Simultaneous press -> winner=%b", dut.winner);
 $finish;
end
endmodule

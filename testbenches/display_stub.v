// Simulation-only stand-in for display.v: removes the LT24 driver so the
// game-logic testbench (tb_selfcheck.v) runs in seconds. Not for synthesis.
module display(input i_clk, i_rst, input [2:0] i_state, input [1:0] winner,
    output LT24Wr_n, LT24Rd_n, LT24CS_n, LT24RS, LT24Reset_n,
    output [15:0] LT24Data, output LT24LCDOn);
endmodule

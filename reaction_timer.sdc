#**************************************************************
# go_game_clock.sdc - timing constraints for the Go game clock
# Target: DE1-SoC (Cyclone V 5CSEMA5F31C6), 50 MHz on CLOCK2_50
#
# Port names below must match the top-level ports in src/top.v
# (the same names used for pin assignments in Main_Fsm.qsf).
#**************************************************************

#--------------------------------------------------------------
# Clock
#--------------------------------------------------------------
create_clock -name clk -period 20.000 [get_ports clk]
derive_clock_uncertainty

#--------------------------------------------------------------
# Asynchronous inputs (push-buttons and reset switch)
# These are synchronised and debounced inside the design
# (button_input.v / debounce.v), so they are not timed.
#--------------------------------------------------------------
set_false_path -from [get_ports {btn_start btn_restart btn_p1 btn_p2 rst}]

#--------------------------------------------------------------
# Slow outputs (7-segment display and status LEDs)
# Viewed by a human, no timing relationship to an external clock.
#--------------------------------------------------------------
set_false_path -to [get_ports {seg[*] o_state[*]}]

#--------------------------------------------------------------
# LT24 LCD interface
# The LT24 is driven by the design's own write strobe (LT24Wr_n),
# generated from clk, so outputs are constrained relative to clk.
#--------------------------------------------------------------
set_output_delay -clock clk 5.000 [get_ports {LT24Data[*] LT24RS LT24Wr_n LT24Rd_n LT24CS_n LT24Reset_n LT24LCDOn}]

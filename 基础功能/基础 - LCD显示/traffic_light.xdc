# ====================================================================
# == XDC Constraints for Traffic Light Controller with LCD Display  ==
# ====================================================================
#
# Target Top Module: traffic_light_controller_top
#

# --- 1. Clock and Reset ---
# 50MHz main system clock
set_property -dict {PACKAGE_PIN K21 IOSTANDARD LVCMOS33} [get_ports clk_50M]
create_clock -period 20.000 -name sys_clk -waveform {0.000 10.000} [get_ports clk_50M]

# Reset button/switch (BTN6), connected to the active-low input port
set_property -dict {PACKAGE_PIN U5 IOSTANDARD LVCMOS33} [get_ports reset_n_btn]


# --- 2. Inputs (Car Sensors via DIP Switches) ---
# Main Road (A) sensors
set_property -dict {PACKAGE_PIN T3 IOSTANDARD LVCMOS33} [get_ports AS1] ;# Connected to dip_sw[0]
set_property -dict {PACKAGE_PIN J3 IOSTANDARD LVCMOS33} [get_ports AS2] ;# Connected to dip_sw[1]

# Side Road (B) sensors
set_property -dict {PACKAGE_PIN M2 IOSTANDARD LVCMOS33} [get_ports BS1] ;# Connected to dip_sw[2]
set_property -dict {PACKAGE_PIN P1 IOSTANDARD LVCMOS33} [get_ports BS2] ;# Connected to dip_sw[3]


# --- 3. Outputs (Traffic Lights and Status LEDs) ---
# Main Road (A) Lights
set_property -dict {PACKAGE_PIN B24 IOSTANDARD LVCMOS33} [get_ports AG] ;# Connected to leds[0]
set_property -dict {PACKAGE_PIN E21 IOSTANDARD LVCMOS33} [get_ports AY] ;# Connected to leds[1]
set_property -dict {PACKAGE_PIN A24 IOSTANDARD LVCMOS33} [get_ports AR] ;# Connected to leds[2]

# Side Road (B) Lights
set_property -dict {PACKAGE_PIN D23 IOSTANDARD LVCMOS33} [get_ports BG] ;# Connected to leds[3]
set_property -dict {PACKAGE_PIN C22 IOSTANDARD LVCMOS33} [get_ports BY] ;# Connected to leds[4]
set_property -dict {PACKAGE_PIN C21 IOSTANDARD LVCMOS33} [get_ports BR] ;# Connected to leds[5]

# Heartbeat LED (1Hz blink)
set_property -dict {PACKAGE_PIN E20 IOSTANDARD LVCMOS33} [get_ports led_blink] ;# Connected to leds[6]


# --- 4. Outputs (LCD Digital Video Interface) ---
set_property -dict {PACKAGE_PIN H22 IOSTANDARD LVCMOS33} [get_ports video_clk]
set_property -dict {PACKAGE_PIN E26 IOSTANDARD LVCMOS33} [get_ports {video_red[2]}]
set_property -dict {PACKAGE_PIN F24 IOSTANDARD LVCMOS33} [get_ports {video_red[1]}]
set_property -dict {PACKAGE_PIN K23 IOSTANDARD LVCMOS33} [get_ports {video_red[0]}]
set_property -dict {PACKAGE_PIN F23 IOSTANDARD LVCMOS33} [get_ports {video_green[2]}]
set_property -dict {PACKAGE_PIN E23 IOSTANDARD LVCMOS33} [get_ports {video_green[1]}]
set_property -dict {PACKAGE_PIN K22 IOSTANDARD LVCMOS33} [get_ports {video_green[0]}]
set_property -dict {PACKAGE_PIN D25 IOSTANDARD LVCMOS33} [get_ports {video_blue[1]}]
set_property -dict {PACKAGE_PIN E25 IOSTANDARD LVCMOS33} [get_ports {video_blue[0]}]
set_property -dict {PACKAGE_PIN J24 IOSTANDARD LVCMOS33} [get_ports video_hsync]
set_property -dict {PACKAGE_PIN H24 IOSTANDARD LVCMOS33} [get_ports video_vsync]
set_property -dict {PACKAGE_PIN G24 IOSTANDARD LVCMOS33} [get_ports video_de]


# --- 5. Board Configuration Settings ---
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
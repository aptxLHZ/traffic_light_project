# =========================================================================
# == XDC Constraints for Final Traffic Light Controller (with EVP)       ==
# =========================================================================
#
# Target Top Module: top_final
#

# --- 1. Clock and Reset ---
set_property -dict {PACKAGE_PIN K21 IOSTANDARD LVCMOS33} [get_ports clk_50M]
create_clock -period 20.000 -name sys_clk -waveform {0.000 10.000} [get_ports clk_50M]
set_property -dict {PACKAGE_PIN U5 IOSTANDARD LVCMOS33} [get_ports reset_n_btn]


# --- 2. Emergency Vehicle Buttons (via DIP Switches) ---
# Main Road Emergency Buttons (主路)
set_property -dict {PACKAGE_PIN T3 IOSTANDARD LVCMOS33} [get_ports {main_emergency_btns[0]}] ;# dip_sw[0]
set_property -dict {PACKAGE_PIN J3 IOSTANDARD LVCMOS33} [get_ports {main_emergency_btns[1]}] ;# dip_sw[1]
set_property -dict {PACKAGE_PIN M2 IOSTANDARD LVCMOS33} [get_ports {main_emergency_btns[2]}] ;# dip_sw[2]

# Side Road Emergency Buttons (支路)
set_property -dict {PACKAGE_PIN M6 IOSTANDARD LVCMOS33} [get_ports {side_emergency_btns[0]}] ;# dip_sw[8]
set_property -dict {PACKAGE_PIN N7 IOSTANDARD LVCMOS33} [get_ports {side_emergency_btns[1]}] ;# dip_sw[9]
set_property -dict {PACKAGE_PIN M7 IOSTANDARD LVCMOS33} [get_ports {side_emergency_btns[2]}] ;# dip_sw[10]


# --- 3. Standard Vehicle Sensors (via DIP Switches) ---
# (虽然在最终版固定循环逻辑中未使用，但为保持接口完整性而分配引脚)
# Main Road Sensors (主路)
set_property -dict {PACKAGE_PIN P1 IOSTANDARD LVCMOS33} [get_ports AS1] ;# dip_sw[3]
set_property -dict {PACKAGE_PIN P4 IOSTANDARD LVCMOS33} [get_ports AS2] ;# dip_sw[4]

# Side Road Sensors (支路)
set_property -dict {PACKAGE_PIN L5 IOSTANDARD LVCMOS33} [get_ports BS1] ;# dip_sw[5]
set_property -dict {PACKAGE_PIN L3 IOSTANDARD LVCMOS33} [get_ports BS2] ;# dip_sw[6]


# --- 4. Outputs (LEDs for Straight and Left Turn Lights) ---
# Main Road Straight Lights (主路直行灯)
set_property -dict {PACKAGE_PIN B24 IOSTANDARD LVCMOS33} [get_ports AG_S] ;# leds[0]
set_property -dict {PACKAGE_PIN E21 IOSTANDARD LVCMOS33} [get_ports AY_S] ;# leds[1]
set_property -dict {PACKAGE_PIN A24 IOSTANDARD LVCMOS33} [get_ports AR_S] ;# leds[2]

# Side Road Straight Lights (支路直行灯)
set_property -dict {PACKAGE_PIN D23 IOSTANDARD LVCMOS33} [get_ports BG_S] ;# leds[3]
set_property -dict {PACKAGE_PIN C22 IOSTANDARD LVCMOS33} [get_ports BY_S] ;# leds[4]
set_property -dict {PACKAGE_PIN C21 IOSTANDARD LVCMOS33} [get_ports BR_S] ;# leds[5]

# Main Road Left Turn Lights (主路左转灯)
set_property -dict {PACKAGE_PIN E20 IOSTANDARD LVCMOS33} [get_ports AG_L] ;# leds[6]
set_property -dict {PACKAGE_PIN B22 IOSTANDARD LVCMOS33} [get_ports AY_L] ;# leds[7]

# Side Road Left Turn Lights (支路左转灯)
set_property -dict {PACKAGE_PIN C23 IOSTANDARD LVCMOS33} [get_ports BG_L] ;# leds[8]
set_property -dict {PACKAGE_PIN A23 IOSTANDARD LVCMOS33} [get_ports BY_L] ;# leds[9]


# --- 5. Outputs (LCD Digital Video Interface) ---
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


# --- 6. Board Configuration Settings ---
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
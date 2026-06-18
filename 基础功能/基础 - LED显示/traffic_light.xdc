# =============================================================
# == Constraints for Traffic Light Controller (Basic Task)   ==
# =============================================================

# --- Clock and Reset ---
# Map the 50MHz system clock to the 'clk' input port
set_property -dict {PACKAGE_PIN K21 IOSTANDARD LVCMOS33} [get_ports clk]
# Define the clock signal properties for timing analysis
create_clock -period 20.000 -name sys_clk_pin -waveform {0.000 10.000} [get_ports clk]

# Map the on-board reset button (BTN6) to the active-low 'reset_n' input port
set_property -dict {PACKAGE_PIN U5 IOSTANDARD LVCMOS33} [get_ports reset_n]


# --- Inputs (Car Sensors) ---
# Map DIP switches to the car sensor inputs
# Main Road (A) sensors
set_property -dict {PACKAGE_PIN T3 IOSTANDARD LVCMOS33} [get_ports AS1] ;# Main road sensor 1 -> DIP_SW[0]
set_property -dict {PACKAGE_PIN J3 IOSTANDARD LVCMOS33} [get_ports AS2] ;# Main road sensor 2 -> DIP_SW[1]
# Side Road (B) sensors
set_property -dict {PACKAGE_PIN M2 IOSTANDARD LVCMOS33} [get_ports BS1] ;# Side road sensor 1 -> DIP_SW[2]
set_property -dict {PACKAGE_PIN P1 IOSTANDARD LVCMOS33} [get_ports BS2] ;# Side road sensor 2 -> DIP_SW[3]


# --- Outputs (Traffic Lights) ---
# Map LEDs to the traffic light output signals
# Main Road (A) Lights
set_property -dict {PACKAGE_PIN B24 IOSTANDARD LVCMOS33} [get_ports AG] ;# Main road Green -> LEDS[0]
set_property -dict {PACKAGE_PIN E21 IOSTANDARD LVCMOS33} [get_ports AY] ;# Main road Yellow -> LEDS[1]
set_property -dict {PACKAGE_PIN A24 IOSTANDARD LVCMOS33} [get_ports AR] ;# Main road Red -> LEDS[2]
# Side Road (B) Lights
set_property -dict {PACKAGE_PIN D23 IOSTANDARD LVCMOS33} [get_ports BG] ;# Side road Green -> LEDS[3]
set_property -dict {PACKAGE_PIN C22 IOSTANDARD LVCMOS33} [get_ports BY] ;# Side road Yellow -> LEDS[4]
set_property -dict {PACKAGE_PIN C21 IOSTANDARD LVCMOS33} [get_ports BR] ;# Side road Red -> LEDS[5]

# 将新添加的 led_blink 输出端口映射到 LED D16 (在XDC中为 leds[15])
set_property -dict {PACKAGE_PIN B20 IOSTANDARD LVCMOS33} [get_ports led_blink]

# --- Board Configuration Settings (from provided file) ---
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
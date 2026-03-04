# System Clock (100 MHz)
set_property -dict {PACKAGE_PIN W5 IOSTANDARD LVCMOS33} [get_ports {clk}];
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports {clk}];

# Reset Pin
set_property -dict {PACKAGE_PIN U18 IOSTANDARD LVCMOS33} [get_ports {rst}];

# UART Rx (from PC by USB)
set_property -dict {PACKAGE_PIN B18 IOSTANDARD LVCMOS33} [get_ports {data_rx}];

# UART Tx (to PC by USB) 
set_property -dict {PACKAGE_PIN A18 IOSTANDARD LVCMOS33} [get_ports {data_tx}];
###############################################################################
# Nexys A7-100T Constraints (Minimum Required)
# - Clock: CLK100MHZ (100 MHz)
# - UART TX: UART_TXD_IN (USB-UART output to PC)
###############################################################################

## 100 MHz System Clock
set_property PACKAGE_PIN E3 [get_ports CLK100MHZ]
set_property IOSTANDARD LVCMOS33 [get_ports CLK100MHZ]
create_clock -period 10.000 -name sys_clk -waveform {0 5} [get_ports CLK100MHZ]

## UART TX (FPGA -> PC through USB-UART)
set_property PACKAGE_PIN D4 [get_ports UART_TXD_IN]
set_property IOSTANDARD LVCMOS33 [get_ports UART_TXD_IN]
set_property DRIVE 8 [get_ports UART_TXD_IN]
set_property SLEW FAST [get_ports UART_TXD_IN]

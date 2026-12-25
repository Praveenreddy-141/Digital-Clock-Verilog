
##=========================================================
## PROJECT : DIGITAL CLOCK
## BOARD   : DIGILENT NEXYS A7-100T
## FPGA    : XC7A100T-CSG324-1
##=========================================================

##---------------------------------------------------------
## 100 MHz ONBOARD CLOCK
##---------------------------------------------------------

set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports { CLK100MHZ }]

create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { CLK100MHZ }]

##---------------------------------------------------------
## RESET BUTTON - CENTER BUTTON (BTNC)
## Active HIGH
##---------------------------------------------------------

set_property -dict { PACKAGE_PIN N17 IOSTANDARD LVCMOS33 } [get_ports { reset }]

##---------------------------------------------------------
## SEVEN SEGMENT DISPLAY
## COMMON ANODE - ACTIVE LOW
##
## seg[0] = CA = a
## seg[1] = CB = b
## seg[2] = CC = c
## seg[3] = CD = d
## seg[4] = CE = e
## seg[5] = CF = f
## seg[6] = CG = g
##---------------------------------------------------------

set_property -dict { PACKAGE_PIN T10 IOSTANDARD LVCMOS33 } [get_ports { seg[0] }]

set_property -dict { PACKAGE_PIN R10 IOSTANDARD LVCMOS33 } [get_ports { seg[1] }]

set_property -dict { PACKAGE_PIN K16 IOSTANDARD LVCMOS33 } [get_ports { seg[2] }]

set_property -dict { PACKAGE_PIN K13 IOSTANDARD LVCMOS33 } [get_ports { seg[3] }]

set_property -dict { PACKAGE_PIN P15 IOSTANDARD LVCMOS33 } [get_ports { seg[4] }]

set_property -dict { PACKAGE_PIN T11 IOSTANDARD LVCMOS33 } [get_ports { seg[5] }]

set_property -dict { PACKAGE_PIN L18 IOSTANDARD LVCMOS33 } [get_ports { seg[6] }]

##---------------------------------------------------------
## DECIMAL POINT
##---------------------------------------------------------

set_property -dict { PACKAGE_PIN H15 IOSTANDARD LVCMOS33 } [get_ports { dp }]

##---------------------------------------------------------
## EIGHT DIGIT ANODE CONTROL
##---------------------------------------------------------

set_property -dict { PACKAGE_PIN J17 IOSTANDARD LVCMOS33 } [get_ports { an[0] }]

set_property -dict { PACKAGE_PIN J18 IOSTANDARD LVCMOS33 } [get_ports { an[1] }]

set_property -dict { PACKAGE_PIN T9 IOSTANDARD LVCMOS33 } [get_ports { an[2] }]

set_property -dict { PACKAGE_PIN J14 IOSTANDARD LVCMOS33 } [get_ports { an[3] }]

set_property -dict { PACKAGE_PIN P14 IOSTANDARD LVCMOS33 } [get_ports { an[4] }]

set_property -dict { PACKAGE_PIN T14 IOSTANDARD LVCMOS33 } [get_ports { an[5] }]

set_property -dict { PACKAGE_PIN K2 IOSTANDARD LVCMOS33 } [get_ports { an[6] }]

set_property -dict { PACKAGE_PIN U13 IOSTANDARD LVCMOS33 } [get_ports { an[7] }]

##=========================================================
## END OF XDC
##=========================================================

set_property -dict { PACKAGE_PIN H11 IOSTANDARD LVCMOS33 } [get_ports { clk }];
create_clock -period 20.000 -name sys_clk [get_ports { clk }];

set_property -dict { PACKAGE_PIN J13 IOSTANDARD LVCMOS33 PULLDOWN true } [get_ports { pb[0] }];
set_property -dict { PACKAGE_PIN L13 IOSTANDARD LVCMOS33 PULLDOWN true } [get_ports { pb[1] }];
set_property -dict { PACKAGE_PIN J14 IOSTANDARD LVCMOS33 PULLDOWN true } [get_ports { pb[2] }];
set_property -dict { PACKAGE_PIN J11 IOSTANDARD LVCMOS33 PULLDOWN true } [get_ports { pb[3] }];
set_property -dict { PACKAGE_PIN J12 IOSTANDARD LVCMOS33 PULLDOWN true } [get_ports { pb[4] }];

set_property -dict { PACKAGE_PIN H4 IOSTANDARD LVCMOS33 } [get_ports { digit[0] }];
set_property -dict { PACKAGE_PIN H3 IOSTANDARD LVCMOS33 } [get_ports { digit[1] }];
set_property -dict { PACKAGE_PIN H2 IOSTANDARD LVCMOS33 } [get_ports { digit[2] }];
set_property -dict { PACKAGE_PIN H1 IOSTANDARD LVCMOS33 } [get_ports { digit[3] }];
set_property -dict { PACKAGE_PIN L3 IOSTANDARD LVCMOS33 } [get_ports { Seven_Segment[7] }];
set_property -dict { PACKAGE_PIN P4 IOSTANDARD LVCMOS33 } [get_ports { Seven_Segment[6] }];
set_property -dict { PACKAGE_PIN P2 IOSTANDARD LVCMOS33 } [get_ports { Seven_Segment[5] }];
set_property -dict { PACKAGE_PIN M3 IOSTANDARD LVCMOS33 } [get_ports { Seven_Segment[4] }];
set_property -dict { PACKAGE_PIN M1 IOSTANDARD LVCMOS33 } [get_ports { Seven_Segment[3] }];
set_property -dict { PACKAGE_PIN J4 IOSTANDARD LVCMOS33 } [get_ports { Seven_Segment[2] }];
set_property -dict { PACKAGE_PIN K4 IOSTANDARD LVCMOS33 } [get_ports { Seven_Segment[1] }];
set_property -dict { PACKAGE_PIN J2 IOSTANDARD LVCMOS33 } [get_ports { Seven_Segment[0] }];

set_property -dict { PACKAGE_PIN M4  IOSTANDARD LVCMOS33 } [get_ports { lcd_data[0] }];
set_property -dict { PACKAGE_PIN L5  IOSTANDARD LVCMOS33 } [get_ports { lcd_data[1] }];
set_property -dict { PACKAGE_PIN P11 IOSTANDARD LVCMOS33 } [get_ports { lcd_data[2] }];
set_property -dict { PACKAGE_PIN N11 IOSTANDARD LVCMOS33 } [get_ports { lcd_data[3] }];
set_property -dict { PACKAGE_PIN P13 IOSTANDARD LVCMOS33 } [get_ports { lcd_data[4] }];
set_property -dict { PACKAGE_PIN M14 IOSTANDARD LVCMOS33 } [get_ports { lcd_data[5] }];
set_property -dict { PACKAGE_PIN M12 IOSTANDARD LVCMOS33 } [get_ports { lcd_data[6] }];
set_property -dict { PACKAGE_PIN K12 IOSTANDARD LVCMOS33 } [get_ports { lcd_data[7] }];
set_property -dict { PACKAGE_PIN P5  IOSTANDARD LVCMOS33 } [get_ports { lcd_e }];
set_property -dict { PACKAGE_PIN M5  IOSTANDARD LVCMOS33 } [get_ports { lcd_rs }];

set_property -dict { PACKAGE_PIN L14 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { uart_rx }];
set_property -dict { PACKAGE_PIN M13 IOSTANDARD LVCMOS33 } [get_ports { uart_tx }];

set_property -dict { PACKAGE_PIN G11 IOSTANDARD LVCMOS33 } [get_ports { servo[0] }];
set_property -dict { PACKAGE_PIN C14 IOSTANDARD LVCMOS33 } [get_ports { servo[1] }];
set_property -dict { PACKAGE_PIN D14 IOSTANDARD LVCMOS33 } [get_ports { servo[2] }];

set_property -dict { PACKAGE_PIN E13 IOSTANDARD LVCMOS33 } [get_ports { slot_led[0] }];
set_property -dict { PACKAGE_PIN F13 IOSTANDARD LVCMOS33 } [get_ports { slot_led[1] }];
set_property -dict { PACKAGE_PIN F14 IOSTANDARD LVCMOS33 } [get_ports { slot_led[2] }];

set_property CFGBVS VCCO [current_design];
set_property CONFIG_VOLTAGE 3.3 [current_design];

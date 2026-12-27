## =============================================================================
## Rang buoc chan cho fpga_top tren ZedBoard (XC7Z020-CLG484-1)
## =============================================================================

## ---- Clock he thong 100 MHz (GCLK) ----
set_property PACKAGE_PIN Y9 [get_ports clk]
create_clock -period 10.000 -name sys_clk_pin -waveform {0.000 5.000} [get_ports clk]
## Clock CPU 25 MHz duoc Vivado tu suy ra tu MMCM (generated clock)

## ---- Nut nhan ----
set_property PACKAGE_PIN P16 [get_ports btnc]    ;# BTNC = Reset
set_property PACKAGE_PIN N15 [get_ports btnl]    ;# BTNL = Run (giu nut de CPU chay)

## ---- Cong tac gat ----
set_property PACKAGE_PIN F22 [get_ports {sw[0]}]
set_property PACKAGE_PIN G22 [get_ports {sw[1]}]
set_property PACKAGE_PIN H22 [get_ports {sw[2]}]
set_property PACKAGE_PIN F21 [get_ports {sw[3]}]
set_property PACKAGE_PIN H19 [get_ports {sw[4]}]
set_property PACKAGE_PIN H18 [get_ports {sw[5]}]
set_property PACKAGE_PIN H17 [get_ports {sw[6]}]
set_property PACKAGE_PIN M15 [get_ports {sw[7]}]

## ---- LED ----
set_property PACKAGE_PIN T22 [get_ports {led[0]}]
set_property PACKAGE_PIN T21 [get_ports {led[1]}]
set_property PACKAGE_PIN U22 [get_ports {led[2]}]
set_property PACKAGE_PIN U21 [get_ports {led[3]}]
set_property PACKAGE_PIN V22 [get_ports {led[4]}]
set_property PACKAGE_PIN W22 [get_ports {led[5]}]
set_property PACKAGE_PIN U19 [get_ports {led[6]}]
set_property PACKAGE_PIN U14 [get_ports {led[7]}]

## ---- IOSTANDARD theo bank (theo ZedBoard Master XDC) ----
## Bank 13, 33: 3.3 V co dinh. Bank 34, 35: VADJ (jumper J18, mac dinh 1.8 V)
set_property IOSTANDARD LVCMOS33 [get_ports -of_objects [get_iobanks 13]]
set_property IOSTANDARD LVCMOS33 [get_ports -of_objects [get_iobanks 33]]
set_property IOSTANDARD LVCMOS18 [get_ports -of_objects [get_iobanks 34]]
set_property IOSTANDARD LVCMOS18 [get_ports -of_objects [get_iobanks 35]]

## ---- Tin hieu vao bat dong bo (nut, cong tac) khong can phan tich timing ----
set_false_path -from [get_ports {btnc btnl sw[*]}]
set_false_path -to   [get_ports {led[*]}]

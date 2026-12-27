# # Bộ vi xử lý ARM đơn chu kỳ trên ZedBoard

Final project môn Thiết kế số và Vi xử lý: CPU ARM 32-bit đơn chu kỳ viết bằng VHDL,
chạy trên ZedBoard (Zynq XC7Z020), Vivado 2024.2.

## Các file
| Nhóm | File |
|---|---|
| Datapath | alu, extend, regfile, pc_register, datapath |
| Điều khiển | arm_main_decoder, arm_alu_decoder, arm_decoder, arm_condition_check, arm_flags_register, arm_controller |
| Tích hợp | arm, imem, dmem, top |
| Giao tiếp board | clk_gen, fpga_top (top tổng hợp) |
| Kiểm thử | top_tb, fpga_top_tb |
| Khác | zedboard.xdc, memfile.dat (chương trình kiểm thử, 34 lệnh) |

## Chạy
1. Tạo project Vivado cho XC7Z020-CLG484-1, thêm các file `.vhd`, `zedboard.xdc`, `memfile.dat`.
2. Mô phỏng: đặt `top_tb` làm top, chạy `run all`, log báo `TEST PASSED`.
3. Board: đặt `fpga_top` làm top, Generate Bitstream rồi nạp.

## Dùng trên board
- BTNC: reset. Giữ BTNL: CPU chạy.
- SW6 = 0: xem thanh ghi R[SW3..0]; SW6 = 1: xem ô DMEM[SW5..0]; SW7 = 1: xem PC.
- LD7..LD0: 8 bit thấp của giá trị được chọn.
- Kết quả đúng: ô 8 = 124 (tổng mảng), ô 11 = 240.

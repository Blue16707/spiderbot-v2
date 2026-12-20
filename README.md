# SpiderBot V2.1 — Robot Nhện 4 Chân LCD Cảm Xúc 1.69" & Miệng Gắp Nhện Thật

Dự án robot nhện 4 chân (`12-DOF`) có **màn hình LCD IPS 1.69" (`ST7789`) hiển thị cụm 4 mắt nhện biểu cảm**, **cơ chế miệng gắp ngang giống nhện thật (`Chelicerae` + `Pedipalps`)**, **Camera FPV `OV2640`**, **Trạm Đế quét thẻ NFC (`PN532`)**, và **Firmware chia 2 chế độ (`AUTO AI` + `MANUAL`)**.

## Cấu trúc Thư mục

| Thư mục / File | Nội dung |
| :--- | :--- |
| [`docs/BOM_V2.1.md`](docs/BOM_V2.1.md) | Bảng tổng hợp linh kiện chốt cuối (kèm link Google Sheets theo dõi mua hàng) |
| [`docs/ASSEMBLY_AND_SAFETY_CHECKLIST.md`](docs/ASSEMBLY_AND_SAFETY_CHECKLIST.md) | Quy trình test nguồn, căn góc `90°` & lắp ráp an toàn 5 bước |
| [`hardware/schematics/spiderbot_v2_schematic.svg`](hardware/schematics/spiderbot_v2_schematic.svg) | Sơ đồ nguyên lý vector toàn hệ thống (nguồn tách đôi, 3 MCU, LCD, ToF, NFC) |
| [`hardware/schematics/PINOUT_AND_WIRING.md`](hardware/schematics/PINOUT_AND_WIRING.md) | Bảng Pinout chốt cứng (không xung đột Octal PSRAM) & bố cục bo đục lỗ `7x9cm` |
| [`hardware/cad_3d/scad/`](hardware/cad_3d/scad/) | Mã nguồn thiết kế cơ khí 3D tham số OpenSCAD (chỉnh sửa được theo từng mm) |
| [`hardware/cad_3d/stl/`](hardware/cad_3d/stl/) | **12 file `.STL` chuẩn manifold** sẵn sàng mang đi in 3D (`PETG` / `PLA+`) |
| [`firmware/shared/spider_protocol.h`](firmware/shared/spider_protocol.h) | Giao thức gói tin dùng chung giữa `ESP32-S3`, `ESP32-C3` và Trạm Đế NFC |
| [`firmware/spider_s3/`](firmware/spider_s3/) | Đại não `ESP32-S3 CAM N16R8`: LCD `ST7789` 4 mắt, FPV `OV2640`, Dual-Mode `AUTO AI`/`MANUAL`, Web Dashboard |
| [`firmware/spider_c3/`](firmware/spider_c3/) | Tiểu não `ESP32-C3`: 4 chân IK, Kìm nhện Soft Bite Limit, 2× `VL53L0X` (`20ms` chống rơi), `ESP-NOW` |
| [`firmware/base_nfc/`](firmware/base_nfc/) | Trạm Đế NFC `ESP32-C3` + `PN532` + `WS2812B` + Buzzer phát `ESP-NOW` `< 5ms` |

## Cách nạp Firmware (PlatformIO)
```bash
# 1. Nạp Tiểu não ESP32-C3 (trên thân nhện)
cd firmware/spider_c3 && pio run -t upload

# 2. Nạp Đại não ESP32-S3 CAM N16R8 + Web UI LittleFS
cd firmware/spider_s3 && pio run -t uploadfs && pio run -t upload

# 3. Nạp Trạm Đế NFC (ESP32-C3 Base)
cd firmware/base_nfc && pio run -t upload
```

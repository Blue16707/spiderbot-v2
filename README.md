# SpiderBot V2.3 — Robot Nhện 4 Chân High-Tech LCD Cảm Xúc 1.69" & Miệng Gắp Nhện Thật

Dự án robot nhện 4 chân (`12-DOF`, **khớp càng đôi Double-Shear siêu cứng**, nâng cấp **6× `MG92B` @ `6.0V`** cho 4 khớp Đùi + 2 khớp Miệng) tích hợp **màn hình LCD IPS 1.69" (`ST7789`) hiển thị cụm 4 mắt nhện nhảy biểu cảm**, **cơ chế miệng gắp ngang giống nhện thật (`Chelicerae` + `Pedipalps`)**, **Camera FPV `OV2640`**, **Trạm Đế NFC bát giác (`PN532`)**, và **Firmware chia 2 chế độ (`AUTO AI` + `MANUAL`)**.

![SpiderBot V2.3 Full Assembly](hardware/cad_3d/previews/cad_01_full_assembly.png)

## Cấu trúc Repository (Đầy đủ 100% — Đồng bộ V2.3)

| Thư mục / File | Nội dung |
| :--- | :--- |
| [`docs/BOM_V2.3.md`](docs/BOM_V2.3.md) | Bảng tổng hợp linh kiện chốt cuối (`6× MG92B` + `11× MG90S`, kèm link Google Sheets theo dõi mua hàng) |
| [`docs/ASSEMBLY_AND_SAFETY_CHECKLIST.md`](docs/ASSEMBLY_AND_SAFETY_CHECKLIST.md) | **Hướng dẫn lắp ráp phần cứng 6 bước V2.3 có ảnh minh họa** (khớp càng đôi M3, test `UBEC 6.0V`, căn `90°`) |
| [`docs/MASTER_PLAN.md`](docs/MASTER_PLAN.md) | Kế hoạch chuẩn bị tổng thể 7 phân hệ + ảnh concept [`docs/concept_render.jpg`](docs/concept_render.jpg) |
| [`hardware/schematics/spiderbot_v2_schematic.svg`](hardware/schematics/spiderbot_v2_schematic.svg) | Sơ đồ nguyên lý vector toàn hệ thống (nguồn tách đôi `UBEC 6.0V` / `MINI560 5.0V`, 3 MCU, LCD, ToF, NFC) |
| [`hardware/schematics/perfboard_7x9_layout.svg`](hardware/schematics/perfboard_7x9_layout.svg) | Bản vẽ trực quan mặt trên bo đục lỗ `7×9 cm` (vị trí từng module qua Header, mã màu dây, 5 mẹo hàn) |
| [`hardware/schematics/physical_mounting_map.svg`](hardware/schematics/physical_mounting_map.svg) | Mặt cắt ngang bố trí linh kiện & đường luồn dây trong khung 3D V2.3 + Đế NFC bát giác |
| [`hardware/schematics/PINOUT_AND_WIRING.md`](hardware/schematics/PINOUT_AND_WIRING.md) | Bảng Pinout chốt cứng (tránh Octal PSRAM `GPIO 35/36/37`) & bố cục hàn bo `7x9cm` |
| [`hardware/cad_3d/scad/`](hardware/cad_3d/scad/) | Mã nguồn thiết kế 3D tham số OpenSCAD **V2.3** (gồm cả `00_full_assembly.scad`) |
| [`hardware/cad_3d/stl/`](hardware/cad_3d/stl/) | **12 file `.STL` V2.3 chuẩn manifold (`6.8 MB`)** sẵn sàng in 3D + [`PRINT_SETTINGS.md`](hardware/cad_3d/PRINT_SETTINGS.md) |
| [`hardware/cad_3d/previews/`](hardware/cad_3d/previews/) | 5 ảnh render studio tổng thể, tách lớp và cận cảnh từng cụm cơ khí |
| [`simulator/spiderbot_simulator.html`](simulator/spiderbot_simulator.html) | Trình mô phỏng 3D tương tác thời gian thực (LCD cảm xúc, kìm nhện, FPV, NFC, khóa chống rơi) |
| [`firmware/shared/spider_protocol.h`](firmware/shared/spider_protocol.h) | Giao thức gói tin dùng chung giữa `ESP32-S3`, `ESP32-C3` và Trạm Đế NFC |
| [`firmware/spider_s3/`](firmware/spider_s3/) | Đại não `ESP32-S3 CAM N16R8`: LCD `ST7789 1.69"`, FPV `OV2640`, Dual-Mode `AUTO AI`/`MANUAL`, Web Dashboard |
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

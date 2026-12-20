# HƯỚNG DẪN IN 3D KHUNG CƠ KHÍ SPIDERBOT V2.1

- **Chất liệu khuyên dùng:** `PETG` (dẻo dai, chịu nhiệt tốt khi servo nóng) hoặc `PLA+` (cứng, dễ in đẹp).
- **Thông số Slicer (Bambu Studio / Cura / PrusaSlicer):**
  - **Đầu phun (Nozzle):** `0.4 mm`
  - **Độ dày lớp (Layer Height):** `0.20 mm` *(riêng cặp bánh răng kìm `04/05_chelicera_gear_*.stl` nên in **`0.12 mm`** để răng ăn khớp siêu mượt)*
  - **Thành vỏ (Walls / Perimeters):** `3` vòng
  - **Độ đặc (Infill):** `25%` (Gyroid hoặc Cubic); riêng `04/05_chelicera_gear_*.stl` in `40%` để chịu lực kẹp `3.5 kg.cm`.
  - **Support:** Chỉ bật `Tree Support (Touching Buildplate)` cho `03_head_lcd_169.stl` và `08_leg_coxa.stl`. Các chi tiết khác in phẳng không cần support.

## Danh sách 12 file `.STL` cần in (trong thư mục `hardware/cad_3d/stl/`)

| STT | File `.STL` | Số lượng in | Ghi chú lắp ráp |
| :-: | :--- | :-: | :--- |
| 1 | `01_chassis_bottom.stl` | **1** | Tầng dưới chứa Pin LiPo 2S + `VL53L0X` chống rơi + 4 hốc servo háng |
| 2 | `02_chassis_top.stl` | **1** | Tầng trên giữ bo `7x9cm` + lưới loa hộp `4Ω 3W` |
| 3 | `03_head_lcd_169.stl` | **1** | Đầu tích hợp ngàm **LCD 1.69" ST7789** (+15°), **OV2640** (-15°), **VL53L0X** miệng |
| 4 | `04_chelicera_gear_left.stl` | **1** | Kìm nhện trái liền bánh răng `Z=16` (gắn trực tiếp horn `MG92B CH13`) |
| 5 | `05_chelicera_gear_right.stl` | **1** | Kìm nhện phải liền bánh răng `Z=16` (bắt trục ốc `M3` ăn khớp 1:1 với kìm trái) |
| 6 | `06_mouth_pitch_bracket.stl` | **1** | Khung xoay Pitch cụm miệng (`CH12`) — gắn vào 2 tai dưới cằm cụm đầu |
| 7 | `07_pedipalp_pair.stl` | **1** | Cặp 2 xúc tu phụ Pedipalps hai bên miệng |
| 8 | `08_leg_coxa.stl` | **4** | Khớp Háng cho 4 chân (`MG90S`) |
| 9 | `09_leg_femur.stl` | **4** | Khớp Đùi cho 4 chân (`MG90S`) |
| 10 | `10_leg_tibia.stl` | **4** | Khớp Cẳng cho 4 chân (bọc thêm ống co nhiệt `Φ6–8mm` ở đầu chân chống trượt) |
| 11 | `11_nfc_base_case.stl` | **1** | Thân Trạm Đế NFC (chứa `ESP32-C3` + `PN532` + `Buzzer`) |
| 12 | `12_nfc_base_lid.stl` | **1** | Nắp Trạm Đế mỏng `1.6mm` (nên in nhựa **trắng sữa** để vòng LED `WS2812B` xuyên sáng đẹp) |

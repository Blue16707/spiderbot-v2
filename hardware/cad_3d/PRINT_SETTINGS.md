# HƯỚNG DẪN IN 3D KHUNG CƠ KHÍ SPIDERBOT V2.3 (HIGH-TECH REINFORCED)

- **Chất liệu khuyên dùng:** `PETG` (dẻo dai, chịu lực kẹp & chịu nhiệt servo tốt) hoặc `PLA+` (bề mặt sắc nét, dễ in đẹp).
- **Thông số Slicer chuẩn (Bambu Studio / OrcaSlicer / Cura / PrusaSlicer):**
  - **Đầu phun (Nozzle):** `0.4 mm`
  - **Độ dày lớp (Layer Height):** `0.20 mm` *(riêng cặp bánh răng kìm `04/05_chelicera_gear_*.stl` in **`0.12 mm`** để răng ăn khớp êm mượt)*.
  - **Thành vỏ (Wall Loops):** `3–4` vòng *(tăng độ bền cho các khớp càng đôi Double-Shear chịu tải)*.
  - **Độ đặc (Infill):**
    - Thân & Đầu (`01`, `02`, `03`) & Đế NFC: **`15%` Gyroid** (2–3 wall — giảm ~50g trọng lượng cho servo chân)
    - **4 Chân V2.3 (`08/09/10_leg_*.stl`):** **`30%` Gyroid** (đảm bảo cứng vững tuyệt đối)
    - **Cặp bánh răng + Kìm (`04/05_chelicera_gear_*.stl`):** **`40%` Gyroid** (chịu lực kẹp `MG92B 3.5 kg.cm`)
  - **Support:** Bật **`Tree Support (Touching Buildplate)`** cho các chi tiết có khớp càng đôi (`08_leg_coxa.stl`, `09_leg_femur.stl`, `10_leg_tibia.stl`), cụm đầu (`03_head_lcd_169.stl`) và mai lưng (`02_chassis_top.stl`).

## Danh sách 12 file `.STL` V2.3 cần in (`hardware/cad_3d/stl/`)

| STT | File `.STL` | SL in | Dung lượng | Ghi chú V2.3 & Ốc vít đi kèm |
| :-: | :--- | :-: | :-: | :--- |
| 1 | `01_chassis_bottom.stl` | **1** | 1.3 MB | Đáy thân giáp + 4 hốc `MG90S` háng + khe Velcro Pin 2S + cửa sổ `VL53L0X` |
| 2 | `02_chassis_top.stl` | **1** | 1.0 MB | Mai giáp phân tầng + khe gió CNC + **4 cầu khóa háng trên** (4× `M3×12mm`) |
| 3 | `03_head_lcd_169.stl` | **1** | 891 KB | Đầu kính Visor AR **LCD `1.69"`** (+15°) + trán `OV2640` (-15°) + 2 ốp thái dương |
| 4 | `04_chelicera_gear_left.stl` | **1** | 539 KB | Kìm nhện trái gân gia cường liền bánh răng `Z=16` (in `0.12mm`, bắt horn `MG92B CH13`) |
| 5 | `05_chelicera_gear_right.stl` | **1** | 454 KB | Kìm nhện phải liền bánh răng `Z=16` (in `0.12mm`, bắt trục `M3×14mm`) |
| 6 | `06_mouth_pitch_bracket.stl` | **1** | 506 KB | Giá xoay Pitch (`CH12`) có **cầu giáp che nửa trên cặp bánh răng** |
| 7 | `07_pedipalp_pair.stl` | **1** | 309 KB | Cặp 2 xúc tu phụ Pedipalps hai bên miệng (`M2.5`) |
| 8 | `08_leg_coxa.stl` | **4** | 337 KB | Khớp Háng **càng đôi Double-Shear** + vây giáp vai (cần `4× M3×10mm` chốt đối tâm) |
| 9 | `09_leg_femur.stl` | **4** | 516 KB | Đùi **dầm hộp khung giàn** + càng đôi (cần `4× M3×10mm` chốt đối tâm) |
| 10 | `10_leg_tibia.stl` | **4** | 668 KB | Cẳng **gân chữ I + càng đôi gối + đế chân vát rộng** (cần `4× M3×10mm` chốt đối tâm) |
| 11 | `11_nfc_base_case.stl` | **1** | 337 KB | Vỏ Trạm Đế NFC dạng **Dock Bát giác vát cạnh** (lỗ USB-C + 4 trụ `PN532`) |
| 12 | `12_nfc_base_lid.stl` | **1** | 75 KB | Nắp bát giác mỏng **`1.6 mm`** (nên in nhựa **trắng sữa** để vòng `WS2812B` xuyên sáng) |

> **Tổng ốc vít khuyên chuẩn bị trong gói `F6`:** ~`32× M2×8mm` (bắt 15 servo), `16× M3×10mm` + đai ốc chống tự tháo (chốt đối tâm 12 khớp càng đôi + cầu khóa háng), `8× M3×12mm` (ghép thân, đầu & trục kìm).

# BẢNG TỔNG HỢP LINH KIỆN CHỐT CUỐI (BOM V2.3)
## DỰ ÁN: SPIDERBOT V2 — LCD CẢM XÚC 1.69" + KÌM NHỆN CHELICERAE + DUAL-MODE AI

- **Mã tài liệu:** `SPIDER-BOM-V2.3`
- **Cập nhật so với V2.0:**
  - Chốt **Màn hình LCD IPS `1.69"` bo góc (`ST7789` SPI 240×280)** là linh kiện **bắt buộc** gắn mặt đầu nhện hiển thị cụm 4 mắt nhện biểu cảm.
  - Cập nhật cơ cấu miệng từ hàm trên–dưới sang **Kìm Nhện Ngang đối xứng (Chelicerae)** dùng cặp bánh răng 1:1 (`MG92B CH13`) + Khớp gập cụm miệng (`MG92B CH12`) + **Cặp Xúc tu phụ Pedipalps** (`MG90S CH14`).
  - Chốt phương án điều khiển thủ công: **Tay cầm Bluetooth PS4 + Web Joystick FPV** trên điện thoại/Laptop.
- **Google Sheet theo dõi mua hàng:** [SpiderBot V2.3 — BOM & Theo Dõi Mua Linh Kiện](https://docs.google.com/spreadsheets/d/1N9AYStNtKnpKLZNQiI-ya1mruZl9lMA0HH91IJFcZDo/edit)

---

### Nhóm A — Khối Vi Điều Khiển, Thị Giác FPV & Màn LCD Đầu Nhện

| Mã | Tên linh kiện | Thông số bắt buộc khi mua | SL dùng | SL mua | Đơn giá (VNĐ) | Thành tiền (VNĐ) | Vai trò |
| :-: | :--- | :--- | :-: | :-: | ---: | ---: | :--- |
| A1 | Vi điều khiển chính + Camera | **`ESP32-S3 CAM N16R8`** *(16MB Flash, **8MB Octal PSRAM**)* | 1 | 1 | 175.000 | 175.000 | Đại não: FPV, LCD cảm xúc, Dual-Mode AI/Manual, Audio I2S |
| A2 | Cụm Camera góc rộng | **`OV2640` góc `120°` (cáp dài `50–75mm`)** | 1 | 1 | 85.000 | 85.000 | Gắn trên trán nghiêng 15° nhìn rõ 2 mũi kìm khi canh gắp |
| A3 | Vi điều khiển phụ (Tiểu não) | **`ESP32-C3 SuperMini`** *(18×22mm)* | 1 | 2 | 45.000 | 90.000 | Nội suy IK 15 servo, đọc 2× `VL53L0X`, nhận `ESP-NOW` (1 dự phòng) |
| A4 | Cảm biến Laser ToF | **`VL53L0X` I2C** *(có chân `XSHUT`)* | 2 | 2 | 60.000 | 120.000 | 1 cái giữa vòm miệng đo tầm gắp `3–5cm`; 1 cái dưới bụng chống rơi bàn |
| A5 | **Màn hình LCD Cảm xúc (Bắt buộc)** | **LCD IPS `1.69"` bo góc (`ST7789V2` SPI `240×280`, 3.3V/5V)** | 1 | 1 | 115.000 | 115.000 | Gắn mặt đầu nhện hiển thị cụm 4 mắt nhện biểu cảm 60 FPS |

### Nhóm B — Khối 4 Chân 3-DOF & Cơ Cấu Kìm Nhện Thật (Chelicerae + Pedipalps)

| Mã | Tên linh kiện | Thông số bắt buộc khi mua | SL dùng | SL mua | Đơn giá (VNĐ) | Thành tiền (VNĐ) | Vai trò |
| :-: | :--- | :--- | :-: | :-: | ---: | ---: | :--- |
| B1 | Mạch mở rộng xung Servo | **`PCA9685` 16 kênh PWM 12-bit (I2C)** | 1 | 1 | 55.000 | 55.000 | Xuất PWM cứng cho 12 servo chân + 3 servo miệng/xúc tu |
| B2 | Servo khớp Háng, Cẳng & Xúc tu | **`MG90S` bánh răng kim loại 100%** *(không dùng SG90 nhựa)* | 9 | 11 | 45.000 | 495.000 | 4 Háng (`CH0,3,6,9`) + 4 Cẳng (`CH2,5,8,11`) + 1 Xúc tu (`CH14`) + 2 dự phòng |
| B3 | Servo Đùi & Kìm Nhện lực khỏe | **`MG92B` (3.5 kg.cm @ 6V, bánh răng kim loại)** | 6 | 6 | 75.000 | 450.000 | **4 khớp Đùi (`CH1,4,7,10` gánh tải chính ~45-55% công suất)** + `CH12` gập miệng + `CH13` kẹp kìm |
| B4 | Khung in 3D toàn bộ | **Nhựa in 3D `PETG` hoặc `PLA+`** *(file `.STL` trong `hardware/cad_3d/stl/`)* | 1 | 1 | 220.000 | 220.000 | Thân giáp phân tầng V2.3, 4 chân khớp càng đôi chữ I, đầu Visor LCD 1.69", kìm + cầu giáp, đế NFC bát giác |
| B5 | Đệm ma sát kìm & chân | **Mút cao su non EVA `2mm` + Ống co nhiệt `Φ6–8mm`** | 1 | 1 | 30.000 | 30.000 | Lót mặt trong kìm chống trượt vật trơn; bọc 4 mũi chân chống trượt bàn |

### Nhóm C — Khối Phát Nhạc & Hiệu Ứng Âm Thanh (On-board Audio)

| Mã | Tên linh kiện | Thông số bắt buộc khi mua | SL dùng | SL mua | Đơn giá (VNĐ) | Thành tiền (VNĐ) | Vai trò |
| :-: | :--- | :--- | :-: | :-: | ---: | ---: | :--- |
| C1 | Khuếch đại âm thanh số | **`MAX98357A` I2S Class-D (3.2W)** | 1 | 1 | 45.000 | 45.000 | Nhận âm thanh số I2S từ `ESP32-S3`, chống rè khi servo chạy |
| C2 | Loa phát nhạc | **Loa toàn dải `4Ω 3W` có hộp cộng hưởng kín** | 1 | 1 | 45.000 | 45.000 | Âm lượng to, ấm cho nhạc nhảy & phản hồi cảm xúc |

### Nhóm D — Khối Trạm Đế Quét Thẻ NFC (Base Station)

| Mã | Tên linh kiện | Thông số bắt buộc khi mua | SL dùng | SL mua | Đơn giá (VNĐ) | Thành tiền (VNĐ) | Vai trò |
| :-: | :--- | :--- | :-: | :-: | ---: | ---: | :--- |
| D1 | Vi điều khiển Trạm Đế | **`ESP32-C3 SuperMini`** + Cáp USB-C | 1 | 1 | 45.000 | 45.000 | Đọc thẻ NFC và phát `ESP-NOW` (<5ms) sang Nhện |
| D2 | Module đọc thẻ NFC | **`PN532 NFC/RFID V3` (13.56 MHz, I2C)** | 1 | 1 | 85.000 | 85.000 | Quét thẻ xuyên nắp nhựa in 3D `≤ 2mm` |
| D3 | Bộ thẻ trạng thái | **Thẻ trắng `NFC NTAG215` (13.56 MHz)** | 5 | 5 | 6.000 | 30.000 | 5 thẻ: Manual / Auto AI / Music / Wave / Calibrate |
| D4 | Đèn & Còi trên Đế | **Vòng LED `WS2812B` (8/12 bóng) + Còi Buzzer 5V** | 1 | 1 | 30.000 | 30.000 | Báo màu chế độ & kêu bíp xác nhận khi quẹt thẻ |

### Nhóm E — Khối Điều Khiển Thủ Công (Manual Mode)

| Mã | Tên linh kiện | Thông số bắt buộc khi mua | SL dùng | SL mua | Đơn giá (VNĐ) | Thành tiền (VNĐ) | Vai trò |
| :-: | :--- | :--- | :-: | :-: | ---: | ---: | :--- |
| E1 | Tay cầm Bluetooth | **Tay cầm `PS4 DualShock 4` (OEM)** *(+ Web Joystick miễn phí)* | 1 | 1 | 240.000 | 240.000 | Lái mượt 4 hướng, cò `R2` bóp kìm theo lực, kết hợp Web FPV |

### Nhóm F — Khối Nguồn Tách Đôi & Vật Tư Đấu Nối

| Mã | Tên linh kiện | Thông số bắt buộc khi mua | SL dùng | SL mua | Đơn giá (VNĐ) | Thành tiền (VNĐ) | Vai trò |
| :-: | :--- | :--- | :-: | :-: | ---: | ---: | :--- |
| F1 | Pin nguồn động lực | **Pin LiPo `2S 7.4V 1300–1500mAh 25C–35C` (jack XT60 — tối ưu trọng lượng nhẹ ~90g)** | 1 | 2 | 175.000 | 350.000 | Cấp dòng xả cao cho 15 servo (1 chạy + 1 sạc thay nóng) |
| F2 | Bộ sạc cân bằng | **Sạc cân bằng `B3 Pro 2S/3S LiPo`** | 1 | 1 | 95.000 | 95.000 | Sạc cân bằng áp an toàn cho pin LiPo 2S |
| F3 | Hạ áp nhánh Động lực | **`UBEC Hobbywing 5V/6V – 5A` (gạt jumper `6.0V`)** | 1 | 1 | 75.000 | 75.000 | Cấp riêng **`6.0V`** vào cọc `V+` của `PCA9685` để `MG92B` đạt đủ `3.5 kg.cm` |
| F4 | Hạ áp nhánh Logic sạch | **Buck `MINI560 5V – 3A` (cố định 5V)** | 1 | 1 | 30.000 | 30.000 | Nuôi riêng `ESP32-S3`, `C3`, Camera, LCD 1.69", Loa |
| F5 | Bảo vệ & Lọc nguồn | **2× Tụ hóa `1000µF 16V` + Công tắc `10A` + Còi báo `2S Lipo Alarm`** | 1 | 1 | 45.000 | 45.000 | Chống sụt áp rail servo, báo khi pin tụt `7.0V` |
| F6 | Dây dẫn & Ốc cơ khí | Dây Silicon `18AWG`, Jack `XT60`, dây Dupont, bo đục lỗ `7x9cm`, hộp ốc `M2×8mm (32 con)` + **`M3×10mm (16 con) & đai ốc chống tự tháo M3` cho khớp càng đôi V2.3** + `M3×12mm (8 con)`, dây Velcro | 1 | 1 | 110.000 | 110.000 | Hoàn thiện đấu nối & lắp khung in 3D chắc chắn |

---

**TỔNG DỰ TOÁN FULL OPTION (ĐÃ GỒM 2 PIN + LINH KIỆN DỰ PHÒNG): `3.060.000 VNĐ`**
*(Bản tiết kiệm 1 pin: ~`2.885.000 VNĐ`)*

# KẾ HOẠCH CHUẨN BỊ TOÀN DIỆN TRƯỚC KHI MUA LINH KIỆN
## DỰ ÁN: SPIDERBOT V2 (MÀN LCD CẢM XÚC + MIỆNG GẮP NHỆN THẬT + DUAL-MODE AI)

> [!IMPORTANT]
> Mục tiêu của kế hoạch này là **hoàn thiện 100% thiết kế cơ khí (`.STL`), sơ đồ nguyên lý & đi dây, firmware biên dịch sạch (chia 2 chế độ Tự động AI & Tự điều khiển), Trạm Đế NFC và BOM chốt cuối** trước khi bạn bỏ tiền đặt mua linh kiện — giúp tránh mua sai mã, cháy mạch hay in 3D lại nhiều lần.

---

## 1. KIẾN TRÚC TỔNG THỂ HỆ THỐNG

```mermaid
flowchart TD
    subgraph BASE["Trạm Đế NFC (Base Station)"]
        NFC["PN532 NFC + 5 Thẻ"] --> C3_BASE["ESP32-C3 Base"]
        C3_BASE --> LED_BASE["LED WS2812B + Buzzer"]
    end

    subgraph CTRL["Điều khiển & AI Ngoài"]
        JOY["Tay cầm Bluetooth / Web Joystick + FPV"]
        AI_CLOUD["Gemini API / Server AI (Function Calling)"]
    end

    subgraph SPIDER["Thân & Đầu SpiderBot V2"]
        S3["ESP32-S3 CAM N16R8 (Đại não)"]
        CAM["OV2640 120° (Trán)"] --> S3
        S3 --> LCD["LCD IPS ST7789 (Mắt cảm xúc)"]
        S3 --> AMP["MAX98357A I2S + Loa 3W"]
        S3 <-->|"UART 115200/921600"| C3_BODY["ESP32-C3 SuperMini (Tiểu não)"]
        TOF["2x VL53L0X (Miệng & Bụng)"] -->|"I2C"| C3_BODY
        C3_BODY -->|"I2C 0x40"| PCA["PCA9685 16-ch PWM"]
        PCA --> LEGS["12x MG90S (4 Chân 3-DOF)"]
        PCA --> MOUTH["2x MG92B + 1x MG90S (Kìm Nhện + Xúc tu)"]
    end

    C3_BASE -->|"ESP-NOW (<5ms)"| C3_BODY
    JOY <-->|"Wi-Fi WebSocket / BLE"| S3
    AI_CLOUD <-->|"Wi-Fi HTTPS/WS"| S3
```

---

## 2. CHIA CHI TIẾT 7 PHÂN HỆ CÔNG VIỆC CẦN LÀM

### Phần 1 — Thiết kế Cơ khí & File In 3D (CAD / `.STL`)
*Công cụ thực hiện: **OpenSCAD / Python CadQuery** (thiết kế tham số chuẩn milimet, xuất trực tiếp file `.STL` sẵn sàng gửi đi in 3D bằng nhựa `PETG` hoặc `PLA+`).*

1. **Khung Thân chính (Main Chassis — 2 tầng):**
   * Tầng dưới: Khoang gài **Pin LiPo 2S** (có rãnh luồn dây Velcro cân bằng trọng tâm giữa thân) + lỗ bắt cảm biến `VL53L0X` nhìn thẳng xuống mặt bàn.
   * Tầng trên: Khay gắn bo đục lỗ `7x9cm` chứa `ESP32-S3`, `ESP32-C3`, `PCA9685`, `UBEC 5A`, `MINI560 5V`, `MAX98357A` và hộp loa `4Ω 3W`.
2. **Hệ 4 Chân 3-DOF (12 khớp `MG90S`):**
   * Thiết kế 3 chi tiết lặp cho 4 chân: **Khớp Háng (Coxa)**, **Đùi (Femur)**, **Cẳng (Tibia)** kèm rãnh đi dây servo gọn gàng và khe lắp tay đòn (servo horn) tiêu chuẩn `MG90S`.
3. **Cụm Đầu Tích hợp (Head Stack):**
   * Ngàm giữ màn hình **LCD IPS `1.54"` hoặc `1.69"` (`ST7789`)** nghiêng ngẩng `15°` về phía người nhìn.
   * Ngàm ống kính **Camera `OV2640` 120°** ngay trên trán, chúc xuống `15°` để khung hình FPV nhìn thấy 2 mũi kìm ở mép dưới.
   * Hốc gắn **`VL53L0X` phía trước** đặt chính giữa vòm miệng (nhìn xuyên qua khe giữa 2 kìm).
4. **Cơ cấu Miệng gắp giống nhện thật (Chelicerae + Pedipalps):**
   * **Cặp bánh răng 1:1 (`Spur Gear`, module `m=1.0`, `Z=16`):** Servo `MG92B` (`CH13`) gắn trực tiếp vào bánh răng trái, ăn khớp kéo bánh răng phải quay ngược chiều đồng bộ.
   * **2 Càng kìm cong đối xứng (Chelicerae):** Độ mở tối đa `65–75 mm`, mũi cong vào trong, mặt trong có khía giữ và rãnh dán đệm cao su non **EVA 2mm**.
   * **Khớp gập cụm miệng (`CH12` — `MG92B`):** Giá chữ U cho phép toàn bộ cụm kìm gập từ `-10°` (cụp gọn khi đi) đến `+42°` (vươn sát mặt bàn khi gắp).
   * **2 Xúc tu phụ (Pedipalps — tùy chọn `CH14`):** 2 càng mảnh hai bên dẫn hướng & ôm giữ vật thể.
5. **Vỏ Hộp Trạm Đế NFC (Base Station Enclosure):**
   * Nắp trên dày `≤ 2.0 mm` để module `PN532` bắt thẻ xuyên nhựa nhạy; khoét rãnh tán sáng cho vòng LED `WS2812B` và lỗ thoát âm còi Buzzer.

---

### Phần 2 — Thiết kế Điện, Sơ đồ Nguyên lý & Bố trí Chân (Schematic & Pinout)
*Công cụ thực hiện: **Sơ đồ nguyên lý (SVG/KiCad Netlist)** + **Bảng nối dây chuẩn (Wiring Table)** + **Bố cục hàn bo đục lỗ `7x9cm`**, kiểm tra kỹ không đụng các chân Octal PSRAM (`GPIO 35, 36, 37`) trên `ESP32-S3 N16R8`.*

1. **Sơ đồ Phân phối Nguồn tách đôi (Chống sập Camera & LCD):**
   * `Pin LiPo 2S (7.4V–8.4V)` → `Công tắc gạt 10A` + `Còi báo áp Lipo Alarm` → tách 2 nhánh song song:
     * **Nhánh Động lực:** `UBEC 5V/6V 5A` + `2x Tụ hóa 1000µF 16V` → cọc `V+ / GND` của `PCA9685` (nuôi 12x `MG90S` + 2x `MG92B`).
     * **Nhánh Logic sạch:** `MINI560 5V 3A` → nuôi `ESP32-S3`, `ESP32-C3`, `OV2640`, `MAX98357A`, `ST7789` (qua nguồn 3.3V ổn áp) và `2x VL53L0X`.
   * *Bắt buộc nối chung dây `GND` giữa 2 nhánh tại 1 điểm (Star Ground).*
2. **Bảng Pinout chốt cứng (3 Vi điều khiển):**
   * **`ESP32-S3 CAM N16R8`:** Chân Camera cố định theo board + 4–5 chân SPI cho `ST7789` (`SCLK`, `MOSI`, `DC`, `RST`, `BLK`) + 3 chân I2S cho `MAX98357A` (`BCLK`, `LRC`, `DIN`) + 2 chân UART (`TX/RX`) sang `ESP32-C3`.
   * **`ESP32-C3 SuperMini` (Thân Nhện):** I2C (`SDA/SCL`) dùng chung cho `PCA9685` (`0x40`) và 2x `VL53L0X` (thêm 2 chân `XSHUT_FRONT`, `XSHUT_BOT` để đổi địa chỉ I2C thành `0x30` và `0x31` lúc khởi động) + 2 chân UART sang S3.
   * **`ESP32-C3 SuperMini` (Trạm Đế NFC):** I2C cho `PN532`, 1 chân Data cho `WS2812B`, 1 chân PWM cho Buzzer.
3. **Bản đồ Kênh Servo `PCA9685` (`CH0–CH14`):** Khóa cứng theo [SpiderBot_BOM_Linh_Kien.md](file:///home/antigravity/upload/SpiderBot_BOM_Linh_Kien.md) (`CH0–11`: 4 chân, `CH12`: Pitch miệng, `CH13`: Đóng/mở kìm, `CH14`: Xúc tu Pedipalps).

---

### Phần 3 — Phần mềm Firmware Chia 2 Mode (`AUTO AI` & `MANUAL CONTROL`)
*Công cụ thực hiện: **PlatformIO (C++ / ESP-IDF / Arduino framework)** — biên dịch kiểm tra ngay trên máy ảo để đảm bảo 0 lỗi trước khi có mạch.*

#### A. Giao thức giao tiếp nội bộ (Protocol Spec)
* Định nghĩa cấu trúc gói tin gọn nhẹ (`Struct` / JSON) qua **UART (`S3 ↔ C3`)** và **ESP-NOW (`Đế NFC → C3`)** để mọi lệnh đi lại không bị nghẽn hay rớt gói.

#### B. Firmware `ESP32-C3` (Tiểu não Vận động & An toàn)
* **Bộ giải Động học ngược (3-DOF Inverse Kinematics):** Chuyển tọa độ đầu chân `(x, y, z)` thành 3 góc servo mượt mà (đi tiến/lùi/xoay, hạ thấp đầu cúi gắp, vẫy chân chào, nhún nhảy theo BPM).
* **Bộ điều khiển Kìm Nhện (`CH12`, `CH13`, `CH14`):** Hỗ trợ kẹp theo tỉ lệ `%` và giới hạn **Soft Bite Limit** (tự nhả nhẹ 2–3° sau khi kẹp chặt để không cháy `MG92B`).
* **Task An toàn thời gian thực (`20ms`):**
  * `VL53L0X` dưới bụng thấy khoảng cách tăng đột ngột (`> 8 cm` = hụt mép bàn) → **ngắt mọi lệnh tiến** (kể cả lệnh từ AI hay Joystick), phanh gấp, lùi 1 bước và báo `S3` bật mắt `SHOCK`.
  * `VL53L0X` dưới miệng thấy vật vào tầm `3–5 cm` → gửi cờ `OBJECT_IN_RANGE` lên `S3` (hoặc tự đớp ngay khi đang ở chế độ Săn mồi).

#### C. Firmware `ESP32-S3` (Đại não, FPV, LCD Cảm xúc, Âm thanh & Dual-Mode)
* **Module Màn hình LCD Cảm xúc (`ST7789` dùng `LovyanGFX` / `TFT_eSPI` DMA):**
  * Vẽ cụm 4 mắt nhện nhảy (`Idle`, `Hunt`, `Happy`, `Love`, `Music`, `Angry`, `Shock`, `Sleep`) ở `30–60 FPS`, có chớp mắt ngẫu nhiên và liếc đồng tử theo hướng di chuyển/vật thể.
* **Module Camera FPV (`OV2640`) & Âm thanh I2S (`MAX98357A`):** Stream MJPEG mượt lên Web/App + phát âm thanh hiệu ứng/nhạc không bị rè.
* **Chế độ 1 — `AUTO_AI_MODE` (Tự động AI):**
  * *Tầng Edge (Offline — không cần Wi-Fi):* Xử lý ảnh cục bộ trên `ESP32-S3` (Color/Blob tracking hoặc model **TinyML TFLite Micro INT8**) tìm tâm vật thể `(cx, cy)` → tự xoay nhện căn tâm → tiến tới → cúi đầu → `VL53L0X` báo `3–5 cm` → **Đớp gắp & đổi mắt vui vẻ**.
  * *Tầng Cloud AI (Có Wi-Fi — Gemini API Function Calling):* Gửi khung hình / câu lệnh người dùng lên Gemini → nhận lệnh JSON Tool Call (`set_emotion`, `grab_object`, `move_spider`, `play_music`) → thực thi tự động.
* **Chế độ 2 — `MANUAL_MODE` (Tự điều khiển):**
  * Điều khiển trực tiếp qua **Tay cầm Bluetooth (`PS4 DualShock 4` / `Bluepad32`)** hoặc **Web Joystick** tích hợp sẵn trên `ESP32-S3`.
  * Cần trái = bò 4 hướng/xoay; Cần phải = cúi/ngẩng cụm kìm `CH12`; Cò `R2` = mở/đớp kìm `CH13` mượt theo lực bóp; Nút bấm = đổi cảm xúc LCD & phát nhạc.

---

### Phần 4 — Hệ thống Trạm Đế Quét Thẻ NFC (Base Station)
* **Firmware `ESP32-C3` Trạm Đế:** Đọc UID 5 thẻ `NTAG215` qua `PN532`, đổi màu vòng LED `WS2812B`, kêu Buzzer xác nhận và bắn gói tin `ESP-NOW` sang Nhện đổi chế độ tức thì:
  1. **Thẻ Xanh dương:** Chuyển `MANUAL_MODE` (Lái Joystick + FPV).
  2. **Thẻ Đỏ:** Chuyển `AUTO_AI_MODE` (Tự săn & gắp vật).
  3. **Thẻ Tím:** Chế độ Phát nhạc & Nhảy theo nhịp.
  4. **Thẻ Vàng:** Chế độ Giao tiếp / Vẫy chân chào.
  5. **Thẻ Trắng (Master):** Chế độ Nghỉ / Hiệu chuẩn `90°` toàn bộ Servo.

---

### Phần 5 — Giao diện Web Điều khiển FPV & Hiệu chuẩn Servo (Web Dashboard)
* Giao diện Web nhỏ gọn (lưu trực tiếp trong Flash `LittleFS` của `ESP32-S3` hoặc chạy trên Laptop) kết nối `WebSocket`:
  * Xem **Camera FPV `OV2640`** trực tiếp có tâm ngắm (crosshair) + thông số `VL53L0X`.
  * Nút chuyển nhanh **`AUTO AI` ↔ `MANUAL`**, tay cầm ảo Joystick + thanh kéo kìm `CH12/CH13`.
  * **Trang Hiệu chuẩn (Calibration Tool):** Chỉnh góc offset `±15°` cho từng kênh `CH0–CH14` và lưu vào bộ nhớ EEPROM/NVS (cực kỳ quan trọng lúc mới lắp ráp cơ khí!).

---

### Phần 6 — Mô phỏng & Kiểm chứng trước khi mua linh kiện
1. **Kiểm chứng Cơ khí:** Render kiểm tra trực quan các file `.STL` (góc mở kìm, ăn khớp bánh răng, độ hở khi 4 chân co duỗi).
2. **Kiểm chứng Firmware:** Chạy `pio run` (PlatformIO) biên dịch thành công cả 3 firmware (`spider_s3`, `spider_c3`, `base_nfc`) ngay trên VM.
3. **Kiểm chứng Luồng AI:** Chạy thử trên trình mô phỏng 3D [spiderbot_simulator.html](file:///home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/e3d3f82f-99c4-4956-81bd-f50b8540e00a/spiderbot_simulator.html) trước khi có mạch thật.

---

### Phần 7 — Chốt BOM V2.1 & Checklist Mua Hàng / Lắp Ráp An Toàn
* Cập nhật [SpiderBot_BOM_Linh_Kien.md](file:///home/antigravity/upload/SpiderBot_BOM_Linh_Kien.md) (chốt LCD `ST7789` gắn đầu, thêm tùy chọn xúc tu `CH14`, rà soát lại ốc vít/dây cáp).
* **Xuất Google Sheets** bảng theo dõi mua hàng (đơn giá, số lượng, trạng thái đặt hàng) và **đẩy toàn bộ repo lên GitHub (`Blue16707`)** để bạn lưu trữ & dùng lâu dài.
* Kèm **Quy trình Lắp ráp & Test nguồn 5 bước** (test điện áp `5.0V` từng mạch Buck trước khi cắm ESP32, căn `90°` servo trước khi bắt ốc hàm kìm).

---

## 3. CÔNG CỤ, API & PLUGINS SẼ DÙNG

| Công cụ / Plugin / API | Mục đích sử dụng trong dự án | Trạng thái |
| :--- | :--- | :--- |
| **OpenSCAD / Python (`cadquery`/`trimesh`)** | Viết mã CAD tham số & xuất thẳng file in 3D **`.STL`** (Thân, Chân, Đầu LCD, Bánh răng + Kìm nhện, Đế NFC) | Sẵn sàng trên VM |
| **PlatformIO (`pio`)** | Tổ chức & biên dịch kiểm chứng 3 firmware (`ESP32-S3`, `ESP32-C3`, `NFC Base`) | Cài & chạy trực tiếp trên VM |
| **GitHub (`github` plugin — `Blue16707`)** | Tạo repository lưu toàn bộ code, sơ đồ nguyên lý, file `.STL` và tài liệu | Đã kết nối |
| **Google Sheets / Docs (`gsheets`, `gdocs`)** | Tạo bảng BOM mua hàng theo dõi chi phí & tài liệu hướng dẫn lắp ráp | Đã kết nối |
| **Gemini API** | Tích hợp cho chế độ `AUTO_AI_MODE` (Vision + Function Calling điều khiển LCD & Kìm) | Sẵn sàng tích hợp (cần API Key khi chạy thật) |

---

## 4. ĐỀ XUẤT THỨ TỰ THỰC HIỆN (SPRINT PLAN)

1. **Bước 1 (Chốt nền tảng):** Cập nhật BOM V2.1 + Xuất bảng theo dõi Google Sheets + Tạo GitHub Repo cho dự án.
2. **Bước 2 (Điện & Nguyên lý):** Vẽ Sơ đồ nguyên lý chi tiết + Bảng Pinout chốt cứng cho cả 3 MCU + Bố cục hàn bo đục lỗ.
3. **Bước 3 (Cơ khí 3D):** Thiết kế mã CAD tham số & xuất bộ file `.STL` (đặc biệt là cụm Đầu LCD + Cặp bánh răng & Kìm nhện Chelicerae + Vỏ Đế NFC).
4. **Bước 4 (Phần mềm 3 Firmware + Web UI):** Viết đầy đủ code cho `ESP32-S3` (Dual-Mode `AUTO AI` & `MANUAL`, LCD `ST7789`, FPV, Audio), `ESP32-C3` (IK 4 chân, Kìm, `VL53L0X` Safety), `Base Station NFC` và Web Dashboard — biên dịch kiểm chứng 0 lỗi.
5. **Bước 5 (Đóng gói & Bàn giao):** Đẩy toàn bộ lên GitHub + xuất hướng dẫn lắp ráp & hiệu chuẩn 5 bước.

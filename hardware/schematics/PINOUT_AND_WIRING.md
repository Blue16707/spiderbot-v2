# SƠ ĐỒ NGUYÊN LÝ, BẢNG CHÂN (PINOUT) & HƯỚNG DẪN ĐẤU DÂY
## DỰ ÁN: SPIDERBOT V2 (ESP32-S3 CAM + ESP32-C3 + LCD 1.69" + KÌM NHỆN + ĐẾ NFC)

> **File sơ đồ mạch vector:** [spiderbot_v2_schematic.svg](./spiderbot_v2_schematic.svg)

---

## 1. SƠ ĐỒ PHÂN PHỐI NGUỒN TÁCH ĐÔI (BẮT BUỘC CHỐNG SẬP CAMERA & LCD)

```text
[ Pin LiPo 2S 7.4V (XT60) ] ──► [ Công tắc gạt 10A ] ──► [ Còi báo áp 2S Lipo Alarm ]
                                        │
                  ┌─────────────────────┴─────────────────────┐
                  ▼ (Nhánh Động Lực - Dòng cao 5A–7.5A)       ▼ (Nhánh Logic Sạch - 5V 3A)
        [ UBEC Hobbywing 5A — Gạt 6.0V ]                 [ Buck MINI560 5V 3A (Cố định 5V) ]
                  │                                           │
          (+ 2× Tụ 1000µF 16V)                        ┌───────┼───────┬──────────┐
                  ▼                                   ▼       ▼       ▼          ▼
        [ PCA9685 cọc V+ / GND ]                 [ESP32-S3] [ESP32-C3] [MAX98357A] [PCA9685 VCC]
          ├── CH0–CH11: 8× MG90S (Háng/Cẳng) + 4× MG92B (4 Đùi @ 6.0V)         (5V pin)  (5V pin)   (VIN 5V)   (Logic 3.3V/5V)
          ├── CH12: 1× MG92B (Gập miệng)              │
          ├── CH13: 1× MG92B (Kẹp kìm nhện)           └─► 3.3V Out ──► [LCD ST7789 1.69"] & [2× VL53L0X]
          └── CH14: 1× MG90S (Xúc tu phụ)

  ⚠️ QUAN TRỌNG: Nối chung dây GND giữa UBEC 5A và MINI560 5V tại ĐÚNG 1 ĐIỂM (Star Ground)
                 để tín hiệu PWM/UART không bị trôi mức logic.
```

---

## 2. BẢNG PINOUT CHỐT CỨNG (KHÔNG XUNG ĐỘT PSRAM & CAMERA)

### 2.1. Vi điều khiển 1: `ESP32-S3 CAM N16R8` (Đại não — Freenove / ESP32-S3-WROOM-1 CAM)
> ⚠️ **TUYỆT ĐỐI KHÔNG DÙNG:** `GPIO 35, 36, 37` (đã bị Octal PSRAM 8MB chiếm cứng bên trong chip) và các chân Camera `OV2640` tích hợp sẵn trên board (`GPIO 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 15, 16, 17, 18`).

| Phân hệ | Chân trên linh kiện | Chân trên `ESP32-S3 CAM` | Giao thức / Ghi chú |
| :--- | :--- | :---: | :--- |
| **LCD IPS `1.69"` (`ST7789V2`)** | `VCC` | `3.3V` | Nguồn sạch từ `ESP32-S3` / `MINI560` |
| | `GND` | `GND` | Mass chung |
| | `SCL / SCLK` | **`GPIO 21`** | Hardware SPI Clock (`40 MHz` DMA) |
| | `SDA / MOSI` | **`GPIO 47`** | Hardware SPI Data |
| | `RES / RST` | **`GPIO 48`** | Reset phần cứng LCD |
| | `DC / RS` | **`GPIO 45`** | Data/Command select |
| | `CS` | **`GPIO 14`** | Chip Select (có thể kéo GND nếu chỉ dùng 1 SPI) |
| | `BLK` | **`GPIO 2`** | PWM chỉnh độ sáng nền LCD (hoặc nối 3.3V) |
| **Âm thanh `MAX98357A` I2S** | `VIN` | `5V` (từ `MINI560`) | Cấp 5V cho công suất loa 3W to, rõ |
| | `GND` | `GND` | Mass chung |
| | `BCLK` | **`GPIO 41`** | I2S Bit Clock |
| | `LRC` | **`GPIO 42`** | I2S Left/Right Word Select |
| | `DIN` | **`GPIO 1`** | I2S Data Out |
| **UART sang `ESP32-C3` (Thân)** | `TX` → nối vào `RX` của C3 | **`GPIO 38`** | UART1 `115200 bps` (gửi lệnh đi/kìm) |
| | `RX` ← nối từ `TX` của C3 | **`GPIO 39`** | UART1 `115200 bps` (nhận trạng thái ToF/NFC) |
| **Nút nhấn chuyển Mode nhanh** | `BTN_MODE` (tùy chọn) | **`GPIO 0`** | Nút `BOOT` có sẵn trên board (nhấn nhanh đổi AI ↔ Manual) |

---

### 2.2. Vi điều khiển 2: `ESP32-C3 SuperMini` (Tiểu não vận động trên Thân Nhện)

| Phân hệ | Chân trên linh kiện | Chân trên `ESP32-C3` | Giao thức / Ghi chú |
| :--- | :--- | :---: | :--- |
| **Nguồn** | `5V` / `GND` | `5V` / `GND` | Lấy từ nhánh `MINI560 5V` |
| **Bus I2C chung** | `SDA` (`PCA9685` + `2× VL53L0X`) | **`GPIO 8`** | I2C `400 kHz` (trở kéo lên có sẵn trên module) |
| | `SCL` (`PCA9685` + `2× VL53L0X`) | **`GPIO 9`** | I2C `400 kHz` |
| **Đổi địa chỉ `2× VL53L0X`** | `XSHUT` (ToF Miệng) | **`GPIO 2`** | Boot kéo HIGH → gán địa chỉ I2C **`0x30`** |
| | `XSHUT` (ToF Bụng chống rơi) | **`GPIO 3`** | Boot kéo HIGH sau → gán địa chỉ I2C **`0x31`** |
| **UART nối `ESP32-S3`** | `RX` ← nối từ `GPIO 38` (S3) | **`GPIO 20`** | UART1 nhận lệnh vận động & kìm |
| | `TX` → nối vào `GPIO 39` (S3) | **`GPIO 21`** | UART1 gửi khoảng cách ToF & thẻ NFC lên S3 |
| **LED báo trạng thái** | LED tích hợp trên board | **`GPIO 8` (hoặc `GPIO 10`)** | Nhấp nháy khi nhận gói tin `ESP-NOW` |

> **Tại sao cần 2 chân `XSHUT`?** Mọi cảm biến `VL53L0X` xuất xưởng đều có chung địa chỉ I2C `0x29`. Khi khởi động, `ESP32-C3` kéo cả 2 chân `XSHUT` xuống `LOW`, sau đó bật `XSHUT_FRONT` lên `HIGH` để đổi địa chỉ cảm biến miệng thành `0x30`, rồi mới bật `XSHUT_BOT` lên `HIGH` đổi thành `0x31`. Nhờ vậy cả 2 cảm biến chạy song song trên cùng 2 dây I2C không bị xung đột!

---

### 2.3. Vi điều khiển 3: `ESP32-C3 SuperMini` (Trạm Đế Quét Thẻ NFC — Base Station)

| Phân hệ | Chân trên linh kiện | Chân trên `ESP32-C3` | Ghi chú |
| :--- | :--- | :---: | :--- |
| **Nguồn** | Cáp USB Type-C `5V` | Cổng USB-C | Cắm sạc điện thoại / cổng USB Laptop |
| **Module `PN532 V3` (gạt công tắc I2C)** | `SDA` / `SCL` | **`GPIO 8` / `GPIO 9`** | Gạt DIP switch trên PN532: `SEL0=ON, SEL1=OFF` (I2C) |
| | `VCC` / `GND` | `3.3V` / `GND` | Chạy ổn định ở 3.3V |
| **Vòng LED `WS2812B`** | `DIN` | **`GPIO 4`** | Nối qua trở `330Ω` nếu dây dài; cấp `VCC` từ `5V` |
| **Còi Buzzer 5V (Active/Passive)** | `I/O` (`+`) | **`GPIO 5`** | Phát tiếng bíp xác nhận khi quẹt thẻ |

---

## 3. BẢN ĐỒ KÊNH SERVO TRÊN `PCA9685` (ĐỊA CHỈ I2C `0x40`)

| Kênh | Vị trí trên SpiderBot V2 | Loại Servo | Góc giữa (Calib) | Phạm vi an toàn |
| :-: | :--- | :--- | :-: | :--- |
| `CH0, CH1, CH2` | Chân Trước Trái (Háng – **Đùi** – Cẳng) | `MG90S` / **`MG92B`** / `MG90S` | `90°` | `40° – 140°` |
| `CH3, CH4, CH5` | Chân Trước Phải (Háng – **Đùi** – Cẳng) | `MG90S` / **`MG92B`** / `MG90S` | `90°` | `40° – 140°` |
| `CH6, CH7, CH8` | Chân Sau Trái (Háng – **Đùi** – Cẳng) | `MG90S` / **`MG92B`** / `MG90S` | `90°` | `40° – 140°` |
| `CH9, CH10, CH11` | Chân Sau Phải (Háng – **Đùi** – Cẳng) | `MG90S` / **`MG92B`** / `MG90S` | `90°` | `40° – 140°` |
| **`CH12`** | **Khớp Gập Cụm Miệng (Mouth Pitch)** | **`MG92B`** | `90°` | `75°` (cụp) ↔ `135°` (vươn sát bàn) |
| **`CH13`** | **Khớp Kẹp Kìm Nhện (Chelicerae)** | **`MG92B`** | `90°` | `45°` (khép kẹp) ↔ `125°` (mở 75mm) |
| **`CH14`** | **Cặp Xúc tu phụ (Pedipalps)** | **`MG90S`** | `90°` | `60°` (ôm vật) ↔ `120°` (mở) |
| `CH15` | *Dự phòng* | — | — | Dùng nếu cháy kênh |

---

## 4. BỐ CỤC HÀN BO ĐỤC LỖ `7x9cm` (PERFBOARD LAYOUT)

* **Nửa sau bo (gần giắc XT60):** Công tắc 10A → Bus đường nguồn `7.4V` (dây `18AWG`) chia vào đầu vào `UBEC 5A` và `MINI560 5V`. Hàn sẵn 2 tụ hóa `1000µF 16V` ngay sát đầu ra `UBEC 5A` nối vào cầu đấu `V+ / GND` của `PCA9685`.
* **Giữa bo:** Cắm header cái cho `ESP32-C3 SuperMini` và `PCA9685` (đặt hướng hàng chân 16 kênh servo quay ra 2 bên sườn để cắm 12 dây chân gọn gàng, không vắt ngang bo).
* **Phía trước bo (gần đầu nhện):** Header cắm `ESP32-S3 CAM` (hướng cáp camera `OV2640` và cáp 8 dây LCD `ST7789` đi thẳng ra mặt đầu), đặt `MAX98357A` bên hông gần hộp loa `4Ω 3W`.

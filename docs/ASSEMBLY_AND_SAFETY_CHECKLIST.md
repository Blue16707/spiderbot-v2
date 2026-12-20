# QUY TRÌNH LẮP RÁP & TEST AN TOÀN 5 BƯỚC (SPIDERBOT V2.1)

> **Nguyên tắc vàng:** TUYỆT ĐỐI KHÔNG cắm toàn bộ mạch cùng lúc ở lần cấp điện đầu tiên. Làm đúng 5 bước sau để không cháy `ESP32-S3`, `LCD 1.69"` hay gãy răng servo.

### Bước 1 — Kiểm tra nguồn tách đôi bằng đồng hồ VOM (Trước khi cắm MCU)
1. Hàn công tắc `10A` + giắc `XT60` vào đầu vào của **`UBEC 5V/6V 5A`** và **`MINI560 5V 3A`**.
2. Gắn Pin LiPo `2S` (chưa cắm bất kỳ bo ESP32/LCD/Servo nào), bật công tắc và đo:
   - Đầu ra `MINI560`: phải đạt **`4.95V – 5.10V`** (nếu quá `5.3V` dừng ngay!).
   - Đầu ra `UBEC 5A`: đạt **`5.0V` hoặc `6.0V`** (gạt jumper `5V` nếu dùng `MG90S` thường, `6V` nếu cần lực kẹp khỏe tối đa).
3. Nối dây mass chung (`Star Ground`) giữa `GND` của `UBEC` và `GND` của `MINI560`.

### Bước 2 — Nạp Firmware & Test rời từng bo qua USB-C
1. Nạp `firmware/spider_c3` cho `ESP32-C3` thân nhện → mở Serial Monitor `115200` xác nhận `PCA9685 (0x40)` và `2× VL53L0X (0x30 & 0x31)` nhận đủ.
2. Nạp `firmware/spider_s3` (nhớ chạy cả `uploadfs` để nạp Web UI `index.html`) → xác nhận màn hình **LCD `1.69"` hiện 4 mắt nhện chớp mượt** và kết nối Wi-Fi `SpiderBot_V2` (`192.168.4.1`) xem được hình Camera `OV2640`.
3. Nạp `firmware/base_nfc` cho `ESP32-C3` Trạm Đế → quẹt lần lượt 5 thẻ `NTAG215`, ghi lại 4 byte `UID` in trên Serial và điền vào mảng `CARD_MAP` trong `firmware/base_nfc/src/main.cpp`.

### Bước 3 — Căn giữa `90°` cho toàn bộ 15 Servo TRƯỚC KHI bắt ốc
1. Cắm toàn bộ 15 servo (`CH0–CH14`) vào `PCA9685` (CHƯA lắp tay đòn horn nhựa vào trục servo!).
2. Cấp nguồn và bật chế độ **`CALIB 90°`** (trên Web UI hoặc quẹt Thẻ Trắng) → toàn bộ 15 trục servo quay về đúng tâm `90°`.
3. Giữ nguyên trạng thái đang cấp nguồn (hoặc tắt nhẹ tay không xoay trục):
   - Lắp 4 chân theo tư thế đứng vuông góc tự nhiên.
   - Lắp **Cặp bánh răng kìm nhện (`04/05_chelicera_gear_*.stl`)** sao cho ở góc `90°` hai càng kìm mở khoảng `40–45 mm` (nửa hành trình) và ăn khớp đều răng.

### Bước 4 — Dán đệm ma sát & Hoàn thiện cơ khí
1. Cắt dải **mút cao su non EVA 2mm** dán vào mặt trong 2 càng kìm `Chelicerae` để gắp vật trơn không trượt.
2. Bọc **ống co nhiệt `Φ6–8mm`** lên 4 đầu chân `10_leg_tibia.stl` và khò nhẹ để tăng ma sát bám mặt bàn.
3. Gắn `VL53L0X` miệng (`0x30`) nhìn xuyên qua khe giữa 2 kìm và `VL53L0X` bụng (`0x31`) hướng vuông góc xuống mặt bàn.

### Bước 5 — Hiệu chuẩn tinh & Test khóa chống rơi mép bàn
1. Mở Web Dashboard `http://192.168.4.1` → chỉnh góc offset `±15°` cho các chân đứng cân bằng (tự động lưu NVS trong `ESP32-C3`).
2. Test thủ công **khóa an toàn `20ms`**: đặt nhện lên bàn, nhấc nhẹ phần đầu/bụng lên cao `> 9 cm` → kiểm tra xem mắt LCD có lập tức chuyển sang **`SHOCK` (vàng mở to)** và nhện tự lùi chân hay không trước khi thả chạy tự do!

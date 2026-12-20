# HƯỚNG DẪN LẮP RÁP PHẦN CỨNG & TEST AN TOÀN (SPIDERBOT V2.3 HIGH-TECH REINFORCED)

> **Phiên bản tài liệu:** `V2.3` (khớp 100% với bộ 12 file `.STL` V2.3: **4 chân khớp càng đôi Double-Shear + Đùi dầm hộp + Cẳng chữ I + Đầu Visor AR LCD 1.69" + Kìm nhện Chelicerae + Đế NFC bát giác**).
> **Nguyên tắc vàng:** TUYỆT ĐỐI KHÔNG cắm toàn bộ mạch cùng lúc ở lần cấp điện đầu tiên. Làm đúng theo 6 bước dưới đây để tránh cháy `ESP32-S3`, hỏng màn `LCD 1.69"` hay gãy bánh răng servo.

![Toàn cảnh SpiderBot V2.3](../hardware/cad_3d/previews/cad_01_full_assembly.png)

---

## BƯỚC 1 — KIỂM TRA NGUỒN TÁCH ĐÔI BẰNG ĐỒNG HỒ VOM (TRƯỚC KHI CẮM MCU)

Xem chi tiết sơ đồ đấu nối tại [PINOUT_AND_WIRING.md](../hardware/schematics/PINOUT_AND_WIRING.md), [spiderbot_v2_schematic.svg](../hardware/schematics/spiderbot_v2_schematic.svg), bố cục hàn bo [perfboard_7x9_layout.svg](../hardware/schematics/perfboard_7x9_layout.svg) và mặt cắt gắn khung 3D [physical_mounting_map.svg](../hardware/schematics/physical_mounting_map.svg).

![Bố cục hàn bo đục lỗ 7x9cm](../hardware/schematics/perfboard_7x9_layout.svg)

![Mặt cắt gắn linh kiện vào khung 3D](../hardware/schematics/physical_mounting_map.svg)

1. Hàn công tắc gạt `10A` + giắc `XT60` vào đầu vào song song của **`UBEC 5V/6V 5A`** và **`MINI560 5V 3A`**.
2. Hàn `2× tụ hóa 1000µF 16V` (đúng cực `+ / -`) ngay sát đầu ra `UBEC 5A` dẫn vào cọc `V+ / GND` của `PCA9685`.
3. Gắn Pin LiPo `2S` (chưa cắm bất kỳ bo ESP32 / LCD / Servo nào), bật công tắc và đo bằng đồng hồ VOM:
   * Đầu ra **`MINI560`**: phải nằm trong **`4.95V – 5.10V`** *(nếu vượt `5.3V` ngắt ngay!)*.
   * Đầu ra **`UBEC 5A`**: **gạt jumper sang `6.0V`** (đo thực tế `5.95V – 6.10V`) để 6 servo `MG92B` (4 Đùi + 2 Miệng) đạt đủ mô-men `3.5 kg.cm` và chạy mát, bền bỉ.
4. Nối chung 1 dây mass (**Star Ground**) giữa `GND` của `UBEC 5A` và `GND` của `MINI560 5V`.

---

## BƯỚC 2 — NẠP FIRMWARE & TEST RỜI TỪNG BO QUA USB-C

1. **`ESP32-C3` (Thân Nhện — `firmware/spider_c3`):** Nạp code → mở Serial `115200` xác nhận đã nhận đủ `PCA9685 (0x40)` và 2 cảm biến `VL53L0X` ở 2 địa chỉ riêng (`0x30` Miệng, `0x31` Bụng).
2. **`ESP32-S3 CAM N16R8` (`firmware/spider_s3`):** Chạy `pio run -t uploadfs` (nạp giao diện Web `index.html`) rồi `pio run -t upload` → kiểm tra màn **LCD `1.69"` `ST7789`** hiện 4 mắt nhện nhảy chớp mượt; kết nối Wi-Fi `SpiderBot_V2` (pass `12345678`) mở `http://192.168.4.1` thấy hình Camera `OV2640`.
3. **`ESP32-C3` (Trạm Đế NFC — `firmware/base_nfc`):** Gạt DIP switch trên `PN532` sang I2C (`SEL0=ON, SEL1=OFF`) → nạp code → quẹt lần lượt 5 thẻ `NTAG215`, ghi lại 4 byte `UID` trên Serial và cập nhật vào mảng `CARD_MAP` trong `firmware/base_nfc/src/main.cpp`.

---

## BƯỚC 3 — CĂN GIỮA `90°` TOÀN BỘ 15 SERVO TRƯỚC KHI LẮP CƠ KHÍ

1. Cắm đủ 15 servo (`CH0–CH14`) vào `PCA9685` (**chưa lắp tay đòn horn nhựa vào trục servo**).
2. Bật chế độ **`CALIB 90°`** trên Web UI (hoặc quẹt Thẻ Trắng trên Đế NFC) để toàn bộ 15 trục servo xoay về đúng tâm `90°`.
3. Tắt nguồn nhẹ nhàng (không vặn xoay trục servo) để bắt đầu lắp vào bộ khung in 3D **V2.3**.

---

## BƯỚC 4 — LẮP RÁP 4 CHÂN KHỚP CÀNG ĐÔI (DOUBLE-SHEAR CLEVIS V2.3)

![Chi tiết 1 Chân 3-DOF V2.3](../hardware/cad_3d/previews/cad_04_leg_3dof_detail.png)

> **Điểm mới quan trọng ở V2.3:** Mọi khớp chân đều thiết kế dạng **càng đôi chữ U** ôm cả 2 mặt servo (1 mặt bắt trục horn `MG90S`, mặt đối diện chốt trục phụ `M3`) giúp triệt tiêu hoàn toàn độ rơ xoắn.

Thực hiện lặp lại giống nhau cho cả **4 chân** (`CH0–2`, `CH3–5`, `CH6–8`, `CH9–11`):
1. **Lắp Khớp Háng (`08_leg_coxa.stl`):**
   * Bắt servo Háng (`MG90S`) vào 4 hốc góc trên tầng dưới `01_chassis_bottom.stl` bằng ốc `M2×8mm`.
   * Luồn **servo Đùi lực khỏe `MG92B` (`CH1, CH4, CH7, CH10`)** vào lòng khối `08_leg_coxa.stl` *(chú ý dùng đúng `MG92B` cho 4 khớp Đùi gánh tải chính!)* (cố định bằng 2 ốc `M2×8mm`), luồn dây servo qua rãnh dẫn dây bên hông.
   * Gắn mặt trên càng chữ U của `Coxa` vào horn servo Háng (ở góc `90°`), mặt dưới xỏ ốc **`M3×10mm`** làm chốt trục phụ đối tâm (siết vừa tay kèm đai ốc chống tự tháo để khớp xoay trơn).
2. **Lắp Đùi Dầm Hộp (`09_leg_femur.stl`):**
   * Bắt servo Cẳng (`MG90S`) vào hốc đầu ngoài của `09_leg_femur.stl`.
   * Kẹp càng đôi đầu trong của `Femur` ôm trọn 2 mặt khối `Coxa`: mặt trục bắt vào horn servo Đùi (giữ đùi nằm ngang vuông góc thân), mặt đối diện bắt ốc chốt trục phụ **`M3×10mm`**.
3. **Lắp Cẳng Chữ I (`10_leg_tibia.stl`):**
   * Kẹp càng đôi khớp gối của `Tibia` ôm 2 mặt đầu ngoài `Femur`: 1 bên bắt horn servo Cẳng (giữ cẳng vuông góc mặt bàn), bên đối diện bắt ốc chốt trục phụ **`M3×10mm`**.
   * Dùng dây rút nhỏ buộc gọn dây servo qua 2 lỗ dọc sống cẳng.
   * Bọc **ống co nhiệt `Φ6–8mm`** (hoặc dán miếng đệm cao su non mỏng) lên đế bàn chân vát rộng ở đầu `10_leg_tibia.stl` để bám mặt bàn chắc chắn.

---

## BƯỚC 5 — LẮP CỤM ĐẦU VISOR LCD `1.69"`, KÌM NHỆN & GHÉP THÂN 2 TẦNG

![Chi tiết Đầu Visor LCD 1.69" & Kìm Nhện V2.3](../hardware/cad_3d/previews/cad_03_head_chelicerae_detail.png)

1. **Lắp Cụm Đầu (`03_head_lcd_169.stl`):**
   * Đặt **LCD IPS `1.69"` (`ST7789`)** vào khoang phía sau khung Visor (nhớ bóc lớp seal mặt kính và kiểm tra cáp 8 dây SPI đã luồn gọn ra sau).
   * Gắn ống kính **`OV2640` 120°** vào hốc trên trán nghiêng xuống `-15°` (cố định nhẹ bằng keo nến hoặc băng keo 2 mặt 3M).
   * Gắn cảm biến **`VL53L0X` Miệng (`0x30`)** vào khe dưới cằm, đảm bảo mắt laser nhìn thẳng ra giữa khe 2 càng kìm.
2. **Lắp Cơ cấu Kìm Nhện (`04`, `05`, `06`, `07`):**
   * Bắt servo **`MG92B` (`CH13`)** vào hốc trái trên giá `06_mouth_pitch_bracket.stl`.
   * Gắn **kìm trái (`04_chelicera_gear_left.stl`)** vào horn servo `CH13` (đang ở `90°`), rồi đặt **kìm phải (`05_chelicera_gear_right.stl`)** ăn khớp đều răng với kìm trái và bắt ốc trục **`M3×14mm`** vào trụ bên phải sao cho ở `90°` hai mũi kìm mở đối xứng khoảng `40–45 mm`.
   * Cắt 2 dải **mút cao su non EVA `2mm`** dán dọc mặt trong 2 càng kìm (kẹp chặt vật trơn không trượt).
   * Bắt cặp xúc tu phụ **`07_pedipalp_pair.stl`** vào 2 bên giá kìm (nối vào `MG90S CH14` hoặc bắt chốt đàn hồi).
   * Treo cụm `06_mouth_pitch_bracket.stl` vào 2 tai dưới cằm cụm đầu bằng ốc `M3` và nối thanh kéo sang servo **`MG92B` (`CH12`)**.
3. **Ghép Thân 2 Tầng (`01_chassis_bottom.stl` + `02_chassis_top.stl`):**

![Tách lớp lắp ráp SpiderBot V2.3](../hardware/cad_3d/previews/cad_02_exploded_assembly.png)

   * Buộc **Pin LiPo `2S`** bằng dây Velcro vào tầng dưới `01_chassis_bottom.stl` và gắn **`VL53L0X` Bụng (`0x31`)** hướng vuông góc xuống bàn.
   * Đặt bo mạch đục lỗ `7x9cm` (đã cắm `ESP32-S3`, `ESP32-C3`, `PCA9685`, `MAX98357A`, `UBEC`, `MINI560`) + hộp loa `4Ω 3W` vào tầng giữa.
   * Bắt cụm đầu vào mặt trước thân bằng 2 ốc `M3×12mm`.
   * Úp nắp mai giáp **`02_chassis_top.stl`** sao cho **4 cầu khóa háng trên** trùng khít 4 trục háng + 4 cột đứng thân, siết chặt bằng 4 ốc `M3×12mm`.
4. **Lắp Trạm Đế NFC (`11_nfc_base_case.stl` + `12_nfc_base_lid.stl`):**
   * Bắt `PN532` lên 4 trụ nâng bên trong vỏ bát giác, dán vòng LED `WS2812B` quanh viền, luồn cáp USB-C qua khe phía sau cho `ESP32-C3`, rồi ấn khớp nắp mỏng `1.6mm` lên trên.

---

## BƯỚC 6 — HIỆU CHUẨN TINH & TEST KHÓA AN TOÀN CHỐNG RƠI BÀN

1. Bật nguồn, kết nối điện thoại/Laptop vào `http://192.168.4.1` → chỉnh góc offset `±15°` cho 4 chân đứng cân bằng (tự lưu vào NVS của `ESP32-C3`).
2. **Test khóa an toàn `20ms`:** Đặt nhện trên bàn, dùng tay nhấc nhẹ phần bụng trước lên cao `> 9 cm` → xác nhận mắt LCD lập tức chuyển sang **`SHOCK` (vàng mở to)** và 4 chân tự động phanh + lùi 1 bước.
3. **Test gắp vật mẫu:** Đặt khối gỗ/viên kẹo nhẹ `20–40g` trước mặt, quẹt **Thẻ Đỏ (`AUTO AI`)** trên Đế NFC để xem nhện tự xoay ngắm → tiến vào tầm `3–5 cm` → đớp kìm gắp gọn và đổi mắt cười `^ ^`!

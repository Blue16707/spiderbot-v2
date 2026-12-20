// ============================================================================
// SpiderBot V2.3 — NFC Base Station Firmware (ESP32-C3 + PN532 + WS2812B)
// Pinout: I2C SDA=GPIO8, SCL=GPIO9 | WS2812B=GPIO4 | Buzzer=GPIO5
// ============================================================================
#include <Arduino.h>
#include <Wire.h>
#include <WiFi.h>
#include <esp_now.h>
#include <Adafruit_PN532.h>
#include <Adafruit_NeoPixel.h>
#include "spider_protocol.h"

constexpr uint8_t PIN_I2C_SDA = 8;
constexpr uint8_t PIN_I2C_SCL = 9;
constexpr uint8_t PIN_LED     = 4;
constexpr uint8_t PIN_BUZZER  = 5;
constexpr uint8_t LED_COUNT   = 12;

Adafruit_PN532 nfc(-1, -1); // I2C mode (DIP: SEL0=ON, SEL1=OFF)
Adafruit_NeoPixel ring(LED_COUNT, PIN_LED, NEO_GRB + NEO_KHZ800);

// Broadcast MAC (works out-of-the-box without hardcoding Spider C3 MAC)
uint8_t broadcastMac[6] = {0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF};
uint32_t packetSeq = 0;

// Replace these 4-byte UIDs with your actual 5 NTAG215 cards (printed on Serial!)
struct CardMapping {
  uint8_t uid[4];
  ControlMode mode;
  uint32_t color;
  const char* name;
};

const CardMapping CARD_MAP[] = {
  {{0x04, 0xA1, 0x01, 0x01}, MODE_MANUAL,    0x00A8FF, "MANUAL (PS4 + Web FPV)"},
  {{0x04, 0xA1, 0x01, 0x02}, MODE_AUTO_AI,   0xFF3B30, "AUTO AI (Hunt & Grab)"},
  {{0x04, 0xA1, 0x01, 0x03}, MODE_MUSIC,     0xA855F7, "MUSIC & DANCE (I2S)"},
  {{0x04, 0xA1, 0x01, 0x04}, MODE_WAVE,      0xFACC15, "WAVE & GREET"},
  {{0x04, 0xA1, 0x01, 0x05}, MODE_CALIBRATE, 0xFFFFFF, "CALIBRATE 90 DEG"}
};

void setRingColor(uint32_t rgb) {
  for (uint8_t i = 0; i < LED_COUNT; i++) ring.setPixelColor(i, rgb);
  ring.show();
}

void beepConfirm(uint8_t count = 1) {
  for (uint8_t i = 0; i < count; i++) {
    tone(PIN_BUZZER, 1800, 70);
    delay(110);
  }
}

void sendMode(ControlMode mode, uint8_t cardIdx) {
  NfcModePacket pkt{NFC_PACKET_MAGIC, static_cast<uint8_t>(mode), cardIdx, ++packetSeq};
  esp_now_send(broadcastMac, reinterpret_cast<uint8_t*>(&pkt), sizeof(pkt));
  Serial.printf("[ESP-NOW] Sent mode=%u card=%u seq=%lu\n", pkt.mode, pkt.card_index, pkt.seq);
}

void setup() {
  Serial.begin(115200);
  pinMode(PIN_BUZZER, OUTPUT);

  ring.begin();
  ring.setBrightness(65);
  setRingColor(0x00A8FF);

  // Init ESP-NOW
  WiFi.mode(WIFI_STA);
  WiFi.disconnect();
  if (esp_now_init() == ESP_OK) {
    esp_now_peer_info_t peer{};
    memcpy(peer.peer_addr, broadcastMac, 6);
    peer.channel = 0;
    peer.encrypt = false;
    esp_now_add_peer(&peer);
  }

  // Init PN532 over I2C
  Wire.begin(PIN_I2C_SDA, PIN_I2C_SCL);
  nfc.begin();
  if (!nfc.getFirmwareVersion()) {
    Serial.println("[ERR] PN532 not detected! Check SEL0=ON, SEL1=OFF & I2C wiring.");
    setRingColor(0xFF0000);
  } else {
    nfc.SAMConfig();
    Serial.println("[OK] NFC Base Station ready. Tap any NTAG215 card...");
    beepConfirm(2);
  }
}

void loop() {
  uint8_t uid[7] = {0};
  uint8_t uidLen = 0;

  if (nfc.readPassiveTargetID(PN532_MIFARE_ISO14443A, uid, &uidLen, 120)) {
    Serial.print("[NFC] UID: ");
    for (uint8_t i = 0; i < uidLen; i++) Serial.printf("%02X ", uid[i]);
    Serial.println();

    bool matched = false;
    for (uint8_t idx = 0; idx < sizeof(CARD_MAP) / sizeof(CARD_MAP[0]); idx++) {
      if (memcmp(uid, CARD_MAP[idx].uid, 4) == 0) {
        setRingColor(CARD_MAP[idx].color);
        beepConfirm(1);
        sendMode(CARD_MAP[idx].mode, idx + 1);
        Serial.printf("[NFC] Activated: %s\n", CARD_MAP[idx].name);
        matched = true;
        break;
      }
    }

    // Fallback for unprogrammed demo cards: cycle through modes by last UID byte
    if (!matched && uidLen > 0) {
      uint8_t idx = uid[uidLen - 1] % 5;
      setRingColor(CARD_MAP[idx].color);
      beepConfirm(2);
      sendMode(CARD_MAP[idx].mode, idx + 1);
      Serial.printf("[NFC] Unregistered card -> Demo fallback: %s\n", CARD_MAP[idx].name);
    }

    delay(900); // Debounce so one tap does not spam
  }
}

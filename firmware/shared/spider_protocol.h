#pragma once
#include <stdint.h>

// ============================================================================
// SpiderBot V2.3 — Shared Protocol (ESP-NOW Base <-> C3, UART S3 <-> C3)
// ============================================================================

enum ControlMode : uint8_t {
  MODE_MANUAL    = 0,  // PS4 Bluetooth Gamepad + Web FPV Joystick
  MODE_AUTO_AI   = 1,  // Autonomous Hunt/Grab (Edge Vision + Gemini API)
  MODE_MUSIC     = 2,  // I2S Music & 120 BPM Dance
  MODE_WAVE      = 3,  // Greeting / Wave Front-Right Leg
  MODE_CALIBRATE = 4   // Center all 15 servos to 90 deg + Offset tuning
};

enum EmotionId : uint8_t {
  EMO_IDLE  = 0,
  EMO_HUNT  = 1,
  EMO_HAPPY = 2,
  EMO_LOVE  = 3,
  EMO_MUSIC = 4,
  EMO_ANGRY = 5,
  EMO_SHOCK = 6,
  EMO_SLEEP = 7
};

// Compact ESP-NOW packet sent from Base Station (PN532) -> Spider C3 (< 5ms)
struct __attribute__((packed)) NfcModePacket {
  uint8_t magic;       // 0xA5
  uint8_t mode;        // ControlMode
  uint8_t card_index;  // 1..5
  uint32_t seq;
};

static constexpr uint8_t NFC_PACKET_MAGIC = 0xA5;
static constexpr uint32_t UART_BAUD_RATE  = 115200;

// ============================================================================
// SpiderBot V2.3 — Motion & Safety Co-Processor (ESP32-C3 SuperMini)
// Handles: 12-DOF 4-Leg IK Gait, Chelicerae (CH12/13/14) Soft Bite Limit,
//          2x VL53L0X (0x30 Mouth, 0x31 Belly Anti-Drop), ESP-NOW NFC RX
// ============================================================================
#include <Arduino.h>
#include <Wire.h>
#include <WiFi.h>
#include <esp_now.h>
#include <Preferences.h>
#include <Adafruit_PWMServoDriver.h>
#include <VL53L0X.h>
#include <ArduinoJson.h>
#include "spider_protocol.h"

// Pinout locked to PINOUT_AND_WIRING.md
constexpr uint8_t PIN_I2C_SDA    = 8;
constexpr uint8_t PIN_I2C_SCL    = 9;
constexpr uint8_t PIN_XSHUT_F    = 2;  // Front Mouth VL53L0X -> 0x30
constexpr uint8_t PIN_XSHUT_B    = 3;  // Belly Anti-Drop VL53L0X -> 0x31
constexpr uint8_t PIN_UART_RX    = 20; // From ESP32-S3 GPIO38
constexpr uint8_t PIN_UART_TX    = 21; // To ESP32-S3 GPIO39

// PCA9685 Servo PWM pulse bounds (50Hz)
constexpr uint16_t SERVO_MIN_US  = 500;
constexpr uint16_t SERVO_MAX_US  = 2400;
constexpr uint8_t  CH_MOUTH_PITCH = 12;
constexpr uint8_t  CH_CHELICERAE  = 13;
constexpr uint8_t  CH_PEDIPALPS   = 14;

Adafruit_PWMServoDriver pca(0x40);
VL53L0X tofFront;
VL53L0X tofBelly;
Preferences prefs;
HardwareSerial LinkS3(1);

// Runtime Motion State
volatile int8_t   servoOffsets[15] = {0};
volatile uint8_t  currentMode      = MODE_MANUAL;
volatile uint8_t  lastNfcCard      = 0;
volatile bool     nfcEventPending  = false;

float cmdVx      = 0.0f;  // -1.0 .. +1.0
float cmdWz      = 0.0f;  // -1.0 .. +1.0
bool  cmdCrouch  = false;
float targetJaw  = 70.0f; // 0 (closed) .. 100 (open 75mm)
float targetPitch= 12.0f; // -10 .. +45 deg
float targetPalp = 50.0f; // 0 .. 100
float gaitPhase  = 0.0f;

uint16_t distFrontMm = 400;
uint16_t distBellyMm = 45;
bool     edgeDanger  = false;
uint32_t edgeBrakeUntilMs = 0;

// Soft Bite Limit: prevents MG92B stall overheating when gripping rigid objects
bool     biteRelaxActive = false;
uint32_t biteStartMs     = 0;

void setServoAngle(uint8_t ch, float deg) {
  if (ch >= 15) return;
  float clamped = constrain(deg + servoOffsets[ch], 25.0f, 155.0f);
  uint16_t us = static_cast<uint16_t>(SERVO_MIN_US + (clamped / 180.0f) * (SERVO_MAX_US - SERVO_MIN_US));
  pca.writeMicroseconds(ch, us);
}

void centerAllServos() {
  for (uint8_t ch = 0; ch < 15; ch++) setServoAngle(ch, 90.0f);
}

// 3-DOF Analytical Leg Positioning (CH0,3,6,9 Coxa & CH2,5,8,11 Tibia: MG90S | CH1,4,7,10 Femur: MG92B @ 6V)
void updateLegsAndMouth(float dt) {
  if (currentMode == MODE_CALIBRATE) {
    centerAllServos();
    return;
  }

  float vx = cmdVx;
  float wz = cmdWz;

  // 20ms Real-Time Anti-Drop Safety Override
  if (millis() < edgeBrakeUntilMs) {
    vx = -0.65f; // Auto reverse away from table edge
    wz = 0.0f;
  } else if (edgeDanger && vx > 0.0f) {
    vx = 0.0f;
  }

  float moveMag = fabsf(vx) + fabsf(wz);
  if (moveMag > 0.05f) {
    gaitPhase += dt * (5.0f + moveMag * 3.5f);
  }

  const float phases[4] = {0.0f, PI, PI, 0.0f}; // FL, FR, RL, RR
  const float sideSign[4] = {-1.0f, 1.0f, -1.0f, 1.0f};

  for (uint8_t leg = 0; leg < 4; leg++) {
    uint8_t baseCh = leg * 3;
    float coxaDeg  = 90.0f;
    float femurDeg = cmdCrouch ? 112.0f : 92.0f;
    float tibiaDeg = cmdCrouch ? 68.0f  : 88.0f;

    if (currentMode == MODE_WAVE && leg == 1) {
      // Front-Right leg waves hello!
      coxaDeg  = 90.0f + sinf(millis() * 0.008f) * 28.0f;
      femurDeg = 48.0f;
      tibiaDeg = 125.0f;
    } else if (currentMode == MODE_MUSIC) {
      float bounce = sinf(millis() * 0.01256f) * 14.0f; // 120 BPM
      femurDeg = 92.0f + bounce;
      tibiaDeg = 88.0f - bounce;
    } else if (moveMag > 0.05f) {
      float swing = sinf(gaitPhase + phases[leg]);
      float lift  = max(0.0f, cosf(gaitPhase + phases[leg])) * 22.0f;
      float stride = (vx + sideSign[leg] * wz * 0.7f) * 22.0f;
      coxaDeg  = 90.0f + sideSign[leg] * swing * stride;
      femurDeg = (cmdCrouch ? 110.0f : 92.0f) - lift;
      tibiaDeg = (cmdCrouch ? 70.0f  : 88.0f) + lift * 0.6f;
    }

    setServoAngle(baseCh + 0, coxaDeg);
    setServoAngle(baseCh + 1, femurDeg);
    setServoAngle(baseCh + 2, tibiaDeg);
  }

  // Chelicerae Horizontal Pincers (CH13) with Soft Bite Limit
  float effJaw = targetJaw;
  if (effJaw < 22.0f) {
    if (!biteRelaxActive) {
      biteRelaxActive = true;
      biteStartMs = millis();
    } else if (millis() - biteStartMs > 450) {
      // Back off 4% after firm grip to keep MG92B cool
      effJaw = max(effJaw, 20.0f);
    }
  } else {
    biteRelaxActive = false;
  }

  float jawDeg   = 45.0f + (effJaw / 100.0f) * 80.0f; // 45=Closed, 125=Open 75mm
  float pitchDeg = constrain(90.0f + targetPitch, 75.0f, 135.0f);
  float palpDeg  = 60.0f + (targetPalp / 100.0f) * 60.0f;

  setServoAngle(CH_MOUTH_PITCH, pitchDeg);
  setServoAngle(CH_CHELICERAE,  jawDeg);
  setServoAngle(CH_PEDIPALPS,   palpDeg);
}

// ESP-NOW Receive Callback from NFC Base Station
void onEspNowRecv(const uint8_t* /*mac*/, const uint8_t* data, int len) {
  if (len == sizeof(NfcModePacket)) {
    NfcModePacket pkt;
    memcpy(&pkt, data, sizeof(pkt));
    if (pkt.magic == NFC_PACKET_MAGIC) {
      currentMode = pkt.mode;
      lastNfcCard = pkt.card_index;
      nfcEventPending = true;
    }
  }
}

void initDualVL53L0X() {
  pinMode(PIN_XSHUT_F, OUTPUT);
  pinMode(PIN_XSHUT_B, OUTPUT);
  digitalWrite(PIN_XSHUT_F, LOW);
  digitalWrite(PIN_XSHUT_B, LOW);
  delay(20);

  // Boot Front Mouth ToF -> 0x30
  digitalWrite(PIN_XSHUT_F, HIGH);
  delay(20);
  if (tofFront.init()) {
    tofFront.setAddress(0x30);
    tofFront.setMeasurementTimingBudget(20000);
    tofFront.startContinuous();
  }

  // Boot Belly Anti-Drop ToF -> 0x31
  digitalWrite(PIN_XSHUT_B, HIGH);
  delay(20);
  if (tofBelly.init()) {
    tofBelly.setAddress(0x31);
    tofBelly.setMeasurementTimingBudget(20000);
    tofBelly.startContinuous();
  }
}

void parseUartFromS3() {
  static String line;
  while (LinkS3.available()) {
    char c = LinkS3.read();
    if (c == '\n') {
      JsonDocument doc;
      if (deserializeJson(doc, line) == DeserializationError::Ok) {
        if (!doc["mode"].isNull())  currentMode = doc["mode"].as<uint8_t>();
        if (!doc["vx"].isNull())    cmdVx       = doc["vx"].as<float>();
        if (!doc["wz"].isNull())    cmdWz       = doc["wz"].as<float>();
        if (!doc["crouch"].isNull())cmdCrouch   = doc["crouch"].as<bool>();
        if (!doc["jaw"].isNull())   targetJaw   = doc["jaw"].as<float>();
        if (!doc["pitch"].isNull()) targetPitch = doc["pitch"].as<float>();
        if (!doc["palp"].isNull())  targetPalp  = doc["palp"].as<float>();
        if (!doc["cal_ch"].isNull() && !doc["cal_off"].isNull()) {
          uint8_t ch = doc["cal_ch"].as<uint8_t>();
          int8_t off = constrain(doc["cal_off"].as<int>(), -15, 15);
          if (ch < 15) {
            servoOffsets[ch] = off;
            prefs.putBytes("off", (const void*)servoOffsets, sizeof(servoOffsets));
          }
        }
      }
      line = "";
    } else if (line.length() < 256) {
      line += c;
    }
  }
}

void setup() {
  Serial.begin(115200);
  LinkS3.begin(UART_BAUD_RATE, SERIAL_8N1, PIN_UART_RX, PIN_UART_TX);

  prefs.begin("spider_cal", false);
  prefs.getBytes("off", (void*)servoOffsets, sizeof(servoOffsets));

  Wire.begin(PIN_I2C_SDA, PIN_I2C_SCL);
  Wire.setClock(400000);

  pca.begin();
  pca.setOscillatorFrequency(27000000);
  pca.setPWMFreq(50);
  centerAllServos();

  initDualVL53L0X();

  WiFi.mode(WIFI_STA);
  WiFi.disconnect();
  if (esp_now_init() == ESP_OK) {
    esp_now_register_recv_cb(onEspNowRecv);
  }
  Serial.println("[OK] SpiderBot C3 Motion & Safety Controller online.");
}

void loop() {
  static uint32_t lastTickMs = 0;
  static uint32_t lastTeleMs = 0;
  uint32_t now = millis();

  parseUartFromS3();

  // 20ms (50Hz) Real-Time Control & Anti-Drop Safety Loop
  if (now - lastTickMs >= 20) {
    float dt = (now - lastTickMs) / 1000.0f;
    lastTickMs = now;

    distFrontMm = tofFront.readRangeContinuousMillimeters();
    distBellyMm = tofBelly.readRangeContinuousMillimeters();

    // Anti-drop interlock: > 85mm under belly means table edge!
    if (distBellyMm > 85 && distBellyMm < 2000) {
      if (!edgeDanger) {
        edgeDanger = true;
        edgeBrakeUntilMs = now + 500;
      }
    } else {
      edgeDanger = false;
    }

    updateLegsAndMouth(dt);
  }

  // 100ms Telemetry & NFC Sync back to ESP32-S3
  if (now - lastTeleMs >= 100 || nfcEventPending) {
    lastTeleMs = now;
    JsonDocument tele;
    tele["tof_f"] = distFrontMm;
    tele["tof_b"] = distBellyMm;
    tele["edge"]  = edgeDanger ? 1 : 0;
    tele["mode"]  = currentMode;
    if (nfcEventPending) {
      tele["nfc"] = lastNfcCard;
      nfcEventPending = false;
    }
    serializeJson(tele, LinkS3);
    LinkS3.println();
  }
}

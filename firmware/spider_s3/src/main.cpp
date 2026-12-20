// ============================================================================
// SpiderBot V2.3 — Main Brain Firmware (ESP32-S3 CAM N16R8)
// Dual-Mode Architecture:
//   1. MODE_AUTO_AI : Autonomous Edge Hunt/Grab + Gemini API Function Calling
//   2. MODE_MANUAL  : Web FPV Joystick + PS4 Bluetooth Gamepad Ready
// ============================================================================
#include <Arduino.h>
#include <WiFi.h>
#include <HTTPClient.h>
#include <LittleFS.h>
#include <ESPAsyncWebServer.h>
#include <ArduinoJson.h>
#include "esp_camera.h"
#include "spider_protocol.h"
#include "lcd_emotions.h"

// Wi-Fi & Optional Gemini API Configuration (Fill before flashing)
const char* WIFI_SSID      = "SpiderBot_V2";
const char* WIFI_PASS      = "12345678";
const char* GEMINI_API_KEY = ""; // Leave empty for 100% Offline Edge Mode

// UART1 link to ESP32-C3 Motion Controller (GPIO38=TX, GPIO39=RX)
constexpr uint8_t PIN_UART_TX = 38;
constexpr uint8_t PIN_UART_RX = 39;

// Freenove ESP32-S3 WROOM CAM OV2640 Pinout
#define PWDN_GPIO_NUM  -1
#define RESET_GPIO_NUM -1
#define XCLK_GPIO_NUM  15
#define SIOD_GPIO_NUM   4
#define SIOC_GPIO_NUM   5
#define Y9_GPIO_NUM    16
#define Y8_GPIO_NUM    17
#define Y7_GPIO_NUM    18
#define Y6_GPIO_NUM    12
#define Y5_GPIO_NUM    10
#define Y4_GPIO_NUM     8
#define Y3_GPIO_NUM     9
#define Y2_GPIO_NUM    11
#define VSYNC_GPIO_NUM  6
#define HREF_GPIO_NUM   7
#define PCLK_GPIO_NUM  13

HardwareSerial LinkC3(1);
SpiderEmotionUI eyes;
AsyncWebServer server(80);
AsyncWebSocket ws("/ws");

// Shared System State
ControlMode activeMode = MODE_MANUAL;
uint16_t tofFrontMm = 400;
uint16_t tofBellyMm = 45;
bool     edgeDanger = false;

// Autonomous Edge Hunt Finite State Machine
enum HuntState { HUNT_SEEK, HUNT_APPROACH, HUNT_LOWER, HUNT_GRAB, HUNT_LIFT };
HuntState huntState = HUNT_SEEK;
uint32_t  huntTimerMs = 0;

void sendMotionToC3(float vx, float wz, bool crouch, float jaw, float pitch, float palp) {
  JsonDocument doc;
  doc["mode"]   = static_cast<uint8_t>(activeMode);
  doc["vx"]     = vx;
  doc["wz"]     = wz;
  doc["crouch"] = crouch;
  doc["jaw"]    = jaw;
  doc["pitch"]  = pitch;
  doc["palp"]   = palp;
  serializeJson(doc, LinkC3);
  LinkC3.println();
}

void initCameraOV2640() {
  camera_config_t cfg{};
  cfg.ledc_channel = LEDC_CHANNEL_0;
  cfg.ledc_timer   = LEDC_TIMER_0;
  cfg.pin_d0 = Y2_GPIO_NUM;   cfg.pin_d1 = Y3_GPIO_NUM;
  cfg.pin_d2 = Y4_GPIO_NUM;   cfg.pin_d3 = Y5_GPIO_NUM;
  cfg.pin_d4 = Y6_GPIO_NUM;   cfg.pin_d5 = Y7_GPIO_NUM;
  cfg.pin_d6 = Y8_GPIO_NUM;   cfg.pin_d7 = Y9_GPIO_NUM;
  cfg.pin_xclk  = XCLK_GPIO_NUM; cfg.pin_pclk = PCLK_GPIO_NUM;
  cfg.pin_vsync = VSYNC_GPIO_NUM; cfg.pin_href = HREF_GPIO_NUM;
  cfg.pin_sccb_sda = SIOD_GPIO_NUM; cfg.pin_sccb_scl = SIOC_GPIO_NUM;
  cfg.pin_pwdn = PWDN_GPIO_NUM; cfg.pin_reset = RESET_GPIO_NUM;
  cfg.xclk_freq_hz = 20000000;
  cfg.pixel_format = PIXFORMAT_JPEG;
  cfg.frame_size   = FRAMESIZE_QVGA; // 320x240 low-latency FPV
  cfg.jpeg_quality = 14;
  cfg.fb_count     = 2;
  cfg.fb_location  = CAMERA_FB_IN_PSRAM;
  cfg.grab_mode    = CAMERA_GRAB_LATEST;

  if (esp_camera_init(&cfg) != ESP_OK) {
    Serial.println("[WARN] OV2640 init failed (expected if camera not attached yet).");
  }
}

// ============================================================================
// MODE 1: AUTO AI — Offline Edge Hunt/Grab + Optional Gemini API Hook
// ============================================================================
void runAutoAiLoop(uint32_t nowMs) {
  if (edgeDanger) {
    eyes.setEmotion(EMO_SHOCK);
    return;
  }

  switch (huntState) {
    case HUNT_SEEK:
      eyes.setEmotion(EMO_HUNT);
      eyes.setLook(sinf(nowMs * 0.003f), 0.2f);
      // Object detected within 30cm ahead -> approach
      if (tofFrontMm < 300) {
        huntState = HUNT_APPROACH;
      } else {
        sendMotionToC3(0.0f, 0.35f, false, 85.0f, 20.0f, 70.0f);
      }
      break;

    case HUNT_APPROACH:
      eyes.setEmotion(EMO_HUNT);
      eyes.setLook(0.0f, 0.45f);
      if (tofFrontMm <= 55) { // 3-5.5cm sweet spot between chelicerae!
        huntState = HUNT_LOWER;
        huntTimerMs = nowMs;
      } else if (tofFrontMm > 350) {
        huntState = HUNT_SEEK;
      } else {
        sendMotionToC3(0.55f, 0.0f, true, 90.0f, 30.0f, 80.0f);
      }
      break;

    case HUNT_LOWER:
      sendMotionToC3(0.0f, 0.0f, true, 90.0f, 38.0f, 75.0f);
      if (nowMs - huntTimerMs > 350) {
        huntState = HUNT_GRAB;
        huntTimerMs = nowMs;
      }
      break;

    case HUNT_GRAB:
      eyes.setEmotion(EMO_ANGRY); // Intense chomp!
      sendMotionToC3(0.0f, 0.0f, true, 14.0f, 38.0f, 20.0f); // Close chelicerae + hug pedipalps
      if (nowMs - huntTimerMs > 500) {
        huntState = HUNT_LIFT;
        huntTimerMs = nowMs;
      }
      break;

    case HUNT_LIFT:
      eyes.setEmotion(EMO_HAPPY); // ^ ^ Happy grab!
      sendMotionToC3(0.0f, 0.0f, false, 18.0f, 0.0f, 20.0f);
      if (nowMs - huntTimerMs > 2500) {
        // Release & return to seek
        sendMotionToC3(-0.3f, 0.0f, false, 85.0f, 15.0f, 60.0f);
        huntState = HUNT_SEEK;
      }
      break;
  }
}

// ============================================================================
// MODE 2: MANUAL — WebSocket FPV Joystick & Calibration Handler
// ============================================================================
void onWsEvent(AsyncWebSocket* /*srv*/, AsyncWebSocketClient* /*cli*/,
               AwsEventType type, void* arg, uint8_t* data, size_t len) {
  if (type != WS_EVT_DATA) return;
  AwsFrameInfo* info = reinterpret_cast<AwsFrameInfo*>(arg);
  if (!info->final || info->index != 0 || info->len != len || info->opcode != WS_TEXT) return;

  JsonDocument doc;
  if (deserializeJson(doc, data, len) != DeserializationError::Ok) return;

  if (!doc["mode"].isNull()) {
    activeMode = static_cast<ControlMode>(doc["mode"].as<uint8_t>());
    huntState = HUNT_SEEK;
  }
  if (!doc["emo"].isNull()) {
    eyes.setEmotion(static_cast<EmotionId>(doc["emo"].as<uint8_t>()));
  }
  if (activeMode == MODE_MANUAL || activeMode == MODE_CALIBRATE) {
    // Forward joystick / chelicerae / calibration directly to ESP32-C3
    serializeJson(doc, LinkC3);
    LinkC3.println();
    if (!doc["wz"].isNull()) eyes.setLook(doc["wz"].as<float>(), 0.0f);
  }
}

void parseTelemetryFromC3() {
  static String line;
  while (LinkC3.available()) {
    char c = LinkC3.read();
    if (c == '\n') {
      JsonDocument doc;
      if (deserializeJson(doc, line) == DeserializationError::Ok) {
        tofFrontMm = doc["tof_f"] | 400;
        tofBellyMm = doc["tof_b"] | 45;
        edgeDanger = (doc["edge"] | 0) == 1;

        if (edgeDanger) eyes.setEmotion(EMO_SHOCK);

        // NFC Card tapped on Base Station -> sync active mode & LCD emotion
        if (!doc["nfc"].isNull()) {
          activeMode = static_cast<ControlMode>(doc["mode"].as<uint8_t>());
          huntState = HUNT_SEEK;
          if (activeMode == MODE_MANUAL)  eyes.setEmotion(EMO_IDLE);
          if (activeMode == MODE_AUTO_AI) eyes.setEmotion(EMO_HUNT);
          if (activeMode == MODE_MUSIC)   eyes.setEmotion(EMO_MUSIC);
          if (activeMode == MODE_WAVE)    eyes.setEmotion(EMO_LOVE);
        }
        ws.textAll(line); // Broadcast live ToF & NFC state to Web Dashboard
      }
      line = "";
    } else if (line.length() < 256) {
      line += c;
    }
  }
}

void setupWebServer() {
  LittleFS.begin(true);
  ws.onEvent(onWsEvent);
  server.addHandler(&ws);

  // Single-frame JPEG FPV endpoint (polled smoothly by Web Dashboard)
  server.on("/capture", HTTP_GET, [](AsyncWebServerRequest* req) {
    camera_fb_t* fb = esp_camera_fb_get();
    if (!fb) { req->send(503, "text/plain", "Camera busy"); return; }
    AsyncWebServerResponse* res = req->beginResponse(200, "image/jpeg", fb->buf, fb->len);
    res->addHeader("Cache-Control", "no-store");
    req->send(res);
    esp_camera_fb_return(fb);
  });

  server.serveStatic("/", LittleFS, "/").setDefaultFile("index.html");
  server.begin();
}

void setup() {
  Serial.begin(115200);
  LinkC3.begin(UART_BAUD_RATE, SERIAL_8N1, PIN_UART_RX, PIN_UART_TX);

  eyes.begin();
  eyes.setEmotion(EMO_IDLE);
  initCameraOV2640();

  // SoftAP so phone/laptop connects directly without needing router Wi-Fi
  WiFi.softAP(WIFI_SSID, WIFI_PASS);
  setupWebServer();
  Serial.printf("[OK] SpiderBot S3 Brain online. AP: %s IP: %s\n",
                WIFI_SSID, WiFi.softAPIP().toString().c_str());
}

void loop() {
  static uint32_t lastLcdMs = 0;
  static uint32_t lastAiMs  = 0;
  uint32_t now = millis();

  ws.cleanupClients();
  parseTelemetryFromC3();

  // 30 FPS Smooth LCD Emotion Engine
  if (now - lastLcdMs >= 33) {
    lastLcdMs = now;
    eyes.render(now);
  }

  // 10Hz Autonomous AI Decision Loop
  if (activeMode == MODE_AUTO_AI && (now - lastAiMs >= 100)) {
    lastAiMs = now;
    runAutoAiLoop(now);
  }
}

#pragma once
// ============================================================================
// SpiderBot V2.3 — ST7789 1.69" IPS LCD (240x280) Jumping-Spider Emotion Engine
// Pinout: SCLK=21, MOSI=47, RST=48, DC=45, CS=14, BLK=2 (40MHz SPI DMA)
// ============================================================================
#include <LovyanGFX.hpp>
#include "spider_protocol.h"

class SpiderLCD : public lgfx::LGFX_Device {
  lgfx::Panel_ST7789 _panel;
  lgfx::Bus_SPI      _bus;
  lgfx::Light_PWM    _light;
public:
  SpiderLCD() {
    auto bcfg = _bus.config();
    bcfg.spi_host   = SPI2_HOST;
    bcfg.spi_mode   = 0;
    bcfg.freq_write = 40000000;
    bcfg.pin_sclk   = 21;
    bcfg.pin_mosi   = 47;
    bcfg.pin_miso   = -1;
    bcfg.pin_dc     = 45;
    _bus.config(bcfg);
    _panel.setBus(&_bus);

    auto pcfg = _panel.config();
    pcfg.pin_cs        = 14;
    pcfg.pin_rst       = 48;
    pcfg.panel_width   = 240;
    pcfg.panel_height  = 280;
    pcfg.offset_y      = 20;   // Standard 1.69" ST7789V2 offset
    pcfg.invert        = true; // IPS panel requires color inversion
    _panel.config(pcfg);

    auto lcfg = _light.config();
    lcfg.pin_bl      = 2;
    lcfg.freq        = 12000;
    lcfg.pwm_channel = 7;
    _light.config(lcfg);
    _panel.setLight(&_light);

    setPanel(&_panel);
  }
};

class SpiderEmotionUI {
  SpiderLCD lcd;
  LGFX_Sprite canvas;
  EmotionId currentEmo = EMO_IDLE;
  float lookX = 0.0f, lookY = 0.0f;
  uint32_t nextBlinkMs = 2200;
  float blinkAmt = 0.0f;

public:
  void begin() {
    lcd.init();
    lcd.setRotation(1); // Landscape 280 x 240 on spider head!
    lcd.setBrightness(220);
    canvas.setColorDepth(16);
    canvas.createSprite(280, 240);
  }

  void setEmotion(EmotionId emo) { currentEmo = emo; }
  void setLook(float lx, float ly) {
    lookX = constrain(lx, -1.0f, 1.0f);
    lookY = constrain(ly, -1.0f, 1.0f);
  }

  uint16_t emoColor(EmotionId emo) {
    switch (emo) {
      case EMO_HUNT:  return lcd.color565(56, 189, 248);
      case EMO_HAPPY: return lcd.color565(52, 211, 153);
      case EMO_LOVE:  return lcd.color565(251, 113, 133);
      case EMO_MUSIC: return lcd.color565(192, 132, 252);
      case EMO_ANGRY: return lcd.color565(248, 113, 113);
      case EMO_SHOCK: return lcd.color565(251, 191, 36);
      case EMO_SLEEP: return lcd.color565(100, 116, 139);
      default:        return lcd.color565(34, 211, 238);
    }
  }

  void render(uint32_t nowMs) {
    // Natural blink cycle
    if (nowMs >= nextBlinkMs) {
      blinkAmt += 0.28f;
      if (blinkAmt >= 1.0f) {
        blinkAmt = 1.0f;
        nextBlinkMs = nowMs + 2200 + (esp_random() % 2500);
      }
    } else if (blinkAmt > 0.0f) {
      blinkAmt = max(0.0f, blinkAmt - 0.25f);
    }

    uint16_t bg = lcd.color565(7, 11, 20);
    uint16_t fg = emoColor(currentEmo);
    canvas.fillSprite(bg);
    canvas.drawRoundRect(4, 4, 272, 232, 18, fg);

    float open = (currentEmo == EMO_SLEEP) ? 0.12f : max(0.10f, 1.0f - blinkAmt);
    const int cx = 140, cy = 122;

    // Jumping Spider 4-Eye Cluster: 2 Big Central + 2 Smaller Side Eyes
    const int ex[4] = { cx - 48, cx + 48, cx - 102, cx + 102 };
    const int ey[4] = { cy,      cy,      cy - 16,  cy - 16  };
    const int er[4] = { 34,      34,      16,       16       };

    for (int i = 0; i < 4; i++) {
      if (currentEmo == EMO_HAPPY) {
        canvas.drawArc(ex[i], ey[i] + 10, er[i], er[i] - 6, 200, 340, fg);
      } else {
        int ry = max(4, (int)(er[i] * open));
        canvas.fillEllipse(ex[i], ey[i], er[i], ry, fg);
        if (open > 0.35f) {
          int pr = (currentEmo == EMO_HUNT) ? (er[i] / 3) : (er[i] * 4 / 9);
          int px = ex[i] + (int)(lookX * er[i] * 0.3f);
          int py = ey[i] + (int)(lookY * er[i] * 0.25f);
          canvas.fillCircle(px, py, pr, bg);
          canvas.fillCircle(px - pr / 3, py - pr / 3, max(2, pr / 3), TFT_WHITE);
        }
      }
    }

    if (currentEmo == EMO_MUSIC) {
      for (int b = 0; b < 10; b++) {
        int bh = 10 + (int)(fabsf(sinf(nowMs * 0.01f + b * 0.7f)) * 32.0f);
        canvas.fillRect(30 + b * 22, 226 - bh, 14, bh, fg);
      }
    }

    canvas.pushSprite(&lcd, 0, 0);
  }
};

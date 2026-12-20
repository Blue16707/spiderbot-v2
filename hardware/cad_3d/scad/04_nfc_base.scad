include <spiderbot_params.scad>

// Part selector: "case" | "lid"
PART = "case";

BASE_D = 92;   // Circular NFC Base Station diameter (mm)
BASE_H = 26;

module nfc_base_case() {
    difference() {
        cylinder(d = BASE_D, h = BASE_H, center = false);
        // Inner electronics cavity (ESP32-C3 + PN532 + Buzzer)
        translate([0, 0, 3])
            cylinder(d = BASE_D - 6, h = BASE_H, center = false);
        // USB Type-C Cable Cutout on rear edge
        translate([0, -BASE_D / 2, 10])
            cube([13, 12, 9], center = true);
        // Acoustic vent holes for Buzzer
        for (a = [0 : 60 : 300]) {
            rotate([0, 0, a])
            translate([26, 0, 0])
                cylinder(d = 2.5, h = 8, center = true);
        }
    }
    // Internal support posts for PN532 V3 (40x42.5mm) raised near top lid
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * 16, sy * 17, 10])
            cylinder(d = 4.5, h = 14, center = true);
    }
}

// Thin 1.6mm top lid for strong 13.56MHz NFC coupling + translucent WS2812B LED ring groove
module nfc_base_lid() {
    difference() {
        union() {
            cylinder(d = BASE_D, h = 1.6, center = false);
            // Snap-fit inner lip
            translate([0, 0, 1.6])
            difference() {
                cylinder(d = BASE_D - 6.4, h = 3.5, center = false);
                cylinder(d = BASE_D - 10.4, h = 4.0, center = false);
            }
        }
        // Subtle 0.6mm recessed ring on top for WS2812B light diffusion
        translate([0, 0, 0])
        difference() {
            cylinder(d = 66, h = 0.7, center = false);
            cylinder(d = 54, h = 0.8, center = false);
        }
    }
}

if (PART == "case") nfc_base_case();
else if (PART == "lid") nfc_base_lid();
else nfc_base_case();

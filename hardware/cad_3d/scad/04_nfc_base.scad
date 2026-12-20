include <spiderbot_params.scad>

// Part selector: "case" | "lid"
PART = "case";

BASE_D = 94;
BASE_H = 24;

// Sleek Low-Profile Chamfered Octagonal Tech-Dock NFC Base
module nfc_base_case() {
    difference() {
        // Chamfered tapered octagonal podium ($fn=8 for sleek faceted tech look)
        hull() {
            translate([0, 0, 0])  cylinder(d = BASE_D, h = 3, $fn = 8);
            translate([0, 0, 4])  cylinder(d = BASE_D + 2, h = 14, $fn = 8);
            translate([0, 0, 21]) cylinder(d = BASE_D - 4, h = 3, $fn = 8);
        }
        // Inner electronics cavity
        translate([0, 0, 3.2])
            cylinder(d = BASE_D - 8, h = BASE_H, $fn = 8);
        // Rear USB Type-C Cutout
        translate([0, -BASE_D / 2, 10])
            rbox(13.5, 14, 8.5, r = 2);
        // Bottom Buzzer Vents
        for (a = [0 : 60 : 300]) {
            rotate([0, 0, a])
            translate([24, 0, 0])
                cylinder(d = 2.6, h = 8, center = true);
        }
    }
    // 4 Internal PN532 Standoffs
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * 16, sy * 17, 10])
            cylinder(d = 4.6, h = 14, center = true);
    }
}

// Thin 1.6mm Octagonal Translucent Lid with Halo Ring Groove
module nfc_base_lid() {
    difference() {
        union() {
            cylinder(d = BASE_D - 4, h = 1.6, $fn = 8);
            translate([0, 0, 1.6])
            difference() {
                cylinder(d = BASE_D - 8.5, h = 3.5, $fn = 8);
                cylinder(d = BASE_D - 12.5, h = 4.2, $fn = 8);
            }
        }
        // Circular WS2812B Halo Light-Diffuser Groove
        translate([0, 0, -0.1])
        difference() {
            cylinder(d = 66, h = 0.75);
            cylinder(d = 54, h = 0.9);
        }
    }
}

if (PART == "case") nfc_base_case();
else if (PART == "lid") nfc_base_lid();
else nfc_base_case();

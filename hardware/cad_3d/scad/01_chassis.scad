include <spiderbot_params.scad>

// ============================================================================
// SpiderBot V2.3 — High-Tech Reinforced Chassis (Dual-Shear Coxa + Layered Armor)
// Part selector: "bottom" | "top"
// ============================================================================
PART = "bottom";

CHASSIS_L = 118;
CHASSIS_W = 90;
CHASSIS_H = 28;

module chassis_bottom() {
    difference() {
        union() {
            // Sculpted Multi-Faceted Lower Armored Hull
            hull() {
                translate([0, 0, 2])   bevel_box(CHASSIS_W - 4, CHASSIS_L - 8, 7, r = 10, c = 2.0);
                translate([0, -2, -6]) bevel_box(CHASSIS_W - 24, CHASSIS_L - 28, 4, r = 8, c = 1.4);
            }

            // 4 Heavy-Duty Reinforced Coxa Outrigger Pods (Dual-Shear Top+Bottom Deck Support)
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * 38, sy * 38, 4])
                rotate([0, 0, sx * sy * -45])
                    bevel_box(34, 24, 13, r = 4, c = 1.8);
            }

            // 4 Structural Corner Standoff Towers
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * 28, sy * 43, CHASSIS_H / 2])
                    cylinder(d = 9, h = CHASSIS_H, center = true);
            }

            // Reinforced Front Head Docking Bulkhead (+Y forward)
            translate([0, CHASSIS_L / 2 - 4, 11])
                bevel_box(50, 9, 22, r = 3, c = 1.4);
        }

        // Internal Electronics & 2S LiPo Bay
        translate([0, -4, 4.5])
            rbox(68, 88, 11, r = 7);

        // 4 Coxa MG90S Servo Cutouts
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 38, sy * 38, 4])
            rotate([0, 0, sx * sy * -45])
                servo_cutout(20);
        }

        // 2S LiPo Velcro Slots
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 20, -14 + sy * 16, -5])
                cube([4.5, 18, 12], center = true);
        }

        // Bottom VL53L0X Anti-Drop Sensor Window
        translate([0, 33, -5])
            rbox(TOF_W, TOF_H, 14, r = 1.2);

        // Standoff M3 Screw Holes
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 28, sy * 43, CHASSIS_H / 2])
                cylinder(d = M3_HOLE, h = CHASSIS_H + 4, center = true);
        }

        // Front Head M3 Bolt Holes
        for (sx = [-1, 1]) {
            translate([sx * 15, CHASSIS_L / 2 - 4, 12])
            rotate([90, 0, 0])
                cylinder(d = M3_HOLE, h = 16, center = true);
        }
    }
}

// High-Tech Layered Cyber-Armor Top Carapace
module chassis_top() {
    difference() {
        union() {
            // Primary Faceted Tech-Shell (Tapered Aero Profile)
            hull() {
                translate([0, 0, 0])    bevel_box(CHASSIS_W - 6, CHASSIS_L - 8, 4.5, r = 10, c = 1.5);
                translate([0, -4, 11])  bevel_box(CHASSIS_W - 22, CHASSIS_L - 24, 9, r = 8, c = 2.2);
                translate([0, -10, 18]) bevel_box(46, 68, 5, r = 6, c = 1.6);
            }

            // Raised Dorsal Tech-Spine Armor Plate (Layered Look)
            translate([0, -6, 20.5])
                bevel_box(34, 58, 3.2, r = 4, c = 1.0);

            // Side Aero Fairing Plates with Angled Shoulder Shields
            for (sx = [-1, 1]) {
                translate([sx * 37, 0, 4])
                    bevel_box(13, 50, 10, r = 3, c = 1.8);
                // Dual-Shear Upper Coxa Pivot Bridges (stabilizes all 4 leg hips!)
                for (sy = [-1, 1]) {
                    translate([sx * 38, sy * 38, 0])
                    rotate([0, 0, sx * sy * -45])
                        bevel_box(22, 16, 4.0, r = 3, c = 0.8);
                }
            }
        }

        // Hollow Inner Electronics Cavity (70x90mm Perfboard + Speaker)
        hull() {
            translate([0, -2, -2]) rbox(72, 92, 13, r = 7);
            translate([0, -8, 10]) rbox(58, 74, 9, r = 6);
        }

        // CNC-Style Diagonal Side Intake Vents
        for (sx = [-1, 1], k = [-2 : 2]) {
            translate([sx * 32, -8 + k * 9.5, 9])
            rotate([0, sx * 38, 18 * sx])
                cube([16, 3.2, 6], center = true);
        }

        // Tech Acoustic Grille Louvers (Rear Dorsal)
        for (i = [-2 : 2]) {
            translate([i * 5.8, -22, 21])
                rbox(2.6, 20, 8, r = 1.0);
        }

        // Twin Recessed Cyber Light-Pipe Accent Channels along spine
        for (sx = [-1, 1]) {
            translate([sx * 11, 10, 21.8])
                rbox(2.4, 24, 1.6, r = 1.0);
        }

        // Corner M3 Mounting Holes + Upper Coxa Pivot Holes
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 28, sy * 43, 0])
                cylinder(d = M3_HOLE, h = 26, center = true);
            translate([sx * 38, sy * 38, 0])
                cylinder(d = M3_HOLE, h = 10, center = true);
        }
    }
}

if (PART == "bottom") chassis_bottom();
else if (PART == "top") chassis_top();
else {
    chassis_bottom();
    translate([0, 0, CHASSIS_H]) chassis_top();
}

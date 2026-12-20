include <spiderbot_params.scad>

// Part selector: "bottom" | "top"
PART = "bottom";

CHASSIS_L = 114;
CHASSIS_W = 86;
CHASSIS_H = 26;

module chassis_bottom() {
    difference() {
        union() {
            // Sculpted boat-hull lower belly carapace (chamfered underside)
            hull() {
                translate([0, 0, 2])   bevel_box(CHASSIS_W - 4, CHASSIS_L - 8, 6, r = 12, c = 1.8);
                translate([0, -2, -5]) bevel_box(CHASSIS_W - 22, CHASSIS_L - 28, 4, r = 10, c = 1.2);
            }

            // 4 Streamlined Angled Shoulder Pods for Coxa MG90S Servos
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * 36, sy * 36, 3])
                rotate([0, 0, sx * sy * -45])
                    bevel_box(30, 20, 10, r = 4, c = 1.5);
            }

            // 4 Standoff Columns for Top Armor Shell
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * 27, sy * 42, CHASSIS_H / 2])
                    cylinder(d = 8, h = CHASSIS_H, center = true);
            }

            // Front Sculpted Neck Bulkhead (+Y forward)
            translate([0, CHASSIS_L / 2 - 4, 10])
                bevel_box(46, 8, 20, r = 3, c = 1.2);
        }

        // Inner battery & wiring bay recess
        translate([0, -4, 4])
            rbox(66, 86, 10, r = 8);

        // 4 Coxa MG90S Servo Cutouts
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 36, sy * 36, 3])
            rotate([0, 0, sx * sy * -45])
                servo_cutout(18);
        }

        // 2S LiPo Velcro Slots
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 20, -14 + sy * 16, -4])
                cube([4.5, 18, 12], center = true);
        }

        // Bottom VL53L0X Anti-Drop Sensor Window (Front-center)
        translate([0, 32, -4])
            cube([TOF_W, TOF_H, 14], center = true);

        // Standoff M3 Screw Holes
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 27, sy * 42, CHASSIS_H / 2])
                cylinder(d = M3_HOLE, h = CHASSIS_H + 4, center = true);
        }

        // Front Head Bolt Holes
        for (sx = [-1, 1]) {
            translate([sx * 14, CHASSIS_L / 2 - 4, 12])
            rotate([90, 0, 0])
                cylinder(d = M3_HOLE, h = 14, center = true);
        }
    }
}

// Sculpted Faceted Armored Spider Carapace (Top Shell)
module chassis_top() {
    difference() {
        union() {
            // Multi-faceted aerodynamic spider shell (lower base -> domed dorsal spine -> rear abdomen)
            hull() {
                translate([0, 0, 0])    bevel_box(CHASSIS_W - 6, CHASSIS_L - 8, 4, r = 12, c = 1.2);
                translate([0, -4, 10])  bevel_box(CHASSIS_W - 22, CHASSIS_L - 26, 8, r = 10, c = 2.0);
                translate([0, -12, 16]) bevel_box(42, 64, 5, r = 8, c = 1.5);
            }
            // Side armor shoulder flares
            for (sx = [-1, 1]) {
                translate([sx * 34, 0, 3])
                    bevel_box(12, 46, 8, r = 3, c = 1.5);
            }
        }

        // Hollow internal cavity for 70x90mm Perfboard + ESP32-S3/C3 + Speaker
        hull() {
            translate([0, -2, -2]) rbox(72, 92, 12, r = 8);
            translate([0, -8, 9])  rbox(56, 72, 8, r = 6);
        }

        // Angled Sci-Fi Side Cooling & Acoustic Vents
        for (sx = [-1, 1], k = [-2 : 2]) {
            translate([sx * 30, -10 + k * 9, 8])
            rotate([0, sx * 35, 0])
                cube([14, 3.2, 6], center = true);
        }

        // Dorsal Speaker Grille Louvers
        for (i = [-2 : 2]) {
            translate([i * 6.5, -24, 17])
                rbox(3.0, 22, 8, r = 1.2);
        }

        // Recessed Accent Trim Groove along dorsal spine
        translate([0, 12, 18.2])
            rbox(18, 28, 1.5, r = 2);

        // Corner M3 Mounting Counterbores
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 27, sy * 42, 0])
                cylinder(d = M3_HOLE, h = 24, center = true);
        }
    }
}

if (PART == "bottom") chassis_bottom();
else if (PART == "top") chassis_top();
else {
    chassis_bottom();
    translate([0, 0, CHASSIS_H]) chassis_top();
}

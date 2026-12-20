include <spiderbot_params.scad>

// Part selector for CLI export: "bottom" | "top"
PART = "bottom";

CHASSIS_L = 112;
CHASSIS_W = 84;
CHASSIS_H = 26;

module chassis_bottom() {
    difference() {
        union() {
            // Main octagonal body plate
            hull() {
                cube([CHASSIS_W - 14, CHASSIS_L, 3.6], center = true);
                cube([CHASSIS_W, CHASSIS_L - 20, 3.6], center = true);
            }
            // 4 Corner Coxa Servo Mounting Bosses (angled 45 deg outward)
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * 36, sy * 38, 1.8])
                rotate([0, 0, sx * sy * -45])
                    cube([28, 18, 7.2], center = true);
            }
            // 4 Vertical Standoff Posts for Top Deck
            for (sx = [-1, 1], sy = [-1, 1]) {
                translate([sx * 28, sy * 44, CHASSIS_H / 2])
                    cylinder(d = 7.5, h = CHASSIS_H, center = true);
            }
            // Front Head Mounting Flange (+Y is forward)
            translate([0, CHASSIS_L / 2 - 2, 10])
                cube([44, 6, 20], center = true);
        }

        // Cutouts for 4 Coxa MG90S Servos
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 36, sy * 38, 2])
            rotate([0, 0, sx * sy * -45])
                servo_cutout(16);
        }

        // 2S LiPo Velcro Strap Slots (Center-rear for balance)
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 20, -14 + sy * 16, 0])
                cube([4.5, 18, 10], center = true);
        }

        // Bottom VL53L0X Anti-Drop Sensor Window (Front-center)
        translate([0, 34, 0])
            cube([TOF_W, TOF_H, 10], center = true);

        // Standoff M3 Screw Holes
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 28, sy * 44, CHASSIS_H / 2])
                cylinder(d = M3_HOLE, h = CHASSIS_H + 4, center = true);
        }

        // Front Head Bolt Holes (M3 x2)
        for (sx = [-1, 1]) {
            translate([sx * 14, CHASSIS_L / 2 - 2, 12])
            rotate([90, 0, 0])
                cylinder(d = M3_HOLE, h = 12, center = true);
        }
    }
}

module chassis_top() {
    difference() {
        union() {
            hull() {
                cube([CHASSIS_W - 14, CHASSIS_L, 3.0], center = true);
                cube([CHASSIS_W, CHASSIS_L - 20, 3.0], center = true);
            }
            // Perfboard 70x90mm retaining rim
            translate([0, -2, 2.5])
                difference() {
                    cube([74, 94, 4], center = true);
                    cube([70.5, 90.5, 6], center = true);
                }
        }
        // Corner M3 mounting holes matching bottom standoffs
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 28, sy * 44, 0])
                cylinder(d = M3_HOLE, h = 10, center = true);
        }
        // Cooling & Speaker Acoustic Grille Slots
        for (i = [-3 : 3]) {
            translate([i * 7, -26, 0])
                cube([3.2, 24, 10], center = true);
        }
        // Cable pass-through slots for 15 servos
        for (sx = [-1, 1]) {
            translate([sx * 31, 6, 0])
                cube([6, 36, 10], center = true);
        }
    }
}

if (PART == "bottom") chassis_bottom();
else if (PART == "top") chassis_top();
else {
    chassis_bottom();
    translate([0, 0, CHASSIS_H + 2]) chassis_top();
}

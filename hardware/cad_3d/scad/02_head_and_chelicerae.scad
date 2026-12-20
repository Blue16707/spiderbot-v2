include <spiderbot_params.scad>

// Part selector: "head" | "chelicera_left" | "chelicera_right" | "mouth_bracket" | "pedipalps"
PART = "head";

// 1. Head Housing: ST7789 1.69" LCD (tilted +15 deg) + OV2640 (tilted -15 deg) + VL53L0X chin
module head_lcd_169() {
    difference() {
        union() {
            // Main armored spider head shell
            hull() {
                translate([0, 0, 18]) cube([48, 22, 36], center = true);
                translate([0, 12, 16]) rotate([15, 0, 0]) cube([45, 6, 34], center = true);
            }
            // Forehead OV2640 Camera Hood
            translate([0, 8, 38])
            rotate([-15, 0, 0])
                cube([20, 18, 16], center = true);
            // Lower Chin Hinge Ears for CH12 Mouth Pitch Bracket
            for (sx = [-1, 1]) {
                translate([sx * 18, 6, -4])
                    cube([5, 16, 12], center = true);
            }
        }

        // Hollow internal cavity for LCD PCB + ribbon wires
        translate([0, 2, 18])
            cube([LCD_PCB_W, 18, LCD_PCB_H], center = true);

        // Front LCD Active Display Window (angled +15 deg upward)
        translate([0, 12, 16])
        rotate([15, 0, 0])
            cube([LCD_WIN_W, 14, LCD_WIN_H], center = true);

        // OV2640 Camera Lens Bore (angled -15 deg downward to see pincer tips)
        translate([0, 10, 38])
        rotate([90 - 15, 0, 0])
            cylinder(d = CAM_LENS_D, h = 24, center = true);

        // Chin VL53L0X Front ToF Sensor Cutout (looks between chelicerae)
        translate([0, 12, 0])
            cube([TOF_W, 14, TOF_H], center = true);

        // Rear M3 mounting holes to Chassis Front Flange
        for (sx = [-1, 1]) {
            translate([sx * 14, -10, 14])
            rotate([90, 0, 0])
                cylinder(d = M3_HOLE, h = 14, center = true);
        }

        // CH12 Hinge Pivot Holes (M3)
        for (sx = [-1, 1]) {
            translate([sx * 18, 8, -6])
            rotate([0, 90, 0])
                cylinder(d = M3_HOLE, h = 10, center = true);
        }
    }
}

// 2. Biomimetic Curved Spider Chelicera (with integrated 1:1 Spur Gear)
module chelicera_arm(side = -1) {
    // side = -1 (Left, driven by MG92B CH13), side = +1 (Right, meshed follower)
    mirror([side == 1 ? 1 : 0, 0, 0])
    difference() {
        union() {
            // Meshing 1:1 Spur Gear Base
            spur_gear(GEAR_TEETH, GEAR_MOD, GEAR_THICK, bore = (side == -1 ? 5.2 : 3.3));
            // Curved Fang / Mandible Sweeping Outward then Inward (Real Spider Labidognath Profile)
            hull() {
                translate([0, 6, 0]) cylinder(d = 8.5, h = GEAR_THICK, center = true);
                translate([-14, 22, 0]) cylinder(d = 7.5, h = GEAR_THICK, center = true);
            }
            hull() {
                translate([-14, 22, 0]) cylinder(d = 7.5, h = GEAR_THICK, center = true);
                translate([-10, 38, 0]) cylinder(d = 6.2, h = GEAR_THICK, center = true);
            }
            hull() {
                translate([-10, 38, 0]) cylinder(d = 6.2, h = GEAR_THICK, center = true);
                translate([-1.5, 45, 0]) cylinder(d = 3.2, h = GEAR_THICK * 0.75, center = true);
            }
            // Inner Serrated Grip Ridges (for EVA 2mm pad backing)
            for (k = [0 : 3]) {
                translate([-9.5 + k * 1.4, 24 + k * 4.5, 0])
                    cylinder(d = 2.6, h = GEAR_THICK, center = true);
            }
        }
        // Recess for MG92B Servo Horn on Left Gear
        if (side == -1) {
            translate([0, 0, -GEAR_THICK / 2 + 1.1])
                hull() {
                    cylinder(d = 6.2, h = 2.4, center = true);
                    translate([-10, 14, 0]) cylinder(d = 4.2, h = 2.4, center = true);
                }
        }
    }
}

// 3. Mouth Pitch Bracket (Holds CH13 MG92B + Gear Pivot Pins + CH14 Pedipalp Mount)
module mouth_pitch_bracket() {
    center_dist = GEAR_MOD * GEAR_TEETH; // 19.2mm exact mesh distance
    difference() {
        union() {
            // Base plate carrying both chelicerae gears
            translate([0, 12, 0]) cube([42, 28, 3.5], center = true);
            // Side hinge arms mating with head_lcd_169 chin ears
            for (sx = [-1, 1]) {
                translate([sx * 22, 2, 6]) cube([3.5, 14, 16], center = true);
            }
            // Right Gear Passive Pivot Boss
            translate([center_dist / 2, 16, 4]) cylinder(d = 6.5, h = 6, center = true);
        }
        // Left MG92B Servo Cutout centered at X = -center_dist/2
        translate([-center_dist / 2, 16, 0])
            servo_cutout(14);
        // Right Gear M3 Pivot Bolt Hole
        translate([center_dist / 2, 16, 2])
            cylinder(d = M3_HOLE, h = 14, center = true);
        // Side Hinge Holes (M3)
        for (sx = [-1, 1]) {
            translate([sx * 22, 0, 10])
            rotate([0, 90, 0])
                cylinder(d = M3_HOLE, h = 10, center = true);
        }
    }
}

// 4. Articulated Spider Pedipalps Pair (Flanking feelers)
module pedipalp_pair() {
    for (sx = [-1, 1]) {
        translate([sx * 16, 0, 0])
        mirror([sx == 1 ? 1 : 0, 0, 0])
        difference() {
            union() {
                cylinder(d = 7, h = 4, center = true);
                hull() {
                    cylinder(d = 5, h = 4, center = true);
                    translate([-8, 16, 0]) cylinder(d = 4.2, h = 4, center = true);
                }
                hull() {
                    translate([-8, 16, 0]) cylinder(d = 4.2, h = 4, center = true);
                    translate([-3, 30, 0]) cylinder(d = 2.6, h = 3.5, center = true);
                }
            }
            cylinder(d = M25_HOLE, h = 8, center = true);
        }
    }
}

if (PART == "head") head_lcd_169();
else if (PART == "chelicera_left") chelicera_arm(-1);
else if (PART == "chelicera_right") chelicera_arm(1);
else if (PART == "mouth_bracket") mouth_pitch_bracket();
else if (PART == "pedipalps") pedipalp_pair();
else head_lcd_169();

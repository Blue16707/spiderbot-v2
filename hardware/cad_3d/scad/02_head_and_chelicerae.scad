include <spiderbot_params.scad>

// Part selector: "head" | "chelicera_left" | "chelicera_right" | "mouth_bracket" | "pedipalps"
PART = "head";

// 1. Sleek Visor-Style Jumping-Spider Head Housing (1.69" LCD + Brow OV2640 + Chin ToF)
module head_lcd_169() {
    difference() {
        union() {
            // Aerodynamic faceted helmet shell tapering smoothly to front visor
            hull() {
                translate([0, -2, 19])  bevel_box(54, 22, 38, r = 8, c = 2.5);
                translate([0, 12, 17])  rotate([15, 0, 0]) bevel_box(48, 8, 35, r = 7, c = 2.0);
                translate([0, 4, 38])   bevel_box(36, 20, 8, r = 6, c = 2.0);
            }
            // Integrated Sculpted Forehead Camera Brow (OV2640 tilted -15 deg)
            hull() {
                translate([0, 6, 37])   bevel_box(24, 18, 13, r = 5, c = 2.0);
                translate([0, 14, 35])  rotate([90 - 15, 0, 0]) cylinder(d = 17, h = 6, center = true);
            }
            // Cheek armor plates flanking the chin
            for (sx = [-1, 1]) {
                translate([sx * 21, 5, -3])
                    bevel_box(6, 18, 14, r = 2, c = 1.0);
            }
        }

        // Hollow internal bay for ST7789 1.69" PCB & wires
        translate([0, 1, 18])
            rbox(LCD_PCB_W, 20, LCD_PCB_H, r = 3);

        // Recessed Rounded Visor Bezel Frame around 1.69" LCD
        translate([0, 14.5, 16.5])
        rotate([15, 0, 0])
            rbox(LCD_WIN_W + 4.5, 6, LCD_WIN_H + 4.0, r = 5.5);

        // Active 1.69" LCD Display Window cutout
        translate([0, 11, 16.5])
        rotate([15, 0, 0])
            rbox(LCD_WIN_W, 14, LCD_WIN_H, r = 4.0);

        // OV2640 Camera Lens Bore (-15 deg downward to see chelicerae tips)
        translate([0, 11, 35.5])
        rotate([90 - 15, 0, 0])
            cylinder(d = CAM_LENS_D, h = 26, center = true);

        // Chin VL53L0X Front ToF Window
        translate([0, 12, 0])
            rbox(TOF_W, 16, TOF_H, r = 1.5);

        // Rear M3 Chassis Mounting Holes
        for (sx = [-1, 1]) {
            translate([sx * 14, -10, 14])
            rotate([90, 0, 0])
                cylinder(d = M3_HOLE, h = 16, center = true);
        }

        // CH12 Chin Hinge Pivot Holes
        for (sx = [-1, 1]) {
            translate([sx * 21, 7, -6])
            rotate([0, 90, 0])
                cylinder(d = M3_HOLE, h = 12, center = true);
        }
    }
}

// 2. Sculpted 3D-Tapered Cyber-Spider Chelicera (with 1:1 Spur Gear)
module chelicera_arm(side = -1) {
    mirror([side == 1 ? 1 : 0, 0, 0])
    difference() {
        union() {
            // Precision 1:1 Spur Gear Hub
            spur_gear(GEAR_TEETH, GEAR_MOD, GEAR_THICK, bore = (side == -1 ? 5.2 : 3.3));

            // Organic Tapered 3D Beveled Spider Fang (sweeps wide then hooks inward)
            hull() {
                translate([-2, 7, 0])    cylinder(d1 = 9.5, d2 = 7.5, h = GEAR_THICK, center = true);
                translate([-15, 20, -0.5]) cylinder(d1 = 8.2, d2 = 6.2, h = GEAR_THICK - 0.5, center = true);
            }
            hull() {
                translate([-15, 20, -0.5]) cylinder(d1 = 8.2, d2 = 6.2, h = GEAR_THICK - 0.5, center = true);
                translate([-14, 34, -1.0]) cylinder(d1 = 6.8, d2 = 4.8, h = GEAR_THICK - 1.2, center = true);
            }
            hull() {
                translate([-14, 34, -1.0]) cylinder(d1 = 6.8, d2 = 4.8, h = GEAR_THICK - 1.2, center = true);
                translate([-3.5, 45, -1.5]) cylinder(d1 = 3.2, d2 = 1.8, h = GEAR_THICK - 2.4, center = true);
            }

            // Sleek Inner Micro-Teeth (holds EVA 2mm grip strip securely)
            for (k = [0 : 3]) {
                translate([-11.5 + k * 1.9, 23 + k * 4.8, -0.8])
                    cylinder(d1 = 2.4, d2 = 1.6, h = GEAR_THICK - 1.4, center = true);
            }
        }
        // Recess for MG92B Servo Horn on Left Driven Gear
        if (side == -1) {
            translate([0, 0, -GEAR_THICK / 2 + 1.1])
            hull() {
                cylinder(d = 6.4, h = 2.4, center = true);
                translate([-10, 14, 0]) cylinder(d = 4.2, h = 2.4, center = true);
            }
        }
    }
}

// 3. Sleek Shrouded Mouth Pitch Bracket (CH12)
module mouth_pitch_bracket() {
    center_dist = GEAR_MOD * GEAR_TEETH; // 19.2mm
    difference() {
        union() {
            // Chamfered gear carrier plate
            translate([0, 13, 0]) bevel_box(46, 28, 4.0, r = 6, c = 1.0);
            // Sculpted side hinge arms
            for (sx = [-1, 1]) {
                translate([sx * 24, 3, 6]) bevel_box(4, 15, 16, r = 2, c = 0.8);
            }
            // Right Gear Pivot Boss
            translate([center_dist / 2, 16, 4]) cylinder(d = 6.5, h = 6, center = true);
        }
        translate([-center_dist / 2, 16, 0]) servo_cutout(14);
        translate([center_dist / 2, 16, 2]) cylinder(d = M3_HOLE, h = 14, center = true);
        for (sx = [-1, 1]) {
            translate([sx * 24, 0, 10])
            rotate([0, 90, 0])
                cylinder(d = M3_HOLE, h = 12, center = true);
        }
    }
}

// 4. Sculpted 2-Segment Articulated Spider Pedipalps (CH14)
module pedipalp_pair() {
    for (sx = [-1, 1]) {
        translate([sx * 18, 0, 0])
        mirror([sx == 1 ? 1 : 0, 0, 0])
        difference() {
            union() {
                cylinder(d = 7.2, h = 4.2, center = true);
                hull() {
                    cylinder(d = 5.4, h = 4.0, center = true);
                    translate([-10, 14, -1]) cylinder(d = 4.4, h = 3.6, center = true);
                }
                hull() {
                    translate([-10, 14, -1]) cylinder(d = 4.4, h = 3.6, center = true);
                    translate([-4, 29, -3]) cylinder(d1 = 3.0, d2 = 1.8, h = 3.0, center = true);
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

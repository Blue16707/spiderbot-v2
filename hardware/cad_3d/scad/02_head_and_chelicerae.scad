include <spiderbot_params.scad>

// ============================================================================
// SpiderBot V2.3 — High-Tech AR-Visor Head + Semi-Shrouded Ribbed Chelicerae
// Part selector: "head" | "chelicera_left" | "chelicera_right" | "mouth_bracket" | "pedipalps"
// ============================================================================
PART = "head";

// 1. Cyber-Visor Head Housing (1.69" LCD + Sleek Optical Camera Turret + Side Tech Cheeks)
module head_lcd_169() {
    difference() {
        union() {
            // Swept Faceted AR-Visor Helmet Shell
            hull() {
                translate([0, -2, 19])  bevel_box(56, 24, 39, r = 7, c = 2.8);
                translate([0, 12, 17])  rotate([15, 0, 0]) bevel_box(50, 9, 36, r = 6, c = 2.2);
                translate([0, 4, 39])   bevel_box(38, 22, 8, r = 5, c = 2.0);
            }

            // Sculpted Forehead Optical Sensor Brow (OV2640 tilted -15 deg)
            hull() {
                translate([0, 5, 38])   bevel_box(26, 20, 13, r = 4, c = 2.0);
                translate([0, 15, 35.5]) rotate([90 - 15, 0, 0]) cylinder(d = 18, h = 6, center = true);
            }

            // Armored Temple Side Pods (Tech Styling)
            for (sx = [-1, 1]) {
                translate([sx * 28, 3, 19])
                    bevel_box(5, 18, 24, r = 2, c = 1.2);
                // Reinforced Chin Hinge Ears
                translate([sx * 22, 6, -3])
                    bevel_box(6.5, 19, 15, r = 2, c = 1.2);
            }
        }

        // Hollow LCD PCB Bay
        translate([0, 1, 18])
            rbox(LCD_PCB_W, 22, LCD_PCB_H, r = 3);

        // Deep Recessed AR-Visor Bezel Frame
        translate([0, 15.5, 16.5])
        rotate([15, 0, 0])
            rbox(LCD_WIN_W + 5.5, 6.5, LCD_WIN_H + 4.5, r = 5.5);

        // Active 1.69" LCD Window Cutout
        translate([0, 11, 16.5])
        rotate([15, 0, 0])
            rbox(LCD_WIN_W, 16, LCD_WIN_H, r = 4.0);

        // Decorative Side Tech Slots on Temple Pods
        for (sx = [-1, 1], kz = [-5, 0, 5]) {
            translate([sx * 30.2, 4, 19 + kz])
                rbox(2.5, 10, 2.2, r = 0.8);
        }

        // OV2640 Lens Bore (-15 deg downward)
        translate([0, 11, 36])
        rotate([90 - 15, 0, 0])
            cylinder(d = CAM_LENS_D, h = 28, center = true);

        // Chin VL53L0X Front ToF Cutout
        translate([0, 12, 0])
            rbox(TOF_W, 18, TOF_H, r = 1.5);

        // Rear M3 Chassis Bolts
        for (sx = [-1, 1]) {
            translate([sx * 15, -10, 14])
            rotate([90, 0, 0])
                cylinder(d = M3_HOLE, h = 18, center = true);
        }

        // CH12 Chin Hinge Pivot Holes
        for (sx = [-1, 1]) {
            translate([sx * 22, 7, -6])
            rotate([0, 90, 0])
                cylinder(d = M3_HOLE, h = 14, center = true);
        }
    }
}

// 2. Heavy-Duty Ribbed Tactical Spider Chelicera (Thicker 6.8mm root, beveled spine)
module chelicera_arm(side = -1) {
    mirror([side == 1 ? 1 : 0, 0, 0])
    difference() {
        union() {
            // Precision 1:1 Spur Gear Hub
            spur_gear(GEAR_TEETH, GEAR_MOD, GEAR_THICK + 1.0, bore = (side == -1 ? 5.2 : 3.3));

            // Reinforced Beveled Cyber-Fang Arm (sweeps wide then hooks inward)
            hull() {
                translate([-2, 7, 0])     cylinder(d1 = 10.5, d2 = 8.5, h = GEAR_THICK + 1.0, center = true);
                translate([-16, 21, -0.4]) cylinder(d1 = 9.2, d2 = 7.2, h = GEAR_THICK + 0.4, center = true);
            }
            hull() {
                translate([-16, 21, -0.4]) cylinder(d1 = 9.2, d2 = 7.2, h = GEAR_THICK + 0.4, center = true);
                translate([-15, 36, -0.9]) cylinder(d1 = 7.6, d2 = 5.6, h = GEAR_THICK - 0.4, center = true);
            }
            hull() {
                translate([-15, 36, -0.9]) cylinder(d1 = 7.6, d2 = 5.6, h = GEAR_THICK - 0.4, center = true);
                translate([-3.5, 47, -1.4]) cylinder(d1 = 3.8, d2 = 2.2, h = GEAR_THICK - 1.8, center = true);
            }

            // Inner Tactical Grip Teeth (anchors EVA 2mm non-slip pad)
            for (k = [0 : 3]) {
                translate([-12.5 + k * 2.0, 24 + k * 5.0, -0.7])
                    cylinder(d1 = 2.6, d2 = 1.8, h = GEAR_THICK - 0.8, center = true);
            }
        }
        // Decorative recessed tech groove on top face
        translate([-12, 26, 2.8])
        rotate([0, 0, -14])
            rbox(2.2, 14, 1.4, r = 0.8);

        // MG92B Servo Horn Pocket on Left Driven Gear
        if (side == -1) {
            translate([0, 0, -(GEAR_THICK + 1.0) / 2 + 1.1])
            hull() {
                cylinder(d = 6.4, h = 2.4, center = true);
                translate([-10, 14, 0]) cylinder(d = 4.2, h = 2.4, center = true);
            }
        }
    }
}

// 3. Semi-Shrouded Tech Mouth Pitch Bracket (CH12) with Upper Gear Bridge Arch
module mouth_pitch_bracket() {
    center_dist = GEAR_MOD * GEAR_TEETH; // 19.2mm
    difference() {
        union() {
            // Heavy-duty chamfered carrier deck
            translate([0, 13, 0]) bevel_box(48, 30, 4.5, r = 6, c = 1.2);
            // Sculpted side hinge arms
            for (sx = [-1, 1]) {
                translate([sx * 25, 3, 6]) bevel_box(4.5, 16, 17, r = 2, c = 1.0);
            }
            // Semi-Shrouded Rear Gear Guard Arch (frames meshing gears like mecha armor)
            translate([0, 4, 6.5])
                bevel_box(36, 9, 9, r = 2.5, c = 1.2);
            // Right Gear Pivot Boss
            translate([center_dist / 2, 16, 4.5]) cylinder(d = 7.0, h = 6.5, center = true);
        }
        translate([-center_dist / 2, 16, 0]) servo_cutout(16);
        translate([center_dist / 2, 16, 2]) cylinder(d = M3_HOLE, h = 16, center = true);
        for (sx = [-1, 1]) {
            translate([sx * 25, 0, 10])
            rotate([0, 90, 0])
                cylinder(d = M3_HOLE, h = 14, center = true);
        }
    }
}

// 4. Tech-Sculpted 2-Segment Articulated Pedipalps (CH14)
module pedipalp_pair() {
    for (sx = [-1, 1]) {
        translate([sx * 19, 0, 0])
        mirror([sx == 1 ? 1 : 0, 0, 0])
        difference() {
            union() {
                cylinder(d = 8.0, h = 4.8, center = true);
                hull() {
                    cylinder(d = 6.0, h = 4.6, center = true);
                    translate([-11, 15, -1]) cylinder(d = 5.0, h = 4.0, center = true);
                }
                hull() {
                    translate([-11, 15, -1]) cylinder(d = 5.0, h = 4.0, center = true);
                    translate([-4, 31, -3]) cylinder(d1 = 3.4, d2 = 2.0, h = 3.4, center = true);
                }
            }
            cylinder(d = M25_HOLE, h = 10, center = true);
        }
    }
}

if (PART == "head") head_lcd_169();
else if (PART == "chelicera_left") chelicera_arm(-1);
else if (PART == "chelicera_right") chelicera_arm(1);
else if (PART == "mouth_bracket") mouth_pitch_bracket();
else if (PART == "pedipalps") pedipalp_pair();
else head_lcd_169();

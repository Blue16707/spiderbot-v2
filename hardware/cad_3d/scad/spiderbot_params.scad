// ============================================================================
// SpiderBot V2.1 — Shared Parametric Mechanical Dimensions (Unit: mm)
// Tolerance tuned for FDM 0.4mm nozzle (PETG / PLA+)
// ============================================================================
$fn = 48;

TOL = 0.25;          // Clearance tolerance for FDM fit
WALL = 2.6;          // Standard structural wall thickness

// MG90S / MG92B Micro Servo Dimensions
SERVO_L = 22.8 + TOL;
SERVO_W = 12.2 + TOL;
SERVO_H = 22.5;
SERVO_EAR_SPACING = 27.8;
M2_HOLE = 2.1;
M25_HOLE = 2.6;
M3_HOLE = 3.2;

// ST7789 1.69" IPS LCD Module (Landscape orientation on spider head)
LCD_PCB_W = 39.2 + TOL;
LCD_PCB_H = 30.2 + TOL;
LCD_WIN_W = 33.0;
LCD_WIN_H = 28.0;

// OV2640 Wide-Angle Camera Lens
CAM_LENS_D = 12.4 + TOL;

// VL53L0X Breakout Board
TOF_W = 13.5 + TOL;
TOF_H = 10.8 + TOL;

// Chelicerae 1:1 Meshing Spur Gear Parameters
GEAR_MOD = 1.2;
GEAR_TEETH = 16;
GEAR_PITCH_R = (GEAR_MOD * GEAR_TEETH) / 2; // 9.6mm -> Center distance = 19.2mm
GEAR_THICK = 5.5;

// Helper: Standard MG90S/MG92B cutout with 2 mounting screw holes
module servo_cutout(depth = 12) {
    cube([SERVO_L, SERVO_W, depth], center = true);
    for (sx = [-1, 1]) {
        translate([sx * SERVO_EAR_SPACING / 2, 0, 0])
            cylinder(d = M2_HOLE, h = depth + 2, center = true);
    }
}

// Helper: Involute-style 3D printable spur gear
module spur_gear(teeth = GEAR_TEETH, mod = GEAR_MOD, thick = GEAR_THICK, bore = 4.8) {
    pitch_r = (mod * teeth) / 2;
    outer_r = pitch_r + mod * 0.85;
    root_r  = pitch_r - mod * 1.1;
    difference() {
        union() {
            cylinder(r = root_r, h = thick, center = true);
            for (i = [0 : teeth - 1]) {
                rotate([0, 0, i * 360 / teeth])
                hull() {
                    translate([root_r - 0.3, 0, 0])
                        cube([0.6, mod * 1.55, thick], center = true);
                    translate([outer_r - 0.3, 0, 0])
                        cube([0.6, mod * 0.85, thick], center = true);
                }
            }
        }
        cylinder(d = bore, h = thick + 2, center = true);
    }
}

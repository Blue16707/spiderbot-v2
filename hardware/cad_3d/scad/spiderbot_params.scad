// ============================================================================
// SpiderBot V2.2 — Industrial Mecha-Spider Shared Parameters & Bevel Helpers
// ============================================================================
$fn = 48;

TOL  = 0.25;         // FDM 0.4mm nozzle clearance
WALL = 2.6;

// MG90S / MG92B Servo
SERVO_L = 22.8 + TOL;
SERVO_W = 12.2 + TOL;
SERVO_EAR_SPACING = 27.8;
M2_HOLE  = 2.1;
M25_HOLE = 2.6;
M3_HOLE  = 3.2;

// ST7789 1.69" Rounded-Corner IPS LCD (Landscape)
LCD_PCB_W = 39.2 + TOL;
LCD_PCB_H = 30.2 + TOL;
LCD_WIN_W = 33.4;
LCD_WIN_H = 27.6;

// OV2640 & VL53L0X
CAM_LENS_D = 12.4 + TOL;
TOF_W = 13.5 + TOL;
TOF_H = 10.8 + TOL;

// Chelicerae 1:1 Spur Gear
GEAR_MOD   = 1.2;
GEAR_TEETH = 16;
GEAR_THICK = 5.6;

// Helper: Chamfered / Beveled 3D Box (Industrial Design Look)
module bevel_box(w, d, h, r = 2.5, c = 1.6) {
    hull() {
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * (w/2 - r), sy * (d/2 - r), 0])
                cylinder(r = r, h = h - 2*c, center = true);
            translate([sx * (w/2 - r - c), sy * (d/2 - r - c), 0])
                cylinder(r = max(0.5, r - c), h = h, center = true);
        }
    }
}

// Helper: Rounded 2D extrusion
module rbox(w, d, h, r = 3) {
    hull() {
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * (w/2 - r), sy * (d/2 - r), 0])
                cylinder(r = r, h = h, center = true);
    }
}

// Helper: Standard MG90S/MG92B cutout
module servo_cutout(depth = 14) {
    cube([SERVO_L, SERVO_W, depth], center = true);
    for (sx = [-1, 1])
        translate([sx * SERVO_EAR_SPACING / 2, 0, 0])
            cylinder(d = M2_HOLE, h = depth + 2, center = true);
}

// Helper: Clean 3D-printable bevel-edged spur gear
module spur_gear(teeth = GEAR_TEETH, mod = GEAR_MOD, thick = GEAR_THICK, bore = 4.8) {
    pitch_r = (mod * teeth) / 2;
    outer_r = pitch_r + mod * 0.82;
    root_r  = pitch_r - mod * 1.05;
    difference() {
        union() {
            cylinder(r = root_r, h = thick, center = true);
            for (i = [0 : teeth - 1]) {
                rotate([0, 0, i * 360 / teeth])
                hull() {
                    translate([root_r - 0.3, 0, 0])
                        cube([0.6, mod * 1.5, thick - 0.6], center = true);
                    translate([outer_r - 0.3, 0, 0])
                        cube([0.6, mod * 0.82, thick - 0.8], center = true);
                }
            }
            // Raised central hub ring for mechanical detail
            cylinder(r = root_r * 0.62, h = thick + 1.0, center = true);
        }
        cylinder(d = bore, h = thick + 4, center = true);
    }
}

// ============================================================================
// SpiderBot V2.1 — Full 3D CAD Assembly & Detail Preview (Exact STL Geometry)
// Modes: "full" | "exploded" | "head_detail" | "leg_detail" | "nfc_detail"
// ============================================================================
include <spiderbot_params.scad>
use <01_chassis.scad>
use <02_head_and_chelicerae.scad>
use <03_legs_3dof.scad>
use <04_nfc_base.scad>

VIEW = "full";
EXPLODE = 0; // 0 = assembled, 1 = exploded view

module assembled_leg(exp = 0) {
    // Coxa
    color("#38bdf8") leg_coxa();
    // Femur (attached at coxa distal servo X=16, Z=10)
    translate([20 + exp * 16, 0, 10])
    rotate([90, -15, 0]) {
        color("#64748b") leg_femur();
        // Tibia (attached at femur distal servo X=46)
        translate([46 + exp * 18, 0, 0])
        rotate([0, 0, -82])
            color("#1e293b") leg_tibia();
    }
}

module assembled_head_and_mouth(exp = 0) {
    // Head housing with 1.69" LCD cutout (+15 deg) & OV2640 forehead (-15 deg)
    color("#334155") head_lcd_169();

    // Visual reference: Glowing 1.69" ST7789 LCD glass panel inside bezel
    translate([0, 12.5, 16])
    rotate([15, 0, 0])
        color("#0ea5e9", 0.85) cube([LCD_WIN_W - 1, 1.5, LCD_WIN_H - 1], center = true);

    // Visual reference: OV2640 lens glass
    translate([0, 17, 36.5])
    rotate([90 - 15, 0, 0])
        color("#0f172a") cylinder(d = 10, h = 4, center = true);

    // Mouth Pitch Bracket (CH12) under chin
    translate([0, 8 + exp * 14, -16 - exp * 14])
    rotate([-12, 0, 0]) {
        color("#475569") mouth_pitch_bracket();

        // 1:1 Meshing Chelicerae Gears + Curved Spider Fangs (CH13)
        center_dist = GEAR_MOD * GEAR_TEETH; // 19.2mm
        translate([-center_dist / 2, 16 + exp * 10, 5 + exp * 10])
        rotate([0, 0, 22])
            color("#f59e0b") chelicera_arm(-1);

        translate([center_dist / 2, 16 + exp * 10, 5 + exp * 10])
        rotate([0, 0, -22 + (180 / GEAR_TEETH)])
            color("#fbbf24") chelicera_arm(1);

        // Articulated Pedipalps flanking chelicerae (CH14)
        translate([0, 14 + exp * 16, 1 - exp * 6])
            color("#22d3ee") pedipalp_pair();
    }
}

module full_spider(exp = 0) {
    // 1. Bottom Chassis
    color("#1e293b") chassis_bottom();

    // 2. Top Chassis Deck
    translate([0, 0, 28 + exp * 26])
        color("#475569") chassis_top();

    // 3. Head + LCD 1.69" + Chelicerae Mouth
    translate([0, 66 + exp * 24, -2])
        assembled_head_and_mouth(exp);

    // 4. Four 3-DOF Articulated Legs
    leg_angles = [135, 45, 225, 315];
    leg_pos = [
        [-36,  38, 1.8],
        [ 36,  38, 1.8],
        [-36, -38, 1.8],
        [ 36, -38, 1.8]
    ];
    for (i = [0 : 3]) {
        translate([
            leg_pos[i][0] + cos(leg_angles[i]) * exp * 16,
            leg_pos[i][1] + sin(leg_angles[i]) * exp * 16,
            leg_pos[i][2]
        ])
        rotate([0, 0, leg_angles[i]])
            assembled_leg(exp);
    }
}

module assembled_nfc_base(exp = 0) {
    color("#334155") nfc_base_case();
    translate([0, 0, 26.2 + exp * 22])
        color("#e2e8f0", 0.9) nfc_base_lid();
}

if (VIEW == "full") {
    full_spider(0);
    translate([165, -20, -45]) assembled_nfc_base(0);
} else if (VIEW == "exploded") {
    full_spider(1);
} else if (VIEW == "head_detail") {
    assembled_head_and_mouth(EXPLODE);
} else if (VIEW == "leg_detail") {
    assembled_leg(EXPLODE);
} else if (VIEW == "nfc_detail") {
    assembled_nfc_base(1);
}

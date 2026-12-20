// ============================================================================
// SpiderBot V2.2 — Industrial Mecha-Spider Full Assembly & Detail Preview
// ============================================================================
include <spiderbot_params.scad>
use <01_chassis.scad>
use <02_head_and_chelicerae.scad>
use <03_legs_3dof.scad>
use <04_nfc_base.scad>

VIEW = "full";
EXPLODE = 0;

module assembled_leg(exp = 0) {
    color("#0ea5e9") leg_coxa();
    translate([20 + exp * 16, 0, 10])
    rotate([90, -14, 0]) {
        color("#334155") leg_femur();
        translate([48 + exp * 18, 0, 0])
        rotate([0, 0, -78])
            color("#1e293b") leg_tibia();
    }
}

module assembled_head_and_mouth(exp = 0) {
    // Sleek Visor Head Shell
    color("#273449") head_lcd_169();

    // 1.69" ST7789 LCD Black Glass + Glowing Jumping-Spider 4-Eye Cluster (visual ref)
    translate([0, 12.6, 16.5])
    rotate([15, 0, 0]) {
        color("#050811") rbox(LCD_WIN_W - 0.5, 1.4, LCD_WIN_H - 0.5, r = 3.5);
        // 2 Big Central Cyan Eyes + 2 Side Eyes (proud of LCD glass for crisp visibility)
        for (sx = [-1, 1]) {
            translate([sx * 7.5, 1.3, 0])   rotate([90, 0, 0]) color("#22d3ee") cylinder(d = 8.4, h = 0.8, center = true);
            translate([sx * 7.5, 1.8, 0])   rotate([90, 0, 0]) color("#050811") cylinder(d = 3.6, h = 0.5, center = true);
            translate([sx * 13.5, 1.3, 2])  rotate([90, 0, 0]) color("#38bdf8") cylinder(d = 4.2, h = 0.8, center = true);
        }
    }

    // OV2640 Camera Lens Glass
    translate([0, 17.5, 34.5])
    rotate([90 - 15, 0, 0]) {
        color("#0f172a") cylinder(d = 11, h = 3.5, center = true);
        translate([0, 0, 1.5]) color("#38bdf8") cylinder(d = 5, h = 1.2, center = true);
    }

    // Mouth Pitch Bracket (CH12) + Meshing Chelicerae (CH13) + Pedipalps (CH14)
    translate([0, 7 + exp * 14, -15 - exp * 14])
    rotate([-12, 0, 0]) {
        color("#334155") mouth_pitch_bracket();

        center_dist = GEAR_MOD * GEAR_TEETH; // 19.2mm
        translate([-center_dist / 2, 16 + exp * 10, 5 + exp * 10])
        rotate([0, 0, 22])
            color("#64748b") chelicera_arm(-1);

        translate([center_dist / 2, 16 + exp * 10, 5 + exp * 10])
        rotate([0, 0, -22 + (180 / GEAR_TEETH)])
            color("#475569") chelicera_arm(1);

        translate([0, 14 + exp * 16, 1 - exp * 6])
            color("#06b6d4") pedipalp_pair();
    }
}

module full_spider(exp = 0) {
    color("#1e293b") chassis_bottom();
    translate([0, 0, 26 + exp * 26])
        color("#334155") chassis_top();
    translate([0, 66 + exp * 22, -2])
        assembled_head_and_mouth(exp);

    leg_angles = [135, 45, 225, 315];
    leg_pos = [
        [-36,  36, 3],
        [ 36,  36, 3],
        [-36, -36, 3],
        [ 36, -36, 3]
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
    color("#1e293b") nfc_base_case();
    translate([0, 0, 24.2 + exp * 20])
        color("#e2e8f0", 0.9) nfc_base_lid();
}

if (VIEW == "full") {
    full_spider(0);
    translate([160, -15, -45]) assembled_nfc_base(0);
} else if (VIEW == "exploded") {
    full_spider(1);
} else if (VIEW == "head_detail") {
    assembled_head_and_mouth(EXPLODE);
} else if (VIEW == "leg_detail") {
    assembled_leg(EXPLODE);
} else if (VIEW == "nfc_detail") {
    assembled_nfc_base(1);
}

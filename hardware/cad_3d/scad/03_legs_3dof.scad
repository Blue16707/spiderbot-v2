include <spiderbot_params.scad>

// ============================================================================
// SpiderBot V2.3 — Heavy-Duty Double-Shear Clevis & I-Beam High-Tech 3-DOF Legs
// 3x stronger against lateral/torsional flex + Boston-Dynamics style cyber armor
// Part selector: "coxa" | "femur" | "tibia" (Print 4x of each)
// ============================================================================
PART = "coxa";

// 1. Heavy-Duty Double-Shear Coxa Yoke (Hugs both top & bottom of Coxa axis!)
module leg_coxa() {
    difference() {
        union() {
            // Double-Shear Clevis Fork (Top plate + Bottom support arm = zero wobble!)
            translate([0, 0, 11])  bevel_box(28, 22, 4.8, r = 5, c = 1.0);
            translate([0, 0, -11]) bevel_box(28, 22, 4.8, r = 5, c = 1.0);
            // Solid Armored Spine connecting Top & Bottom Clevis + Holding Femur MG90S
            translate([16, 0, 0])
                bevel_box(18, 34, 27, r = 4, c = 1.8);
            // Outer Shoulder Armor Fin
            translate([24, 0, 2])
                bevel_box(6, 24, 22, r = 2, c = 1.2);
        }
        // Top Horn Bore & Bottom M3 Opposite Pivot Pin Hole
        translate([-6, 0, 11])  cylinder(d = 5.4, h = 10, center = true);
        translate([-6, 0, -11]) cylinder(d = M3_HOLE, h = 10, center = true);
        // Femur MG90S Servo Cutout
        translate([16, 0, 0])
        rotate([0, 90, 90])
            servo_cutout(26);
        // Side Cable Routing Channel
        translate([16, 15, 0]) rbox(6, 6, 12, r = 1.5);
    }
}

// 2. Heavy-Duty Box-Truss Armored Femur (Double-Shear Clevis + Internal Cable Channel)
module leg_femur() {
    difference() {
        union() {
            // Double-Shear Proximal Clevis Yoke (Straddles the Coxa Femur Servo!)
            for (sz = [-1, 1]) {
                translate([0, 0, sz * 11])
                    hull() {
                        cylinder(d = 18, h = 4.6, center = true);
                        translate([16, 0, 0]) cylinder(d = 16, h = 4.6, center = true);
                    }
            }
            // Thick High-Tech Box-Truss Structural Thigh Beam (50mm joint-to-joint)
            hull() {
                translate([14, 0, 0])  bevel_box(16, 20, 22, r = 4, c = 1.8);
                translate([34, 2, 0])  bevel_box(22, 22, 20, r = 4, c = 1.8);
                translate([50, 0, 0])  bevel_box(26, 20, 18, r = 4, c = 1.8);
            }
            // Distal Tibia MG90S Armored Housing
            translate([50, 0, 0])
                bevel_box(30, 22, 18, r = 4, c = 1.8);
        }

        // Clearance slot for Coxa body inside proximal clevis
        translate([-2, 0, 0])
            rbox(22, 26, 16.8, r = 3);

        // Proximal Servo Horn Bore (+Z) & M3 Opposite Pivot Hole (-Z)
        translate([0, 0, 11])  cylinder(d = 5.4, h = 10, center = true);
        translate([0, 0, -11]) cylinder(d = M3_HOLE, h = 10, center = true);

        // Tech Truss Weight-Reduction Windows (Angled Parallelograms for High-Tech Look)
        for (kx = [21, 31]) {
            translate([kx, 1, 0])
            rotate([0, 0, -20])
                rbox(6.5, 11, 28, r = 2.0);
        }

        // Recessed Side Tech Accent Channels
        for (sz = [-1, 1]) {
            translate([27, 9.8, sz * 4])
                rbox(22, 2.0, 2.4, r = 0.8);
        }

        // Distal Tibia MG90S Servo Cutout
        translate([50, 0, 0])
            servo_cutout(26);
    }
}

// 3. Heavy-Duty Dual-Rib I-Beam Cyber-Tibia (Double-Shear Knee + Contoured Rubber Foot)
module leg_tibia() {
    difference() {
        union() {
            // Double-Shear Knee Clevis Yoke (Straddles Femur Distal Servo = Rock Solid!)
            for (sz = [-1, 1]) {
                translate([0, 0, sz * 11])
                    hull() {
                        cylinder(d = 19, h = 4.6, center = true);
                        translate([16, -2, 0]) cylinder(d = 15, h = 4.6, center = true);
                    }
            }
            // Sculpted Armored Knee Cap Shield
            hull() {
                translate([10, 6, 0])  bevel_box(14, 10, 24, r = 3, c = 1.6);
                translate([18, -2, 0]) bevel_box(14, 15, 22, r = 3, c = 1.6);
            }
            // Reinforced Tapered Main Cyber-Shin Body (I-Beam Profile)
            hull() {
                translate([16, -2, 0])  bevel_box(16, 16, 18, r = 3.5, c = 1.6);
                translate([44, -9, 0])  bevel_box(18, 13, 13, r = 3, c = 1.4);
                translate([72, -20, 0]) bevel_box(12, 10, 9.5, r = 2.5, c = 1.2);
            }
            // Contoured Non-Slip Cyber Foot Pad (for heat-shrink / rubber boot)
            translate([77, -23, 0])
            rotate([0, 0, -25])
                bevel_box(11, 11, 10.5, r = 3.5, c = 1.5);
        }

        // Knee Clevis Clearance Slot for Femur Servo
        translate([-2, 0, 0])
            rbox(22, 26, 16.8, r = 3);

        // Knee Horn Bore (+Z) & M3 Opposite Pivot Pin (-Z)
        translate([0, 0, 11])  cylinder(d = 5.4, h = 10, center = true);
        translate([0, 0, -11]) cylinder(d = M3_HOLE, h = 10, center = true);

        // I-Beam Side Weight-Reduction Pockets (leaves strong central web + thick outer ribs!)
        for (sz = [-1, 1]) {
            hull() {
                translate([25, -4, sz * 6.5]) cylinder(d = 7.5, h = 5, center = true);
                translate([55, -14, sz * 4.5]) cylinder(d = 4.5, h = 5, center = true);
            }
        }

        // Integrated Servo Cable Zip-Tie Pass-Throughs
        translate([34, -7, 0]) cylinder(d = 3.2, h = 20, center = true);
        translate([52, -13, 0]) cylinder(d = 3.2, h = 16, center = true);
    }
}

if (PART == "coxa") leg_coxa();
else if (PART == "femur") leg_femur();
else if (PART == "tibia") leg_tibia();
else leg_coxa();

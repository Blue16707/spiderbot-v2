include <spiderbot_params.scad>

// Part selector: "coxa" | "femur" | "tibia" (Print 4x of each)
PART = "coxa";

// 1. Streamlined Beveled Coxa Shoulder Joint
module leg_coxa() {
    difference() {
        union() {
            bevel_box(26, 18, 4.5, r = 5, c = 1.0);
            translate([16, 0, 10])
                bevel_box(16, 32, 23, r = 3.5, c = 1.5);
        }
        translate([-5, 0, 0]) cylinder(d = 5.2, h = 10, center = true);
        translate([16, 0, 10])
        rotate([0, 90, 90])
            servo_cutout(22);
    }
}

// 2. Armored Mecha-Spider Femur (Thigh — 48mm joint-to-joint)
module leg_femur() {
    difference() {
        union() {
            // Sculpted tapered armored beam
            hull() {
                cylinder(d = 16, h = 7.5, center = true);
                translate([22, 2.5, 0]) cylinder(d = 18, h = 8.5, center = true);
                translate([48, 0, 0])   cylinder(d = 16, h = 7.5, center = true);
            }
            // Beveled Tibia Servo Shroud
            translate([48, 0, 4])
                bevel_box(28, 19, 13, r = 3.5, c = 1.5);
        }
        // Proximal horn bore
        cylinder(d = 5.2, h = 12, center = true);
        // Chamfered lightening window
        translate([22, 1, 0]) rbox(16, 6.5, 14, r = 2.5);
        // Distal MG90S cutout
        translate([48, 0, 4]) servo_cutout(18);
    }
}

// 3. Iconic Curved Spider-Claw Tibia (Beveled Armored Blade Shin)
module leg_tibia() {
    difference() {
        union() {
            // Sculpted Knee Armor Cap
            hull() {
                cylinder(d = 17, h = 7.5, center = true);
                translate([10, 5, 0]) cylinder(d = 10, h = 6.5, center = true);
            }
            // Upper Armored Shin Segment
            hull() {
                cylinder(d = 15.5, h = 7.0, center = true);
                translate([28, -3, 0]) cylinder(d1 = 12.5, d2 = 9.5, h = 6.8, center = true);
            }
            // Lower Curved Spider Claw Taper
            hull() {
                translate([28, -3, 0]) cylinder(d1 = 12.5, d2 = 9.5, h = 6.8, center = true);
                translate([58, -14, 0]) cylinder(d1 = 8.2, d2 = 6.0, h = 6.0, center = true);
                translate([76, -24, 0]) cylinder(d = 6.2, h = 5.5, center = true);
            }
        }
        // Horn bore & locking screw
        cylinder(d = 5.2, h = 12, center = true);
        translate([9.5, -1, 0]) cylinder(d = M2_HOLE, h = 12, center = true);
        // Recessed decorative cyber-accent slot
        translate([26, -3, 3.2]) rbox(16, 3.2, 1.8, r = 1.2);
        // Cable zip-tie holes
        translate([40, -8, 0]) cylinder(d = 3.0, h = 12, center = true);
    }
}

if (PART == "coxa") leg_coxa();
else if (PART == "femur") leg_femur();
else if (PART == "tibia") leg_tibia();
else leg_coxa();

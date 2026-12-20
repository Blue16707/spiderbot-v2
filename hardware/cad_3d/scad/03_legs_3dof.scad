include <spiderbot_params.scad>

// Part selector: "coxa" | "femur" | "tibia" (Print 4x of each)
PART = "coxa";

// 1. Coxa (Hip joint linking vertical Coxa servo to horizontal Femur servo)
module leg_coxa() {
    difference() {
        union() {
            // Vertical horn plate
            cube([24, 18, 4], center = true);
            // Perpendicular Femur servo holder
            translate([16, 0, 10])
                cube([14, 32, 22], center = true);
        }
        // Coxa servo shaft hole
        translate([-4, 0, 0]) cylinder(d = 5.2, h = 10, center = true);
        // Femur MG90S cutout
        translate([16, 0, 10])
        rotate([0, 90, 90])
            servo_cutout(20);
    }
}

// 2. Femur (Thigh segment — 46mm joint-to-joint)
module leg_femur() {
    difference() {
        union() {
            hull() {
                cylinder(d = 15, h = 6, center = true);
                translate([46, 0, 0]) cylinder(d = 15, h = 6, center = true);
            }
            // Tibia MG90S mount pocket at distal end
            translate([46, 0, 4])
                cube([28, 18, 12], center = true);
        }
        // Proximal horn shaft hole
        cylinder(d = 5.2, h = 10, center = true);
        // Weight-reduction truss slot
        translate([20, 0, 0]) cube([16, 6, 10], center = true);
        // Distal MG90S cutout
        translate([46, 0, 4]) servo_cutout(16);
    }
}

// 3. Tibia (Lower leg / spider shin — 74mm tapered foot for heat-shrink grip tip)
module leg_tibia() {
    difference() {
        union() {
            hull() {
                cylinder(d = 15, h = 6, center = true);
                translate([24, -4, 0]) cylinder(d = 11, h = 6, center = true);
            }
            hull() {
                translate([24, -4, 0]) cylinder(d = 11, h = 6, center = true);
                translate([72, -16, 0]) cylinder(d = 6.2, h = 5.5, center = true);
            }
        }
        // Horn shaft + screw holes
        cylinder(d = 5.2, h = 10, center = true);
        translate([9, -1.5, 0]) cylinder(d = M2_HOLE, h = 10, center = true);
        // Cable zip-tie holes
        translate([26, -4, 0]) cylinder(d = 3.2, h = 10, center = true);
    }
}

if (PART == "coxa") leg_coxa();
else if (PART == "femur") leg_femur();
else if (PART == "tibia") leg_tibia();
else leg_coxa();

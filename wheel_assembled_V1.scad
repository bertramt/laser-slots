// Assembled 20-face slot wheel. Parts are in inches; the model is in millimeters.
include <parts/wheelparts.scad>

inch = 25.4;

// A spoke covers 2 faces and a back rim the next 3. That pair repeats four times.
faces_per_step = spoke_faces + back_rim_faces;

module cut_part() {
    linear_extrude(height = stock * inch, convexity = 8)
        scale([inch, inch])
            children();
}

module back_spoke() {
    color("silver")
        cut_part()
            back_spoke_2d();
}

module back_rim() {
    color("darkgray")
        cut_part()
            back_rim_2d();
}

// The face body is 2 inches tall. The rim sits on that body, and the tabs
// pass through the plywood.
module front_rim() {
    color("lightgray")
    translate([0, 0, (stock + face_body) * inch])
        cut_part()
            front_rim_2d();
}

// Square hole on the carriage-bolt shoulder. One washer on each side of the spokes.
module washer(z) {
    color("tan")
    translate([0, 0, z])
        cut_part()
            washer_2d();
}

// Thickness runs outward from the apothem. Height stands up from the back plate,
// so the bottom of the face body rests on that plate.
module face_plate() {
    color("wheat")
    translate([face_apothem * inch, 0, (stock + face_body / 2) * inch])
        multmatrix([
            [0, 0, 1, 0],
            [1, 0, 0, 0],
            [0, 1, 0, 0],
            [0, 0, 0, 1]
        ])
            cut_part()
                face_2d();
}

module wheel() {
    for (face = [0:face_count - 1])
        rotate([0, 0, face * face_angle]) {
            rotate([0, 0, face_angle / 2])
                face_plate();

            if (face % faces_per_step == 0) {
                back_spoke();
                // Four front rims, each covering 5 faces.
                rotate([0, 0, face_angle / 2])
                    front_rim();
            }
            // Center the back rim on the middle of its 3 faces.
            if (face % faces_per_step == spoke_faces)
                rotate([0, 0, face_angle / 2])
                    back_rim();
        }

    washer(-stock * inch);
    washer(stock * inch);
}

wheel();

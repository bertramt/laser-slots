// Assembled 20-face slot wheel with a solid back. Parts are in inches; the model is in millimeters.
// Four full backs make the back plate. A 608 sits on each side of the spokes.
// The back hub is the spokes, one pocket plate, and a retainer.
// The front hub is three pocket plates and a retainer.
include <parts/wheelparts.scad>

inch = 25.4;

module cut_part() {
    linear_extrude(height = stock * inch, convexity = 8)
        scale([inch, inch])
            children();
}

// Each full back covers 5 faces. The profile is centered on +X, and the faces
// sit half a step around, so the quarter is turned with the front rim.
module back_spoke_full() {
    color("silver")
        cut_part()
            back_spoke_full_2d();
}

// The face body is 2 inches tall. The rim sits on that body, and the tabs
// pass through the plywood.
module front_rim() {
    color("lightgray")
    translate([0, 0, (stock + face_body) * inch])
        cut_part()
            front_rim_2d();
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

// Hub stack on the back of the wheel: retainer, pocket plate, then the full back.
// The 608 sits in the two pocket layers and against the retainer.
// The plates turn with the quarters so the 1/4 inch holes line up.
module hub_retainer() {
    color("burlywood")
    rotate([0, 0, face_angle / 2])
    translate([0, 0, -2 * stock * inch])
        cut_part()
            hub_retainer_2d();
}

module hub_pocket() {
    color("tan")
    rotate([0, 0, face_angle / 2])
    translate([0, 0, -stock * inch])
        cut_part()
            hub_pocket_2d();
}

module bearing(z) {
    color("dimgray")
    translate([0, 0, z])
        linear_extrude(height = bearing_width * inch)
            difference() {
                circle(d = bearing_od * inch);
                circle(d = bearing_bore * inch);
            }
}

// Front hub: three pocket plates on the spokes, then a retainer.
// Three 1/8 inch plates are deeper than the 7 mm bearing, so the 608
// sits against the retainer.
module front_hub() {
    for (layer = [0:2])
        color("tan")
        rotate([0, 0, face_angle / 2])
        translate([0, 0, (1 + layer) * stock * inch])
            cut_part()
                hub_pocket_2d();

    color("burlywood")
    rotate([0, 0, face_angle / 2])
    translate([0, 0, 4 * stock * inch])
        cut_part()
            hub_retainer_2d();
}

module wheel() {
    for (face = [0:face_count - 1])
        rotate([0, 0, face * face_angle]) {
            rotate([0, 0, face_angle / 2])
                face_plate();

            if (face % back_spoke_full_faces == 0)
                rotate([0, 0, face_angle / 2]) {
                    back_spoke_full();
                    front_rim();
                }
        }

    hub_retainer();
    hub_pocket();
    bearing(-stock * inch);
    front_hub();
    bearing(4 * stock * inch - bearing_width * inch);
}

wheel();

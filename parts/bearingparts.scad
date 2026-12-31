// Cut profiles for the 608 bearing holder. Shapes are in inches.
// Both plates are 2 x 2 inch, cut from 1/8 inch plywood.
//
// The holder plate slips over the outside of the bearing. Cut two.
// The retainer lands on the outer ring and keeps the bearing against the face.

stock = 1/8;
plate = 2;
plate_corner = 1/4;

// One hole in each corner, set in from the center of the round.
corner_hole = 1/4;
corner_hole_inset = 1/8;

mm = 1/25.4;

// 608: 8 mm bore, 22 mm outside, 7 mm wide.
bearing_bore = 8 * mm;
bearing_od = 22 * mm;
bearing_width = 7 * mm;

// The outer-ring face runs from 18 mm to 22 mm. A housing shoulder
// larger than 20 mm misses that face, so the retainer hole is 19 mm.
retainer_hole = 19 * mm;

// Slip fit around the outside of the bearing.
pocket_clearance = 0.4 * mm;
pocket_hole = bearing_od + pocket_clearance;

$fn = 96;

module plate_2d() {
    offset(r = plate_corner)
        square(plate - 2 * plate_corner, center = true);
}

module corner_holes() {
    inset = plate / 2 - plate_corner - corner_hole_inset;
    for (x = [-1, 1], y = [-1, 1])
        translate([x * inset, y * inset])
            circle(d = corner_hole);
}

module bearing_holder_2d() {
    difference() {
        plate_2d();
        circle(d = pocket_hole);
        corner_holes();
    }
}

module bearing_retainer_2d() {
    difference() {
        plate_2d();
        circle(d = retainer_hole);
        corner_holes();
    }
}

// Cut profiles for a 20-face slot wheel. Every part is 1/8 inch plywood.
// These modules are the flat shapes, in inches. The thickness is the stock.
//
// A full turn is 20 faces of 18 degrees. A back spoke covers 2 faces,
// a back rim the next 3, and that pair repeats four times.
// A front rim covers 5 faces.
// A full back spoke covers 5 faces, a quarter turn. Four of them make the back.

face_count = 20;
face_angle = 360 / face_count;

spoke_faces = 2;
back_rim_faces = 3;
front_rim_faces = 5;
back_spoke_full_faces = 5;

// Each face is 2 inches square. The width is split into five equal
// parts — margin, tab, gap, tab, margin — and the tabs are 1/4 inch deep.
face_width = 2;
face_body = 2;
tab_width = face_width / 5;
tab_depth = 1/4;
tab_centers = [-tab_width, tab_width];

// The flat face sits at this distance from the hub, so neighboring side edges meet.
face_apothem = (face_width / 2) / tan(face_angle / 2);
// Those edges meet on this circle.
corner_radius = (face_width / 2) / sin(face_angle / 2);

// Every part is cut from this plywood.
stock = 1/8;

// The rim stands 0.55 inch past those corners. The band is 1.4 inch wide.
rim_beyond = 0.55;
rim_width = 1.4;
rim_radius = corner_radius + rim_beyond;
rim_inner = rim_radius - rim_width;

// One 5/16 inch bolt at the middle of each face, 0.95 inch in from the rim.
bolt_diameter = 5/16;
bolt_from_rim = 0.95;
bolt_circle = rim_radius - bolt_from_rim;

// The spoke bears on the square shoulder of a 5/16 inch carriage bolt.
// The flat is 5/16 inch wide. Sides leave the bolt corners at 45 degrees
// and run out to neck_radius, where four spokes meet.
center_bolt = 5/16;
neck_radius = 2;
washer_diameter = 3;

// A 1/8 inch hole on each spoke centerline, 1 inch from the hub.
// The washers get the same four holes, one on each spoke.
index_hole = 1/8;
index_radius = 1;

// The full back spoke centers on a 608 bearing: 22 mm outside.
// The hub hole is a slip fit, the same size as the bearing holder.
mm = 1/25.4;
bearing_od = 22 * mm;
hub_clearance = 0.4 * mm;
hub_hole = bearing_od + hub_clearance;

// Each slot is the flat tab, opened this much on every side so the plywood can enter.
// The rectangle lies in the plane of that face.
slot_clearance = 0.01;

// Straight segments stand in for the arcs. One degree is plenty at this size.
arc_step = 1;

$fn = 96;

function polar(r, a) = [r * cos(a), r * sin(a)];

// Arc from a0 to a1, including both ends.
function arc(r, a0, a1, step = arc_step) =
    let (n = max(1, ceil(abs(a1 - a0) / step)))
    [for (i = [0:n]) polar(r, a0 + (a1 - a0) * i / n)];

// Face centers for a part that covers `count` faces, symmetric about +X.
function face_centers(count) =
    [for (i = [0:count - 1]) (i - (count - 1) / 2) * face_angle];

// Point on the flat face whose normal is `angle`.
// n is inches outward from the inner face, t is inches to the side.
function face_point(angle, n, t) = [
    (face_apothem + n) * cos(angle) - t * sin(angle),
    (face_apothem + n) * sin(angle) + t * cos(angle)
];

// Rectangle matching one tab on the face centered at `angle`.
module tab_slot(angle, t_center) {
    n0 = -slot_clearance;
    n1 = stock + slot_clearance;
    t0 = t_center - tab_width / 2 - slot_clearance;
    t1 = t_center + tab_width / 2 + slot_clearance;
    polygon([
        face_point(angle, n0, t0),
        face_point(angle, n1, t0),
        face_point(angle, n1, t1),
        face_point(angle, n0, t1)
    ]);
}

// Bolt hole and two tab slots for every face in the list.
module rim_holes(angles) {
    for (a = angles) {
        translate(polar(bolt_circle, a))
            circle(d = bolt_diameter);
        for (t = tab_centers)
            tab_slot(a, t);
    }
}

// Annular rim band covering `faces` faces, centered on +X.
module rim_2d(faces) {
    half = faces * face_angle / 2;
    difference() {
        polygon(concat(
            arc(rim_radius, -half, half),
            arc(rim_inner, half, -half)
        ));
        rim_holes(face_centers(faces));
    }
}

module face_2d() {
    w = face_width / 2;
    h = face_body / 2;
    x0 = tab_centers[0] - tab_width / 2;
    x1 = tab_centers[0] + tab_width / 2;
    x2 = tab_centers[1] - tab_width / 2;
    x3 = tab_centers[1] + tab_width / 2;
    polygon([
        [-w, -h],
        [x0, -h], [x0, -h - tab_depth], [x1, -h - tab_depth], [x1, -h],
        [x2, -h], [x2, -h - tab_depth], [x3, -h - tab_depth], [x3, -h],
        [w, -h],
        [w, h],
        [x3, h], [x3, h + tab_depth], [x2, h + tab_depth], [x2, h],
        [x1, h], [x1, h + tab_depth], [x0, h + tab_depth], [x0, h],
        [-w, h]
    ]);
}

module front_rim_2d() {
    rim_2d(front_rim_faces);
}

module back_rim_2d() {
    rim_2d(back_rim_faces);
}

module back_spoke_2d() {
    half = spoke_faces * face_angle / 2;
    bolt_r = center_bolt / 2;
    side = neck_radius * cos(45);
    difference() {
        polygon(concat(
            [
                [bolt_r, bolt_r],
                [side, side],
                polar(rim_inner, half)
            ],
            arc(rim_radius, half, -half),
            [
                polar(rim_inner, -half),
                [side, -side],
                [bolt_r, -bolt_r]
            ]
        ));
        rim_holes(face_centers(spoke_faces));
        translate([index_radius, 0])
            circle(d = index_hole);
    }
}

// Solid quarter of the back. The hub is a quarter of the 608 hole.
module back_spoke_full_2d() {
    half = back_spoke_full_faces * face_angle / 2;
    difference() {
        polygon(concat(
            arc(hub_hole / 2, -half, half),
            arc(rim_radius, half, -half)
        ));
        rim_holes(face_centers(back_spoke_full_faces));
    }
}

module washer_2d() {
    difference() {
        circle(d = washer_diameter);
        square(center_bolt, center = true);
        for (a = [0:90:270])
            translate(polar(index_radius, a))
                circle(d = index_hole);
    }
}

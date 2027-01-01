// Cut profiles for the one-way hub catch. Shapes are in inches.
// The catch plate clamps to the 5/16 inch axle. Pawls pivot between
// that plate and a matching ring, and catch the 1/4 inch hub bolts.
// The plate and ring have holes for four pawls, 90 degrees apart.
//
// Drive is counterclockwise when looking at the wheel from the front.
// From the back, that same motion is clockwise.
include <wheelparts.scad>

catch_plate_diameter = 5;
catch_ring_inner_diameter = 3.9;
catch_nut_flats = 1/2 + 0.016;
catch_pivot_hole = 1/8;
catch_pawl_pivot_hole = 1/8 + 0.02;
catch_bolt_hole = 1/8 + 0.016;
catch_washer_diameter = 3/8;
catch_washer_stack = 0.27;

// Pivot sits just outside the bolt circle, close behind the engaged bolt.
catch_pivot_radius = 2.15;
catch_pivot_from_bolt = -22;

catch_center_radius = 0.85;
catch_ring_inner = 2.05;
catch_spoke_width = 0.42;
// Spokes sit halfway between hub bolts so the bolt circle stays open.
catch_spoke_angle = 22.5;

catch_bolt_clearance = 0.008;
catch_face_y = -(hub_bolt / 2 + catch_bolt_clearance);

// Spring hole sits just outside the 5 inch plate and ring.
catch_spring_radius = 2.60;
catch_spring_hook_radius = 2.32;
catch_spring_hook_angle = 1;

// Park stop holds the engaged pose. Lift stop lets the pawl rise
// far enough for the next bolt, then blocks further swing.
catch_inward_stop_radius = 2.40;
catch_inward_stop_angle = -13.8;
catch_outward_stop_radius = 2.32;
catch_outward_stop_angle = -31.6;

function catch_pivot_point(bolt_angle = 0) =
    polar(catch_pivot_radius, bolt_angle + catch_pivot_from_bolt);

function catch_spring_point(bolt_angle = 0) =
    polar(catch_spring_radius, bolt_angle + catch_pivot_from_bolt);

function catch_spring_hook_point(bolt_angle = 0) =
    polar(catch_spring_hook_radius, bolt_angle + catch_spring_hook_angle);

function catch_inward_stop_point(bolt_angle = 0) =
    polar(catch_inward_stop_radius, bolt_angle + catch_inward_stop_angle);

function catch_outward_stop_point(bolt_angle = 0) =
    polar(catch_outward_stop_radius, bolt_angle + catch_outward_stop_angle);

// Plate outline: a center land for the axle nut, four spokes, and an
// outer ring that carries the pivots and stop bolts.
module catch_plate_blank_2d() {
    union() {
        circle(r = catch_center_radius);
        difference() {
            circle(d = catch_plate_diameter);
            circle(r = catch_ring_inner);
        }
        for (a = [catch_spoke_angle, catch_spoke_angle + 90,
                  catch_spoke_angle + 180, catch_spoke_angle + 270])
            rotate(a)
                translate([catch_center_radius - 0.05, -catch_spoke_width / 2])
                    square([catch_ring_inner - catch_center_radius + 0.1, catch_spoke_width]);
    }
}

module catch_hardware_holes_2d() {
    for (bolt_angle = [0, 90, 180, 270]) {
        translate(catch_pivot_point(bolt_angle))
            circle(d = catch_bolt_hole);
        translate(catch_inward_stop_point(bolt_angle))
            circle(d = catch_bolt_hole);
        translate(catch_outward_stop_point(bolt_angle))
            circle(d = catch_bolt_hole);
        translate(catch_spring_hook_point(bolt_angle))
            circle(d = catch_bolt_hole);
    }
}

module catch_plate_holes_2d() {
    // Hex pocket for the 5/16 inch nut, 1/2 inch across the flats.
    rotate(30)
        circle(d = catch_nut_flats / cos(30), $fn = 6);
    catch_hardware_holes_2d();
}

module catch_plate_2d() {
    difference() {
        catch_plate_blank_2d();
        catch_plate_holes_2d();
    }
}

// Plain ring that closes the pawl sandwich. Same outer diameter as the plate.
module catch_ring_2d() {
    difference() {
        circle(d = catch_plate_diameter);
        circle(d = catch_ring_inner_diameter);
        catch_hardware_holes_2d();
    }
}

// Pawl for the hub bolt at 0 degrees, drawn in the engaged pose.
// The body is a teardrop: wide at the pivot, tapering to the tooth.
// The steep catch face seats on the drive side of the bolt.
// The shallow ramp faces the next bolt so overrun lifts the pawl.
module catch_pawl_engaged_2d() {
    pivot = catch_pivot_point(0);
    tail = catch_spring_point(0);
    belly = [1.76, -0.46];
    tip = [hub_bolt_radius, catch_face_y - 0.02];
    difference() {
        hull() {
            translate(pivot)
                circle(d = 0.58);
            translate(tail)
                circle(d = 0.34);
            translate(belly)
                circle(d = 0.50);
            translate(tip)
                circle(d = 0.30);
        }
        // Steep catch face: flatten the tooth under the bolt.
        translate([-0.2, catch_face_y])
            square([3.2, 1.2]);
        // Shallow overrun ramp on the side facing the next bolt.
        polygon([
            [hub_bolt_radius - 0.62, catch_face_y + 0.02],
            [hub_bolt_radius - 0.12, catch_face_y],
            [hub_bolt_radius - 0.42, -0.78]
        ]);
        translate(pivot)
            circle(d = catch_pawl_pivot_hole);
        translate(tail)
            circle(d = catch_bolt_hole);
    }
}

// Flat cut profile, pivot at the origin.
module catch_pawl_2d() {
    pivot = catch_pivot_point(0);
    translate(-pivot)
        catch_pawl_engaged_2d();
}

module catch_washer_2d() {
    difference() {
        circle(d = catch_washer_diameter);
        circle(d = catch_bolt_hole);
    }
}

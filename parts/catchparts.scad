// Cut profiles for the one-way hub catch. Shapes are in inches.
// The catch plate clamps to the 5/16 inch axle. Pawls pivot between
// that plate and a matching ring, and catch the 1/4 inch hub bolts.
// The plate and ring have holes for four pawls, 90 degrees apart.
//
// Drive is counterclockwise when looking at the wheel from the front.
// From the back, that same motion is clockwise.
include <wheelparts.scad>

catch_plate_diameter = 5.25;
catch_ring_inner_diameter = 3.9;
catch_nut_flats = 1/2 - 0.010;
catch_pivot_hole = 1/8;
catch_pawl_pivot_hole = 1/8 + 0.02;
catch_bolt_hole = 1/8 + 0.016;
// Gap between the plate and ring so the 1/4 inch pawls can swing.
catch_pawl_gap = 0.27;

// Pivot sits just outside the bolt circle, close behind the engaged bolt.
catch_pivot_radius = 2.15;
catch_pivot_from_bolt = -22;

catch_center_radius = 0.85;
// One 1/8 inch shim on the outer plate face. Two plates alone are
// thinner than the 5/16 inch nut, so the shim carries the same hex.
catch_shim_diameter = 2 * catch_center_radius;
catch_ring_inner = catch_ring_inner_diameter / 2;
catch_spoke_width = 0.42;
// Spokes sit halfway between hub bolts so the bolt circle stays open.
catch_spoke_angle = 22.5;

catch_bolt_clearance = 0.008;
catch_face_y = -(hub_bolt / 2 + catch_bolt_clearance);

// Spring hole sits just outside the 5.25 inch plate and ring.
catch_spring_radius = catch_plate_diameter / 2 + 0.10;

// Spacer pockets follow the pawl from the engaged pose to the lift limit.
catch_spacer_clearance = 0.02;
catch_spacer_park = 0;
catch_spacer_lift = -24;
// Three 1/8 inch bolts through each spacer clamp the plate, spacers, and ring.
catch_spacer_bolt_radius = (catch_ring_inner + catch_plate_diameter / 2) / 2;
catch_spacer_bolt_angles = [12, 30, 48];

function catch_pivot_point(bolt_angle = 0) =
    polar(catch_pivot_radius, bolt_angle + catch_pivot_from_bolt);

function catch_spring_point(bolt_angle = 0) =
    polar(catch_spring_radius, bolt_angle + catch_pivot_from_bolt);

// Plate outline: a center land for the axle nut, four spokes, and an
// outer ring that carries the pivot bolts.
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

module catch_spacer_station_holes_2d() {
    for (a = catch_spacer_bolt_angles)
        translate(polar(catch_spacer_bolt_radius, a))
            circle(d = catch_bolt_hole);
}

module catch_spacer_holes_2d() {
    for (station = [0, 90, 180, 270])
        rotate(station)
            catch_spacer_station_holes_2d();
}

module catch_hardware_holes_2d() {
    for (bolt_angle = [0, 90, 180, 270])
        translate(catch_pivot_point(bolt_angle))
            circle(d = catch_bolt_hole);
    catch_spacer_holes_2d();
}

module catch_plate_holes_2d() {
    // Hex pocket for the 5/16 inch nut, 0.490 inch across the flats.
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

// Center washer that sits on the outer catch plate and deepens the nut hex.
module catch_shim_2d() {
    difference() {
        circle(d = catch_shim_diameter);
        rotate(30)
            circle(d = catch_nut_flats / cos(30), $fn = 6);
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

// Solid pawl body, without holes, used to cut the spacer pockets.
module catch_pawl_solid_2d() {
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
    }
}

// Pawl for the hub bolt at 0 degrees, drawn in the engaged pose.
// The body is a teardrop: wide at the pivot, tapering to the tooth.
// The steep catch face seats on the drive side of the bolt.
// The shallow ramp faces the next bolt so overrun lifts the pawl.
module catch_pawl_engaged_2d() {
    pivot = catch_pivot_point(0);
    tail = catch_spring_point(0);
    difference() {
        catch_pawl_solid_2d();
        translate(pivot)
            circle(d = catch_pawl_pivot_hole);
        translate(tail)
            circle(d = catch_bolt_hole);
    }
}

module catch_pawl_solid_pose_2d(rot = 0, station = 0) {
    pivot = catch_pivot_point(0);
    rotate(station)
        translate(pivot)
            rotate(rot)
                translate(-pivot)
                    catch_pawl_solid_2d();
}

// Pocket for one pawl, swept from the engaged pose to the lift limit.
module catch_pawl_pocket_2d(station = 0) {
    for (rot = [catch_spacer_park:-1:catch_spacer_lift])
        offset(catch_spacer_clearance)
            catch_pawl_solid_pose_2d(rot, station);
}

// Full spacer ring with the four pawl pockets cut out.
module catch_spacer_ring_2d() {
    difference() {
        circle(d = catch_plate_diameter);
        circle(d = catch_ring_inner_diameter);
        for (station = [0, 90, 180, 270])
            catch_pawl_pocket_2d(station);
    }
}

// One of the four identical spacer pieces left between the pawl pockets.
// One end is the lift stop for one pawl. The other end is the park stop
// for the next pawl.
module catch_spacer_2d() {
    difference() {
        intersection() {
            catch_spacer_ring_2d();
            polygon(concat([[0, 0]], [for (a = [-2:1:73]) polar(3.2, a)]));
        }
        catch_spacer_station_holes_2d();
    }
}

// Flat cut profile, pivot at the origin.
module catch_pawl_2d() {
    pivot = catch_pivot_point(0);
    translate(-pivot)
        catch_pawl_engaged_2d();
}

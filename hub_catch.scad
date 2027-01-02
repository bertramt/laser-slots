// One-way catch for the V2 hub. The catch plate clamps to the 5/16 inch
// axle. The open ring sits toward the hub so the hub bolts can reach the
// pawls. Two pawls sit between that ring and the plate, catch the hub
// bolts when the shaft turns one way, then lift so the wheel can
// free-spin after the shaft stops. Four spacer pieces between the
// plate and ring limit each pawl. Three bolts through each spacer
// clamp the stack. A shim washer on the outer plate carries the
// same 0.490 inch hex, so the nut has enough wood to sit in.
// The plate and ring already have holes for four pawls.
//
// Drive is counterclockwise when looking at the wheel from the front.
// From the back, that same motion is clockwise. The view here is from
// the back, so the catch is visible.
use <wheel_assembled_V2.scad>
include <parts/catchparts.scad>

inch = 25.4;

// 5/16-18 hex nut, 1/2 inch across the flats.
nut_flats = 1/2;
nut_thickness = 0.22;
rod_diameter = 5/16;
bolt_diameter = 1/8;
bolt_head = 1/4;
bolt_head_thickness = 0.08;
small_nut_flats = 1/4;
small_nut_thickness = 0.10;
bolt_shank = hub_bolt;
hub_gap = 0.26;

module cut_part() {
    linear_extrude(height = stock * inch, convexity = 8)
        scale([inch, inch])
            children();
}

module hex_nut() {
    cylinder(h = nut_thickness * inch, d = nut_flats * inch / cos(30), $fn = 6);
}

module small_hex_nut() {
    cylinder(h = small_nut_thickness * inch, d = small_nut_flats * inch / cos(30), $fn = 6);
}

module axle_rod(z0, z1) {
    color("silver")
    translate([0, 0, z0])
        cylinder(h = z1 - z0, d = rod_diameter * inch);
}

module sandwich_bolt(z0, z1) {
    color("silver") {
        translate([0, 0, z0])
            cylinder(h = z1 - z0, d = bolt_diameter * inch);
        translate([0, 0, z0 - bolt_head_thickness * inch])
            cylinder(h = bolt_head_thickness * inch, d = bolt_head * inch, $fn = 6);
        translate([0, 0, z1])
            small_hex_nut();
    }
}

// Back hub retainer occupies z = -2 stock to -1 stock. The catch sits
// further out, on the back of the wheel. The ring faces the hub so the
// hub bolts pass through its open center. The plate clamps on the outside.
retainer_outer = -2 * stock * inch;
ring_inner = retainer_outer - hub_gap * inch;
ring_outer = ring_inner - 2 * stock * inch;
pawl_inner = ring_outer;
pawl_outer = pawl_inner - 2 * stock * inch;
plate_inner = ring_outer - catch_pawl_gap * inch;
plate_outer = plate_inner - 2 * stock * inch;
shim_outer = plate_outer - stock * inch;
inner_nut_outer = plate_inner;
inner_nut_inner = plate_inner + nut_thickness * inch;
outer_nut_inner = shim_outer;
front_face = 5 * stock * inch;
rod_back = shim_outer - 0.25 * inch;
bolt_tip = pawl_outer;

module catch_plate_stack() {
    for (layer = [0:1])
        color("tan")
        translate([0, 0, plate_outer + layer * stock * inch])
            cut_part()
                catch_plate_2d();
}

module catch_shim() {
    color("wheat")
    translate([0, 0, shim_outer])
        cut_part()
            catch_shim_2d();
}

module catch_ring_stack() {
    for (layer = [0:1])
        color("burlywood")
        translate([0, 0, ring_outer + layer * stock * inch])
            cut_part()
                catch_ring_2d();
}

module catch_pawls() {
    for (bolt_angle = [0, 180])
        rotate([0, 0, bolt_angle])
            for (layer = [0:1])
                color("goldenrod")
                translate([0, 0, pawl_outer + layer * stock * inch])
                    cut_part()
                        catch_pawl_engaged_2d();
}

module catch_spacers() {
    for (bolt_angle = [0, 90, 180, 270])
        rotate([0, 0, bolt_angle])
            for (layer = [0:1])
                color("peru")
                translate([0, 0, pawl_outer + layer * stock * inch])
                    cut_part()
                        catch_spacer_2d();
}

module catch_sandwich_bolts() {
    z0 = plate_outer;
    z1 = ring_inner;
    for (bolt_angle = [0, 180])
        translate(catch_pivot_point(bolt_angle) * inch)
            sandwich_bolt(z0, z1);
    for (station = [0, 90, 180, 270])
        for (a = catch_spacer_bolt_angles)
            translate(polar(catch_spacer_bolt_radius, station + a) * inch)
                sandwich_bolt(z0, z1);
}

module hub_bolt_shanks() {
    for (a = [0:45:315])
        color("silver")
        translate([hub_bolt_radius * inch * cos(a), hub_bolt_radius * inch * sin(a), bolt_tip])
            cylinder(h = retainer_outer - bolt_tip + 3 * stock * inch, d = bolt_shank * inch);
}

module catch_hardware() {
    axle_rod(rod_back, front_face + 0.15 * inch);

    color("dimgray")
    translate([0, 0, inner_nut_outer])
        hex_nut();
    color("dimgray")
    translate([0, 0, outer_nut_inner])
        rotate([0, 0, 30])
            hex_nut();

    catch_ring_stack();
    catch_spacers();
    catch_pawls();
    catch_plate_stack();
    catch_shim();
    catch_sandwich_bolts();
    hub_bolt_shanks();
}

// Turn the assembly so the default camera looks at the catch.
// The V2 hub plates are turned half a face, so the catch turns with them.
rotate([180, 0, 0]) {
    wheel();
    rotate([0, 0, face_angle / 2])
        catch_hardware();
}

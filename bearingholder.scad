// Holder for a 608 bearing. The plates are the profiles in parts/bearingparts.scad.
//
// Two sheets are 1/4 inch (6.35 mm). A 608 is 7 mm wide, so the bearing
// stands about 0.026 inch proud of the wood. shim is the cardboard
// thickness that fills that gap. Leave it at 0 until you know.
include <parts/bearingparts.scad>

shim = 0;
show_bearing = true;

module pocket_plate() {
    color("tan")
        linear_extrude(stock)
            bearing_holder_2d();
}

module retainer_plate() {
    color("burlywood")
        linear_extrude(stock)
            bearing_retainer_2d();
}

module bearing() {
    color("silver")
        linear_extrude(bearing_width)
            difference() {
                circle(d = bearing_od);
                circle(d = bearing_bore);
            }
}

module bearing_holder() {
    if (show_bearing)
        bearing();

    pocket_plate();
    translate([0, 0, stock])
        pocket_plate();

    translate([0, 0, 2 * stock + shim])
        retainer_plate();
}

bearing_holder();

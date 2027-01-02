# laser-slots
Parts and pieces for a laser cut slot machine. This is not a full machine, just some of the parts needed for a larger project.

Note: I may not have actually read the readme! I've just been letting my agent write it as I go and didn't want to bother with it right now until things are in a more complete state.


Render every part to `svgoutputs/` and `pngoutputs/`, and every root assembly to `renders/`:

```bash
./build.sh
```

## V1

`wheel_assembled_V1.scad` is the 20-face wheel. It spins on a 5/16 inch carriage bolt. The washers have a square hole that sits on the bolt shoulder, so the bolt turns with the wheel. The back uses four spokes that cover two faces each, and four rims that cover the next three faces.

V1 can be used with the 608 bearing holders in `bearingholder.scad`. Each holder stacks two pocket plates around the bearing and a retainer that keeps the bearing in place. The carriage bolt runs through the 8 mm bearing bore.

![Assembled wheel V1](renders/wheel_assembled_V1.png)

![608 bearing holder](renders/bearingholder.png)

## V2

`wheel_assembled_V2.scad` is the second assembled wheel. The back is four solid quarters, each covering five faces. A 608 sits in the hub: the back and one pocket plate form the pocket, and a retainer lands on the outer ring. Still WIP

![Assembled wheel V2](renders/wheel_assembled_V2.png)

## Hub catch

`hub_catch.scad` is the one-way drive for the V2 wheel. The catch plate clamps to the 5/16 inch threaded axle with two nuts. The center hole is a 0.490 inch hex that fits the 5/16 inch nut, so the plate turns with the rod. Two 1/8 inch plates are thinner than the nut, so a shim washer with the same hex sits on the outer plate. The matching 5.25 inch ring sits toward the hub, and its 3.9 inch open center lets the hub bolts reach the pawls. The plate uses that same 3.9 inch opening. Two pawls sit between that ring and the plate. The plate and ring have the same holes every 90 degrees, so the catch can take four pawls. Each pawl pivots on a 1/8 inch bolt. The plate and ring stay 0.27 inch apart so the pawl can swing. A steep catch face drives a hub bolt one way, and a ramp lets the next bolt lift the pawl. Four spacer pieces sit between the plate and ring. Each spacer is one piece left from a ring after the pawl pockets are cut out: one end is the lift stop for one pawl, and the other end parks the next pawl. Three 1/8 inch bolts through each spacer clamp the plate, spacers, and ring. A spring on the outboard pawl hole pulls the pawl back in. After the shaft stops, the wheel free-spins.

Cut two catch plates, two rings, four pawls, eight spacers, and one catch shim. The catch sits on the back of the wheel.

![Hub catch](renders/hub_catch.png)

# laser-slots
Parts and pieces for a laser cut slot machine. This is not a full machine, just some of the parts needed for a larger project.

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

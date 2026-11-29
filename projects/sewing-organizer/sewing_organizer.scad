// Sewing organizer — a pincushion dish.
//
// A round dish with a pincushion cup in the middle. The ring-shaped trough
// around the cup holds spools, a thimble and small scissors; one fenced-off
// segment of it has magnets under the floor so loose pins stay put.
//
// Parts (set `part`):
//   "dish"    — the dish, printed upright as modelled, no supports.
//   "puck"    — the disc the cushion fabric is gathered around.
//   "preview" — dish + puck + a stand-in cushion. Rendering only, never export.
//
// Everything is in mm. Build direction is +Z.

part = "dish"; // [dish, puck, preview]

/* [Dish] */
dish_d  = 150;   // outside diameter at the rim
dish_h  = 32;    // height of the outer rim
flare   = 25;    // outer wall lean from vertical (deg); keep <= 40 to print clean
wall    = 3;     // outer wall thickness
floor_t = 4;     // floor thickness (magnets live inside this)
fillet  = 5;     // inside fillet where the trough floor meets the walls
rim_r   = 1.4;   // rounding on the two rims
base_chamfer = 0.8;

/* [Cushion cup] */
cup_id    = 66;  // inside diameter at the cup rim
cup_taper = 1.5; // the cup narrows by this much (radius) from rim to floor,
                 // so the cushion wedges tighter the further it is pushed in
cup_wall  = 3;   // cup wall thickness at the rim
cup_h     = 34;  // cup rim height (a touch above the dish rim)
pushout_d = 12;  // hole under the cushion: poke it out from below

/* [Magnetic pin zone] */
magnet_d    = 6.3;  // disc magnet diameter (measured)
magnet_h    = 3;    // disc magnet thickness (measured)
magnet_n    = 5;    // how many, in an arc under the trough floor
magnet_pitch = 12;  // degrees between magnets
magnet_fit  = 0.4;  // pocket diameter = magnet_d + this. 0.2 printed too tight on
                    // the Troodon (magnets needed heat to go in); 0.4 untested
magnet_skin = 0.6;  // plastic left between magnet and the pins
pin_zone_at  = -90; // direction of the pin zone (deg, 0 = +X)
pin_zone_deg = 72;  // angular width between the two fences
fence_h = 11;       // fence height above the floor (0 = no fences)
fence_t = 2.4;      // fence thickness

/* [Scissor rest] */
notch_at    = 150; // direction of the rim scallop (deg)
notch_r     = 20;  // scallop radius
notch_depth = 5;   // how far it dips below the rim (0 = none)

/* [Cushion puck] */
puck_gap = 0.75; // radial room left for fabric between puck and cup wall
puck_t   = 5;    // puck thickness
lace_n   = 8;    // lacing/glue holes in the puck (0 = none)
lace_d   = 3;

$fa = 2;
$fs = 0.4;

// ---------------------------------------------------------------- derived

// Rounding the rim shaves the sharp outer corner back a little; push the wall
// out by that much so the finished rim really measures dish_d.
rim_trim = rim_r * (tan(flare) + 1 / cos(flare) - 1);
R      = dish_d / 2 + rim_trim;
Rb     = R - dish_h * tan(flare);        // outside radius at the bed
wall_x = wall / cos(flare);              // wall thickness measured horizontally
cup_ri = cup_id / 2;                     // cup inside radius at the rim
cup_rb = cup_ri - cup_taper;             // cup inside radius at the floor
cup_ro = cup_ri + cup_wall;              // cup outside radius
top    = max(dish_h, cup_h) + 10;

function wall_in(z) = Rb + z * tan(flare) - wall_x;   // wall inner radius at z

mag_r     = (cup_ro + wall_in(floor_t)) / 2;          // magnets sit mid-trough
pocket_h  = floor_t - magnet_skin;
puck_d    = 2 * (cup_rb - puck_gap);

assert(pocket_h >= magnet_h, "floor_t - magnet_skin must be at least magnet_h");
assert(wall >= 2 * rim_r && cup_wall >= 2 * rim_r, "rim_r too big for the walls");

echo(base_d = 2 * Rb, trough_floor_w = wall_in(floor_t) - cup_ro,
     trough_rim_w = wall_in(dish_h) - cup_ro, magnet_circle_r = mag_r,
     puck_d = puck_d);

// ---------------------------------------------------------------- profile

// Half cross-section (X = radius, Y = height), deliberately overshooting below
// the bed and past the axis so that only the rims get rounded.
module profile_raw() {
    e = 5;
    difference() {
        union() {
            polygon([[-e, -e], [Rb - e * tan(flare), -e], [R, dish_h], [-e, dish_h]]);
            translate([-e, -e]) square([cup_ro + e, cup_h + e]);
        }
        // trough, with its two bottom corners filleted
        offset(r = fillet) offset(delta = -fillet)
            polygon([[cup_ro, floor_t], [wall_in(floor_t), floor_t],
                     [wall_in(top), top], [cup_ro, top]]);
        // cup interior, tapering in towards the floor
        polygon([[-e - 1, floor_t], [cup_rb, floor_t],
                 [cup_rb + (top - floor_t) * cup_taper / (cup_h - floor_t), top],
                 [-e - 1, top]]);
    }
}

module profile() {
    difference() {
        intersection() {
            offset(r = rim_r) offset(r = -rim_r) profile_raw();
            square([R + 1, top]);
        }
        // 45 deg chamfer on the bed edge (elephant-foot relief)
        polygon([[Rb - base_chamfer - 1, -1], [Rb + 5, -1], [Rb + 5, 5 + base_chamfer]]);
    }
}

// ---------------------------------------------------------------- features

// Low radial fence across the trough, trimmed so it merges into the cup and
// the outer wall without poking through either.
module fence() {
    intersection() {
        union() {
            translate([cup_ro - 1, -fence_t / 2, floor_t - 1])
                cube([R, fence_t, fence_h + 1 - fence_t / 2]);
            translate([cup_ro - 1, 0, floor_t + fence_h - fence_t / 2])
                rotate([0, 90, 0]) cylinder(d = fence_t, h = R, $fn = 32);
        }
        rotate_extrude(convexity = 4)
            polygon([[cup_ro - 1, 1], [wall_in(1) + wall_x / 2, 1],
                     [wall_in(dish_h - 1) + wall_x / 2, dish_h - 1],
                     [cup_ro - 1, dish_h - 1]]);
    }
}

module magnet_pockets() {
    for (i = [0 : magnet_n - 1])
        rotate([0, 0, pin_zone_at + (i - (magnet_n - 1) / 2) * magnet_pitch])
            translate([mag_r, 0, 0]) {
                translate([0, 0, -0.01])
                    cylinder(d = magnet_d + magnet_fit, h = pocket_h + 0.01, $fn = 48);
                // lead-in so first-layer squish doesn't close the mouth
                translate([0, 0, -0.01])
                    cylinder(d1 = magnet_d + magnet_fit + 1, d2 = magnet_d + magnet_fit,
                             h = 0.5, $fn = 48);
            }
}

module scissor_notch() {
    rotate([0, 0, notch_at])
        translate([R - 30, 0, dish_h + notch_r - notch_depth])
            rotate([0, 90, 0]) cylinder(r = notch_r, h = 40, $fn = 120);
}

// ---------------------------------------------------------------- parts

module dish() {
    difference() {
        union() {
            rotate_extrude(convexity = 6) profile();
            if (fence_h > 0)
                for (s = [-1, 1])
                    rotate([0, 0, pin_zone_at + s * pin_zone_deg / 2]) fence();
        }
        if (magnet_n > 0) magnet_pockets();
        if (notch_depth > 0) scissor_notch();
        if (pushout_d > 0) {
            translate([0, 0, -1]) cylinder(d = pushout_d, h = floor_t + 2);
            translate([0, 0, -0.01])
                cylinder(d1 = pushout_d + 1.6, d2 = pushout_d, h = 0.8);
        }
    }
}

// Solid in the middle (so a needle pushed straight down can't find the
// push-out hole), holes near the edge for lacing or glue.
module puck() {
    c = 1;
    difference() {
        union() {
            cylinder(d1 = puck_d - 2 * c, d2 = puck_d, h = c);
            translate([0, 0, c]) cylinder(d = puck_d, h = puck_t - 2 * c);
            translate([0, 0, puck_t - c]) cylinder(d1 = puck_d, d2 = puck_d - 2 * c, h = c);
        }
        if (lace_n > 0)
            for (i = [0 : lace_n - 1])
                rotate([0, 0, i * 360 / lace_n])
                    translate([puck_d / 2 - 7, 0, -1])
                        cylinder(d = lace_d, h = puck_t + 2, $fn = 24);
    }
}

// Stand-in for the stuffed fabric cushion. Rendering only.
module cushion_mock() {
    dome = 13;
    rs = (cup_ri * cup_ri + dome * dome) / (2 * dome);
    color("mediumpurple") {
        translate([0, 0, floor_t + puck_t])
            cylinder(r1 = cup_rb - 0.2, r2 = cup_ri - 0.2, h = cup_h - floor_t - puck_t);
        translate([0, 0, cup_h])
            intersection() {
                translate([0, 0, dome - rs]) sphere(r = rs, $fn = 96);
                cylinder(r = cup_ri, h = dome + 1);
            }
    }
}

if (part == "dish") dish();
else if (part == "puck") puck();
else if (part == "preview") {
    color("steelblue") dish();
    color("gainsboro") translate([0, 0, floor_t]) puck();
    cushion_mock();
}

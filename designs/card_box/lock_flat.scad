// Lock test for flat-printed walls: one piece of the lid end wall, one of the base
// end wall, and the slider. The slider keeps the tested hooks and ribs; a pin on it
// now drops into an L-shaped slot in the base wall and slides back under a tab.
// Print "plate" as exported, PCTG, 0.2 mm layers, no supports.

/* [Part] */
part = "plate"; // [plate, slider_only, open, locked, lowering, clash, path, held, none]

/* [Slider variant] */
// base: tested hooks. big: barbs reach further behind the wall (1.0 mm instead of 0.7) on thinner leaves.
// long: the hook post is 8 mm long instead of 4. both: big and long.
variant = "both"; // [base, big, long, both]

$fn = 48;
seam = 45;
width = 60;                     // piece of end wall between the corner clips
skin = 1.4; lid_t = 3; base_t = 2.5;
park = 11; travel = 10;         // slider front end, open; distance to locked
lock = park + travel;

slider_len = 28; zc = 50.5;
is_big = variant == "big" || variant == "both";
is_long = variant == "long" || variant == "both";
post_y = is_long ? 10 : 14; post_len = is_long ? 8 : 4;
gc = is_big ? 2.0 : 1.6;        // gap between the two spring leaves
sbarb = is_big ? 3.3 : 3.0;     // how far the barbs reach, from the middle
slot_h = 4.6; barb = 3.0;
rib = [[0, 2], [20, 27]]; rib_h = 4.4;
pin_u = 20; pin_w = 4; pin_h = 3; pin_z = 40; play = .25;
click_u = 14; click_z = 46.2;

at = 0;                         // slider position for "path"

module along_y(y, len) translate([0, y + len, 0]) rotate([90, 0, 0]) linear_extrude(len) children();
// 45 degree cone in a wall's outer face
module dimple(y) translate([-.01, y, click_z]) rotate([0, 90, 0]) cylinder(r1 = .8, r2 = 0, h = .8);

// x: depth into the wall (0 = outer face), y: along the wall, z: height
module lid_wall() {
  y0 = park + rib[0][0] - .15;
  y1 = lock + rib[1][1] + .15;
  difference() {
    translate([0, 0, seam]) cube([lid_t, width, 20]);
    translate([-1, y0, zc - slot_h / 2]) cube([skin + 1.01, y1 - y0, slot_h]);
    translate([skin, y0 - .3, zc - barb - .4]) cube([lid_t - skin + .01, y1 - y0 + .6, 2 * barb + .8]);
    for (p = [park, lock]) dimple(p + click_u);
  }
}

module base_wall() {
  u0 = park + pin_u - play;
  u1 = lock + pin_u + pin_w + play;
  difference() {
    translate([0, 0, seam - 18]) cube([base_t, width, 18]);
    // way in from the top, then back under the tab
    translate([-1, u0, pin_z - pin_h / 2 - play]) {
      cube([base_t + 2, pin_w + 2 * play, 20]);
      cube([base_t + 2, u1 - u0, pin_h + 2 * play]);
    }
  }
}

module hook2d() polygon([[-.21, zc + gc / 2], [skin + 1.4, zc + gc / 2], [skin + 1.4, zc + 2.2],
  [skin + .5, zc + sbarb], [skin + .05, zc + sbarb], [skin + .05, zc + 2.2], [-.21, zc + 2.2]]);

module slider() {
  difference() {
    translate([-4.2, 0, 35]) cube([4, slider_len, 22]);
    translate([-5, 2, zc - gc / 2]) cube([6, post_y + post_len - 1.2, gc]);
    for (z = [zc + 2.2, zc - 3.0]) translate([-5, 2, z]) cube([6, post_y + post_len - 1.2, .8]);
    translate([-5, post_y + post_len, zc - 3.0]) cube([6, .8, 6]);
    // V grips in the front face, which lies on the bed
    for (i = [0 : 3]) translate([-4.2, 20 + i * 2, 36.5]) linear_extrude(8)
      polygon([[-.01, -.6], [-.01, .6], [.6, 0]]);
  }
  along_y(post_y, post_len) { hook2d(); translate([0, 2 * zc]) mirror([0, 1]) hook2d(); }
  for (r = rib) translate([-.21, r[0], zc - rib_h / 2]) cube([.21 + skin - .15, r[1] - r[0], rib_h]);
  // catch pin
  translate([-.21, pin_u, pin_z - pin_h / 2]) cube([.21 + base_t - .3, pin_w, pin_h]);
  // click bump
  translate([-.21, click_u, click_z]) rotate([0, 90, 0]) cylinder(r1 = .6, r2 = .25, h = .56);
}

module lid_with_slider(y, lift = 0) translate([0, 0, lift]) {
  lid_wall();
  translate([0, y, 0]) slider();
}
module shown(y, lift = 0) {
  color("SteelBlue") base_wall();
  color("LightSteelBlue") translate([0, 0, lift]) lid_wall();
  color("Orange") translate([0, y, lift]) slider();
}
// lying with the outer face on the bed
module flat(z_ref) translate([z_ref, 0, 0]) rotate([0, -90, 0]) children();

if (part == "open") shown(park);
else if (part == "locked") shown(lock);
else if (part == "lowering") shown(park, 9);
// empty: parts at position "at", open and locked
else if (part == "clash") for (y = [park, lock]) translate([0, 100 * y, 0]) intersection() {
  lid_with_slider(y);
  union() { base_wall(); }
}
else if (part == "path") intersection() { translate([0, at, 0]) slider(); union() { lid_wall(); base_wall(); } }
// must overlap: the locked lid pulled up 1 mm
else if (part == "held") intersection() { lid_with_slider(lock, 1); base_wall(); }
else if (part == "slider_only") translate([0, 0, 4.2]) flat(60) slider();
else if (part == "plate") {
  flat(seam) base_wall();
  flat(2 * seam) lid_wall();
  translate([0, 0, 4.2]) flat(110) slider();
}

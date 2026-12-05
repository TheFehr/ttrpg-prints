// Folding card box v2. Print every part flat as exported, PCTG, 0.2 mm layers,
// no supports. Quantities: clip x4, wall_strip x2, tab_divider x4 sets (optional),
// everything else x1. The per-player pieces are riser_pieces.scad; the live page
// in preview/ sizes them from a player's card counts.
//
// Base: two folding halves; the insert frame slides down onto dovetail rails and
// locks all four corners. Loose divider-and-riser pieces drop into its groove
// ladder and set the size of the four compartments. Lid: two folding halves
// joined by strips, corners held by outside clips. Two hooked sliders lock lid to
// base (push to the back).
use <lock_flat.scad>

/* [Part] */
part = "closed"; // [closed, exploded, base_left, base_right, insert, lid_left, lid_right, clip, wall_strip, top_strip, slider_left, slider_right, riser_left, riser_right, tab_divider, spreader, open, asm_base, asm_insert, asm_lid, asm_clips, asm_strips, asm_sliders, asm_spreader, asm_risers]

/* [Split] */
// Box and frame never change. Only the divider-and-riser pieces do: pick the groove
// where each column's divider stands (0 = 6 mm of front compartment, each step +3 mm,
// up to 16). Left column: Action in front, Reaction behind. Right: Bonus, Other.
left_k = 14;
right_k = 4;
col_w = 68.6;         // compartment width
centre_t = 2.4;       // wall between the columns
depth_use = 62;       // front and back compartment together
spare_d = 5;

$fn = 48;
card_h = 93; tab_h = 8; div_w = 67.5; div_wall = 1.6; step = 22; ins_floor = 1.2;

// walls
t = 2.5;              // floors, long walls, base walls
t_end = 3;            // lid end walls, thick enough for the lock
web = .4; web_w = .6; axis = web / 2;
post = 3.6;           // insert perimeter, carries the rail grooves
ins_fit = .05;        // the base parts are sized with this, do not change it
ins_gap = .3;         // insert outer faces to the walls: only the rails guide it
rail_fit = .1;        // gap between rail and groove when seated

function sum(v, n) = n <= 0 ? 0 : v[n - 1] + sum(v, n - 1);
inner = t - axis;                           // inner face of a base wall, from the hinge line
cav = inner + ins_fit + post;               // where the compartments start
Cx = 2 * col_w + centre_t;
Cy = depth_use + 2 * div_wall + spare_d;
Lx = Cx + 2 * cav;                          // between the hinge lines
Ly = Cy + 2 * cav;
seam_z = 45; rim_top = 55; top = 130;
Hb = seam_z - axis;                         // base wall height (flat)
Hl = top - seam_z - axis;                   // lid wall height (flat)
split = Lx / 2;
knob_fit = .05;

// lock (as tested)
park = 11 + (Ly + 2 * axis - 60) / 2 - axis;
lock = park + 10;

// rails (as tested)
rail_at = inner + 6; neck = 3; tip = 5; rail_d = 1.8; taper = .3;
rail_lo = t + 1.7; rail_hi = seam_z;

// clips and strips (as tested)
clip_at = 7; clip_bump = 3.8; lip_d = 1.3; c_fit = .1; c_arm = 1.6; c_len = 10.5;
strip_at = 8.5; strip_base = 1.6; stop = 4;

// slot in the insert's front wall for the character card, standing upfront
pc_w = 67; pc_t = 1.2; pc_inner = .95;     // width, thickness, wall left behind it
pc_y = cav - pc_inner - pc_t;
pc_floor = t + ins_fit + ins_floor;

function col_x(c) = cav + c * (col_w + centre_t);
function back_end() = cav + depth_use + div_wall;
function row_floor(r) = t + ins_fit + ins_floor + r * step;

// ---------------------------------------------------------------- placing
module mx() translate([Lx, 0, 0]) mirror([1, 0, 0]) children();
module my() translate([0, Ly, 0]) mirror([0, 1, 0]) children();
module fold_front(a) translate([0, 0, axis]) rotate([-a, 0, 0]) translate([0, 0, -axis]) children();
module fold_left(a) translate([0, 0, axis]) rotate([0, a, 0]) translate([0, 0, -axis]) children();
// lid coordinates (lid lying on its top, like the base) <-> closed box
module flip() translate([0, Ly, top]) rotate([180, 0, 0]) children();

// ---------------------------------------------------------------- sheet pieces (flat)
// hinge V seen along the hinge: floor side at +, wall side (thickness tw) at -
module v2(tw) polygon([[-web_w / 2, web], [web_w / 2, web], [web_w / 2 + t - web + .01, t + .01],
                       [web_w / 2 + t - web + .01, 8], [-web_w / 2 - tw + web - .01, 8],
                       [-web_w / 2 - tw + web - .01, tw + .01]]);
module hinge_x(tw) translate([Lx / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(Lx + 20, center = true) v2(tw);
module hinge_y(tw) translate([0, Ly / 2, 0]) rotate([90, 0, 0]) linear_extrude(Ly + 20, center = true) mirror([0, 0]) v2y(tw);
// same profile for the left hinge, in (x, z)
module v2y(tw) v2(tw);

module floor_panel(te) difference() {
  cube([Lx, Ly, t]);
  hinge_x(t);
  my() hinge_x(t);
  // left and right hinges: profile in (x, z)
  for (side = [0, 1]) translate([side ? Lx : 0, 0, 0]) mirror([side, 0, 0])
    translate([0, Ly + 10, 0]) rotate([90, 0, 0]) linear_extrude(Ly + 20) v2(te);
}
module webs(te) {
  for (y = [0, Ly]) translate([te - .05, y - web_w / 2 - .01, 0]) cube([Lx - 2 * te + .1, web_w + .02, web]);
  for (x = [0, Lx]) translate([x - web_w / 2 - .01, 0, 0]) cube([web_w + .02, Ly, web]);
}
module front_panel(H, te) difference() {
  translate([te - .05, -H, 0]) cube([Lx - 2 * te + .1, H, t]);
  hinge_x(t);
}
module left_panel(H, te) difference() {
  translate([-H, -axis, 0]) cube([H, Ly + 2 * axis, te]);
  translate([0, Ly + 10, 0]) rotate([90, 0, 0]) linear_extrude(Ly + 20) v2(te);
  // the corners are not hinged
  for (y = [-2, Ly]) translate([-web_w / 2, y, -1]) cube([te + 1, 2, te + 2]);
}

// puzzle knob at the middle split
module knob(y, g = 0) translate([split, y, -2]) linear_extrude(10) offset(delta = g) {
  translate([-.01, -2]) square([2.6, 4]);
  translate([3.6, 0]) circle(3);
}
module knobs(H, g = 0) for (y = [-H / 2, Ly / 2, Ly + H / 2]) knob(y, g);
module half(side, H) {
  if (side == 0) intersection() {
    children();
    union() { translate([-200, -200, -5]) cube([200 + split, 500, 20]); knobs(H); }
  } else difference() {
    children();
    translate([-200, -200, -5]) cube([200 + split, 500, 20]);
    knobs(H, knob_fit);
  }
}

// ---------------------------------------------------------------- base
module dove2d(z, g = 0) {
  s = taper * (z - rail_lo) / (rail_hi - rail_lo);
  offset(delta = g) polygon([[-neck / 2 + s, -.3], [neck / 2 - s, -.3], [neck / 2 - s, 0],
                             [tip / 2 - s, rail_d], [-tip / 2 + s, rail_d], [-neck / 2 + s, 0]]);
}
module dove(z0, z1, g = 0) hull() for (z = [z0, z1 - .01]) translate([0, 0, z]) linear_extrude(.01) dove2d(z, g);

// cuts given in closed-box coordinates
module notches() for (x = [-1, Lx - t + axis]) translate([x, park + 19.75, 38.25]) {
  cube([t + 1 - axis, 4.5, 20]);
  cube([t + 1 - axis, 14.5, 3.5]);
}
module labels() for (c = [0, 1], r = [0, 1])
  translate([c ? split + 13 : 10, .4, 13 + r * 15]) rotate([90, 0, 0]) linear_extrude(1) {
    translate([8, 0]) text([["ACTION", "BONUS"], ["REACTION", "OTHER"]][r][c], size = 5.5,
                           valign = "center", font = "Liberation Sans:style=Bold");
    if (r * 2 + c == 0) circle(d = 6);
    if (r * 2 + c == 1) polygon([[-3, -2.5], [3, -2.5], [0, 3]]);
    if (r * 2 + c == 2) rotate(45) square(4.5, center = true);
    if (r * 2 + c == 3) square(4.8, center = true);
  }

module base_front(is_front) {
  difference() {
    front_panel(Hb, t);
    if (is_front) fold_front(-90) labels();
  }
  for (x = [rail_at, Lx - rail_at]) translate([x, axis, t]) rotate([90, 0, 0]) dove(rail_lo, rail_hi);
}
module base_end(right) {
  difference() {
    left_panel(Hb, t);
    fold_left(-90) { if (right) mx() notches(); else notches(); }
  }
  for (y = [rail_at, Ly - rail_at]) translate([axis, y, t]) rotate([0, 0, -90]) rotate([90, 0, 0]) dove(rail_lo, rail_hi);
}
// the back wall is the mirror image of a front wall
module base_sheet() {
  floor_panel(t); webs(t);
  base_front(true);
  my() base_front(false);
  base_end(false);
  mx() base_end(true);
}
module base_folded() {
  floor_panel(t); webs(t);
  fold_front(90) base_front(true);
  my() fold_front(90) base_front(false);
  fold_left(90) base_end(false);
  mx() fold_left(90) base_end(true);
}

// ---------------------------------------------------------------- insert (closed-box coordinates)
// groove ladder for the dividers: left column grooves every 3 mm, right column
// shifted by half a step, so the centre wall is never grooved on both sides at once
g_pitch = 3; g_w = 1.5; g_d = .8; g_first = 6; k_max = 16; d_t = 1.2;
function gy(c, k) = cav + g_first + k * g_pitch + c * g_pitch / 2;

// rail grooves: loose, with a snug band near each end of the travel, and a funnel
pad_bands = [[5, 10], [38, 44]];
loose = .45;
module dovex(z0, z1, g0, g1) hull() {
  translate([0, 0, z0]) linear_extrude(.01) dove2d(z0, g0);
  translate([0, 0, z1 - .01]) linear_extrude(.01) dove2d(z1, g1);
}
module rail_groove(z0, ztop) {
  dovex(z0 - 1, z0 + 4, 1.6, loose);
  dovex(z0 + 4, pad_bands[0][0], loose, loose);
  dovex(pad_bands[0][0], pad_bands[0][1], rail_fit, rail_fit);
  dovex(pad_bands[0][1], pad_bands[1][0], loose, loose);
  dovex(pad_bands[1][0], pad_bands[1][1], rail_fit, rail_fit);
  dovex(pad_bands[1][1], ztop, loose, loose);
}
module divider_grooves() for (k = [0 : k_max]) {
  translate([cav - g_d, gy(0, k), pc_floor]) cube([g_d + .01, g_w, rim_top]);
  translate([col_x(1) - centre_t - .01, gy(0, k), pc_floor]) cube([g_d + .01, g_w, rim_top]);
  translate([col_x(1) - g_d, gy(1, k), pc_floor]) cube([g_d + .01, g_w, rim_top]);
  translate([Lx - cav - .01, gy(1, k), pc_floor]) cube([g_d + .01, g_w, rim_top]);
}

module insert() {
  z0 = t + ins_fit; a = inner + ins_gap;
  difference() {
    union() {
      translate([a, a, z0]) cube([Lx - 2 * a, Ly - 2 * a, seam_z - z0]);
      // rim above the base walls, centres the lid
      translate([t_end - axis + .25, t - axis + .25, seam_z - .01])
        cube([Lx - 2 * (t_end - axis + .25), Ly - 2 * (t - axis + .25), rim_top - seam_z + .01]);
    }
    translate([cav, cav, z0 + ins_floor]) cube([Cx, Cy, rim_top]);
    translate([(Lx - pc_w) / 2, pc_y, pc_floor]) cube([pc_w, pc_t, rim_top]);
    for (side = [0, 1]) {
      translate([0, side ? Ly : 0, 0]) mirror([0, side, 0]) for (x = [rail_at, Lx - rail_at])
        translate([x, inner, 0]) rail_groove(z0, rim_top + 1);
      translate([side ? Lx : 0, 0, 0]) mirror([side, 0, 0]) for (y = [rail_at, Ly - rail_at])
        translate([inner, y, 0]) rotate([0, 0, -90]) mirror([1, 0, 0]) rail_groove(z0, rim_top + 1);
    }
    divider_grooves();
  }
  // wall between the columns, wall behind the back compartments, sides of the spare slot
  intersection() {
    translate([cav - .01, cav - .01, z0]) cube([Cx + .02, Cy + .02, rim_top - z0]);
    difference() {
      union() {
        translate([col_x(1) - centre_t, 0, z0]) cube([centre_t, back_end() + div_wall, rim_top]);
        translate([0, back_end(), z0]) cube([Lx, div_wall, rim_top]);
        for (x = [0, Lx / 2 + (div_w + 1) / 2]) translate([x, back_end() + div_wall, z0])
          cube([Lx / 2 - (div_w + 1) / 2, spare_d + 1, rim_top]);
      }
      divider_grooves();
    }
  }
}

// ---------------------------------------------------------------- divider and riser (loose)
floor_top = t + ins_fit + ins_floor;
riser_h = step;
plate_len = col_w + 2 * g_d - .3;
plate_h = rim_top - floor_top - .3;
function back_len(c, k) = back_end() - gy(c, k) - g_w - .3;
// as it stands in the box; plate_at(c, k) is the front face of the plate
module divider_riser(c, k) {
  L = back_len(c, k);
  bw = col_w - .4;
  translate([c ? col_x(1) - g_d + .15 : cav - g_d + .15, gy(c, k) + (g_w - d_t) / 2, floor_top]) {
    difference() {
      cube([plate_len, d_t, plate_h]);
      // finger notch to lift it out
      translate([plate_len / 2, -1, plate_h]) rotate([-90, 0, 0]) cylinder(r = 9, h = d_t + 2);
    }
    // the riser: open at the bottom and the back, three walls and a top
    translate([(plate_len - bw) / 2, d_t - .01, 0]) difference() {
      cube([bw, L + .01, riser_h]);
      translate([1.6, -.1, -.01]) cube([bw - 3.2, L + 1, riser_h - 1.6]);
    }
  }
}
// printed on its front face: the plate lies flat and the riser walls stand up from it
module divider_riser_print(c, k) translate([0, plate_h, 0]) rotate([90, 0, 0]) translate([-(c ? col_x(1) - g_d + .15 : cav - g_d + .15), -(gy(c, k) + (g_w - d_t) / 2), -floor_top]) divider_riser(c, k);
module risers_assembled() { divider_riser(0, left_k); divider_riser(1, right_k); }

// tabbed card dividers: Spells / Weapons / Features
module tab_divider(k) {
  tw = div_w / 3;
  color("Goldenrod") linear_extrude(.8) {
    square([div_w, card_h]);
    translate([k * tw, card_h - 3]) offset(r = 2) translate([2, 2]) square([tw - 4, tab_h - 1]);
  }
  color("Black") translate([(k + .5) * tw, card_h + tab_h / 2, .79]) linear_extrude(.4)
    text(["SPELLS", "WEAPONS", "FEATURES"][k], size = 2.6, halign = "center", valign = "center",
         font = "Liberation Sans:style=Bold");
}

// ---------------------------------------------------------------- lid
module groove2d() polygon([[-.6, -.01], [.6, -.01], [1.15, .7], [1.15, .9], [0, 2.05], [-1.15, .9], [-1.15, .7]]);
module groove_y(x, y0, y1) translate([x, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) groove2d();
module dimple() translate([0, 0, -.01]) cylinder(r1 = .8, r2 = 0, h = .8);

// all lid clip grooves, on the flat sheet
module clip_grooves() {
  for (side = [0, 1]) translate([0, side ? Ly : 0, 0]) mirror([0, side, 0]) for (x = [clip_at, Lx - clip_at]) {
    groove_y(x, -Hl + 4, 1.5);
  }
  for (side = [0, 1]) translate([0, side ? Ly : 0, 0]) mirror([0, side, 0])
    for (x = [clip_bump, Lx - clip_bump]) translate([x, axis - 30, 0]) dimple();
  for (side = [0, 1]) translate([side ? Lx : 0, 0, 0]) mirror([side, 0, 0]) for (y = [clip_at, Ly - clip_at]) {
    translate([0, y, 0]) rotate([0, 0, -90]) groove_y(0, -Hl + 4, 1.5);
  }
  for (side = [0, 1]) translate([side ? Lx : 0, 0, 0]) mirror([side, 0, 0])
    for (y = [clip_bump, Ly - clip_bump]) translate([axis - 30, y, 0]) dimple();
}
// seam strip grooves and click dimples
module strip_grooves() {
  for (side = [0, 1]) translate([0, side ? Ly : 0, 0]) mirror([0, side, 0]) for (s = [-1, 1]) {
    groove_y(split + s * strip_at, -Hl - 1, -stop);
    translate([split + s * 2.6, -10, 0]) dimple();
  }
  for (s = [-1, 1]) {
    groove_y(split + s * strip_at, -1.5, Ly - stop);
    translate([split + s * 2.6, Ly - 10, 0]) dimple();
  }
}
// lock slot, channel and dimples, in closed-box coordinates, left end
module lid_lock() {
  y0 = park - .15; y1 = lock + 27.15;
  translate([-axis - 1, y0, 48.2]) cube([2.4, y1 - y0, 4.6]);
  translate([-axis + 1.4, y0 - .3, 46.7]) cube([t_end - 1.4 + .01, y1 - y0 + .6, 7.6]);
  for (p = [park, lock]) translate([-axis - .01, p + 14, 46.2]) rotate([0, 90, 0]) cylinder(r1 = .8, r2 = 0, h = .8);
}
module lid_front() front_panel(Hl, t_end);
module lid_end() difference() {
  left_panel(Hl, t_end);
  // the right end is mirrored afterwards, which mirrors the cut with it
  fold_left(-90) flip() lid_lock();
}
module lid_sheet() difference() {
  union() {
    floor_panel(t_end); webs(t_end);
    lid_front(); my() lid_front();
    // "flip" swaps front and back but keeps left and right
    lid_end(); mx() lid_end();
  }
  clip_grooves();
  strip_grooves();
}
module only(i) intersection() {
  lid_sheet();
  if (i == 0) translate([t_end - .05, -Hl - 1, -1]) cube([Lx - 2 * t_end + .1, Hl + 1, 9]);
  else if (i == 1) translate([t_end - .05, Ly, -1]) cube([Lx - 2 * t_end + .1, Hl + 1, 9]);
  else if (i == 2) translate([-Hl - 1, -2, -1]) cube([Hl + 1, Ly + 4, 9]);
  else if (i == 3) translate([Lx, -2, -1]) cube([Hl + 1, Ly + 4, 9]);
  else translate([0, 0, -1]) cube([Lx, Ly, 9]);
}
// folded, in lid coordinates (webs are left out, they bend)
module lid_folded_local() {
  only(4);
  fold_front(90) only(0);
  my() fold_front(90) my() only(1);
  fold_left(90) only(2);
  mx() fold_left(90) mx() only(3);
}
module lid_folded() flip() lid_folded_local();

// outside corner clip, front left corner, lid coordinates; all four are identical
module lip2d() polygon([[-c_fit - .01, .45], [.1, .45], [.65, .9], [.85, .9], [lip_d, .45],
                        [lip_d, -.45], [.85, -.9], [.65, -.9], [.1, -.45], [-c_fit - .01, -.45]]);
module lip(z0, z1) intersection() {
  translate([0, 0, z0]) linear_extrude(z1 - z0) lip2d();
  translate([0, 2, 0]) rotate([90, 0, 0]) linear_extrude(4)
    polygon([[-c_fit - .02, z0], [lip_d, z0 + lip_d + c_fit], [lip_d, z1 + 1], [-c_fit - .02, z1 + 1]]);
}
module bump() hull() { sphere(c_fit + .25); for (z = [-1.2, 1.2]) translate([-.05, 0, z]) sphere(.05); }
module clip() {
  o = -axis - c_fit;
  translate([o - c_arm, o - c_arm, -c_arm - c_fit]) {
    cube([c_arm, c_len + c_arm - o, Hl + c_arm + c_fit]);
    cube([c_len + c_arm - o, c_arm, Hl + c_arm + c_fit]);
    cube([c_arm + 5, c_arm + 5, c_arm]);
  }
  translate([-axis, clip_at, 0]) lip(0, Hl - 4.6);
  translate([clip_at, -axis, 0]) rotate([0, 0, 90]) lip(0, Hl - 4.6);
  translate([o, clip_bump, 30]) bump();
  translate([clip_bump, o, 30]) rotate([0, 0, 90]) bump();
}
module clips_local(lift = 0) translate([0, 0, -lift]) { clip(); mx() clip(); my() clip(); mx() my() clip(); }

// seam strip: x centred on the seam, open end at y = 0, lips up
module slip2d() polygon([[-.45, -c_fit - .01], [.45, -c_fit - .01], [.45, .1], [.9, .65], [.9, .85],
                         [.45, lip_d], [-.45, lip_d], [-.9, .85], [-.9, .65], [-.45, .1]]);
module strip(L) {
  translate([-strip_at - 2.5, 0, -strip_base - c_fit]) cube([2 * strip_at + 5, L, strip_base]);
  for (s = [-1, 1]) translate([s * strip_at, L - stop - .3, 0]) rotate([90, 0, 0])
    linear_extrude(L - stop - .3) slip2d();
  for (x = [-2.6, 2.6]) translate([x, L - 10, -c_fit - .01]) cylinder(r1 = .6, r2 = .25, h = .35);
}
module strips_local(out = 0) {
  fold_front(90) translate([split, -Hl, -out]) strip(Hl);
  my() fold_front(90) translate([split, -Hl, -out]) strip(Hl);
  translate([split, 0, -out]) strip(Ly);
}

// Spreader ring: stands inside the lid just above the insert rim and stops the walls
// folding in while the lid is off the box. A rib across the middle braces the long walls.
sp_z0 = rim_top + 1; sp_h = 16;
sp_x = t_end - axis + .1; sp_yf = t - axis + .1;      // outer faces, .1 from the lid walls
module spreader() {
  y_back = Ly - sp_yf;
  difference() {
    translate([sp_x, sp_yf, sp_z0]) cube([Lx - 2 * sp_x, y_back - sp_yf, sp_h]);
    // hollow: ends 2.4, back 2.4, front 1.4 so the character card passes
    translate([sp_x + 2.4, sp_yf + 1.4, sp_z0 - 1]) cube([Lx - 2 * sp_x - 4.8, y_back - sp_yf - 3.8, sp_h + 2]);
  }
  // centre rib, up to the back wall; it stops short of the card at the front
  translate([Lx / 2 - 1, 6, sp_z0]) cube([2, y_back - 2.4 - 6 + .01, sp_h]);
  // friction beads, .1 proud of the walls
  for (x = [sp_x, Lx - sp_x]) translate([x, Ly / 2, sp_z0 + 2]) cylinder(r = .2, h = sp_h - 4, $fn = 12);
  for (y = [sp_yf, y_back]) for (x = [Lx * .3, Lx * .7]) translate([x, y, sp_z0 + 2]) cylinder(r = .2, h = sp_h - 4, $fn = 12);
}

module pc_card() translate([(Lx - 66) / 2, pc_y + .3, pc_floor]) cube([66, .6, card_h]);

module slider_at(y, right = false) {
  if (right) mx() translate([-axis, y, 0]) slider();
  else translate([-axis, y, 0]) slider();
}

// ---------------------------------------------------------------- layouts
module flat_slider() translate([0, 0, 4.2]) translate([57, 0, 0]) rotate([0, -90, 0]) slider();

if (part == "closed" || part == "exploded") {
  e = part == "exploded" ? 1 : 0;
  y = e ? park : lock;
  color("SteelBlue") base_folded();
  color("Gainsboro") translate([0, 0, 75 * e]) insert();
  translate([0, 0, 150 * e]) {
    color("LightSteelBlue") lid_folded();
    color("Orange") { translate([-15 * e, 0, 0]) slider_at(y); translate([15 * e, 0, 0]) slider_at(y, true); }
    color("Firebrick") flip() { clips_local(50 * e); strips_local(25 * e); }
  }
  color("Goldenrod") translate([0, 0, 110 * e]) risers_assembled();
}
else if (part == "open") {
  color("SteelBlue") base_folded();
  color("Gainsboro") insert();
  color("White") pc_card();
  color("Goldenrod") risers_assembled();
  // card stacks: front compartments full height, back ones standing on the risers
  for (c = [0, 1]) {
    k = c ? right_k : left_k;
    fd = gy(c, k) - cav;
    for (i = [0 : floor((fd - 3) / 1.4) - 1]) color("White")
      translate([col_x(c) + 1.2, cav + 1.5 + i * 1.4, floor_top]) cube([66, .6, card_h]);
    for (i = [0 : floor((back_len(c, k) - 3) / 1.4) - 1]) color("White")
      translate([col_x(c) + 1.2, gy(c, k) + g_w + 1.5 + i * 1.4, floor_top + riser_h]) cube([66, .6, card_h]);
  }
}
else if (part == "base_left") half(0, Hb) base_sheet();
else if (part == "base_right") half(1, Hb) base_sheet();
else if (part == "lid_left") half(0, Hl) lid_sheet();
else if (part == "lid_right") half(1, Hl) lid_sheet();
else if (part == "insert") translate([0, 0, -t - ins_fit]) insert();
else if (part == "spreader") translate([0, 0, -sp_z0]) spreader();
else if (part == "riser_left") divider_riser_print(0, left_k);
else if (part == "riser_right") divider_riser_print(1, right_k);
else if (part == "tab_divider") for (k = [0 : 2]) translate([k * (div_w + 5), 0, 0]) tab_divider(k);
else if (part == "clip") translate([0, 0, c_arm + c_fit]) clip();
else if (part == "wall_strip") translate([0, 0, strip_base + c_fit]) strip(Hl);
else if (part == "top_strip") translate([0, 0, strip_base + c_fit]) strip(Ly);
else if (part == "slider_left") flat_slider();
else if (part == "slider_right") mirror([0, 1, 0]) flat_slider();
// the same parts in assembled position, for the whole-box view of the live page
else if (part == "asm_base") base_folded();
else if (part == "asm_insert") insert();
else if (part == "asm_lid") lid_folded();
else if (part == "asm_clips") flip() clips_local();
else if (part == "asm_strips") flip() strips_local();
else if (part == "asm_sliders") { slider_at(lock); slider_at(lock, true); }
else if (part == "asm_spreader") spreader();
else if (part == "asm_risers") risers_assembled();

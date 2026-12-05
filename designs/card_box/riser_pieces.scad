// Card box: the pieces that change from player to player.
// Each column of the box insert holds one divider-and-riser piece: a divider wall
// that drops into the groove ladder, with a hollow riser behind it that lifts the
// back compartment 22 mm so those card names show over the front row. The tabbed
// dividers separate spells / weapons / features inside a compartment.
//
// Groove k puts the divider 6 + 3 k mm from the front of the insert (0 to 16). The
// left column's grooves are shifted half a step from the right column's.
// Everything prints flat as exported (PCTG, 0.2 mm layers, no supports).

/* [Piece] */
// Which piece to produce.
piece = "left_riser"; // [left_riser, right_riser, tab_dividers, assembled]

/* [Dividers] */
// Groove of the left column's divider (Action in front, Reaction behind).
left_k = 14; // [0:16]
// Groove of the right column's divider (Bonus in front, Other behind).
right_k = 4; // [0:16]

/* [Hidden] */
$fn = 48;

// ---- fixed by the box (see box_v2.scad) --------------------------------------
col_w = 68.6;             // compartment width
g_d = .8;                 // groove depth in the walls
d_t = 1.2;                // divider thickness
riser_h = 22;             // how much the back compartment is lifted
floor_top = 3.75;         // top of the insert floor
rim_top = 55;             // top of the insert
depth_use = 62;           // front and back compartment together
div_wall = 1.6;
plate_len = col_w + 2 * g_d - .3;
plate_h = rim_top - floor_top - .3;

// depth of the back compartment behind groove k of column c (0 left, 1 right)
function back_len(c, k) = depth_use + div_wall - 6 - 3 * k - 1.5 * c - 1.5 - .3;

// Printed on its front face: the plate lies flat, the riser walls stand up from it.
// x along the plate, y up the plate (the finger notch is at y = 0), z out of the bed.
module riser_piece(c, k) {
  L = back_len(c, k);
  bw = col_w - .4;
  difference() {
    cube([plate_len, plate_h, d_t]);
    // finger notch to lift it out
    translate([plate_len / 2, 0, -1]) cylinder(r = 9, h = d_t + 2);
  }
  // riser: three walls and a top, open at the bottom and the back
  translate([(plate_len - bw) / 2, plate_h - riser_h, d_t - .01]) difference() {
    cube([bw, riser_h, L + .01]);
    translate([1.6, 1.6, -.1]) cube([bw - 3.2, riser_h, L + 1]);
  }
}

// one tabbed divider, flat; the labels are 0.4 mm raised
div_w = 67.5; card_h = 93; tab_h = 8;
module tab_divider(k) {
  tw = div_w / 3;
  labels = ["SPELLS", "WEAPONS", "FEATURES"];
  linear_extrude(.8) {
    square([div_w, card_h]);
    translate([k * tw, card_h - 3]) offset(r = 2) translate([2, 2]) square([tw - 4, tab_h - 1]);
  }
  translate([(k + .5) * tw, card_h + tab_h / 2, .79]) linear_extrude(.4)
    text(labels[k], size = 2.6, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
}

// Both riser pieces where they stand in the box (for the whole-box view of the page).
cav = 5.95; centre_t = 2.4; g_w = 1.5;
function gy(c, k) = cav + 6 + 3 * k + c * 1.5;
module riser_assembled(c, k) {
  L = back_len(c, k);
  bw = col_w - .4;
  translate([c ? cav + col_w + centre_t - g_d + .15 : cav - g_d + .15, gy(c, k) + (g_w - d_t) / 2, floor_top]) {
    difference() {
      cube([plate_len, d_t, plate_h]);
      translate([plate_len / 2, -1, plate_h]) rotate([-90, 0, 0]) cylinder(r = 9, h = d_t + 2);
    }
    translate([(plate_len - bw) / 2, d_t - .01, 0]) difference() {
      cube([bw, L + .01, riser_h]);
      translate([1.6, -.1, -.01]) cube([bw - 3.2, L + 1, riser_h - 1.6]);
    }
  }
}

if (piece == "assembled") { riser_assembled(0, left_k); riser_assembled(1, right_k); }
else if (piece == "left_riser") riser_piece(0, left_k);
else if (piece == "right_riser") riser_piece(1, right_k);
else for (k = [0 : 2]) translate([k * (div_w + 5), 0, 0]) tab_divider(k);

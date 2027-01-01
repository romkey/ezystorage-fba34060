// Rack for four filament spools hanging side by side in an Ezy Storage 18 L
// IP67 bin (FBA34060), with thin separators between them.
//
//   feed_base    - half a base with an upright that holds a dowel; print two.
//                  The spools hang on the dowel and spin, to feed a printer
//   separator    - thin divider that stands in the base; print three
//   dowel_full   - printed dowel in one piece, for beds over 300 mm; print one
//   dowel_half   - half of the same dowel, for smaller beds; print two
//   dowel_pin    - joins the two dowel halves; print one
//
// Desiccant goes in the corner troughs from desiccant_holders.scad.
// Everything prints without supports. SPDX-License-Identifier: MIT

use <desiccant_holders.scad>

/* [What to render] */
part = "feed_layout"; // [feed_layout, feed_base, separator, dowel_full, dowel_half, dowel_pin]

/* [Bin interior, at the floor (its narrowest)] */
bin_length = 315;
bin_width = 220;
bin_height = 215;

/* [Spools] */
spool_d = 200;
// Your widest spool
spool_w = 67;
// Side-to-side play for each spool
spool_play = 2.4;
spool_bore = 52;

/* [Dowel] */
// 25.4 is a 1 inch dowel
dowel_d = 25.4;
dowel_clearance = 0.8;
// Two-piece printed dowel only: looseness of the pin that joins the halves
pin_clearance = 0.3;
// Height of the spools' centres above the bin floor
spool_z = 107;

/* [Separators] */
sep_t = 1.6;
// Added to the slots that hold the separators
sep_clearance = 0.4;

/* [Base] */
upright_t = 8;
// Material behind the end of the dowel
cheek = 2.5;
// Gap around the joint between the two halves
joint_clearance = 0.2;

/* [Hidden] */
$fn = 96;
eps = 0.01;
count = 4;
pitch = spool_w + spool_play + sep_t;
inner = count / 2 * pitch;          // inside face of each upright
outer = inner + upright_t;
rail_in = 44;                       // rails run along both sides of the floor
rail_out = 58;
rail_h = 10;
rail_y = (rail_in + rail_out) / 2;
slot_floor = 2;                     // left under the separator slots
tie_h = 2;                          // cross tie that passes under the spools
joint_x = 15;                       // keeps the joint away from the middle slot
// A spool hangs from the top of its bore, so the dowel sits above its centre
axis_z = spool_z + (spool_bore - dowel_d) / 2;
cradle_r = (dowel_d + dowel_clearance) / 2;
dowel_len = 2 * (outer - cheek) - 1.5;
// The printed dowel has a flat underneath, cut where its sides reach 45 degrees
flat_z = dowel_d / 2 * cos(45);
pin_w = 0.6 * dowel_d;              // across the flats of the octagon
pin_len = 120;
pin_up = 0.04 * dowel_d;            // off centre, for more material under it
sep_r = spool_d / 2 + 1;
sep_z = sep_r + 4;

// ---- Checks ---------------------------------------------------------------

assert(2 * outer <= bin_length - 10, "rack is too long: use narrower spools or less play");
assert(spool_z + spool_d / 2 <= bin_height - 5, "spools would touch the bin lid");
assert(spool_z - spool_d / 2 >= tie_h + 3, "spools would drag on the base");
assert(sep_z + sep_r <= bin_height - 5, "separators are too tall for the bin");
assert(2 * sep_r <= bin_width - 6, "separators are too wide for the bin");
assert(dowel_d >= 15 && dowel_d <= spool_bore - 8, "dowel does not suit the spool bore");
assert(sep_t >= 1.2 && sep_t <= 4, "sep_t must be 1.2 to 4 mm");
assert(cheek >= 1.2 && upright_t - cheek >= 4, "dowel needs at least 4 mm of support");

echo(dowel_length = dowel_len, dowel_height = axis_z, pitch = pitch,
     total_length = 2 * outer);

// ---- Base -----------------------------------------------------------------

module slab(z, h) {
    translate([0, 0, z]) linear_extrude(height = h) children();
}

// Jigsaw tab that points towards -x from the origin
module tab(grow = 0) {
    offset(delta = grow) {
        translate([-4, -2.5]) square([4 + eps, 5]);
        translate([-6, 0]) circle(r = 4, $fn = 48);
    }
}

// Both halves are the same part. One rail runs past the middle and ends in a
// tab, the other stops short with a socket, so a half turned round fits.
module rails() {
    translate([-joint_x, rail_in]) square([joint_x + outer, rail_out - rail_in]);
    translate([-joint_x, rail_y]) tab();
    difference() {
        translate([joint_x + joint_clearance, -rail_out])
            square([outer - joint_x - joint_clearance, rail_out - rail_in]);
        translate([joint_x, -rail_y]) mirror([1, 0]) tab(joint_clearance);
    }
}

module sep_slots() {
    w = sep_t + sep_clearance;
    for (i = [0:count / 2 - 1])
        translate([i * pitch - w / 2, -rail_out - 1]) square([w, 2 * rail_out + 2]);
}

// The part that lies on the bin floor
module floor_frame() {
    slab(0, slot_floor) rails();
    slab(slot_floor - eps, rail_h - slot_floor + eps) difference() {
        rails();
        sep_slots();
    }
    // Low cross ties: one under the middle of a spool, one under the upright
    slab(0, tie_h) translate([pitch / 2 - 6, -rail_y]) square([12, 2 * rail_y]);
    slab(0, tie_h) translate([inner, -rail_y]) square([upright_t, 2 * rail_y]);
}

// Upright seen from the end of the bin: x is across it, y is up
module upright_2d() {
    top = axis_z + dowel_d / 2;
    half = cradle_r + 8;
    difference() {
        polygon([[-rail_out, 0], [rail_out, 0], [rail_out, rail_h],
                 [half, axis_z - cradle_r - 8], [half, top], [-half, top],
                 [-half, axis_z - cradle_r - 8], [-rail_out, rail_h]]);
        // Window for airflow, steep enough to print without support
        polygon([[-36, rail_h], [36, rail_h], [0, axis_z - cradle_r - 14]]);
    }
}

// Open at the top, so the dowel drops in
module cradle_2d() {
    translate([0, axis_z]) {
        circle(r = cradle_r);
        translate([-cradle_r, 0]) square([2 * cradle_r, dowel_d]);
        // Funnel at the mouth
        polygon([[-cradle_r, dowel_d / 2 - 5], [cradle_r, dowel_d / 2 - 5],
                 [cradle_r + 6, dowel_d / 2 + 1], [-cradle_r - 6, dowel_d / 2 + 1]]);
    }
}

// Stands a 2D end view up in the bin, from x to x + t
module stand(x, t) {
    translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = t) children();
}

module feed_base() {
    floor_frame();
    stand(outer - cheek, cheek) upright_2d();
    stand(inner, upright_t - cheek + eps) difference() {
        upright_2d();
        cradle_2d();
    }
}

// ---- Separator ------------------------------------------------------------

// Bar with round ends
module bar(a, b, w) {
    hull() {
        translate(a) circle(d = w);
        translate(b) circle(d = w);
    }
}

// Seen from the end of the bin. The ring reaches just past the spool flanges,
// so a loose loop of filament cannot drop between two spools.
module separator_2d() {
    gap = dowel_d / 2 + 2;          // never touches or carries the dowel
    side = gap + 5;
    low = axis_z - gap;
    difference() {
        union() {
            translate([0, sep_z]) difference() {
                circle(r = sep_r, $fn = 180);
                circle(r = sep_r - 10, $fn = 180);
            }
            intersection() {
                translate([0, sep_z]) circle(r = sep_r, $fn = 180);
                union() {
                    // Guides on both sides of the dowel opening
                    translate([-side, low - 10]) square([2 * side, bin_height]);
                    for (s = [-1, 1]) {
                        bar([s * side, low], [s * (sep_r - 5), sep_z], 10);
                        bar([s * (side - 5), low - 4], [s * rail_y, 24], 10);
                    }
                }
            }
            // Feet that stand in the base
            for (s = [-1, 1])
                translate([s * rail_y - 6, slot_floor + 0.4]) square([12, 24]);
        }
        translate([-gap, low]) square([2 * gap, bin_height]);
        // Funnel at the top
        translate([0, sep_z + sep_r])
            polygon([[-gap, -14], [gap, -14], [gap + 9, 1], [-gap - 9, 1]]);
    }
}

module separator() {
    linear_extrude(height = sep_t) separator_2d();
}

// ---- Printed dowel --------------------------------------------------------

// Octagon standing on a flat, so neither the pin nor its hole needs support
module octagon(w) {
    rotate(22.5) circle(d = w / cos(22.5), $fn = 8);
}

module dowel_2d() {
    intersection() {
        circle(d = dowel_d);
        translate([-dowel_d, -flat_z]) square(2 * dowel_d);
    }
}

// Both versions lie along x and are printed lying down, so that the layers run
// along the dowel and the spools cannot snap it between them.
module dowel_full() {
    translate([0, 0, flat_z]) stand(-dowel_len / 2, dowel_len) dowel_2d();
}

// The joint is at x = 0
module dowel_half() {
    translate([0, 0, flat_z]) difference() {
        stand(0, dowel_len / 2) dowel_2d();
        stand(-1, pin_len / 2 + 2)
            translate([0, pin_up]) octagon(pin_w + pin_clearance);
    }
}

module dowel_pin() {
    translate([0, 0, pin_w / 2]) hull() {
        stand(-pin_len / 2 + 1, pin_len - 2) octagon(pin_w);
        stand(-pin_len / 2, pin_len) octagon(pin_w - 2);
    }
}

// Put together, with the dowel's axis on the x axis
module printed_pin() {
    translate([0, 0, pin_up - pin_w / 2]) dowel_pin();
}

module printed_halves() {
    translate([0, 0, -flat_z]) pair() dowel_half();
}

// Resting in the cradles on the two edges of its flat. The halves and pin
// together have the same outline as the dowel in one piece.
module printed_dowel() {
    translate([0, 0, axis_z - sqrt(pow(cradle_r, 2) - pow(flat_z, 2))]) dowel_full();
}

// ---- Layout preview -------------------------------------------------------

module spool(x, z) {
    stand_x = x - spool_w / 2;
    color("#e9ecef") for (dx = [0, spool_w - 4])
        stand(stand_x + dx, 4) translate([0, z]) difference() {
            circle(d = spool_d);
            circle(d = spool_bore);
        }
    color("#577590") stand(stand_x + 4, spool_w - 8) translate([0, z]) difference() {
        circle(d = spool_d - 30);
        circle(d = spool_bore);
    }
}

module spools(z) {
    for (i = [0:count - 1]) spool((i - (count - 1) / 2) * pitch, z);
}

module separators() {
    for (i = [-1:1]) stand(i * pitch - sep_t / 2, sep_t) separator_2d();
}

module dowel() {
    translate([-dowel_len / 2, 0, axis_z - dowel_clearance / 2]) rotate([0, 90, 0])
        cylinder(d = dowel_d, h = dowel_len);
}

// Two closed troughs along each side
module troughs() {
    length = 124;
    for (r = [0, 180]) rotate(r) for (i = [-1, 0])
        translate([i * length, 0, 0]) rotate([90, 0, 90]) closed("corner", length - 2);
}

module bin_floor() {
    color("#ced4da") translate([-bin_length / 2, -bin_width / 2]) {
        slab(-2, 2) square([bin_length, bin_width]);
        slab(-2, 14) difference() {
            offset(delta = 2) square([bin_length, bin_width]);
            square([bin_length, bin_width]);
        }
    }
}

module pair() {
    for (r = [0, 180]) rotate(r) children();
}

module layout() {
    bin_floor();
    color("#f4a259") pair() feed_base();
    color("#8ecae6") separators();
    troughs();
    color("#d4a373") dowel();
    // Leave the front spools out so the rack can be seen
    for (i = [0, 1]) spool((i - (count - 1) / 2) * pitch, spool_z);
}

if (part == "feed_base") feed_base();
else if (part == "separator") separator();
else if (part == "dowel_full") dowel_full();
else if (part == "dowel_half") dowel_half();
else if (part == "dowel_pin") dowel_pin();
else if (part == "feed_layout") layout();
else assert(false, str("unknown part: ", part));

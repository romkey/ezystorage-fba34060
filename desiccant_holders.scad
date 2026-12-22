// Desiccant holders for filament stored in an Ezy Storage 18 L IP67 bin
// (FBA34060).
//
// Spools lying flat, in one stack against one end of the bin:
//   arc    - curved cassette that stands in the pocket beside the stack
//   hub    - round canister that drops into the spools' centre holes
// Spools standing up, side by side:
//   corner - trough that lies along the floor in the corner under the spools
//            (see spool_rack.scad for the matching rack and separators)
//
// Everything prints without supports. SPDX-License-Identifier: MIT

/* [What to render] */
part = "layout"; // [layout, arc_body, arc_lid, hub_body, hub_lid, corner_body, corner_lid]

/* [Bin interior, at the floor (its narrowest)] */
bin_length = 315;
bin_width = 220;
bin_height = 215;

/* [Spools] */
spool_d = 200;
spool_w = 67;
spool_bore = 52;
spool_count = 3;

/* [Desiccant] */
// Must be smaller than your smallest bead
slot = 1.6;

/* [Arc cassette] */
arc_height = 95;
// Air gap between the spools and the cassette
arc_gap = 4;
// Outside thickness, front to back
arc_depth = 28;
// Degrees of the spool it wraps around
arc_span = 100;

/* [Hub canister] */
hub_d = 46;
hub_height = 62;

/* [Corner trough] */
// Body length. Two closed troughs lie end to end on each side of the bin
corner_length = 122;
// Height of the trough against the bin wall
corner_height = 48;
// Distance from the bin's centre line to the trough's inner edge
corner_inner = 61;
// Air gap to spools that stand on the floor
corner_gap = 3;
// Rounding of the edge that sits where the bin's wall meets its floor
corner_round = 12;

/* [Construction] */
wall = 1.6;
rib = 1.6;
floor_t = 1.6;
lid_t = 2;
// Gap between lid skirt and body, per side. Raise it if the lid is too tight
lid_clearance = 0.2;
// How far the snap ridge sticks out. Lower it if the lid is too hard to open
snap = 0.5;

/* [Hidden] */
$fn = 96;
eps = 0.01;
ring = 2;           // solid ring between rows of slots
row_target = 15;    // approximate slot length
band = 8;           // solid band at the rim, where the lid snaps in
skirt_h = 5.5;
skirt_t = 1.6;
ridge_h = 1.6;
ridge_z = 3.6;      // centre of the ridge, measured from the lid plate
notch_w = 12;       // pry notch at the rim
notch_h = 1.4;
r_in = spool_d / 2 + arc_gap;
r_out = r_in + arc_depth;
arc_webs = [-arc_span / 6, arc_span / 6];
arc_width = arc_span < 180 ? 2 * r_out * sin(arc_span / 2) : 2 * r_out;

corner_r = spool_d / 2 + corner_gap;     // curve, centred on a spool on the floor
corner_outer = bin_width / 2 - 3;
corner_axis = [0, spool_d / 2];
corner_top = sqrt(pow(corner_r, 2) - pow(spool_d / 2 - corner_height, 2));

// ---- Checks ---------------------------------------------------------------

assert(slot >= 0.8 && slot <= 4, "slot must be between 0.8 and 4 mm");
assert(rib >= 0.8 && wall >= 1.2, "rib or wall is too thin to print");
assert(snap >= 0 && snap < wall - 0.8, "snap groove would cut through the wall");
assert(arc_span >= 40 && arc_span <= 120, "arc_span must be 40 to 120 degrees");
assert(arc_depth >= 16, "arc_depth leaves no room for desiccant");
assert(arc_width <= bin_width - 6, "arc cassette is too wide for the bin");
assert(spool_d + arc_gap + arc_depth <= bin_length - 5,
       "arc cassette does not fit beside the spools");
assert(arc_height + lid_t <= bin_height - 5 && arc_height >= 40,
       "arc_height must be at least 40 and fit under the bin lid");
assert(hub_d <= spool_bore - 2 && hub_d >= 25,
       "hub canister does not fit the spool bore");
assert(hub_height >= 30, "hub_height is too short");
assert(2 * (corner_length + lid_t) <= bin_length - 60,
       "two corner troughs would hit the bin's rounded corners");
assert(corner_height >= 35 && corner_outer - corner_top >= 14,
       "corner_height leaves the top of the trough too narrow");
assert(corner_inner >= 50 && corner_inner <= 70, "corner_inner must be 50 to 70 mm");
assert(spool_count * spool_w <= bin_height, "spool stack is too tall for the bin");

// ---- 2D profiles ----------------------------------------------------------

module sector(r1, r2, span) {
    n = 72;
    polygon(concat(
        [for (i = [0:n]) let (a = -span / 2 + span * i / n) r2 * [cos(a), sin(a)]],
        [for (i = [n:-1:0]) let (a = -span / 2 + span * i / n) r1 * [cos(a), sin(a)]]));
}

// Cross-section of the trough: x is the distance from the bin's centre line,
// y is the height above the bin floor
module corner_section() {
    difference() {
        translate([corner_inner, 0])
            square([corner_outer - corner_inner, corner_height]);
        translate(corner_axis) circle(r = corner_r, $fn = 240);
        translate([corner_outer - corner_round, 0]) difference() {
            translate([0, -1]) square(corner_round + 1);
            translate([0, corner_round]) circle(r = corner_round);
        }
    }
}

// Outer outline, optionally shrunk by `inset`
module outline(kind, inset = 0) {
    offset(delta = -inset)
        if (kind == "arc")
            offset(r = 5, $fn = 32) offset(delta = -5) sector(r_in, r_out, arc_span);
        else if (kind == "corner")
            offset(r = 2.5, $fn = 32) offset(delta = -2.5) corner_section();
        else
            circle(d = hub_d);
}

module shell(kind, t = wall) {
    difference() {
        outline(kind);
        outline(kind, t);
    }
}

// Evenly spaced radial cuts through the wall between radii r and r + wall
module wall_slots(r, span, skip = []) {
    full = span >= 360;
    count = floor(span * PI / 180 * r / (slot + rib));
    step = span / count;
    for (i = [0:count - 1]) {
        a = -span / 2 + (i + 0.5) * step;
        margin = (slot / 2 + wall / 2 + 0.8) / r * 180 / PI;
        blocked = [for (s = skip) if (abs(a - s) < margin) 1];
        if (full || len(blocked) == 0)
            rotate(a) translate([r - 0.5, -slot / 2]) square([wall + 1, slot]);
    }
}

// Evenly spaced cuts through a straight wall that runs along +x from the
// origin, with its thickness towards +y
module straight_slots(length) {
    count = floor((length + rib) / (slot + rib));
    for (i = [0:count - 1])
        translate([(length - count * (slot + rib) + rib) / 2 + i * (slot + rib), -0.5])
            square([slot, wall + 1]);
}

// Every face except the one lying on the bin floor
module corner_slots() {
    low = asin((sqrt(pow(corner_r, 2) - pow(corner_inner, 2))) / corner_r);
    high = asin((spool_d / 2 - corner_height) / corner_r);
    margin = 5 / corner_r * 180 / PI;
    translate(corner_axis) rotate(-(low + high) / 2)
        wall_slots(corner_r, low - high - 2 * margin);
    translate([corner_top + 4, corner_height - wall])
        straight_slots(corner_outer - corner_top - 8);
    translate([corner_outer, corner_round + 1]) rotate(90)
        straight_slots(corner_height - corner_round - 5);
    inner_top = spool_d / 2 - sqrt(pow(corner_r, 2) - pow(corner_inner, 2));
    translate([corner_inner + wall, 4]) rotate(90) straight_slots(inner_top - 7);
}

module slots(kind) {
    if (kind == "arc") {
        // Stop short of the rounded ends, which stay solid
        usable = arc_span - 2 * 8 / r_in * 180 / PI;
        wall_slots(r_in, usable, arc_webs);
        wall_slots(r_out - wall, usable, arc_webs);
    } else if (kind == "corner") {
        corner_slots();
    } else {
        wall_slots(hub_d / 2 - wall, 360);
    }
}

// Webs tie the two long walls together so they cannot bulge
module webs(kind) {
    if (kind == "arc")
        for (a = arc_webs)
            rotate(a) translate([r_in + wall / 2, -wall / 2])
                square([arc_depth - wall, wall]);
}

module pry_notches(kind) {
    if (kind == "arc")
        for (s = [-1, 1])
            rotate(s * arc_span / 2)
                translate([(r_in + r_out) / 2, 0])
                    square([notch_w, 2 * wall + 1], center = true);
    else if (kind == "corner")
        translate([(corner_top + corner_outer) / 2, corner_height])
            square([notch_w - 2, 2 * wall + 1], center = true);
    else
        translate([hub_d / 2, 0]) square([2 * wall + 1, notch_w], center = true);
}

module lid_slots(kind) {
    edge = wall + lid_clearance + skirt_t + 1.2;
    intersection() {
        outline(kind, edge);
        if (kind == "arc") {
            mid = (r_in + r_out) / 2;
            count = floor(arc_span * PI / 180 * mid / (slot + rib));
            difference() {
                for (i = [0:count - 1])
                    rotate(-arc_span / 2 + (i + 0.5) * arc_span / count)
                        translate([r_in, -slot / 2]) square([arc_depth, slot]);
                sector(mid - ring / 2, mid + ring / 2, arc_span);
            }
        } else if (kind == "corner") {
            difference() {
                for (y = [0:slot + rib:corner_height])
                    translate([corner_inner, y])
                        square([corner_outer - corner_inner, slot]);
                translate([corner_top - 2, 0]) square([ring, corner_height]);
            }
        } else {
            n = ceil(hub_d / 2 / (slot + rib));
            difference() {
                for (i = [-n:n])
                    translate([i * (slot + rib) - slot / 2, -hub_d / 2])
                        square([slot, hub_d]);
                square([hub_d, ring], center = true);
            }
        }
    }
}

// Gaps that divide the skirt into springy fingers
module skirt_gaps(kind) {
    if (kind == "arc") {
        for (a = [-3:3])
            rotate(a * arc_span / 7) translate([r_in - 1, -1.5])
                square([arc_depth + 2, 3]);
    } else if (kind == "corner") {
        translate([corner_top - 1, 16]) for (a = [15:60:179])
            rotate(a) square([200, 3], center = true);
    } else {
        for (a = [0:60:179])
            rotate(a) square([hub_d, 3], center = true);
    }
}

// ---- 3D parts -------------------------------------------------------------

module slab(z, h) {
    translate([0, 0, z]) linear_extrude(height = h) children();
}

// Built from flat slabs, so every slot is a fast 2D cut
module body(kind, height) {
    mesh_h = height - floor_t - band;
    rows = max(1, round(mesh_h / (row_target + ring)));
    pitch = mesh_h / rows;
    ridge_at = height - ridge_z;

    slab(0, floor_t) outline(kind);
    for (i = [0:rows - 1]) {
        z = floor_t + i * pitch;
        slab(z - eps, ring + 2 * eps) shell(kind);
        slab(z + ring, pitch - ring) difference() {
            shell(kind);
            slots(kind);
        }
    }
    if (kind == "arc")
        slab(floor_t - eps, mesh_h + 2 * eps) webs(kind);

    // Rim band with a stepped groove for the lid's ridge
    q = ridge_h / 4;
    slab(height - band - eps, band - ridge_z - 2 * q + 2 * eps) shell(kind);
    slab(ridge_at - 2 * q, q + eps) shell(kind, wall - snap / 2);
    slab(ridge_at - q, 2 * q) shell(kind, wall - snap);
    slab(ridge_at + q - eps, q + eps) shell(kind, wall - snap / 2);
    slab(ridge_at + 2 * q - eps, ridge_z - 2 * q - notch_h + 2 * eps) shell(kind);
    slab(height - notch_h, notch_h) difference() {
        shell(kind);
        pry_notches(kind);
    }
}

// Printed as shown, plate on the bed
module lid(kind) {
    gap = wall + lid_clearance;
    q = ridge_h / 4 - 0.05;
    slab(0, lid_t) difference() {
        outline(kind);
        lid_slots(kind);
    }
    difference() {
        union() {
            slab(lid_t - eps, skirt_h + eps) skirt(kind, gap);
            slab(lid_t + ridge_z - 2 * q, 4 * q) skirt(kind, gap - snap / 2);
            slab(lid_t + ridge_z - q, 2 * q) skirt(kind, gap - snap);
        }
        slab(lid_t, skirt_h + 1) skirt_gaps(kind);
    }
}

module skirt(kind, inset) {
    difference() {
        outline(kind, inset);
        outline(kind, wall + lid_clearance + skirt_t);
    }
}

module closed(kind, height) {
    color("#2a9d8f") body(kind, height);
    color("#8ecae6") translate([0, 0, height + lid_t]) mirror([0, 0, 1]) lid(kind);
}

// ---- Layout preview -------------------------------------------------------

module spool() {
    color("#e9ecef") for (z = [0, spool_w - 4]) slab(z, 4) difference() {
        circle(d = spool_d);
        circle(d = spool_bore);
    }
    color("#577590") slab(4, spool_w - 8) difference() {
        circle(d = spool_d - 16);
        circle(d = spool_bore);
    }
}

module layout() {
    centre = [spool_d / 2 + 2, bin_width / 2, 0];
    // Bin floor, plus a low wall for scale
    color("#ced4da") {
        slab(-2, 2) square([bin_length, bin_width]);
        slab(-2, 14) difference() {
            offset(delta = 2) square([bin_length, bin_width]);
            square([bin_length, bin_width]);
        }
    }
    translate(centre) {
        for (i = [0:spool_count - 1]) translate([0, 0, i * spool_w]) {
            spool();
        }
        hubs = min(spool_count, floor(spool_count * spool_w / (hub_height + lid_t)));
        for (i = [0:hubs - 1])
            translate([0, 0, i * (hub_height + lid_t)]) closed("hub", hub_height);
        closed("arc", arc_height);
    }
}

// ---- Capacity report ------------------------------------------------------

arc_ml = ((pow(r_out - wall, 2) - pow(r_in + wall, 2)) * PI * arc_span / 360
          - len(arc_webs) * wall * (arc_depth - 2 * wall))
         * (arc_height - floor_t - skirt_h) / 1000;
hub_ml = PI * pow(hub_d / 2 - wall, 2) * (hub_height - floor_t - skirt_h) / 1000;
echo(arc_ml = round(arc_ml), arc_width = arc_width, hub_ml = round(hub_ml));

if (part == "arc_body") body("arc", arc_height);
else if (part == "arc_lid") lid("arc");
else if (part == "hub_body") body("hub", hub_height);
else if (part == "hub_lid") lid("hub");
else if (part == "corner_body") body("corner", corner_length);
else if (part == "corner_lid") lid("corner");
else if (part == "layout") layout();
else assert(false, str("unknown part: ", part));

// Overlap between parts that must not touch. Every numbered case has to come
// out empty, except case 0, which proves that the test can find a collision.
use <../desiccant_holders.scad>
use <../spool_rack.scad>

// `use` does not bring $fn along. Match the models, or coarse circles overlap.
$fn = 96;

case = 0;
hanging = 107;      // spool centres on the dowel (spool_z)
low = 104;          // the same with a large 58 mm bore
standing = 100.05;  // spools standing on the bin floor

// A lid rests on the rim. Older OpenSCAD reports that contact as a flat,
// zero-volume overlap, so hold the lid 0.01 mm off.
module fitted_lid(kind, height) {
    translate([0, 0, height + 2.01]) mirror([0, 0, 1]) lid(kind);
}

if (case == 0) intersection() { pair() feed_base(); spools(90); }
if (case == 1) intersection() { pair() feed_base(); separators(); }
if (case == 2) intersection() { pair() feed_base(); troughs(); }
if (case == 3) intersection() { feed_base(); rotate(180) feed_base(); }
if (case == 4) intersection() { separators(); troughs(); }
// The dowel rests on its cradles, so it is held 0.01 mm off, like the lids
if (case == 5) intersection() {
    union() { pair() feed_base(); separators(); }
    translate([0, 0, 0.01]) dowel();
}
if (case == 6) intersection() { union() { pair() feed_base(); separators(); } spools(hanging); }
if (case == 7) intersection() { union() { pair() feed_base(); separators(); } spools(low); }
if (case == 8) intersection() { union() { pair() feed_base(); separators(); } spools(standing); }
if (case == 9) intersection() { union() { pair() storage_base(); separators(); } spools(standing); }
if (case == 10) intersection() { troughs(); spools(low); }
if (case == 11) intersection() { troughs(); spools(standing); }
if (case == 12) intersection() { body("arc", 95); fitted_lid("arc", 95); }
if (case == 13) intersection() { body("hub", 62); fitted_lid("hub", 62); }
if (case == 14) intersection() { body("corner", 122); fitted_lid("corner", 122); }

# Desiccant holders for Ezy Storage 18 L filament bins

[![CI](https://github.com/romkey/ezystorage-fba34060/actions/workflows/ci.yml/badge.svg)](https://github.com/romkey/ezystorage-fba34060/actions/workflows/ci.yml)
[![Build](https://github.com/romkey/ezystorage-fba34060/actions/workflows/build.yml/badge.svg)](https://github.com/romkey/ezystorage-fba34060/actions/workflows/build.yml)
[![OpenSCAD](https://img.shields.io/badge/OpenSCAD-parametric-f9d72c?logo=openscad&logoColor=black)](https://openscad.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-2b6cb0.svg)](LICENSE)

Refillable, high-airflow desiccant holders for 3D printer filament stored flat
in an [Ezy Storage 18 L / 19 qt IP67 bin](https://www.walmart.com/ip/6-PACK-EZY-STORAGE-WATERPROOF-4-7Gal-19Qt-18L-STORAGE-BOX-IP67/15923364648)
(model FBA34060). No supports, screws or glue.

![Three spools, the arc cassette and hub canisters on the bin floor](images/layout.png)

## The holders

**Arc cassette.** Stands in the empty pocket beside the spools and curves
around them. The desiccant is a thin 25 mm layer with slots on both sides and
on top, and there is open air behind it. This is the one to print first.

**Hub canister.** Drops into the spools' centre holes, which are otherwise
wasted space. Air moves slowly in there, so treat it as an extra.

| Part | STL | 3MF | Size (mm) | Holds, approx. |
| --- | --- | --- | --- | --- |
| Arc cassette | [STL](stl/arc_body.stl) | [3MF](3mf/arc_body.3mf) | 198 × 63 × 95 | 440 mL, 310 g |
| Arc cassette, tall | [STL](stl/arc_body_tall.stl) | [3MF](3mf/arc_body_tall.3mf) | 198 × 63 × 190 | 920 mL, 640 g |
| Arc lid (fits both) | [STL](stl/arc_lid.stl) | [3MF](3mf/arc_lid.3mf) | 198 × 63 × 7.5 | |
| Hub canister | [STL](stl/hub_body.stl) | [3MF](3mf/hub_body.3mf) | 46 dia. × 62 | 80 mL, 55 g |
| Hub lid | [STL](stl/hub_lid.stl) | [3MF](3mf/hub_lid.3mf) | 46 dia. × 7.5 | |

Weights assume silica gel at about 0.7 g/mL. Closed holders are 2 mm taller
than the body.

| Arc cassette | Arc lid | Hub canister |
| --- | --- | --- |
| ![Arc cassette](images/arc_body.png) | ![Arc lid](images/arc_lid.png) | ![Hub canister](images/hub_body.png) |

## Bin dimensions

| | Length | Width | Height | Source |
| --- | --- | --- | --- | --- |
| Outside | 382 | 288 | 243 | Published; US and Australian listings agree |
| **Inside** | **315** | **220** | **215** | [Officeworks](https://www.officeworks.com.au/shop/officeworks/p/ezy-storage-18l-waterproof-ip67-storage-container-ezywr18l), same tub sold as EZYWR18L |
| Inside width near the floor | | ~227 | | Estimated from the maker's end-on photo |
| Inside width near the rim | | ~245 | | Estimated from the maker's end-on photo |

All in mm. The walls taper, so the published inside figures appear to describe
the narrow end, at the floor. The designs use those smaller numbers.
**Nobody has checked them against a real FBA34060 with a ruler yet**, so
measure yours before a long print.

One stack of three 200 mm spools fits, up to about 71 mm wide each. Push the
stack against one end and a pocket about 115 mm deep is left at the other.

## Printing

- Print in the orientation supplied: bodies upright, lids with the skirt up.
- 0.4 mm nozzle, 0.2 mm layers, no supports. Walls are 1.6 mm, so infill
  hardly matters.
- PETG or PLA both work. Take the desiccant out before drying it in an oven.
- Print a hub canister and lid first. It is small and uses the same snap fit
  as the cassette. If the lid is too tight, raise `lid_clearance`; if it is
  too hard to open, lower `snap`.
- The slots are 1.6 mm wide. **Use beads of 2 mm or larger**, or reduce `slot`.

## Using them

1. Fill to just below the solid band at the rim. The cassette has three
   compartments, so fill each one.
2. Press the lid down until it clicks. To open it, twist a coin or flat
   screwdriver in the notch at the rim.
3. Stack the spools against one end, then stand the cassette in the pocket
   with its curve around them.
4. Add indicating beads or a small hygrometer so you know when to recharge.

Desiccant keeps dry filament dry. It will not quickly dry filament that is
already wet, so dry that first.

## Customizing

Open [`desiccant_holders.scad`](desiccant_holders.scad) in OpenSCAD and use the
Customizer.

| Parameter | Default | Meaning |
| --- | --- | --- |
| `arc_height` | 95 | Cassette body height; the tall version uses 190 |
| `arc_span` | 100 | Degrees of wrap. Use about 80 for a 180 mm printer bed |
| `arc_depth` | 28 | Cassette thickness |
| `spool_d` | 200 | Spool diameter, which sets the curve |
| `hub_d`, `spool_bore` | 46, 52 | Canister diameter and the hole it must fit |
| `slot` | 1.6 | Slot width; keep it below your smallest bead |
| `lid_clearance`, `snap` | 0.2, 0.5 | Lid fit |
| `bin_length`, `bin_width`, `bin_height` | 315, 220, 215 | Bin interior |

Sizes that cannot fit the bin stop the render with a message.

## Building

```sh
make          # STL, 3MF and preview images
make check    # validate the meshes
make test     # confirm impossible parameters are rejected
```

Recent OpenSCAD versions are much faster with
`make -j4 OPENSCAD_FLAGS=--backend=manifold`.

GitHub Actions validates the committed models (CI), and renders everything
from source and compares it with them (Build).

## License

[MIT](LICENSE)

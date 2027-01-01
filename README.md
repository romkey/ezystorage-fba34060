# Filament storage for Ezy Storage 18 L bins

[![CI](https://github.com/romkey/ezystorage-fba34060/actions/workflows/ci.yml/badge.svg)](https://github.com/romkey/ezystorage-fba34060/actions/workflows/ci.yml)
[![Build](https://github.com/romkey/ezystorage-fba34060/actions/workflows/build.yml/badge.svg)](https://github.com/romkey/ezystorage-fba34060/actions/workflows/build.yml)
[![OpenSCAD](https://img.shields.io/badge/OpenSCAD-parametric-f9d72c?logo=openscad&logoColor=black)](https://openscad.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-2b6cb0.svg)](LICENSE)

Refillable, high-airflow desiccant holders and a spool rack for keeping 3D
printer filament in an
[Ezy Storage 18 L / 19 qt IP67 bin](https://www.walmart.com/ip/6-PACK-EZY-STORAGE-WATERPROOF-4-7Gal-19Qt-18L-STORAGE-BOX-IP67/15923364648)
(model FBA34060). No supports, screws or glue.

| Setup | Spools | What to print |
| --- | --- | --- |
| [Feed from the bin](#feed-from-the-bin) | 4, hanging on a dowel | 2 feed bases, 3 separators, 4 corner troughs with lids; a [dowel](#the-dowel), bought or printed |
| [Flat storage](#flat-storage) | 3, stacked | 1 arc cassette with lid, hub canisters if you like |

## Feed from the bin

![Feed rack with two of its four spools left out](images/feed_layout.png)

Four spools hang by their centre holes on one fixed dowel and spin on it.
Nothing supports or rolls against the rims, which suits cardboard spools. The
front two are left out of the picture so the rack can be seen.

- **Feed base.** Two identical halves lock together like a jigsaw. Each has an
  upright with an open cradle for the dowel.
- **Separators.** 1.6 mm thick, standing in slots in the base. They reach just
  past the spool flanges, so loose loops cannot drop between spools. They do
  not touch the dowel or turn with it, and they are open at the top, so the
  loaded dowel drops straight in.
- **Corner troughs.** Desiccant lies along the floor in the corners under the
  spools. About 160 mL (110 g) each, 450 g for all four.

### The dowel

Use one of these:

- **Wood.** A 1 inch (25.4 mm) dowel cut to 293 mm (11 9/16 in). The cradle
  takes up to 26.2 mm; for another size, change `dowel_d`.
- **Printed in one piece.** The stronger and simpler choice, if the 294 mm
  dowel fits your bed, as it should on a Prusa XL or Bambu Lab H3C.
- **Printed in two pieces.** Two dowel halves and one dowel pin. Push the
  pin into one half as far as it goes, then push the other half on until the
  two meet. No glue is needed: the uprights stop the halves from sliding apart.

Set a printed dowel in the cradles with its flat side down.

### Assembly

1. Turn one base half around and press the two halves together. Lower the base
   into the bin.
2. Fill the four troughs, snap on the lids and lay two end to end along each
   side, solid face down.
3. Stand the separators in the slots, opening upwards.
4. Slide the four spools onto the dowel, spread them out to match the gaps and
   lower the dowel into the cradles. Four full spools weigh about 5 kg, so hold
   both ends.

### Getting the filament out

The bin needs one outlet per spool. A PC4-M10 fitting with PTFE tube is the
usual choice. Spool centres are 35.5 mm and 106.5 mm either side of the middle
of the long wall. Fit the outlets high on the wall, and check that they clear
the latches and lid before drilling. **Drilling ends the IP67 rating**, and air
will get in slowly through the tubes, so plug any that are not in use.

## Flat storage

![Three spools, the arc cassette and hub canisters on the bin floor](images/layout.png)

- **Arc cassette.** Stands in the empty pocket beside the stack and curves
  around it. The desiccant is a thin 25 mm layer with slots on both sides and
  on top. Put the stack against one end of the bin first.
- **Hub canister.** Drops into the spools' centre holes. Air moves slowly in
  there, so treat it as an extra.

## Files

| Part | STL | 3MF | Size (mm) | Holds, approx. |
| --- | --- | --- | --- | --- |
| Feed base, half | [STL](stl/feed_base.stl) | [3MF](3mf/feed_base.3mf) | 175 × 116 × 133 | |
| Separator | [STL](stl/separator.stl) | [3MF](3mf/separator.3mf) | 202 × 201 × 1.6 | |
| Dowel, one piece | [STL](stl/dowel_full.stl) | [3MF](3mf/dowel_full.3mf) | 294 × 25 × 22 | |
| Dowel half | [STL](stl/dowel_half.stl) | [3MF](3mf/dowel_half.3mf) | 147 × 25 × 22 | |
| Dowel pin | [STL](stl/dowel_pin.stl) | [3MF](3mf/dowel_pin.3mf) | 120 × 15 × 15 | |
| Corner trough | [STL](stl/corner_body.stl) | [3MF](3mf/corner_body.3mf) | 46 × 48 × 122 | 160 mL, 110 g |
| Corner lid | [STL](stl/corner_lid.stl) | [3MF](3mf/corner_lid.3mf) | 46 × 48 × 7.5 | |
| Arc cassette | [STL](stl/arc_body.stl) | [3MF](3mf/arc_body.3mf) | 198 × 63 × 95 | 440 mL, 310 g |
| Arc cassette, tall | [STL](stl/arc_body_tall.stl) | [3MF](3mf/arc_body_tall.3mf) | 198 × 63 × 190 | 920 mL, 640 g |
| Arc lid (fits both) | [STL](stl/arc_lid.stl) | [3MF](3mf/arc_lid.3mf) | 198 × 63 × 7.5 | |
| Hub canister | [STL](stl/hub_body.stl) | [3MF](3mf/hub_body.3mf) | 46 dia. × 62 | 80 mL, 55 g |
| Hub lid | [STL](stl/hub_lid.stl) | [3MF](3mf/hub_lid.3mf) | 46 dia. × 7.5 | |

Weights assume silica gel at about 0.7 g/mL.

| Feed base | Separator | Dowel half | Corner trough | Arc cassette | Hub canister |
| --- | --- | --- | --- | --- | --- |
| ![Feed base](images/feed_base.png) | ![Separator](images/separator.png) | ![Dowel half](images/dowel_half.png) | ![Corner trough](images/corner_body.png) | ![Arc cassette](images/arc_body.png) | ![Hub canister](images/hub_body.png) |

## Will it fit?

| | Length | Width | Height | Source |
| --- | --- | --- | --- | --- |
| Outside | 382 | 288 | 243 | Published; US and Australian listings agree |
| **Inside** | **315** | **220** | **215** | [Officeworks](https://www.officeworks.com.au/shop/officeworks/p/ezy-storage-18l-waterproof-ip67-storage-container-ezywr18l), same tub sold as EZYWR18L |
| Inside width near the floor | | ~227 | | Estimated from the maker's end-on photo |
| Inside width near the rim | | ~245 | | Estimated from the maker's end-on photo |

All in mm. The walls taper, so the published inside figures appear to describe
the narrow end, at the floor. The designs use those smaller numbers.
**The interior has not been checked with a ruler yet**, so measure yours before
a long print.

The feed rack is the tight one. It assumes:

- Spools up to **200 mm across and 67 mm wide**, with a centre hole of about
  50 to 58 mm. Each spool has 2.4 mm of side play. Measure your widest spool,
  because some brands are wider.
- A rack 300 mm long, which leaves 7.5 mm at each end of the bin.
- 8 mm between the top of the spools and the lid when feeding.

## Printing

- Print in the orientation supplied: troughs, cassettes and canisters upright,
  lids with the skirt up, separators flat, dowel parts lying down.
- 0.4 mm nozzle, 0.2 mm layers, no supports. For the feed base use at least
  3 walls and 25 % infill, since it carries the spools.
- Print the dowel, whole or in halves, with at least 4 walls and 40 % infill. Use
  a brim on the one-piece dowel, whose ends are more likely to lift. Print the
  pin solid (100 % infill), since it carries the load across the joint. Do not
  stand any of them on end: the layers would split under the spools. If the pin is too tight
  or too loose, change `pin_clearance`.
- PETG or PLA both work. Take the desiccant out before drying it in an oven.
- The separators need a bed of about 205 × 205 mm.
- Print one small holder and its lid first to test the snap fit. If the lid is
  too tight, raise `lid_clearance`; if it is too hard to open, lower `snap`.
- The slots are 1.6 mm wide. **Use beads of 2 mm or larger**, or reduce `slot`.

## Filling

Fill to just below the solid band at the rim (the arc cassette has three
compartments), then press the lid down until it clicks. To open it, twist a
coin or flat screwdriver in the notch at the rim. Add indicating beads or a
small hygrometer so you know when to recharge.

Desiccant keeps dry filament dry. It will not quickly dry filament that is
already wet, so dry that first.

## Customizing

Open [`spool_rack.scad`](spool_rack.scad) (base, separators and dowel) or
[`desiccant_holders.scad`](desiccant_holders.scad) (everything that holds
desiccant) in OpenSCAD and use the Customizer.

| File | Parameter | Default | Meaning |
| --- | --- | --- | --- |
| Rack | `spool_w`, `spool_play` | 67, 2.4 | Widest spool, and its side play |
| Rack | `spool_bore`, `spool_z` | 52, 107 | Spool hole, and height of the spool centres |
| Rack | `dowel_d`, `dowel_clearance` | 25.4, 0.8 | Dowel fit |
| Rack | `pin_clearance` | 0.3 | Looseness of the pin in the printed dowel |
| Rack | `sep_t`, `sep_clearance` | 1.6, 0.4 | Separator thickness, and looseness in the base |
| Holders | `corner_length`, `corner_height` | 122, 48 | Corner trough size |
| Holders | `arc_height`, `arc_span`, `arc_depth` | 95, 100, 28 | Cassette size; use a span of about 80 for a 180 mm bed |
| Holders | `hub_d` | 46 | Canister diameter |
| Holders | `slot` | 1.6 | Slot width; keep it below your smallest bead |
| Holders | `lid_clearance`, `snap` | 0.2, 0.5 | Lid fit |
| Both | `spool_d`, `bin_length`, `bin_width`, `bin_height` | 200, 315, 220, 215 | Spool diameter and bin interior |

Sizes that cannot fit the bin stop the render with a message.

## Building

```sh
make          # STL, 3MF and preview images
make check    # validate the meshes
make test     # confirm impossible parameters are rejected
make fit      # confirm assembled parts do not collide
```

Recent OpenSCAD versions are much faster with
`make -j4 OPENSCAD_FLAGS=--backend=manifold`.

GitHub Actions validates the committed models and their fit (CI), and renders
everything from source and compares it with them (Build).

## License

[MIT](LICENSE)

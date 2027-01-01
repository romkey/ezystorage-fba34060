# Regenerate the STL, 3MF and preview files from the OpenSCAD sources.
#
#   make          # models and preview images
#   make models   # STL and 3MF only
#   make check    # validate the meshes
#   make test     # confirm that impossible parameters are rejected
#   make fit      # confirm that assembled parts do not collide
#
# OpenSCAD 2024+ renders much faster with OPENSCAD_FLAGS=--backend=manifold

MAC_OPENSCAD := /Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD
OPENSCAD       ?= $(if $(wildcard $(MAC_OPENSCAD)),$(MAC_OPENSCAD),openscad)
OPENSCAD_FLAGS ?=
PYTHON         ?= python3
# Set OUT=build/ to render somewhere other than the committed files
OUT            ?=

HOLDERS := desiccant_holders.scad
RACK    := spool_rack.scad
SRC     := $(HOLDERS) $(RACK)
RACK_PARTS := feed_base separator dowel_full dowel_half dowel_pin
PARTS := arc_body arc_body_tall arc_lid hub_body hub_lid corner_body corner_lid $(RACK_PARTS)
STLS := $(PARTS:%=$(OUT)stl/%.stl)
TMFS  := $(PARTS:%=$(OUT)3mf/%.3mf)
RACK_VIEWS := feed_layout feed_base separator dowel_half
VIEWS := layout arc_body arc_lid hub_body corner_body $(RACK_VIEWS)
PNGS  := $(VIEWS:%=images/%.png)

# Each output is named after the part it shows, except the tall cassette
ARGS_arc_body_tall := -D 'part="arc_body"' -D arc_height=190
ARGS   = $(or $(ARGS_$*),-D 'part="$*"')
SOURCE = $(if $(filter $*,$(RACK_PARTS) $(RACK_VIEWS)),$(RACK),$(HOLDERS))

CAM_layout   := 150,110,75,50,0,50,1000
CAM_arc_body := 105,0,40,55,0,235,420
CAM_arc_lid  := 105,0,0,50,0,235,400
CAM_hub_body := 0,0,30,55,0,30,230
CAM_corner_body    := 85,22,61,60,0,300,360
CAM_feed_layout    := 0,0,80,60,0,35,900
CAM_feed_base      := 65,0,50,60,0,215,520
CAM_separator      := 0,105,0,0,0,0,560
CAM_dowel_half     := 73,0,10,65,0,310,430

RENDER = $(OPENSCAD) $(OPENSCAD_FLAGS) --hardwarnings
export OPENSCAD OPENSCAD_FLAGS

.PHONY: all models images check test fit clean
all: models images
models: $(STLS) $(TMFS)
images: $(PNGS)

$(OUT)stl/%.stl: $(SRC)
	@mkdir -p $(@D)
	$(RENDER) $(ARGS) --export-format binstl -o $@ $(SOURCE)

$(OUT)3mf/%.3mf: $(SRC)
	@mkdir -p $(@D)
	$(RENDER) $(ARGS) -o $@ $(SOURCE)

images/%.png: $(SRC)
	@mkdir -p $(@D)
	$(RENDER) $(ARGS) --render --imgsize=1200,900 --camera=$(CAM_$*) -o $@ $(SOURCE)

check: models
	$(PYTHON) scripts/check_mesh.py $(STLS) $(TMFS)

test:
	$(PYTHON) scripts/run_tests.py params

fit:
	$(PYTHON) scripts/run_tests.py fit

clean:
	rm -f $(STLS) $(TMFS) $(PNGS)

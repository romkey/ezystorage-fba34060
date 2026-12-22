# Regenerate the STL, 3MF and preview files from desiccant_holders.scad.
#
#   make          # models and preview images
#   make models   # STL and 3MF only
#   make check    # validate the meshes
#   make test     # confirm that impossible parameters are rejected
#
# OpenSCAD 2024+ renders much faster with OPENSCAD_FLAGS=--backend=manifold

MAC_OPENSCAD := /Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD
OPENSCAD       ?= $(if $(wildcard $(MAC_OPENSCAD)),$(MAC_OPENSCAD),openscad)
OPENSCAD_FLAGS ?=
PYTHON         ?= python3
# Set OUT=build/ to render somewhere other than the committed files
OUT            ?=

SRC   := desiccant_holders.scad
PARTS := arc_body arc_body_tall arc_lid hub_body hub_lid
STLS  := $(PARTS:%=$(OUT)stl/%.stl)
TMFS  := $(PARTS:%=$(OUT)3mf/%.3mf)
VIEWS := layout arc_body arc_lid hub_body
PNGS  := $(VIEWS:%=images/%.png)

ARGS_arc_body      := -D 'part="arc_body"'
ARGS_arc_body_tall := -D 'part="arc_body"' -D arc_height=190
ARGS_arc_lid       := -D 'part="arc_lid"'
ARGS_hub_body      := -D 'part="hub_body"'
ARGS_hub_lid       := -D 'part="hub_lid"'
ARGS_layout        := -D 'part="layout"'

CAM_layout   := 150,110,75,50,0,50,1000
CAM_arc_body := 105,0,40,55,0,235,420
CAM_arc_lid  := 105,0,0,50,0,235,400
CAM_hub_body := 0,0,30,55,0,30,230

RENDER = $(OPENSCAD) $(OPENSCAD_FLAGS) --hardwarnings

.PHONY: all models images check test clean
all: models images
models: $(STLS) $(TMFS)
images: $(PNGS)

$(OUT)stl/%.stl: $(SRC)
	@mkdir -p $(@D)
	$(RENDER) $(ARGS_$*) --export-format binstl -o $@ $<

$(OUT)3mf/%.3mf: $(SRC)
	@mkdir -p $(@D)
	$(RENDER) $(ARGS_$*) -o $@ $<

images/%.png: $(SRC)
	@mkdir -p $(@D)
	$(RENDER) $(ARGS_$*) --render --imgsize=1200,900 --camera=$(CAM_$*) -o $@ $<

check: models
	$(PYTHON) scripts/check_mesh.py $(STLS) $(TMFS)

test:
	@mkdir -p build
	@for bad in arc_height=230 arc_span=119 hub_d=60 slot=9 'part="nope"'; do \
	  if $(OPENSCAD) $(OPENSCAD_FLAGS) -D "$$bad" -o build/bad.stl $(SRC) >build/bad.log 2>&1 \
	     || ! grep -q "Assertion" build/bad.log; then \
	    echo "expected an assertion failure for $$bad"; exit 1; \
	  else echo "rejected $$bad"; fi; \
	done

clean:
	rm -f $(STLS) $(TMFS) $(PNGS)

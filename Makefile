RGBDS ?=
PYTHON ?= python3
ASEPRITE ?= aseprite

.PHONY: all clean
all: arcade
clean:
	rm -rf build

# Standalone arcade experiment. Keep the campaign as the default target.
.PHONY: magic check-magic
magic: build/magic/Magic\ Platformer.gbc

build/magic/art.inc: magic/art.py magic/stages.py art/Dungeon-Tiles.aseprite
	mkdir -p build/magic
	"$(PYTHON)" magic/art.py "$(ASEPRITE)"

build/magic/Magic\ Platformer.gbc: $(wildcard magic/*.asm magic/*.inc) src/input.asm src/sound.asm build/magic/art.inc
	"$(RGBDS)rgbasm" -Wall -o build/magic/game.o magic/main.asm
	"$(RGBDS)rgblink" -m build/magic/game.map -n build/magic/game.sym -o "$@" build/magic/game.o
	"$(RGBDS)rgbfix" -v -C -p 0xFF -m 0 -t "DONUTMAGIC" "$@"

check-magic: magic
	"$(PYTHON)" magic/check.py

# Independent arcade cartridge. The collection is the default build.
.PHONY: survival
survival: build/survival/arcade-survival.gbc

build/survival/assets.inc: survival/assets.py art/Dungeon-Tiles.aseprite
	mkdir -p build/survival
	"$(PYTHON)" survival/assets.py "$(ASEPRITE)"

build/survival/arcade-survival.gbc: $(wildcard survival/*.asm survival/*.inc) src/input.asm src/sound.asm build/survival/assets.inc
	"$(RGBDS)rgbasm" -Wall -o build/survival/game.o survival/main.asm
	"$(RGBDS)rgblink" -o "$@" -m build/survival/game.map -n build/survival/game.sym build/survival/game.o
	"$(RGBDS)rgbfix" -v -C -m 0 -p 0xFF -t "DONUT SURVIVAL" "$@"

# Standalone arcade experiment. The collection is the default build.
.PHONY: crossing
crossing: build/dungeon-crossing.gbc

build/crossing.inc: crossing/tiles.py art/Dungeon-Tiles.aseprite art/Rail-Fittings.aseprite
	mkdir -p build
	"$(PYTHON)" crossing/tiles.py "$(ASEPRITE)"

build/dungeon-crossing.gbc: build/crossing.inc $(wildcard crossing/*.asm crossing/*.inc) src/input.asm src/sound.asm
	"$(RGBDS)rgbasm" -Wall -Werror -o build/crossing.o crossing/main.asm
	"$(RGBDS)rgblink" -t -m build/dungeon-crossing.map -n build/dungeon-crossing.sym -o "$@" build/crossing.o
	"$(RGBDS)rgbfix" -v -C -m 0 -p 0xFF -t "DUNGEON CROSS" "$@"

# The standalone programs keep separate object files and all of their own
# private labels. Only the arcade build supplies bank and session hooks.
.PHONY: arcade
arcade: build/arcade/arcade.gbc
ARCADE_OBJS := $(addprefix build/arcade/,main.o magic.o survival.o crossing.o)
ARCADE_FLAGS := -Wall -Werror -P arcade/api.inc

build/arcade:
	mkdir -p $@

build/arcade/menu.inc: arcade/menu.py art/Dungeon-Tiles.aseprite | build/arcade
	"$(PYTHON)" arcade/menu.py "$(ASEPRITE)"

build/arcade/main.o: arcade/main.asm arcade/menu.asm arcade/api.inc src/input.asm build/arcade/menu.inc
	"$(RGBDS)rgbasm" $(ARCADE_FLAGS) -o "$@" arcade/main.asm

build/arcade/magic.o: $(wildcard magic/*.asm magic/*.inc) build/magic/art.inc
build/arcade/survival.o: $(wildcard survival/*.asm survival/*.inc) build/survival/assets.inc
build/arcade/crossing.o: $(wildcard crossing/*.asm crossing/*.inc) build/crossing.inc
build/arcade/%.o: arcade/api.inc src/input.asm src/sound.asm | build/arcade
	"$(RGBDS)rgbasm" $(ARCADE_FLAGS) -o "$@" "$*/main.asm"

build/arcade/arcade.gbc: $(ARCADE_OBJS)
	"$(RGBDS)rgblink" -p 0xff -m build/arcade/arcade.map -n build/arcade/arcade.sym -o "$@" $(ARCADE_OBJS)
	"$(RGBDS)rgbfix" -v -C -m 0x19 -p 0xff -t "DONUT ARCADE" "$@"

.PHONY: check-arcade
check-arcade: arcade magic survival crossing
	"$(PYTHON)" arcade/check.py

.PHONY: arcade-report
arcade-report: arcade
	"$(PYTHON)" arcade/resources.py

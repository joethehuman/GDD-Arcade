RGBDS ?=
PYTHON ?= python3
ASEPRITE ?= aseprite

.PHONY: all clean
all: arcade
clean:
	rm -rf build

# Each direct build links one game with a solo ROM0 shell. Reassemble
# the same sources with COLLECTION for the launcher, records and saves.
ARCADE_FLAGS := -Wall -Werror -P arcade/api.inc
BOOT_DEPS := arcade/api.inc arcade/main.asm src/input.asm
build/arcade/boot-magic.o: SOLO=1
build/arcade/boot-survival.o: SOLO=2
build/arcade/boot-crossing.o: SOLO=3
build/arcade/boot-%.o: $(BOOT_DEPS) | build/arcade
	"$(RGBDS)rgbasm" $(ARCADE_FLAGS) -D SOLO=$(SOLO) -o "$@" arcade/main.asm

.PHONY: magic check-magic
magic: build/magic/Magic\ Platformer.gbc

build/magic/art.inc: magic/art.py magic/stages.py magic/scenery.py $(wildcard magic/art/*.aseprite) art/Dungeon-Tiles.aseprite art/royal_inks.py art/interface.py
	mkdir -p build/magic
	"$(PYTHON)" magic/art.py "$(ASEPRITE)"

build/magic/Magic\ Platformer.gbc: build/arcade/boot-magic.o build/arcade/magic.o
	"$(RGBDS)rgblink" -p 0xff -m build/magic/game.map -n build/magic/game.sym -o "$@" $^
	"$(RGBDS)rgbfix" -v -C -p 0xFF -m 0x19 -t "DONUTMAGIC" "$@"

check-magic: magic
	"$(PYTHON)" magic/check.py

# Independent arcade cartridge. The collection is the default build.
.PHONY: survival
survival: build/survival/arcade-survival.gbc

build/survival/assets.inc: survival/assets.py survival/inlays.py survival/arrangements.py $(wildcard survival/art/*.aseprite) art/Dungeon-Tiles.aseprite art/royal_inks.py art/interface.py
	mkdir -p build/survival
	"$(PYTHON)" survival/assets.py "$(ASEPRITE)"

build/survival/arcade-survival.gbc: build/arcade/boot-survival.o build/arcade/survival.o
	"$(RGBDS)rgblink" -p 0xff -o "$@" -m build/survival/game.map -n build/survival/game.sym $^
	"$(RGBDS)rgbfix" -v -C -m 0x19 -p 0xFF -t "DONUT SURVIVAL" "$@"

.PHONY: crossing
crossing: build/dungeon-crossing.gbc

build/crossing.inc: crossing/tiles.py $(wildcard crossing/art/*.aseprite) art/Dungeon-Tiles.aseprite art/royal_inks.py art/interface.py
	mkdir -p build
	"$(PYTHON)" crossing/tiles.py "$(ASEPRITE)"

build/dungeon-crossing.gbc: build/arcade/boot-crossing.o build/arcade/crossing.o
	"$(RGBDS)rgblink" -p 0xff -m build/dungeon-crossing.map -n build/dungeon-crossing.sym -o "$@" $^
	"$(RGBDS)rgbfix" -v -C -m 0x19 -p 0xFF -t "DUNGEON CROSS" "$@"

# Private symbols remain local to each game object.
.PHONY: arcade
arcade: build/arcade/arcade.gbc
ARCADE_OBJS := $(addprefix build/arcade/,main.o menu-magic.o menu-survival.o menu-crossing.o)

build/arcade:
	mkdir -p $@

MENU_ART := arcade/menu.py arcade/lettering.py arcade/routes.py arcade/trophies.py arcade/scorecards.py arcade/ghost.py arcade/ending.py \
            arcade/Channel-Badges.aseprite arcade/Princess-Donut.aseprite \
            art/Dungeon-Tiles.aseprite art/Title.aseprite \
            art/Dedication.aseprite art/interface.py tools/compile_art.py
build/arcade/menu.inc: $(MENU_ART) | build/arcade
	"$(PYTHON)" arcade/menu.py "$(ASEPRITE)"

build/arcade/main.o: $(BOOT_DEPS) arcade/menu.asm arcade/screen.asm arcade/awards.asm \
                     arcade/save.asm arcade/pages.asm arcade/opening.asm arcade/title_music.asm arcade/scorecards.asm arcade/ending.asm \
                     build/arcade/menu.inc
	"$(RGBDS)rgbasm" $(ARCADE_FLAGS) -D COLLECTION -o "$@" arcade/main.asm

build/arcade/menu-%.o: build/arcade/%.o
	"$(RGBDS)rgbasm" $(ARCADE_FLAGS) -D COLLECTION -o "$@" "$*/main.asm"

build/arcade/magic.o: $(wildcard magic/*.asm magic/*.inc) build/magic/art.inc
build/arcade/survival.o: $(wildcard survival/*.asm survival/*.inc) build/survival/assets.inc
build/arcade/crossing.o: $(wildcard crossing/*.asm crossing/*.inc) build/crossing.inc
build/arcade/%.o: arcade/api.inc src/input.asm src/sound.asm | build/arcade
	"$(RGBDS)rgbasm" $(ARCADE_FLAGS) -o "$@" "$*/main.asm"

build/arcade/arcade.gbc: $(ARCADE_OBJS)
	"$(RGBDS)rgblink" -p 0xff -m build/arcade/arcade.map -n build/arcade/arcade.sym -o "$@" $(ARCADE_OBJS)
	"$(RGBDS)rgbfix" -v -C -m 0x1b -r 2 -p 0xff -t "DONUT ARCADE" "$@"

.PHONY: check-arcade
check-arcade: arcade magic survival crossing
	"$(PYTHON)" arcade/check_opening.py
	"$(PYTHON)" arcade/check.py
	"$(PYTHON)" arcade/check_launch.py

.PHONY: check-arcade-scores
check-arcade-scores: arcade magic survival crossing
	"$(PYTHON)" arcade/test_records.py

.PHONY: check-arcade-transfers
check-arcade-transfers: arcade magic survival crossing
	"$(PYTHON)" arcade/check_transfers.py

.PHONY: check-arcade-routes
check-arcade-routes: arcade magic survival crossing
	"$(PYTHON)" arcade/check_routes.py

.PHONY: arcade-report
arcade-report: arcade
	"$(PYTHON)" arcade/resources.py

.PHONY: arcade-inventory
arcade-inventory:
	"$(PYTHON)" arcade/inventory.py "$(ASEPRITE)"

.PHONY: check-court
check-court: arcade magic survival crossing
	"$(PYTHON)" arcade/check_court.py

.PHONY: check-colors
check-colors: arcade magic survival crossing
	"$(PYTHON)" arcade/check_colors.py

.PHONY: check-ending
check-ending: arcade magic survival crossing
	"$(PYTHON)" arcade/check_ending.py

.PHONY: check-menus
check-menus: arcade magic survival crossing
	"$(PYTHON)" arcade/check_menus.py
	"$(PYTHON)" crossing/check_restart.py

.PHONY: check-book5
check-book5: arcade magic survival crossing
	"$(PYTHON)" arcade/check_book5.py

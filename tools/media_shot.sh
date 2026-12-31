#!/usr/bin/env bash
# First-person media frames in the Chapel Yard scene (needs a GPU box): sudo -u gamedev heavy -- tools/media_shot.sh [--ids=a,b]
# Scenery comes from the Zombie Zone checkouts and is copied to media_scenery/ (never committed). Set GS_ZZ_GAME and
# GS_ZZ_MAPS, or fill media_scenery/ before queuing when the run happens on another box.
set -euo pipefail
cd "$(dirname "$0")/.."
game=${GS_ZZ_GAME:-../game-zombie-zone} maps=${GS_ZZ_MAPS:-../zombie-zone-maps}
if [[ -d $game/assets && -d $maps/maps ]]; then
	mkdir -p media_scenery/sky media_scenery/surfaces media_scenery/props
	touch media_scenery/.gdignore
	cp "$game"/assets/sky/cloudy.jpg "$game"/assets/sky/CREDITS.md media_scenery/sky/
	for s in grass wood_floor wood_planks stone_block brick; do cp -r "$game/assets/surfaces/$s" media_scenery/surfaces/; done
	cp -r "$game"/assets/props/graveyard "$game"/assets/props/furniture media_scenery/props/
	cp "$maps"/maps/zz_chapel.json media_scenery/
fi
godot --headless --path . --import >/dev/null 2>&1 || true
rm -rf screenshots/media
xvfb-run -a -s "-screen 0 1280x720x24" timeout 900 godot --path . --resolution 960x540 -s res://tools/media_shot.gd -- "$@"

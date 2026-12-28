#!/usr/bin/env bash
set -euo pipefail

CAR_BASE="https://raw.githubusercontent.com/zuujis-cc0/free-game-assets-cars/main/models"
ENV_BASE="https://raw.githubusercontent.com/petroulacl/fps-buildings-env-kit/main"

fetch() {
  local url="$1"
  local output="$2"
  mkdir -p "$(dirname "$output")"
  curl --location --fail --silent --show-error --retry 3 "$url" -o "$output"
  test -s "$output"
}

# Player car source remains the existing CC0 vehicle with a separate procedural wheel rig.
fetch "$CAR_BASE/bluehour/bluehour.glb" "assets/cars/bluehour.glb"

# Mint CC0 realistic sports cars are used for varied traffic vehicles.
# Each GLB embeds its PBR color, metallic/roughness and normal textures.
MINT_CAR_BASE="https://mint.gg/free-3d-models/download"
fetch "$MINT_CAR_BASE/blue-sports-car.glb" "assets/cars/broadside.glb"
fetch "$MINT_CAR_BASE/red-sports-car.glb" "assets/cars/longnote.glb"
fetch "$MINT_CAR_BASE/gold-sports-car.glb" "assets/cars/quickstep.glb"
fetch "$MINT_CAR_BASE/green-sports-car.glb" "assets/cars/skipjack.glb"
fetch "$MINT_CAR_BASE/white-sports-car.glb" "assets/cars/windshift.glb"

for letter in {a..u}; do
  fetch "$ENV_BASE/buildings/kenney-city-kit-suburban/Models/GLB%20format/building-type-$letter.glb" "assets/city/building-type-$letter.glb"
done

fetch "$ENV_BASE/buildings/kenney-city-kit-suburban/Models/GLB%20format/tree-large.glb" "assets/city/tree-large.glb"
fetch "$ENV_BASE/props/kenney-city-kit-roads/Models/GLB%20format/road-straight.glb" "assets/roads/road-straight.glb"
fetch "$ENV_BASE/props/kenney-city-kit-roads/Models/GLB%20format/road-crossroad.glb" "assets/roads/road-crossroad.glb"
fetch "$ENV_BASE/props/kenney-city-kit-roads/Models/GLB%20format/light-curved.glb" "assets/roads/light-curved.glb"

fetch "https://raw.githubusercontent.com/zuujis-cc0/free-game-assets-cars/main/LICENSE" "assets/licenses/cars-CC0.txt"
fetch "$ENV_BASE/buildings/kenney-city-kit-suburban/License.txt" "assets/licenses/kenney-city-kit-suburban.txt"
fetch "$ENV_BASE/props/kenney-city-kit-roads/License.txt" "assets/licenses/kenney-city-kit-roads.txt"
fetch "https://creativecommons.org/publicdomain/zero/1.0/legalcode.txt" "assets/licenses/Mint-CC0-1.0.txt"

echo "Downloaded CC0 Mint PBR sports-car traffic, player vehicle, modular city, roads, streetlights and license files."

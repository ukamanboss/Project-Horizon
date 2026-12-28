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

# Keep the known-good CC0 player and traffic vehicles.
for model in bluehour broadside longnote quickstep skipjack windshift; do
  fetch "$CAR_BASE/$model/$model.glb" "assets/cars/$model.glb"
done

# One verified Mint CC0 sports-car GLB; the other Mint color URLs are not assumed.
fetch "https://mint.gg/free-3d-models/download/red-sports-car.glb" "assets/cars/mint-red-sports-car.glb"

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

echo "Downloaded verified Mint CC0 sports car plus known-good CC0 player/traffic vehicles, modular city, roads, streetlights and license files."

# Project Horizon — Production Roadmap

## Combined prototype upgrade
- [x] Rigid-body vehicle base and four raycast suspension points
- [x] Spring/damper suspension response and lateral tire grip
- [x] Brake and handbrake input paths
- [x] Chase and cockpit camera modes
- [x] Expanded procedural city, boulevard network, park and landmark
- [x] Basic moving ambient traffic
- [x] Multi-touch mobile control layout and reset action
- [x] Schematic minimap and checkpoint time-trial
- [x] Simple paint selection in the garage button

## Remaining production work
- [ ] Validate all scripts and APK export with Godot 4.4.1
- [ ] Tune suspension, tire curves, steering and braking through real-device playtests
- [ ] Add traffic lane graph, collision avoidance, signals and traffic collisions
- [ ] Add full route navigation, race event variety, lap timing and progression
- [ ] Add persistent garage, vehicle selection, upgrades and save data
- [ ] Replace primitive geometry with original/licensed optimized 3D assets and PBR materials
- [ ] Add larger varied terrain, world streaming, LOD, occlusion and mobile quality presets
- [ ] Add full weather/day-night transitions and optimized reflection techniques
- [ ] Profile thermals, memory and frame pacing on target Android hardware

## Verification policy
CI export success proves project import/export, not gameplay quality. A release candidate must also pass APK integrity checks and on-device installation, touch-input, physics, thermal and performance tests.


Build validation trigger: source feature integration commit 5a063572.

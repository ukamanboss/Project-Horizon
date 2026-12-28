# Project Horizon — Production Roadmap

## Combined foundation update
- [x] Rigid-body vehicle base and four raycast suspension points
- [x] Spring/damper suspension response and lateral tire grip
- [x] Brake and handbrake input paths
- [x] Chase and cockpit camera modes
- [x] Expanded procedural city, boulevard network, park and landmark
- [x] Basic moving ambient traffic
- [x] Multi-touch mobile control layout and reset action

## Next production milestones
- [ ] Validate all GDScript with Godot 4.4.1 headless editor and Android export
- [ ] Tune suspension, tire curves, steering and braking against real-device playtests
- [ ] Add traffic lane graph, collision avoidance and traffic signals
- [ ] Add race events, checkpoint timing, route navigation and minimap
- [ ] Add garage, vehicle selection, upgrades and persistent save data
- [ ] Replace primitive geometry with licensed/original optimized 3D assets and PBR materials
- [ ] Add terrain districts, world streaming, LOD, occlusion and mobile quality presets
- [ ] Profile thermals, memory and frame pacing on target Android hardware

## Verification policy
CI export success proves project import/export, not gameplay quality. A release candidate must also pass APK integrity checks and on-device installation, touch-input, physics, thermal and performance tests.

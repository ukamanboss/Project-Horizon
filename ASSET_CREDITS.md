# Project Horizon — Third-party 3D asset credits

The Android build fetches a small, pinned-by-repository-path selection of public CC0 assets before Godot imports the project. The assets are bundled into the APK; gameplay does not download them at runtime.

- Sports cars: [zuujis-cc0/free-game-assets-cars](https://github.com/zuujis-cc0/free-game-assets-cars) — CC0 / public domain.
- City buildings, tree, road pieces and streetlight: [petroulacl/fps-buildings-env-kit](https://github.com/petroulacl/fps-buildings-env-kit), sourced from Kenney packs — CC0 / public domain.
- Exact license notices are copied into `assets/licenses/` during the build.

These are game-ready stylized/modular assets, not photorealistic AAA vehicle scans. The project still needs scale/orientation checks and real-device visual/performance testing before any quality claim.

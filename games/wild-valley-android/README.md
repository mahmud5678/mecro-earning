# MECRO: WILD VALLEY — Android Prototype

Native Godot Android open-world project.

## Current world upgrade
- Expanded playable world boundary to 5.2 km square.
- Added six settlement areas, procedural forests and mountain perimeter.
- Added connecting asphalt roads and center markings.
- Rebuilt the main river and tributary as continuous water meshes to remove seams between separate water tiles.
- Added airport runway, terminal and a static passenger-aircraft model.
- Added a small harbor, dock and boat model.
- Added static car and motorcycle display models.
- Retained mobile joystick, touch-look 360 camera, jump/run controls and day/night cycle.

## Controls
- Left bottom: movement joystick
- Drag right side: rotate camera 360 degrees
- JUMP: jump
- RUN: hold to sprint
- Desktop: arrow keys / WASD, mouse drag

## Build
GitHub Actions builds a debug APK and uploads it as `wild-valley-debug-apk`. Open the repository Actions tab, select the latest Android APK build, then download the artifact ZIP.

## Important
This is still a procedural prototype. The airport, aircraft, cars, bike and boat are static visual models, not yet drivable/flyable. The project does not yet contain production-grade external 3D asset packs, detailed animated characters, missions, or full vehicle physics. APK size depends on imported assets and compression; a 600 MB package is a target, not a guaranteed output.

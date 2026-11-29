# Football3D

An original 3D football game prototype built with Godot 4.7.

## Current development

- **V0.1:** playable training-ground prototype.
- **V0.2:** technical foundation refactor in progress.

## V0.2 foundation

Gameplay responsibilities are being separated into small components:

- `scripts/main.gd` — scene composition, pitch, goal, lighting, and touch UI.
- `scripts/player/player_controller.gd` — player movement and touch-direction input.
- `scripts/ball/football.gd` — football physics and kick validation.
- `scripts/camera/follow_camera.gd` — third-person camera tracking.

The goal of this stage is maintainability and safer iteration before adding more gameplay systems. The prototype still uses placeholder geometry and is not a finished football game.

## Current prototype features

- Procedurally created 3D training pitch and simple goal.
- One procedurally assembled stylized player (jersey, shorts, head, arms, socks, and boots) controlled by keyboard or on-screen touch buttons.
- Basic procedural run-cycle motion for arms and legs.
- A physics-based football.
- Pass and shoot actions.
- Third-person follow camera.
- Godot Compatibility renderer for broader mobile support.

## Controls

- Keyboard: W/A/S/D or arrow keys to move.
- Space: shoot (single impulse per key press).
- Touchscreen: directional buttons, PASS and SHOOT.

## Open the project

1. Download or clone this repository.
2. Open the folder containing `project.godot` in Godot 4.7.
3. Run the main scene.

## Known limitations

- The player is still a procedural prototype model, not a production-quality scanned or rigged footballer. No full team models, advanced animation, match rules, menus, audio, or networking yet.
- This branch has not yet been runtime-tested after the V0.2 refactor on Android or desktop.
- The 11-vs-11, offline match modes, and online play remain future milestones.

All game identity and assets will be original. This project does not include eFootball assets or branding.

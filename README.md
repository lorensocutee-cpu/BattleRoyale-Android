# Island Dash — Offline 3D Survival Arena

An original 3D mobile arena-survival prototype built with Godot 4. Explore a low-poly island, collect glowing energy tokens, stay within the safe mist boundary, and reach the beacon. Gameplay is nonviolent: no weapons or combat systems.

## Included
- Third-person character movement and camera
- Touch movement/look controls plus desktop keyboard/mouse fallback
- Procedurally assembled low-poly island, trees and rocks
- Eight collectible energy tokens
- Non-combat rival runners
- Gradually shrinking mist boundary and beacon objective
- Android ARM64 export preset and GitHub Actions APK workflow

## Build
Open with Godot 4.4 or newer. Install matching export templates and Android build tools, then export with the Android preset. The GitHub Actions workflow attempts a cloud debug APK build on pushes to `main` or manual dispatch.

## Controls
- Desktop: WASD to move, right mouse drag to look, Space to jump.
- Android: drag left half to move, drag right half to look, tap JUMP.

## Status
This is an early playable prototype, not a finished commercial game. Online multiplayer, final art/animation, sound, save data, accessibility settings and device performance testing remain future work.

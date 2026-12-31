# Technical Architecture

## Runtime
Godot 4.x, GDScript, 3D scene tree. Initial renderer: Compatibility for broad mobile hardware reach.

## Modules
- Main: scene bootstrap, world composition and game loop.
- Player: movement, camera and interaction proximity.
- ActivityStation: isolated activity rules and stat outcomes.
- SaveManager: versioned local JSON save data.
- HUD: presentation and input affordances.

## Data flow
Player requests interaction -> Main selects nearest station -> station validates requirements and returns a result -> Main applies stats -> HUD refreshes.

## Persistence
Local save file in Godot's user data directory. Save payload is versioned. Cloud sync is intentionally out of MVP scope.

## Platform strategy
Use shared gameplay code and responsive UI. Export presets, platform-specific permissions, signing, device QA and store compliance are required before release. iOS export requires macOS/Xcode.

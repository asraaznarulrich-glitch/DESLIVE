# DESLIVE

**Your life. Your choices. Your future.**

DESLIVE is a cross-platform life-simulation game prototype built with Godot 4 and GDScript. This repository contains the first playable MVP foundation.

## MVP gameplay
- Explore a small 3D neighbourhood in third-person view.
- Walk, run and interact with locations.
- Work to earn money, study to improve skills, rest to restore energy.
- Manage energy, health, knowledge, money and day progression.
- Earn experience and level up through successful activities.
- Complete a daily work-and-study goal for a bonus of 100 credits and 30 XP.
- Save and load progress locally, with automatic save when the app is paused or closed.
- HUD shows daily-goal progress and touch-friendly controls for movement, sprinting and interaction.

## Controls
- **WASD / ZQSD / Arrow keys:** move
- **Shift:** run (or hold the on-screen RUN button on mobile)
- **E:** interact with the nearest activity
- **F5:** save
- **F9:** load

## Run
1. Install Godot 4.3 or newer.
2. Import this repository's `project.godot`.
3. Open the project in Godot and press **F6** to run the current scene or **F5** to run the project.

## Project structure
- `scenes/`: game scenes
- `scripts/`: gameplay, player, daily objectives, save system and UI logic
- `docs/`: design and technical notes
- `tests/`: automated regression tests for saves, daily goals and all four activity loops, plus a manual MVP acceptance checklist

## Current scope
This is a playable vertical-slice foundation, not a finished commercial game. Online multiplayer, cloud saves, full character creator, production art/audio, localization QA, store packaging and device certification are future milestones.

## Target platforms
Windows, Linux, macOS, Android and iOS through Godot export templates. iOS builds require macOS and Xcode.

## License
All rights reserved unless a license is added by the project owner.

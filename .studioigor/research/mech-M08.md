# M08 — Checkpoints — research (2026-11-25)

Hollow Knight's Dashmaster has checkpoints with curveball trail, Popshop357 checkpoint restores with a chime.
Godot: scene snapshots, Autoload for state saving.
Numbers: checkpoints in the demo scope (4 total), each with a Chime of wind 4-6 seconds, movement parameters stay.
Risk: full save file leaks player inventory and collectibles in the game, but in the demo we restore only transformation and enemies and not the axis of the boss.
Design decision: rewind charges pop if already full.

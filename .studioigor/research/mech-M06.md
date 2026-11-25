# M06 — Enemy rules — research (2026-11-25)

Spirits/enemies from the concept: gears, springs, chains.
Sensors: the player is a white ball that spins out if it hits any object head-on.
How to read: enemy edge with a hint (treble or a voice), damage animation.
Numbers: player diameter 16-20 px, attack speed ~3-6 attacks per second, exploitable windows of the enemy motion in 30%.
Real example: Hollow Knight has ~8 enemy types with one exploitable move each — same feel.
On Godot: animations in Action animation2d (deterministic), raycast/overlap using Accuracy: at screen distance the text reads clearly.
Decision: every enemy needs at least one exploitable rule, and damage alone is not the answer.

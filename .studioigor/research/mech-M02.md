# M02 — Rewind — research (2026-11-25)

Sources: docs/concept (user), PRINCETOU/lost crown games as reference.
How references do it: Prince of Persia rewinds the player (camera catches up). We take it as the base — but see decision below.
Numbers: on consoles the rewind length is ~2–6 s with 0.25–0.5 s apply lag; in a demo our rewind is 3 charges x 0.75 s.
On Godot 4.7: store world transform history, apply diffs on rewind; enemies also get their transforms, not a full "time travel".
Decision: world-only rewind (our M11 surgical rewind) is a stretch goal — base mechanic first.
Risk: players confuse rewind with boss unskippable attacks.

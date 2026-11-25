# Assets — research (2026-11-25)

Game: 2D metroidvania, engine: Godot 4.7.2, PC. Art style: **flat miniature** — bleached sand +
blowout black, brass-only saturation, ornamental bands, huge architecture.

## Findings
- 2D assets: Kenney has free 2D packs (CC0); KayKit has stylized chunky 2D kits (CC0, 16-bit-ish,
  too cute for this palette?). Procedural 2D in code (SVG, Python noise, `magick remap`).
- Image generation for 2D sprites is fine at demo scale, but for a flat color style nothing beats
  careful hand-made vector shapes.
- Sounds: Kenney has free 2D audio packs (CC0) — `kenney.nl/assets/sound-and-ui-effects`? Note:
  the user wants fewer words, more camel sounds.
- No Blender install yet; procedural pipeline is the default (see strategy question).

## What this changes
- The hero and camel: generate_image (the agent can do it) — the user sees them on the look-dev board.
- The floor and the background: Kenney 2D pack (parachutes? no — tiles/platform pack) or generate.
- "Fewer words": voice-free, sounds from Kenney + the agent's procedural synth (we have `generate_image`; sounds come from packs).

## Sources
- kenney.nl (CC0, free download)
- npx jsfxr / github.com/chadtrue/jsfxr ( procedurally generated sounds, optional )
- https://kenney.nl/assets (audio packs)

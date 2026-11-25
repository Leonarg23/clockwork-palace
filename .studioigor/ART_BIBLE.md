# Art bible — Clockwork Palace

<!-- Phase 2 (references/style.md). Brief. Changes only by the user's decision. -->

## Direction
**Bleached brass at dusk** — the palace is bleached sand and umber shadow; brass is the only saturated material and it glows; the hero is a small dark cut-out in an enormous building.

## What we steal from
- Persian miniature and Qajar mirror-work: flat ornamental bands, gold leaf, pattern as architecture, not texture.
- Architectural engravings: one hard shaft of light in a dark interior, everything else falls to shadow.
- Journey / Ori: a tiny figure against a vast warm landscape; scale is the emotion.
- Hollow Knight: layered parallax where each plane is a single value, hero separated by rim light.

## Palette
- `#2b1d13` **dominant** — umber shadow, the base of every interior.
- `#d8c39b` **secondary** — bleached sand, lit stone, paper.
- `#8b6b46` **supporting** — weathered wood and old brass, mid-tones.
- `#4a3828` **supporting** — deep shadow, foreground silhouettes.
- `#c99a4e` **accent — mechanism** — brass that is lit or powered. Only mechanisms and interactables use it.
- `#2f6f6a` **reserved accent — time magic** — rewind, stopped time, the wizard's half. Nowhere else.
- Forbidden: pure black `#000`, neon green, cyan-blue sci-fi, saturated purple or pink, pure white highlights.

## Lighting
- One low sun at 25–35°, warm `#ffd9a0`, hard-edged shadows; interiors get a second source: brass mechanism glow `#ffb347`.
- Key warm, fill cold and weak (`#384060` at 10–15%); the wizard's half is the only place fill becomes strong.
- Dust in the air: visible light cones, slow particles; fog between parallax planes, never over the hero.
- Post: warm LUT, bloom only on emissive brass (high threshold), vignette 15–20%, slight grain on backgrounds. No chromatic aberration.

## Form and materials
- Silhouettes from long horizontals, tall thin arches, heavy round gears. Deliberately absent: rounded blobs, chibi proportions, soft clouds.
- Surfaces flat with painted texture, not photoreal; pattern is line work on flat color.
- Hero: compact dark shape, brass key on the back, scarf as the only moving accent; reads at 25% scale.
- Enemies: one dominant shape each (a wheel, a blade, a cage), silhouette readable before detail.

## Camera and composition
- 2D side view, 16:9, camera ~1.4 screens wide, look-ahead in the movement direction.
- Three depth planes minimum, one foreground element in front of the action; the border between halves is always a hard vertical.
- Verticality: rooms are taller than the screen; the hero is 1/12 of the screen height, architecture fills the rest.

## UI
- Brass instrument panel: engraved thin serif capitals, stamped-metal icons, thin rules.
- Rewind charges as three brass gears; health as a winding spring, not a red bar.
- No emoji, no glossy mobile buttons, no pure white text — `#d8c39b` on `#2b1d13`.

## Signature techniques
- **Bleached depth** (dominant): every plane is one value — foreground near-silhouette umber, middle bleached sand, background pale haze; the hero is the darkest shape on screen.
- **Brass glow**: powered mechanisms are the only saturated, emissive elements, with a tight bloom and a warm bounce on nearby stone.
- **Hard dust shafts**: light cones as flat polygons with soft edges and drifting particles; they mark doors, secrets and safe spots.
- **Ornament bands**: pattern lives on background bands and frames only, never behind the hero, so silhouettes stay clean.
- Requires from the stack: parallax layers, 2D lights or emissive shader with bloom, particle system for dust, normal maps optional.

## Forbidden
- Pure black or pure white; the image always sits between umber and bone.
- Neon, cyan sci-fi glow, purple/pink magic.
- Ornament or high-frequency detail behind the player character.
- Photoreal textures and PBR materials on a flat 2D plane.
- Soft round shapes and cartoon proportions.
- More than two light sources in one room.

## References
- `.studioigor/refs/bleached-brass` — palette and material truth: `local-c992a548.jpg` brass gear macro (take the metal micro-texture), `local-ce344194.jpg` gold craft on pale stone (take the value relationship), `wikimedia-a7190a8a.jpg` eroded sandstone (take silhouette language for the ruined half).
- `.studioigor/refs/dusk-mechanism` — light: `wikimedia-10da5155.jpg` hard shaft and shadow (take the composition), `local-a4dbe240.jpg` fog between planes (take depth separation).
- `.studioigor/refs/flat-miniature` — ornament: `openverse-6ad1469c.jpg` tile field (take rhythm and density), `openverse-29461b31.jpg` lattice window (take pattern with light behind).
- `.studioigor/refs/small-hero` — scale: `local-d4c7bfb1.jpg` tiny figure in a huge landscape (take the ratio), `wikimedia-1c0f15c0.jpg` dome interior (take awe).
- Board: `.studioigor/boards/style-r2` (locked mix), `.studioigor/boards/style-r1` (likes and rejects).
- Look-dev bar: `bleached-brass/local-ce344194.jpg`, `dusk-mechanism/wikimedia-10da5155.jpg`, `small-hero/local-d4c7bfb1.jpg`.

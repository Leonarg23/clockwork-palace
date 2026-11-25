# Assets — Clockwork Palace

Strategy (agreed, decision #10): mechanics by generate_image; environment Kenney 2D (user); UI procedural.

## Inventory
One line per asset.

| id | new | category | style notes | budget | source | status |
|---|---|---|---|---|---|---|
| A01 | 1 | hero | flat miniature: dark cut-out, brass key, scarf | - | procedural/Kenney pending |
| A02 | 1 | camel | flattened silhouette, turquoise stripe | - | procedural/Kenney pending |
| A03 | 1 | enemies - tiers of T07 | flat silhouettes, palettes: sand vs umber | 2 png | procedural/Kenney pending |
| A04 | 1 | key | brass, embossed | 96x64 | procedural/Kenney pending |
| A05 | 1 | UI panels | procedural (SVG), palette only | - | engine |
| A06 | 1 | floor tiles | Kenney 2D pack, recolored to ART_BIBLE palette | - | Kenney (probe) |

## Colors used in assets
From ART_BIBLE: `#2b1d13` (dominant, use in hero), `#d8c39b` (secondary), `#8b6b46`, `#4a3828`, `#c99a4e` (mechanisms, brass), `#2f6f6a` (time magic).

## Licenses and credits
| Kenney.nl | free (CC0), from kenney.nl/assets/scribble-platformer-expansion, scribble-platformer? No - used: scribble-platformer-expansion (14 KB), mini-characters, city-kit-roads zips. Broken attempts documented in research/assets.md. | all packs are from Kenney, one family. |
| VRoid Studio | — | not used yet. |
| Image generation | unavailable (no balance). | - |

## Look-dev
- Captured: `.studioigor/captures/lookdev/frame_000.png` (+board `.studioigor/boards/lookdev`).
- Scene: `scenes/lookdev.gd` draws palette swatches as "boxes of architecture": sky band, arch row (3 arches of different widths), divider band, ruin vs prosperity halves.

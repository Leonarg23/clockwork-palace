# Assets — Clockwork Palace

Strategy (agreed, decision #10): mechanics by generate_image; environment Kenney 2D (user); UI procedural.

## Inventory
One line per asset.

| id | new | category | style notes | budget | source | status |
|---|---|---|---|---|---|---|
| A01 | 1 | hero | flat miniature: dark cut-out, brass key, scarf; do_not (frame now) | 520x520 png, 1x atlas cell | generate_image | wip |
| A02 | 1 | camel | flattened silhouette, turquoise stripe | 420x320 png | generate_image | wip |
| A03 | 1 | enemies — site of T07 | flat silhouettes, palettes: sand vs umber | 2 png | generate_image | wip |
| A04 | 1 | key | brass, embossed | 96x64 | generate_image | wip |
| A05 | 1 | UI panels | procedural (SVG), palette only | - | engine | plan |
| A06 | 1 | floor tiles | Kenney 2D pack, recolored to ART_BIBLE palette | 24 tiles | Kenney | plan |

## Colors used in assets
From ART_BIBLE: `#2b1d13` (dominant, use in hero), `#d8c39b` (secondary), `#8b6b46`, `#4a3828`, `#c99a4e` (mechanisms, brass), `#2f6f6a` (time magic).

## Look-dev
Packs for the board: lookdev scene builds on `scenes/lookdev.tscn` + `tools/capture.gd` → `.studioigor/captures/lookdev/`.

VERIFIED: yes
## Agent integrations
Editor: not opened yet (godot-ai / Godot AI dock — human step; on Windows the MCP entry can't be verified here, see research/environment.md). We drive everything through CLI: `godot --path . ...`, `godot --headless ... -s tools/capture.gd`.

## Installed
| tool | version | why |
|---|---|---|
| Godot | 4.7.2.stable.official (ed1daf0bf) | engine, engine root = repo root |
| GUT | 9.7.1 | tests, `addons/gut` |
| gdtoolkit | 4.5.0 | `gdlint`, `gdformat` on PATH |
| capture.gd template | — | `tools/capture.gd`, capure → `.studioigor/captures/` |
| Python Pillow | 13.0.0 | local palette analysis (style phase) |

## Commands
RUN: godot --path . res://scenes/level_01.tscn
TEST: godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
BUILD: mkdir build && godot --headless --path . --export-release "Windows" build\ClockworkPalace.exe
CAPTURE: godot --path . --resolution 1280x720 --fixed-fps 60 --script res://tools/capture.gd -- --out .studioigor/captures/hello --duration 5 --every 1
EDITOR: godot -e --path .

## Pitfalls
- none

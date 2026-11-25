# Technology — Clockwork Palace

<!-- Phase 3 (references/stack.md). ENGINE — one of: godot, godot-mono, unity,
unreal, web, defold, bevy (read by studio.py and envcheck.py). DIMENSION — 2D or 3D
(2.5D with 3D models is 3D); envcheck.py recommends Blender for 3D. -->
ENGINE: godot
ENGINE VERSION: 4.7.2 (2026-08-18)
DIMENSION: 2D
LANGUAGE: GDScript
PLATFORMS: PC (Windows), keyboard + gamepad, later Mac/Linux via export

## Decision
- context: 2D metroidvania, PC, faithful to the art bible (2D lights, bloom, parallax,
  particles), self-driven with the agent (scenes are text, CLI export).
- options:
  - Godot 4.7.2 — MVP: native, text scenes, CLI export, native 2D lighting matches the
    art bible; down: agent MCP freshness is community, small metroidvania corpus.
  - Defold 1.14.1 — MVP: tiny builds, Lua, strong 2D; down: smaller corpus for
    metroidvania, lower budget fit for this size.
  - Phaser 4.2.1 + Electron — MVP: TypeScript and Playwright frames; down: no 2D lights
    or parallax natively, desktop shell is extra code.
  - Unity 6.3 LTS — MVP: ecosystem and assets; down: editor-driven, login/license, YAML
    scenes not agent-editable, slower loops.
- choice and why: Godot. Text-first scenes, zero accounts, native 2D lights and emissive
  bloom the art bible asks for, exports to Windows from Windows, MCP exists and runs with
  the CLI. The smallest boilerplate for a 2D game of this shape.
- consequences: assets flat 2D with small grid values (bloom-ready); test scenes
  `.tscn` with few nodes; budget target: 120–150 draw calls, ~100–200 MB peak RAM,
  Windows build 60–100 MB unzipped.

## Budgets
- Draw calls: aim 120–150 in the opening screen.
- Memory: peak ~200 MB, steady ~150 MB; saves are tiny (no screenshots, states in JSON).
- Build size: exported Windows: 60–100 MB (7z, Godot 4 base ~5–9 MB compressed per stack.md).
- Loading: menu to playable under 2 s on an average PC.

## Project structure
```
game/
  main/          # Game.tscn, Player.tscn, enems/
  levels/        # the one large level, checkpoints as TDC markers
  systems/       # rewind, traps, devices, sound devices
  ui/
  scenes/        # screens
src/             # .gd scripts if any live here during dev
export_presets.cfg
```

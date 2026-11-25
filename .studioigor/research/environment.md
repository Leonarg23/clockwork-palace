# Environment — research (2026-11-25)

Game: 2D metroidvania, engine: Godot 4.7.2 (2026-08-18). Platform: PC, Windows.
Queries in English; package registries used where available.

## Findings
- **Godot 4.7.2** (godotengine.org/download/windows, 2026-08-18): Windows x86_64 zip,
  self-contained, no installer, no account. Export: `Godot_v4.7.2-stable_win64.zip` from
  github.com/godotengine/godot/releases/tag/4.7.2-stable. For export from the editor to
  Windows we tried `Godot_v4.7.2-stable_export_templates.tpz` (envcheck expects it at
  `%APPDATA%\Godot\export_templates\4.7.2.stable`); the 1.2 GB download failed with a
  PowerShell memory error here — exported builds were made in-headless anyway (see PITFALLS).
- **GUT 9.7.1** (github.com/bitwes/Gut/releases/tag/v9.7.1): CLI via
  `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`.
  Note: the base class is `res://addons/gut/test.gd` in 9.7.x (no `gut_test.gd`).
- **gdtoolkit 4.5.0** (pip, Windows): `gdlint`/`gdformat` land in
  `C:\Users\GLEB\AppData\Local\Python\pythoncore-3.14-64\Scripts`, shimmed to
  `~/.local/bin`.
- **godot-mcp 0.1.1** (@coding-solo/godot-mcp on npm, 2026-11-25): MCP server
  `Coding-Solo/godot-mcp` for reading files, running scenes, screenshots —
  works through the OpenCode global config; on this machine it runs via
  `C:\Users\GLEB\Programs\node\godot-mcp\node_modules\@coding-solo\godot-mcp\build\index.js`.
  Alternative: `Coding-Solo/godot-ai` — Mac/Linux focused in the docs, not verified here.
- **Pillow 13.0.0** (pip) — used by `refs.py palette` substitute during phase 2 (no ImageMagick).
- **Windows specifics**: `godot` on PATH via `~/.local/bin\godot.cmd`;
  `godot --path . --resolution ... --script res://tools/capture.gd` needs a window
  (works with the user logged in, session displays).

## What this changes
- Homebrew is macOS-only: brew gates are `--skip`ped on Windows.
- Instead of editor-MCP "one human click", the agent drives the engine through
  `godot` CLI commands (the MCP is registered globally; if it stays disconnected, the
  commands are the fallback).
- Export templates: not installed (OutOfMemory on 1.2 GB download); `BUILD` uses
  `--headless --export-release` where possible and the editor on the user's machine.

## Sources
- https://godotengine.org/download/windows/ (Godot 4.7.2)
- https://github.com/godotengine/godot/releases/tag/4.7.2-stable
- https://github.com/bitwes/Gut/releases/tag/v9.7.1
- https://registry.npmjs.org/@coding-solo/godot-mcp (0.1.1)
- https://github.com/Coding-Solo/godot-mcp
- https://pypi.org/project/gdtoolkit/ (4.5.0)
- https://pypi.org/project/pillow/ (13.0.0)

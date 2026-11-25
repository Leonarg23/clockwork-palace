# Stack — research (2026-11-25)

Game: 2D side-view metroidvania, PC (Windows), keyboard + gamepad, flat painted art with
2D lights, bloom and dust particles. One large handcrafted level. Single-player.

## Findings
- **Godot 4.7.2** (2026-08-18, Windows x86_64, MIT): self-contained, no installer, no account.
  Scenes and resources are text (`.tscn/.tres/.gd`); headless CLI export (`--headless
  --export-release`); 2D lights (`PointLight2D`, `CanvasModulate`), `WorldEnvironment` glow,
  GPUParticles2D, parallax; Windows export from Windows works out of the box.
- **Godot MCP**: community server `Coding-Solo/godot-mcp` (Node/TypeScript, MCP) exposes
  run/edit/scene tools; a second option is `godot-mcp-pro`. Freshness of each — UNVERIFIED
  beyond the README; we can fall back to CLI + file edits.
- **Defold 1.14.1** (GitHub releases, 2026): tiny runtime, Lua, text collections, `bob.jar`
  builds from the CLI, editor HTTP API. Strong 2D, but a smaller model corpus and fewer
  ready-made metroidvania samples.
- **Phaser 4.2.1** (npm `phaser@latest`, 2026): web-first, fast iteration, Playwright gives
  frames and input; desktop needs Electron/Tauri; 2D lighting/parallax and editor tooling are
  DIY compared to Godot.
- **Unity 6.3 LTS** (6000.3.29 line on the archive page, 2026): huge ecosystem and assets;
  YAML scenes with GUIDs, editor-driven, account + license, MCP options vary by plan.
  Works on Windows, but the agent needs the GUI for most scene work.
- **PC storefront requirements** (Steam/itch) are re-checked in phase 10; nothing here blocks
  a Windows build.

## What this changes
- Web is not a target, so Godot's web-export limits and Phaser's wrapper problem do not matter.
- Godot is the default: text-first, CLI export, 2D lighting matches the art bible, zero
  account friction. Unity is the honest alternative only if the user wants its ecosystem;
  Defold if build size and startup time become the priority; Phaser if the user prefers
  TypeScript and a browser-first workflow.
- The art bible needs 2D lights + emissive bloom + parallax + particles: all native in Godot,
  all doable in Unity, mostly DIY in Phaser, doable in Defold with shaders.

## Sources
- https://godotengine.org/download/windows/ (Godot 4.7.2, 2026-08-18)
- https://github.com/defold/defold/releases/latest (1.14.1)
- https://registry.npmjs.org/phaser/latest (4.2.1)
- https://unity.com/releases/editor/archive (6000.3.29, 6000.6.x, 6000.7.0)
- https://github.com/Coding-Solo/godot-mcp (README, 2026-11-25)

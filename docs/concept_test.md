# Concept test scene

Separate test of the core idea: a short corridor where the palace speaks through broadcasters.

## Launch

- In the menu: `C` or gamepad `Y`.
- Direct run: `godot --path . res://scenes/gyms/concept_gym.tscn`.
- Capture: `tools/inputs/concept.json` drives movement, two ability presses and a choice.

## What is checked

- Right Shift or gamepad `X` gives an immediate visual and sound cue.
- A second press during `0.35 s` is rejected with its own cue.
- The dial shows the remaining cooldown.
- Entering a broadcaster zone plays a short fragment with a caption.
- A random event offers one or two choices. The player may miss fragments between runs.
- Heard clip ids are saved in `user://clockwork_palace/broadcast_seen.json`.

## Editing the story

Fragments and events live in `data/broadcasts.json`. Keep lines short: the sound and the pause matter more than the words. New pools can be added with a `pool` id used by broadcaster zones.

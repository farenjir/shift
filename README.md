# Shift — Prototype 0.2

First-person greybox path (~5 minutes): fast move, shotgun, chasing enemies, exit. No final art. No Shift mechanic yet.

Docs: [`.idea/context/01.init.context.md`](.idea/context/01.init.context.md) (why) · [`.idea/docs/01.init.docs.md`](.idea/docs/01.init.docs.md) (what)

## Open

1. Install [Godot 4.3+](https://godotengine.org/download) (Compatibility / Standard).
2. Godot → **Import** → select `shift/project.godot`.
3. Press **F5** (main scene is `scenes/level_01.tscn`).

## Controls

| Action | Key |
| --- | --- |
| Move | W A S D |
| Look | Mouse |
| Shoot | Left click |
| Free / recapture mouse | Esc |

Reach the far room for **CLEAR**. Death or clear reloads the scene.

## Readable placeholders

- You: dark blue capsule (almost unseen in first person)
- Gun: dark box in front of the camera
- Enemies: red capsules
- Rooms: dark grey CSG, dimmer toward the arena, warmer at the exit

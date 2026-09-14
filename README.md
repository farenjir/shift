# Shift — Slice 1.0

Five-minute first-person path: Backrooms yellow, three weapons, armor, exploding barrels, two Shift beats. Original names and audio — not a Doom remake.

Docs: [`.idea/context/01.init.context.md`](.idea/context/01.init.context.md) (why) · [`.idea/docs/01.init.docs.md`](.idea/docs/01.init.docs.md) (what)

## Open

1. Install [Godot 4.3+](https://godotengine.org/download) (Compatibility / Standard). Project is set to 4.7.
2. Godot → **Import** → select `shift/project.godot`.
3. Press **F5** (main scene is `ui/title.tscn`). **Start** loads `scenes/level_01.tscn`.

Sandbox greybox (not the F5 scene): `scenes/main.tscn`.

## Controls

| Action | Key |
| --- | --- |
| Move | W A S D |
| Look | Mouse |
| Shoot | Left click |
| Weapon 1 / 2 / 3 | `1` pistol · `2` shotgun · `3` nailer (must be picked up first) |
| Next / previous weapon | Mouse wheel, or `E` / `Q` |
| Pause | Esc — resume, mouse sensitivity, quit to title |

Ammo is limited. Shotgun and nailer will not fire at 0 (dry click). Pistol starts with 40 bullets. Shotgun is on a desk in room B. Nailer appears after the first Shift.

Death opens **YOU DIED** (time + kills). The exit in F opens **CLEAR** (time, kills, shifts, secrets x/2). Restart and Title go through the `Game` autoload — the player script does not reload the scene itself.

## Readable placeholders

- You: dark blue capsule
- Pistol / shotgun / nailer: distinct viewmodel boxes
- Stain: red chaser · Hum: sick yellow-green kite · Locker: dark brown tank
- Rooms: damp carpet, mono-yellow walls, stained tiles, buzzing fluorescents
- HUD: big dirty-yellow **AR / HP / AM** + weapon slots

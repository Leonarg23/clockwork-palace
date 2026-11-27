# Playtests

One session — one section. The user's feedback — verbatim. The first question is always "is it fun?".

## PT-01 — 2026-11-28 — vertical slice (menu -> level_01)
- build: b34921a · run: `godot --path .`
- what we tried: menu, movement (A/D, Space), world rewind on the broken bridge (Tab, 3 charges), three checkpoints, goal clock at the end.
- is it fun? … · feedback (verbatim): "Рестарт в конце не работает, в середине - не знаю. Не видно работы перемотки времени: я не увидел рабочей механики, перед подсказкой ничего не происходит. Прыжки работают вроде хорошо, но надо изменить уровень, чтобы четко понять как играется платформинг. Хочется понять, как будет выглядит игра. Думаю, стоит добавить такую механику времени, чтобы она требовала несложного тайминга прожатия. Чтобы механика была легка в понимании, но сложно в ней добиться совершенства. Секретки за усложнением (Hollow Knight и не только)."
- conclusions -> actions:
  1. R restart broke after the goal (`_done` early return) and could miss a physics frame -> moved to `_unhandled_input`.
  2. Rewind "did nothing": the bridge's whole-past history was evicted by the 240-frame cap long before the player reached it -> fallen tiles no longer record, the seeded past stays.
  3. Level rebuilt around readable platforming (jump chain, height steps, two secret gears).
  4. New M13 "time stop on the beat": Shift freezes the world 0.7 s, a perfect beat press gives 1.4 s and refunds the charge.

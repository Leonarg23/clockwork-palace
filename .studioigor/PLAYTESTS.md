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

## PT-02 — 2026-11-28 — slice v2 (rewind visible, beat stop, platforming)
- build: e25878b · run: `godot --path .`
- what we tried: rewind at the broken bridge, platforming chain, beat dial (Shift), two secrets, pendulum corridor.
- is it fun? … · feedback (verbatim): "Отлично! Можно добавить механику, что дается сначала 2 заряда одной из абилок. Потом мы найдем больше. От чекпоинта к чекпоинту дается ограничение зарядов (выход в мастерство, опять же скиловый игрок больше сможет пройти сложные сегменты на меньшем количестве зарядов. Потом добавим постепенное появление абилок и раскрывающее геймплей). Отличная идея с падающими платформами. Надо на них реально добавить визуализацию разрушения (старения). Они должны падать по времени. И добавим платформу, с которой придется прыгать: она начнет падать раньше полного прохода. Абилку на шифт надо тоже градировать. Пусть сначала замедляет, а потом потребуется остановка времени полная. Плиты надо будет точно лучше подготовить визуально: они пока плохо читаются, не видно, что поднимаются с анимацией. Секретки пока неявно сложны и скрыты, но вижу, что работают. Надо проверить на абилках, что получение бонуса сложнее. Мб, на тестовом уровне здесь сделать развилку для 2-го заряда замедления. Вначале надо сделать проходимый фрагмент с замедлением для 1-го заряда. Потом более сложный, а дальше развила или проходи сложный фрагмент с 1-м зарядом."
- conclusions -> actions:
  1. Charges: start with 2, checkpoint refills to the cap (not above), a pickup raises the cap to 3.
  2. Shift tiers: slow (0.3x, 1.3 s) first, full stop after the fork reward; perfect beat extends and refunds.
  3. Aging platforms: cracks, shake, 1.8 s timer, fall; two pit platforms, one narrow enough to force a jump.
  4. Bridge restore is animated: at rewind start the tiles get a 60-frame path from their fallen spot up to the origin, plus a brass flash on lock.
  5. Fork: slow gauntlet (1 charge) -> hard pair -> optional climb with the stop upgrade and a secret.

## PT-03 — 2026-11-28 — slice v3 (charges, tiers, aging)
- build: 8e8c3a8 · run: `godot --path .`
- what we tried: aging platforms, slow/stop tiers, charge caps, fork.
- feedback (verbatim): "Теперь уже вырисовываются механики, и лучше работает всё. Смущает, что плиты стареют, только когда на них ступает игрок. Как передать билд для теста."
- conclusions -> actions:
  1. Aging no longer waits for a step: a platform arms when the hero is within its trigger radius, then falls on its own timer (bridge 2.4 s, pit platforms 2.2 s). Stepping on it also arms it.
  2. Export a Windows build and hand it over as a zip with a controls README.



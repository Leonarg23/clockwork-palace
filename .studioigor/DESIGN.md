# Design — Clockwork Palace

A living document. Changes after playtests — with a line in "Changelog".

## Mechanics
<!-- Statuses: idea → spec → gym → playtest → locked, or cut. tier: mvp — needed
for the vertical slice; full — later. Before a mechanic — research research/mech-<id>.md. -->
| id | mechanic | tier | pillar | status | scene | notes |
|---|---|---|---|---|---|---|
| M01 | Movement: walk, jump, coyote time, jump buffer, ledge grab | mvp | Time is a tool | idea | | the feel is the product |
| M02 | Rewind: rewind the world a few seconds while the hero stays put | mvp | Time is a tool | idea | | core hook; charges, not free |
| M03 | Winding key: melee tool, also winds mechanisms | mvp | Enemies are puzzles | idea | | weak damage, strong utility |
| M04 | Hook: pull distant mechanisms, cross gaps | mvp | A palace split in two | idea | | opens vertical routes |
| M05 | Gear: place, carry and swap a gear to change a machine | mvp | Enemies are puzzles | idea | | puzzle tool |
| M06 | Enemy rules: one readable pattern and one weakness per type | mvp | Enemies are puzzles | idea | | 6–8 types in the demo |
| M07 | Trap: a placed device that triggers on an enemy's path | mvp | Enemies are puzzles | idea | | rewards rewind setups |
| M08 | Checkpoints: heal, refill rewind charges, respawn | mvp | Time is a tool | idea | | death costs time only |
| M09 | Sound devices: short recorded lines, real-time camel reactions | mvp | Few words, many sounds | idea | | story delivery |
| M10 | Boss: the great clock as a machine puzzle | full | Time is a tool | idea | | one boss for the demo |
| M11 | Surgical rewind: rewind one object or limb, not the whole world | mvp | Time is a tool | idea | | signature hook |
| M12 | Trophy mechanisms: a solved enemy yields its mechanism as a tool | full | Enemies are puzzles | idea | | signature hook |
| M13 | Beat stop: Shift freezes the world 0.7 s; a press on the beat gives 1.4 s and refunds the charge | mvp | Time is a tool | playtest | | easy to press, hard to master; secrets behind perfect stops |

## Game designer ideas
<!-- references/gamedesigner.md. Statuses: proposed → approved → M## | rejected (why) | deferred.
Do not propose rejected ideas again. Do not implement unapproved ones. -->
| id | idea | why it's fun | cost S/M/L | point (phase) | status |
|---|---|---|---|---|---|
| G01 | Surgical rewind: rewind one object or limb, not the whole world | precision time surgery feels clever, not like a retry button | M | 1 | approved → M11 |
| G02 | Trophy mechanisms: a solved enemy yields its mechanism as a tool | progress comes from understanding, not numbers | M | 1 | approved → M12 |
| G03 | The key must be wound between hits | combat becomes a rhythm with a vulnerable wind-up | S | 1 | rejected: extra friction on every fight, M11 already rewards timing |
| G04 | Enemies remember the rewind and adapt | a puzzle cannot be solved twice the same way | M | 1 | rejected: doubles enemy logic cost, risks unreadable fights |

## Content
<!-- phase 8 (references/production.md): one line per unit. Statuses: sketch → blockout → art → final. -->
| id | new | signature moment | difficulty 1–10 | axes of difference from the neighbor | story beat | status |
|---|---|---|---|---|---|---|

## Progression and meta
- Tools open the world: key → hook → gear → rewind upgrades. No stats, no XP.
- Each tool also changes combat: hook pulls shields away, gear jams an enemy's mechanism, rewind resets a pattern.
- Shortcuts loop back to checkpoints; the map is one large handcrafted level.

## Economy
<!-- resource: sources → sinks, rate (a guess is fine) -->
- Rewind charges: 3 at start, refilled at checkpoints; no other currency in the demo.
- Health: small pool, restored at checkpoints; enemies drop nothing.

## Difficulty
- philosophy: main path fair, secrets and the boss demanding.
- axes: execution (platforming, timing) + information (reading enemy rules); no stat scaling.
- failure: death returns to the last checkpoint without losing progress or tools.

## Mechanic specs
### M02 — Rewind (world-only)
- hypothesis: player holds rewind; the world rewinds ~2 s while the player stays — pillar: Time is a tool · controls: Tab, rewind button, hold+Tab
- rules: rewind applies to transforms of the world; 0 for player; charges 3, 0.75 s each
- parameters (data/mech/rewind.tres): duration 2.0, charge 0.75
- feel: dust flash, duration 1 s
- acceptance: die, press rewind, enemies back to death state ≤0.1 s
- research: research/mech-M02.md

### M03 — Key
- hypothesis: player winds before attack — a puzzle, not a button mash — pillar: Enemies are puzzles
- controls: E — wind, S — attack; the swing only attacks from the wind
- parameters (data/mech/key.tres): swing 0.15, wind 0.2
- feel: attack ~120 ms, wind sound cue
- acceptance: attack without wind is impossible
- research: research/mech-M03.md

### M04 — Hook
- hypothesis: the player pulls meshes toward the world, opens vertical routes — pillar: A palace split in two
- parameters (data/mech/hook.tres): length 3.5, speed 0.5
- acceptance: pull from 3 m to 3.5 m range, climb

### M05 — Gear
- hypothesis: carry the gear and use as the third attack — pillar: Enemies are puzzles
- rules: pick up gear from defeated gears, carry only one

### M06 — Enemy rules
- hypothesis: each enemy has one readable rule, one exploitable weakness — pillar: Enemies are puzzles
- acceptance: 6–8 types, each with one rule visible in a gym

### M07 — Trap
- hypothesis: plant traps, lure enemies — pillar: Time is a tool
- rules: 1 trap at a time, placed on the ground, triggers on touch

### M08 — Checkpoints
- hypothesis: safe respawn points without loss — pillar: Time is a tool
- acceptance: one per 5 min of gameplay, no loss of progress or tools

### M10 — Boss
- hypothesis: the great clock is a machine puzzle — pillar: Time is a tool
- rules: 1 boss, health 3

### M11 — Surgical rewind
- hypothesis: rewind one object instead of the world — pillar: Time is a tool · signature hook

### M12 — Trophy mechanisms
- hypothesis: a solved enemy yields its mechanism as a tool — pillar: Enemies are puzzles · signature hook

### M01 — Movement
- controls: keyboard + gamepad, coyote time, jump buffer, ledge grab
- research: (movement in phase 6 mechanics, M01)

### M13 — Beat power (slow -> stop)
- hypothesis: one button, one readable beat; mastery is pressing exactly on the notch — pillar: Time is a tool
- controls: Shift; the hand on the dial passes the notch every 1.2 s
- tiers: 1 — slow the world to 0.3x for 1.3 s; 2 — full stop for 0.7 s (unlocked at the fork reward)
- charges: start 2, checkpoint refills to the cap, a pickup raises the cap to 3; a perfect press (within ±0.07 s of the beat) extends the effect and refunds the charge
- frozen: pendulums, bridge collapse, aging platforms; the hero moves normally
- acceptance: a player who saw the dial presses on the beat within 10 tries; a perfect stop is felt as "ИДЕАЛЬНО"
- open: sound cue for the beat, a secret only reachable with a perfect stop

## Changelog
| date | what | why |
|---|---|---|
| 2026-11-25 | concept, story skeleton, draft mechanics and scope | phase 1 |

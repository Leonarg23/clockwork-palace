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
<!-- ### M01 — Name
what · why (pillar) · controls · rules · parameters (in data files) ·
acceptance criteria · "feel" (targets) · research: research/mech-M01.md -->

## Changelog
| date | what | why |
|---|---|---|
| 2026-11-25 | concept, story skeleton, draft mechanics and scope | phase 1 |

# PART XXXIV — A1, the jump-over (2026-12-08)

Branch `freebuff/p34-jump`, based on **`062d3d0`** — the build deployed at
`https://geefense.github.io/Sound-Clash-Brawl-Preview/` when this pass started. Nothing shipped
is changed: both new knobs are URL-only and default to the bytes `062d3d0` already runs.

## 1. What was added

| file | change |
| --- | --- |
| `godot/scripts/TestArena.gd` | `&jump_pass=<metres>` parse (`parse_jump_pass`, `-1` = not asked), `&jump_fwd=<px/s>` as the owner-facing spelling of the existing `&jumpfwd=` (one variable, `_jump_fwd`), both applied to BOTH fighters in `_apply_jump_test_overrides()`, `jump_pass_override` in `window.SC_BOOT`, and the setters `qa_set_jump_overrides(pass_m, fwd)` / `qa_jump_state()` for probes |
| `godot/scripts/BaseFighter.gd` | the two shipped numbers named once: `JUMP_FORWARD_SPEED_DEFAULT 220.0`, `JUMP_PASS_HEIGHT_DEFAULT 0.30`; the exports now default to those. No value changed |
| `godot/tools/p34_jump_sweep.gd` | the sweep, the traces and the extras |
| `godot/tools/p34_flag_check.gd` | pure parse gate: an absent, empty, bare, misspelled or non-numeric parameter must leave the shipped jump alone |
| `qa/p34-jump/jump_sweep_summary.csv` | one row per trial (~130 trials) |
| `qa/p34-jump/jump_sweep_ticks.csv` | one row per physics tick for the traced trials |

The gate check is 24/24 PASS (`?jump_pass=` → not asked, `?jump_pass=`/`?jump_pass=abc`/
`?JUMP_PASS=0.1` → not asked, `?jump_pass=0` → a real 0, `?jump_pass=9` → clamped 2.0;
`?jump_fwd=` and `?jumpfwd=` both reach the same variable, `?jump_fwd=-10`/`abc` → not armed).

**Boot with no flag:** pass height **0.300 m**, forward **220.0 px/s**, apex **0.75 m / 44 ticks** —
the shipped jump. Every row in every sweep reports the same measured apex **0.786 m** and the same
**46** ticks from takeoff to the first grounded tick, so the arc, the camera and the airtime did
not move at any setting tested.

## 2. The 160 px failure, reproduced on the baseline

Parked L!ckshot, mid-stage, Fighter 1 holding forward, both directions (identical mirrored):

* pass-through window: sole above 0.30 m from tick 5, back under at **tick 40** (0.255 m);
* at that tick the bodies are **13.3 px** apart (inside the 64 px pushbox gap), so the arena's
  separation fires with the two centres still 13.3 px apart: **P1 706.7 → 683.2 (−23.51 px)**,
  **P2 720.0 → 747.2 (+27.18 px)**, both in one tick;
* from there both drift forward 1.83 px/tick at a locked 64 px gap and land at tick 46;
* final x1 **692.3**, i.e. **64.0 px short of L!ckshot's centre**. The sides never swap.
* **snap: 23.5 px backwards in one tick (t40)**, plus the defender's 27.2 px forward.

That is the same "lands short and gets shoved back" the owner saw, and the reason: 128.3 px of
forward travel inside a 160 px face-off.

## 3. Axis A — pass height only, forward speed untouched at 220 px/s

| pass height | crosses | side switch | land travel | past centre at rest | snap |
| --- | --- | --- | --- | --- | --- |
| 0.30 shipped | no | — | 132.3 px | −64.0 px | 23.5 px back @t40 |
| 0.25 | no | — | 132.3 px | −64.0 px | 25.4 px back |
| 0.20 | no | — | 132.3 px | −64.0 px | 25.4 px back |
| 0.15 | no | — | 132.3 px | −64.0 px | 27.2 px back @t42, 1 backwards tick |
| 0.14 | no | — | 132.3 px | −64.0 px | 27.2 px back @t42, 1 backwards tick |
| **0.13** | **yes** | **t43** | **203.7 px** | **+75.0 px** | 35.0 px forward @t43 |
| 0.12 / 0.11 / 0.10 / 0.09 / 0.08 | yes | t43 | 203.7 px | +75.0 px | 35.0 px forward @t43 |
| 0.05 / 0.02 | yes | t43 | 201.8 px | +71.3 px | 33.1 px forward @t44 |
| 0.00 | **no** — bodies end 12.4 px apart, overlapping | t43 | 172.4 px | +12.4 px | 7.4 px |

* **Smallest successful pass height: 0.13 m** (0.14 m fails). 0.13 m down to 0.08 m are
  byte-identical in outcome — a plateau — so 0.13 is the edge of the working region, not a lucky
  grid cell. **0.10 m** is the same behaviour with three hundredths of margin.
* **`&jump_pass=0` is not usable**: with no immunity at all the pushbox never re-arms exactly on
  the ground (the sole has to be *above* 0) and the two bodies finish inside one another, 12.4 px
  apart. Never ship 0.
* The 35 px snap at t43 is the same push-separation code the baseline already runs: the jumper's
  own motion (3.67 px) carries his centre 1.4 px past L!ckshot's on the tick the window closes, and
  the split then finishes the swap by 31.32 px on each body. It is forward, not backwards, and it
  replaces the baseline's 23.5 px backward shove.

## 4. Axis B — forward speed only, pass height untouched at 0.30 m

| forward speed | crosses | side switch | land travel | past centre at rest | snap |
| --- | --- | --- | --- | --- | --- |
| 220 shipped | no | — | 132.3 px | −64.0 px | 23.5 px back |
| 230 | no | — | 136.2 px | −64.0 px | 26.8 px back |
| 232 | no | — | 136.9 px | −64.0 px | 27.4 px back |
| **236** | **yes** | **t40** | **216.2 px** | **+87.6 px** | 35.3 px forward |
| 240 | yes | t39 | 218.0 px | +88.0 px | 34.0 px forward |
| 250 | yes | t38 | 222.4 px | +89.0 px | 30.7 px forward |
| 265 | yes | t35–36 | 228.0–229.1 px | +90.5 px | 24.8–25.9 px forward |
| 282 | yes | t34 | 236.6 px | +92.2 px | 20.3 px forward |
| 300 | yes | t31 | 244.5 px | +94.0 px | 14.5 px forward |

* **Smallest successful forward speed: 236 px/s** (+7.3 % over the shipped 220). **240 px/s** is
  the same outcome with a rounder number.
* A combined pass+speed pair was never needed, so no combined grid was run.

## 5. Face-offs and the extras

Face-off table (parked, +X; shipped / pass 0.10 / forward 240) — "cross" + distance past centre:

| gap | shipped | `&jump_pass=0.10` | `&jump_fwd=240` |
| --- | --- | --- | --- |
| 120 px | cross +86.0 (snap 20.5) | cross +75.0 (snap 15.0) | cross +88.0 (snap 14.0) |
| **160 px** | **block −64.0 (23.5)** | **cross +75.0 (35.0)** | **cross +88.0 (34.0)** |
| 200 px | block −64.0 | block −64.0 | block −64.0 |
| 260 px | block −87.6 | block −87.6 | block −72.0 |

So the change widens the crossing band from ≤120 px to ≤160 px and leaves longer gaps untouched.

* **Retreating defender** — shipped and both candidates all end `defender_escaped`: L!ckshot keeps
  his 64 px cushion, landing travel 171.2 px vs his walk, **no backwards ticks, no forced overlap**.
  A defender who walks away still escapes the jump.
* **Pinned at the wall** (L!ckshot on the stage limit, +X cases): shipped is `blocked_short` — he
  gains 95.3 px and is then shoved back **54.4 px in one tick**, 5 backwards ticks (+X) / 13 (−X).
  With `&jump_pass=0.10` it **crosses**: 160.0 px travel, lands 64.0 px past centre, and the
  *defender* is the one displaced — **31.5 px (+X) / 62.9 px (−X) in a single tick** by the
  existing uncapped split. That is the visible snap to watch for on the Chromebook; the existing
  `&landing_cap=1` spreads it (see §6). Nobody leaves the stage box; no body gets stuck.
* **Neutral jump** and **open forward jump (400 px apart)**: identical to shipped at both candidate
  settings — 0.0 px and 172.4 px travel, 160.0 / 227.6 px final gap, zero push. The change is
  confined to jumps that actually meet the other body.

## 6. If the 35 px landing shove looks bad, the cap already exists

The winner (`&jump_pass=0.10`) plus the existing PART XXIX `&landing_cap=1`:

| | crosses | side switch | land travel | past centre at rest | snap | max push/tick |
| --- | --- | --- | --- | --- | --- | --- |
| pass 0.10, uncapped | yes | t43 | 203.7 px | +75.0 px | 35.0 px | 31.32 px |
| pass 0.10, `&landing_cap=1` | yes | t43 | 189.7 px | +64.0 px | **8.0 px** | **4.33 px** |

Same crossing, spread over ~8 ticks instead of one. Not proposed here — reported, because it is the
existing answer to the shove and needs no new constant.

## 7. What the owner can compare on the Chromebook

All three are inert unless the parameter is present, so the plain link stays `062d3d0`:

```
?fighter=2d&shot=night_painted&stage=wide                      (shipped: still lands short)
?fighter=2d&shot=night_painted&stage=wide&jump_pass=0.10       (axis A)
?fighter=2d&shot=night_painted&stage=wide&jump_fwd=240         (axis B)
?fighter=2d&shot=night_painted&stage=wide&jump_pass=0.10&landing_cap=1   (A without the shove)
```

Measured minima are 0.13 m and 236 px/s; 0.10 m and 240 px/s are the same behaviour one step in.

## 8. Checks actually run (all on this branch, all green)

| check | result |
| --- | --- |
| `p34_jump_sweep.gd` | ~130 trials + traces + extras, exit 0; CSVs written |
| `p34_flag_check.gd` | 15 pass + 9 forward cases, 0 FAIL — gates OK |
| `load_clock_check.gd` | 17 checks, 0 failed (the PART XXXIII clock fix is intact) |
| `billboard_quad_check.gd` | 22 checks, 0 failed (BOX pose/hitstop intact) |
| `qa_anim_hold_check.gd` | 15 checks, 0 FAIL |
| `live_match_check.gd` | 935 checks, 0 FAIL — ALL LIVE MATCH CHECKS PASSED |

Not run: a browser capture of any candidate (no deployed build carries these flags yet) and any
touch of Night Stage Wide's art — the match itself was only ever read.

## 9. Caveats

* `max_dx1` (the snap) moves by ~1 px between runs (e.g. 35.0 vs 33.9) because a trial starts on
  whatever physics frame the previous one ended on. Crossed/blocked, the side-switch tick, travel
  and every resting position were identical across runs.
* The 160 px crossing works because the jumper's centre passes L!ckshot's centre on the last
  immune tick. That is a real edge, not an artefact: 0.14 m fails on exactly that 1.4 px. A defender
  stepping into the jump will still stop it — which is the shipped rule and was not changed.
* `jump_air_ticks` is still 44 while the measured takeoff-to-grounded is 46 ticks in the probe
  (it counts the press tick and the landing tick). That measurement is identical at every setting.

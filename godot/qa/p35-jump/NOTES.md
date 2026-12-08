# PART XXXV A — the jump-over, measured against the real L!ckshot

Worker A report, 2026-12-08. Branch `freebuff/p35-jump`, based on the deployed `230e79a`.

## 0. The owner's report, and what it turned out to be

> "The jump_fwd=250 candidate still didn't let me reliably clear L!ckshot in a regular match."

It is not unreliable. Against the shipped L!ckshot it **cannot** work, at any forward speed a
human would accept, and the reason is arithmetic:

* `jump_forward_speed` is **220 px/s** — the same number as Feedback's own `walk_speed`, and only
  15 px/s above L!ckshot's `walk_speed` (205 px/s).
* The airborne pass window (sole above 0.30 m) is **35–36 ticks** of the 44-tick arc, i.e.
  roughly 0.6 s.
* The Counter-Puncher (the shipped default, `MatchSetup.ai_mode = 1`) **walks backwards** at
  205 px/s as soon as its delayed read puts Feedback inside 120 px (`JAB_RANGE * 0.8`).
* Net closing rate is therefore **15 px/s at the shipped speed, 45 px/s at 250** — about
  **11–33 px over the whole jump**. A 160 px face-off needs 96 px of closing (the 160 px gap
  minus the 64 px `BODY_GAP` the bodies may finish on) and **160 px of travel to swap centres**.
  No forward speed a human would accept closes that against a defender who keeps walking away.

There is a **second, independent blocker** underneath the first, and it is the one that survives
the retreat being dealt with: crossing needs

```
forward_speed / 60 × pass_window_ticks > gap
```

The pass window is `44·√(1 − 0.30/apex)` ticks — 34.1 at the shipped 0.75 m, i.e. the 40-tick
window the trace reports once the press and landing ticks are counted. At 220 px/s that is
**146.7 px of reach**, so a 160 px face-off **cannot** cross at any apex: 0.95 m buys 38.4 ticks,
which is 139 px. It needs **240 px/s** to reach 160 px, and 240 px/s is exactly where the rule
test below starts crossing.

That is why the parked 160 px dummy test "passed" at 250 px/s and the real match never did: the
parked dummy is the one opponent in the game that does not walk away.

## 1. The parked-vs-live trace, side by side

`godot/tools/p35_live_jump.gd --mode=explain`, 160 px, 250 px/s, shipped arc. The parked half
disables the sparring controller; the live half leaves the shipped AI running.

| tick | live P1 x | live P2 x | live gap | parked P2 x | parked gap |
| --- | --- | --- | --- | --- | --- |
| 1 | 568.4 | 720.0 | 151.6 | 720.0 | 151.6 |
| 20 | 647.5 | 720.0 | 72.5 | 720.0 | 72.5 |
| 29 | 685.0 | 723.4 | 38.4 | 720.0 | 35.0 |
| 32 | 697.5 | 733.7 | 36.1 | 720.0 | 22.5 |
| 39 | 726.7 | 757.6 | 30.9 | 720.0 | −6.7 (crossed) |
| landing | 713.9 | 777.9 | 64.0 | 735.4 | 86.0 |

The two runs are **identical for 28 ticks**. At tick 29 the live defender's delayed read finally
says "he is close" and the Counter-Puncher backs up at 3.42 px/tick. From then on the jump gains
0.75 px/tick, so the centres never swap: `switch = -1`, the bodies land inside the 64 px gap, and
the landing split shoves Feedback **back** to the near side. The parked dummy never moves, so the
same jump crosses at tick 35.

Reproduced across 30 seeds per gap, 60–260 px, both directions: **0 crossings**.

## 2. Attempt 1 — the measurement (no gameplay change)

`godot/tools/p35_live_jump.gd` boots the real `TestArena.tscn`, keeps `SparringController` in the
shipped mode 1, varies the AI seed per trial, and drives P1 with the same `Command` a held key
produces. Per jump it records: requested and ACTUAL takeoff gap, both world X values and the sole
height at takeoff/apex/landing, the pass window, the pushbox disengage/re-engage ticks, the
side-switch tick, the landing side, the defender's displacement and its behaviour class.
`&jump_trace=1` prints the same summary in a real match (§7).

Baseline (shipped values, live AI, 30 trials per gap and direction):

| gap | dir | crossings | behaviour seen |
| --- | --- | --- | --- |
| 60–120 | both | 0/30 | retreating (the AI is inside 120 px) |
| 140–180 | both | 0/30 | standing |
| 200–260 | both | 0/30 | approaching |

`250 px/s` (the owner's setting): identical, 0/30 everywhere. `jump_pass=0.02` (the PART XXXIV
setting that crossed a parked dummy): also 0/30 everywhere, because pass height cannot open a
window wider than the airtime.

## 3. Attempt 2, step 1 — +0.10 m and +0.20 m of apex

Measured with the back-walk removed, so the result is the arc and nothing else
(`p35_live_jump_apexhold.csv`, 10 trials per cell):

| apex | 100 px | 140 px | 160 px | 200 px | 240 px |
| --- | --- | --- | --- | --- | --- |
| 0.75 m (shipped) | 10/10 | 10/10 | 0/10 | 0/10 | 0/10 |
| 0.85 m (+0.10) | 10/10 | 10/10 | 0/10 | 0/10 | 0/10 |
| 0.95 m (+0.20) | 10/10 | 10/10 | 0/10 | 0/10 | 0/10 |

Height does exactly what the geometry says and nothing more: the sole is above 0.30 m for
`44·√(1 − 0.30/h)` ticks — 34.1 at 0.75 m, 36.4 at 0.85, 38.4 at 0.95. At 220 px/s that is
**+8 px of reach for +0.20 m of apex**, and a taller arc also lifts the crown and mic tip further
into the HUD band. **Rejected**: it does not change a single outcome class, so it is not worth the
picture.

## 4. Attempt 2, step 2 — the one movement change: `&jump_cross=1`

Everything else is the shipped value: 220 px/s, 0.75 m apex, 0.30 m pass height, 44 ticks,
`BODY_GAP` 64, the same camera, the same stage bounds. One rule in two halves, both off unless the
URL asks:

1. **A grounded body cannot walk away from an opponent who is airborne above the pass height.**
   Only the away component is removed, only within 190 px, only while the sole is above the pass
   height. Walking in, guarding, crouching, attacking and the airborne body are untouched. It
   lives in `TestArena._hold_back_walk()`, in the deferred pass that already runs after both
   bodies have moved, so it reverts a measured displacement instead of trusting a state path.
2. **A jump that cleared the body stays cleared.** If the jumper's centre crossed the opponent's
   centre during the arc, `BaseFighter.jump_passed_over` latches and the landing resolver finishes
   the crossing instead of deciding the side from one tick's ordering. This is what stopped a
   clear jump losing a 1.1 px margin and being shoved back.

A retreat that **started before takeoff** still escapes, because the gap is then already wider
than the arc can close. That is the intended counter-play and it still works (§5).

### Result — live AI, 30 trials per gap and direction, shipped arc

| gap (px) | dir | shipped (220, no rule) | rule only (220) | rule + `jump_fwd=250` |
| --- | --- | --- | --- | --- |
| 60, 80, 100 | both | 0/30 | **30/30** | — (already crosses) |
| 120, 140 | both | 0/30 | **30/30** | — |
| **160** | both | 0/30 | 0/30 — `blocked_short` | **30/30** |
| 180, 200, 220 | both | 0/30 | 0/30 | 0/30 — `blocked_short` |

The 60–140 rows are `p35_live_jump_cross*` (shipped 220 px/s); the 160–220 rows are
`p35_live_jump_cross_f250`. The behaviour mix is in every row: 60–100 are `retreating` (the AI is
inside 120 px and the rule stops it leaving), 120–180 `standing`, 200+ `approaching` — and the
crossing rate does not depend on which, which is the point of the rule.

`jump_fwd=240` also gives **30/30 at 160 px, both directions** (`p35_live_jump_cross_f240`), so
250 has margin. Nothing crosses 180 px: 180 px needs 270 px/s to fit inside the 40-tick window,
and at that point the jump is a different move. **The fix for the owner's report is the rule at
250 px/s; the speed alone is not the fix and the rule alone is not the fix.**

### What the crossing looks like

`--mode=regular`, a real 60 s round on the shipped AI, eight deliberate jumps from 132 px:

```
[jump] gap0 132.4 px  vx0 +220  apex 0.78 m  air 46 t  pass 4..40 (36 t)  switch t31  land FAR  gap 65.5  p2 approaching (+72 px)
```

All eight land FAR; the side switch lands on ticks 27–31; the settled gap is 65.5 px, i.e. the
existing 64 px `BODY_GAP` plus the capped landing resolve, never a teleport.

## 5. Counter-play is unchanged

* **Retreat before takeoff** still escapes: the sweeps record `retreating` defenders escaping from
  160 px and beyond; the 60–120 px retreats only lose because the jump was already committed
   inside a body length.
* **Anti-air / attack** still stops him: the same AI's jab reaches 150 px and its BOX 178 px, and
  an interrupted jump is recorded as `interrupted`, not `crossed`.
* **Neutral jump** (no direction held) is untouched: forward travel 0, so it lands where it took
  off.

## 6. What was NOT touched

Combat values, hitboxes, hurtboxes, attack rects, key bindings, L kick, Character Select, Patois,
HUD, Night Stage Wide, `stage_night_alone.png`, the practice drill, the 60 s round, BOX 9/4/18
(plant 5–8, palm 9–12 with the first of six hitstop ticks, follow-through 13) and the
loading-clock fix. `jump_forward_speed`, `jump_apex_height`, `jump_air_ticks` and
`jump_pass_height` keep their shipped defaults; the PART XXXIV flags keep their defaults. With the
parameters absent `_jump_cross_hold` is false and neither half runs, so the plain link is
`230e79a`.

## 7. Links

Normal speed, no diagnostic flags:

```
?fighter=2d&shot=night_painted&stage=wide                                  baseline (230e79a)
?fighter=2d&shot=night_painted&stage=wide&jump_cross=1&jump_fwd=250        the candidate
```

`jump_cross=1` on its own crosses 60–140 px and **not** the neutral 160 px; the speed is the
second half of the same candidate, not an alternative to it.

Diagnostic only (one console line per jump; nothing else changes):

```
?fighter=2d&shot=night_painted&stage=wide&jump_cross=1&jump_trace=1
```

`jump_trace` prints on every landing: takeoff gap, takeoff forward speed, apex sole height,
airtime, pass window, side-switch tick, landing side, landing gap and the defender's behaviour
class. It writes no position or timer.

## 8. Checks

| check | result |
| --- | --- |
| `p34_flag_check.gd` (extended) | 15 pass + 9 forward + 9 apex + 8 trace + 3 shipped-default assertions, **0 FAIL** |
| `live_match_check.gd` | **935 checks, 0 FAIL** — on the merged integration commit |
| `billboard_quad_check.gd` | **22 checks, 0 failed** — BOX 9/4/18 and the 160/190.31/250.94 px reach baseline |
| `load_clock_check.gd` | **17 checks, 0 failed** — round still 60.0 s |
| `p35_live_jump.gd` | baseline 660 trials + 240 at 250 + 120 at 240 + 120 for the apex test; all exit 0 |

With every flag absent, `_jump_cross_hold` is false, `jump_cross_latch` is false on both bodies
and `jump_passed_over` is never set, so the shipped path is unchanged. `p34_flag_check` also
asserts the shipped defaults read from the constants: pass 0.30 m, forward 220 px/s, apex 0.75 m.

## 9. Caveats

* The Counter-Puncher's decision is delayed and seeded; two trials at the same gap can see a
  standing and a retreating defender. Every table here is 30 seeds per cell, and the behaviour mix
  is reported rather than averaged away.
* The measured takeoff gap is not the requested one: the AI drifts during the settle. The tables
  print the measured value for that reason.
* `switch` is the tick the centres swap, one tick before the drawn feet pass; the landing side is
  the authoritative outcome.
* Headless has no renderer. The camera/HUD claim is measured from `camera.position.x`,
  `camera.fov` and the HUD's own rect helpers, not from pixels.

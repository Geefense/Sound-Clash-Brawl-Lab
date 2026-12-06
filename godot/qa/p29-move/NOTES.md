# PART XXIX — what a landing on L!ckshot actually does (movement agent)

Baseline `6badc1f` (= the shipped `60da951` behavior). Everything here is a headless 60 Hz replay of
the real `TestArena.tscn` with the shipped Counter-Puncher, driven through the same `p1_right` /
`p1_jump` InputMap actions a keyboard drives. Nothing was retuned; the one experiment is behind
`&landing_cap=1` and is off by default.

Reproduce:

```bash
cd godot
godot --headless --path . --script res://tools/landing_probe.gd   # writes qa/p29-move/landing_probe.json
```

`shipped_right_plain` is PART XXVIII's p28 right-wall trace (283 ticks, 6 jumps, crossed), tick for
tick; `shipped_left_plain` is its mirror. The browser run of the same URL is the same physics with
the round announcement prepended (browser row 194 = headless row 88).

## 1. Jump 2, right wall — how far back he goes on contact

| tick | what | number |
| --- | --- | --- |
| 87 | gap the tick before contact | 28.60 px |
| **88** | **the contact tick** | gap 28.47 → **64.00** in one tick |
| 88 | separation's own share of his displacement | **−17.76 px = −1066 px/s** |
| 88 | his net world displacement (his +3.67 forward + the −17.76) | **−14.10 px = −846 px/s** |
| 89 | the very next tick | **+3.54 px (+212 px/s) forward again** |
| 89–93 | every following tick | +3.54 px forward |
| 88–94 | `p1.velocity.x` throughout | **220, unchanged** |

The browser measured the same event as −853 px/s (p28 row 194: `sep1` −17.89, `dx1` −14.22). The
small difference is the announcement-phase AI, not the collision.

**So the −853 does not carry into the next tick.** It is not a velocity, an impulse or hitstun: the
fighter's `velocity.x` never changes, his state stays `JUMP`, and on the next tick he is moving
forward again at 212 px/s. What the trace reports as "px/s" is `dx * 60` for one frame — a single
**position snap of 17.8 px (0.127 m)** that the push separation applies after his own move.

Left mirror, same rows: separation +14.35 px, net +10.68 px, then −3.54 px/tick forward again,
`velocity.x` −220 throughout.

## 2. Which side he lands on, and what actually moved him

He is not thrown backwards by a landing rule. `TestArena._separate_fighters()` fires whenever the
two bodies are inside `BODY_GAP` (64 px) with both soles under `jump_pass_height` (0.30 m), and it
splits the overlap evenly:

```gdscript
dir  = 1.0 if (x2 - x1) >= 0.0 else -1.0     # which way "away from the other body" points
half = (BODY_GAP - |gap|) * 0.5
x1  -= dir * half ; x2 += dir * half          # written straight into global_position
```

- **Jump 2**: at contact he is still on his own side (x1 742.69 < x2 788.93), so `dir = +1` and the
  half-split moves him −17.76 px and L!ckshot +17.76 px. `_resolve_landing_overlap()` — the capped
  260 px/s path — **does not run on this tick**, because it only engages when the lander is already
  `IDLE` at the start of the separation, and on the contact tick he is still `JUMP`.
- **The crossing (jump 6, right wall)**: L!ckshot is pinned at 1209.00, Feedback passes over him
  above the pass height with a closest gap of 0.66 px, and at row 276 his sole drops to **0.255 m**,
  under the 0.30 m pass height. At that instant **x1 1209.93 > x2 1209.00** — by 0.93 px — so
  `dir = −1`, Feedback's target clamps to the stage limit at 1210, and **L!ckshot is the body that
  moves: 1209.00 → 1177.46, −31.54 px in one tick (−1892 px/s)**, then −17.44 and −8.72.
- **Left wall mirror**: x1 70.07, x2 71.00, `dir = +1`, Feedback clamps to 70, and the "one body is
  pinned" branch (`x1 <= STAGE_LEFT + 0.5` → `x2 = x1 + 64`) moves L!ckshot **+63.00 px in one tick
  (+3780 px/s)**.

**The side is decided by the sign of `x2 − x1` on the first tick under 0.30 m — not by approach
direction, momentum or a landing rule.** At the wall those two numbers are 0.93 px apart, so the
crossing is a sub-pixel coin flip; that is also why the two walls snap by different amounts (the
pinned branch handles "Feedback pinned left" and "L!ckshot pinned right", but not the other two
corners).

## 3. The excessive correction

Largest single-tick displacement the separation applies, per run (a body may only be pushed
`LANDING_RESOLVE_SPEED` = 260 px/s = 4.33 px/tick by the capped path):

| case | cap | ticks | jumps | crossed | max body move, one tick | shoves > 4.33 px |
| --- | --- | --- | --- | --- | --- | --- |
| shipped_right | off | 283 | 6 | yes | **−48.39 px (−2903 px/s)** | 7 of 15 |
| shipped_left | off | 283 | 6 | yes | **+62.99 px (+3779 px/s)** | 10 of 14 |
| shipped_right | **on** | 283 | 6 | yes | −4.33 px (−260 px/s) | **0 of 26** |
| shipped_left | **on** | 283 | 6 | yes | +4.33 px (+260 px/s) | **0 of 25** |

The −48.39 px is the jump-5 landing (gap 14.61 → 64.00 in one frame); the +62.99 px is the left-wall
crossing. Both are silent 0.35 m warps a player can see, and both are 11–14× the speed the game's own
landing resolve considers acceptable.

## 4. Retreating mid-stage vs the same setup at the wall

| | mid-stage, L!ckshot retreating (jump 2) | wall, L!ckshot pinned (jump 6) |
| --- | --- | --- |
| gap at takeoff | 96.3 px | 64.0 px (he starts the arc over him) |
| gap at contact | 28.47 px (overlapping) | 0.66 px at the closest, then 0.93 px |
| his world move during the arc | +79 px while Feedback gained +138 px | 0 px (pinned at the limit) |
| who the separation moves | both, 17.76 px each | only L!ckshot, 31.54 px (63.00 px on the left wall) |
| outcome | stays on his own side, `dir` still +1 | Feedback pinned at the limit, far side handed over |
| crossing | no | yes |

The wall does not add a crossing rule. It removes L!ckshot's escape: he can no longer retreat 79 px
during the arc, so the pair's order actually flips in mid-air, and the same half-split then has to
push him out of the way instead of pushing Feedback back.

Controlled check at one 96 px gap (`free_96` / `pinned_96`): from a standstill both cross on the first
jump, because the Counter-Puncher has not started retreating yet — 11.80 px split mid-stage vs
31.54 px + 14.02 + 5.30 at the wall. The retreat, not the wall, is what makes the early jumps fail;
the wall is what lets the late one succeed.

## 5. The smallest fix — `&landing_cap=1` (default OFF)

`TestArena._separate_fighters()` computes the same two targets as shipped, then, only with the flag,
moves each body toward its target with `move_toward(pos, target, LANDING_RESOLVE_SPEED * dt)`. No
target, no gap, no side rule and no jump value changes; a correction that used to land in one frame
now lands over the next few.

Jump 2, right wall, contact tick:

| | shipped | `&landing_cap=1` |
| --- | --- | --- |
| tick 88 | gap 28.47 → 64.00, Feedback −17.76 px (−1066 px/s) | gap 28.47 → **37.14**, Feedback **−4.33 px** (−260 px/s) |
| tick 89 | +3.54 px forward | gap 36.89 → 45.56, −4.33 px |
| tick 90 | +3.54 px | gap 45.31 → 53.97, −4.33 px |
| tick 91 | +3.54 px | gap 53.72 → 62.39, −4.33 px |
| end state | gap 64 at x1 746.05 | gap 64 at **x1 746.05 — identical** |
| whole run | 283 ticks, 6 jumps, crossed | 283 ticks, 6 jumps, crossed — **identical** |

The left mirror behaves the same. The crossing is also capped (L!ckshot yields 4.33 px/tick instead
of 31.54 or 63.00 in one frame) and still happens on jump 6 in the same tick count.

Honest side effect: in the contrived `pinned_96` case the cap costs one extra jump (93 ticks / 2 jumps
vs 47 / 1), because the gentler shove pushes Feedback back over three ticks while he is still below
the pass height, so he lands short and jumps again. In the owner's shipped run — both walls — the cap
changed nothing but the smoothness.

## 6. Checks actually run

- `tools/landing_probe.gd`: 8 runs (both walls × plain/cap, plus `free_96` / `pinned_96` × plain/cap),
  all completed, JSON written.
- `tools/staging_replay.gd`, flag off: right **283 ticks, 6 jumps, crossed**, world p1 +790.0 / p2
  +280.1, wall tick 229, x1 1146.0 / x2 1210.0 at the wall; left mirrored — the same world numbers as
  the committed `qa/staging_replay.json`. The only differences are camera floats in the 4th decimal
  (`cam` −0.0396 vs −0.0397 on row 0, before any landing), so nothing in the separation changed with
  the flag off. `qa/staging_replay.json` was restored rather than recommitted.
- `tools/live_match_check.gd`, flag off: **933 checks, 0 FAIL**, ALL LIVE MATCH CHECKS PASSED.

## 7. Not verified here

No local renderer in this VM (no Xvfb/EGL), so there is **no frame capture** of the snap or of the
smoother landing: the numbers above are the evidence, the visual before/after needs the browser on
`&landing_cap=1`. Nothing here proves how the capped landing *looks* in motion — only that the same
correction is applied over 4 ticks instead of 1 and that the end state and the run length are
unchanged.

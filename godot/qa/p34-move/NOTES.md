# PART XXXIV — the stuck-looking movement (Agent 2, diagnostic)

Branch `freebuff/p34-move`, based on **`062d3d0`** (deployed `preview/sprite-test`). This pass
changes **no gameplay value**: walk speed, `BODY_GAP`, the two wall limits, the jump arc, the pass
height, the camera follow/clamp and every move are exactly as shipped. The only additions are a
probe, an inert-by-default read-out flag, its rows and this note.

| added | what it is |
| --- | --- |
| `godot/tools/p34_wall_pin.gd` | controlled push/walk/jump runs, one row per physics tick, both bodies + camera + the separation correction the arena actually applied |
| `godot/scripts/TestArena.gd` (`&p34trace=1`, `qa_set_p34_trace()`) | one console line every 6 physics ticks with the same numbers, for reading off a browser run. Off = no work beyond one boolean check; it only switches the existing `landing_debug` recorder on |
| `godot/qa/p34-move/wall_pin_rows.csv`, `wall_pin_summary.json` | every per-tick baseline row (1250 ticks over 9 cases) and the per-case summary; the probe's own full `wall_pin.json` is regenerated locally and deliberately left out of the commit |

Run:

```
cd godot
/tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . --script res://tools/p34_wall_pin.gd
/tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . --script res://tools/p34_wall_pin.gd -- --case=pin_right --ticks=400
/tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . --script res://tools/p34_wall_pin.gd -- --case=push_parked_mid --trace
```

`--jump-fwd=<px/s>` and `--jump-pass=<m>` are the two test-only knobs for the repeat with Agent 1's
candidate (usually `--jump-fwd=282`, `--jump-pass=0.12`; both are ignored when absent, so the
shipped 220 px/s and 0.30 m are what this note measured).

## 1. What the owner is seeing, in one table

Every 60 Hz tick, during **contact** (pushbox actually pushing) and during a plain walk:

| case | world px/tick (both bodies) | **screen px/tick** | relative screen px/tick | what it reads as |
| --- | --- | --- | --- | --- |
| `push_parked_mid` (pushing a parked L!ckshot) | 1.835 / 1.835 | **0.567 / 0.561** | **0.035** (≈2 px/s) | the pair is a single object sliding |
| `pin_right` (L!ckshot on the 1210 limit) | 0.000 / 0.000 | 0.000 | 0.000 | completely still once the camera settles |
| `solo_wall_right` (nobody in reach) | 0.000 | 0.000 | 0.000 | still |
| `open_walk` (control, nobody in the way) | 3.670 | **2.423** (66 %) | — | clearly moving |
| `jump_corner_right` (landing in the corner) | 1.487 / 1.487 | 2.133 | 1.946 | the pair swaps sides in one shove |

`relative screen px/tick` is `|dsx1| − |dsx2|`: the only motion a player can read as *closing
distance*. Mid-stage in contact it is **0.035 px/tick = 2 px/s**. That is the whole complaint.

## 2. The wall pin: reproduced, and it is the pushbox, not the wall

`pin_right` — Feedback starts at 1050, L!ckshot is already on the 1210 limit, forward held:

| tick | world x1 / x2 | gap before separation | correction applied (`landing_debug`) | x1 after |
| --- | --- | --- | --- | --- |
| 26 | 1145.14 / 1208.94 | 63.61 | split: x1 −0.195, x2 +0.195 | 1145.14 |
| 27 | 1146.00 / 1210.00 | 60.12 | split: x1 −2.804, x2 +1.072 | 1146.00 |
| 28…150 | **1146.00 / 1210.00** | 59.28 | split: x1 **−3.667** (his whole step), x2 **+1.058** (the wall eats it) | 1146.00 |

* `dx1 = 0.00 px` for **123 consecutive ticks** (t = 28…150) with forward held, and **373 ticks**
  in the 400-tick rerun (the run ended, not the pin). This is a stable state, not a glitch that
  clears after 18 ticks. PART XXXIII's "18-tick dead zone" was the length of that browser trace
  window, not the length of the pin.
* The mechanism is the half-split in `_separate_fighters()`: the walk moves him 3.667 px, the
  overlap is 3.667 px, each body is asked for half (1.833 px), L!ckshot cannot take his half
  because the wall clamps him at 1210, so **the whole remainder lands on the walker**: −3.667 px,
  exactly cancelling the step. `BaseFighter.STAGE_LEFT/RIGHT` never touches Feedback here — he is
  pinned at 1146, a full 64 px from the limit.
* Meanwhile the camera is still converging on the new midpoint: **+0.0916 m** (3.751 → 3.843 m)
  across the pin, so the fixed stage point slides **19.1 px left** while both fighters' world X
  is literally motionless. The camera is *not* at its 4.071 m clamp — the target is the pair's midpoint
  (3.843 m); a pair can only reach the clamp if both bodies stand on 1210 together.
* Screen px/tick while pinned starts at **1.9 px left** and decays as the camera settles
  (1.9 → 0.9 → 0.4 px/tick over the first 12 ticks of the pin, `&p34trace=1` lines below). Both
  bodies move together (relative 0.00), so nothing on screen separates: the whole frame slides,
  then stops.

Mirror case `pin_left` behaves identically (pinned at 131.4, 115 still ticks, camera +0.038 m).

## 3. The single-body control: the wall alone also looks stuck

`solo_wall_right` / `solo_wall_left` (L!ckshot parked out of reach): Feedback walks into the wall,
clamps at **1210.0**, and then `dx1 = 0` for **65 ticks** with forward held. The camera still
converges **+0.0886 m** → the stage point slides **17.5 px**. So the "frozen while the stage
slides" look exists without any pushbox contact; it is the camera's follow smoothing finishing
after the body has already stopped (`CAMERA_FOLLOW = 7.0`, ~1 s to settle).

## 4. The open-stage control: movement does read there

`open_walk`: **3.670 px/tick world → 2.423 px/tick screen (66 %)**, and `dsx1` climbs from 1.5 to
3.2 px/tick as the dolly tightens. Nothing is wrong with walking itself, and nothing is wrong with
the camera when there is a reason for the frame to move. The cue is lost **in contact** (70 % of
the world motion absorbed) and **at the wall** (100 %).

## 5. Jump landing in the wall corner

`jump_corner_right`: the jump comes down on top of L!ckshot in the corner and the capped landing
resolve fires once:

```
{ "branch": "resolve", "frame": 1119, "gap_p": 62.035, "lander": "p1",
  "lander_before": 1210.0, "other_before": 1147.965,
  "x1n": 1210.0, "x2n": 1146.0, "side": 1.0, "target": 1210.0 }
```

The lander keeps the wall and **L!ckshot is pushed off it** (1147.97 → 1146.0). Net result: the
pair swaps order — Feedback ends at 1210, L!ckshot at 1146. That is one 2 px correction, not a
snap: the capped resolve is doing exactly what it says. Worth a decision, not a bug in this probe.

## 6. The browser read-out (`&p34trace=1`)

Proven headlessly through `qa_set_p34_trace(true)` (the same function the URL flag calls; a
headless build cannot read `window.location.search`). Mid-stage contact:

```
[p34] t=99 CONTACT x1 692.3 x2 756.3 | world 1.83/1.83 px/t | screen 0.55/0.58 px/t rel 0.03 | cam 0.498 m | stage 536.3 px | push 1.83/1.83 | gap^ 60.3 | still 0/6
```

Wall pin, immediately after contact:

```
[p34] t=57 CONTACT x1 1146.0 x2 1210.0 | world 0.00/0.00 px/t | screen 1.50/1.50 px/t rel 0.00 | cam 3.798 m | stage -151.2 px | push 3.67/1.06 | gap^ 59.3 | still 6/6
[p34] t=63 CONTACT x1 1146.0 x2 1210.0 | world 0.00/0.00 px/t | screen 0.77/0.77 px/t rel 0.00 | cam 3.820 m | stage -155.8 px | push 3.67/1.06 | gap^ 59.3 | still 6/6
[p34] t=69 CONTACT x1 1146.0 x2 1210.0 | world 0.00/0.00 px/t | screen 0.40/0.40 px/t rel 0.00 | cam 3.832 m | stage -158.2 px | push 3.67/1.06 | gap^ 59.3 | still 6/6
```

`world` is px/tick for P1/P2, `screen` the same through the live Camera3D, `rel` the difference
between them, `stage` a fixed stage point in screen px, `push` the correction the arena applied.
Add `&p34trace=1` to any preview link to read these on the deployed page; without it the build is
byte-for-byte the shipped behavior.

## 7. Does normal forward movement read clearly?

* **Open stage: yes.** 2.42 px/tick at 60 fps = **145 px/s of visible travel** against a moving
  background.
* **Mid-stage in contact: barely.** 0.57 px/tick = **34 px/s**, with 2 px/s of relative motion. It
  is not zero, so a careful player can see the pair creep, but there is nothing to tell them they
  are *closing* — the opponent travels with them.
* **At the wall: no, at any frame rate.** After the ~0.25 s camera settle, world and screen motion
  are both exactly 0 while the input is still held. No frame rate recovers a cue that does not
  exist; the only visible motion is the stage sliding 19 px once. On a 60 fps machine that reads as
  "the stage drifts after I stop"; in the ~1 fps Cloud browser the camera moves in ~20 px steps
  per rendered frame, which reads as the stage jumping while the fighters stand still.

This pass does not propose a fix — the two candidate levers (a smaller pushbox split share, or a
camera that stops following while a body is pinned) are gameplay/presentation decisions for the
lead and the owner.

## 8. With Agent 1 candidate — measured, the wall pin is untouched

Run by the lead on the merged tree (`d6981e9` = `062d3d0` + the three PART XXXIV branches), one
command each:

```
/path/Godot --headless --path . --script res://tools/p34_wall_pin.gd                                  # shipped
/path/Godot --headless --path . --script res://tools/p34_wall_pin.gd -- --jump-pass=0.10              # axis A
/path/Godot --headless --path . --script res://tools/p34_wall_pin.gd -- --jump-fwd=240                # axis B
```

| case | shipped | `jump_pass=0.10` | `jump_fwd=240` |
| --- | --- | --- | --- |
| `pin_right` — still ticks | **123** | **123** | **123** |
| `pin_right` — pinned x1 / x2 | 1146.0 / 1210.0 | 1146.0 / 1210.0 | 1146.0 / 1210.0 |
| `pin_right` — push/tick | 3.632 | 3.632 | 3.632 |
| `pin_left` — still ticks | **115** | **115** | **115** |
| `pin_left` — pinned x1 / x2 | 131.4 / 70.0 | 131.4 / 70.0 | 131.4 / 70.0 |
| `push_parked_mid` — world / screen px per tick | 1.835 / 0.572 | 1.835 / 0.555 | 1.835 / 0.557 |
| `open_walk` — world / screen px per tick | 3.670 / 2.423 | 3.670 / 2.440 | 3.670 / 2.423 |
| `jump_corner_right` — resting x1 / x2 | 1210.0 / 1146.0 | 1210.0 / 1146.0 | 1210.0 / 1146.0 |
| `jump_corner_right` — still ticks / contact ticks | 74 / 46 | 71 / 115 | 74 / 46 |
| `jump_corner_left` — resting x1 / x2 | 70.0 / 134.0 | 70.0 / 134.0 | 70.0 / 134.0 |

**The wall pin survives both candidate settings unchanged**: same 123 / 115-tick still run, same
pinned position (1146.0 / 131.4), same 3.632 / 3.611 px/tick half-split. That is expected — it is the
pushbox half-split in `_separate_fighters()`, and neither jump number is read there. A jump-over
tuning change cannot fix the walk-into-the-wall look, and it does not make it worse.

The corner landing still ends in the same place (`1210.0 / 1146.0` and `70.0 / 134.0`) with both
candidates. The one visible difference is axis A: because the body now passes *over* instead of
landing inside the gap, the corner case never needs the uncapped landing resolve (`push/tick`
`0.002` instead of `0.227`, still run 71 instead of 74). Axis B keeps the shipped resolve
(`0.256`). Screen px/tick on `open_walk` varies by ~0.02 between runs from physics-frame phase, as
the jump sweep also reports; positions and tick counts did not vary.

## Limitations

* Headless, 60 Hz, no rendering: screen X is `Camera3D.unproject_position()` of the fighting plane,
  which is the same transform the billboard is drawn through, but the probe never inspects pixels.
* The opponent is a controlled parked body (command `move_x = 0`), not the shipped sparring AI, so
  these are controlled A/B rows — PART XXXIII's 0.4 px/tick figure came from an AI-driven defender
  and differs by that much.
* The browser captures are the lead's job; this pass only proves the console read-out that will
  produce them.

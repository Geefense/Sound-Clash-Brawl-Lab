# PART XXXIII A1 — movement and jump-over, measured

Starting SHA `416d704ac11d311164b0d3b5af1870a705fd43d2` (`preview/sprite-test`, the deployed
branch). The deployed site serves `index.pck` = **93036836 bytes**, which is the Web Preview build
of the code at `900badf` (the verified BOX pose/hitstop fix); `416d704` is the docs commit on top.
Nothing in this pass changed game code: the BOX pose/hitstop work is untouched.

Deployed link used: `?fighter=2d&shot=night_painted&stage=wide` (Night Stage Wide, 2D billboard).

## Method

Two independent readings, no tuning of jump, collision, camera or timing anywhere:

1. **`godot/tools/jump_over_probe.gd`** (new) — boots the real `TestArena.tscn` through `QAMatch`,
   sets `arena.fighter_2d = true` (the `&fighter=2d` path), and drives P1 with the same
   `BaseFighter.Command` a held key produces: forward held, a one-tick jump press, re-pressed the
   tick he is grounded again. One row per physics tick, taken **after** the arena's deferred push
   separation, with: both bodies' world X and screen X (live `Camera3D.unproject_position`), the
   camera's world X, a **fixed stage point** (the stage-centre column, 640 px, on the fighting
   plane), the wall body/face/limit and their screen X, both sole heights, the pushbox gap,
   `overlap = max(0, 64 - gap)` (the separation the arena applied) and whether the pushboxes are
   live. Four placements × two defender behaviours = 8 trials:
   mid-stage and each wall, defender parked and defender retreating.
   Output: `qa/p33-move/jump_over_probe.json`, `qa/p33-move/jump_over_rows.csv`.
2. **The deployed build itself**, through the shipped recorder (`&qa_trace=1&qa_auto=right&qa_wait=1`),
   read from `window.SC_INFO` / `SC_ROWS` in a signed-out browser. `SC_INFO` on the deployed page
   reports the same constants the probe measured headlessly (below), and the same **18-tick**
   dead zone appears there independently.

## The setup constants (deployed `SC_INFO` and headless agree)

| value | |
| --- | --- |
| forward jump speed | 220 px/s |
| jump velocity / gravity | −572.73 px/s / 1561.98 px/s² |
| airborne ticks | 44 |
| apex | 0.75 m |
| pass-through height (`jump_pass_height`) | 0.30 m |
| body gap (pushbox) | 64 px |
| stage limits | 70 / 1210 px; wall bodies at 20 / 1260 px |
| walk speed | P1 220, L!ckshot 205 px/s |

The pass window — the ticks the sole is above 0.30 m — is **ticks 5–40, 36 ticks (0.60 s)**, and at
220 px/s that is **128.3 px of horizontal clearance**. That single number explains the crossing.

## Per jump, tick by tick (`+X` toward the right wall; `−X` mirrors it)

| trial | jump | pass ticks | x1 takeoff | x1 at descent | x2 at descent | centre deficit | world travel | screen travel | stage-point travel | verdict |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| mid/parked | 1 | 5–40 | 578.4 | 683.2 | 747.2 | **−64.0** | 128.3 | 107.7 | −83.3 | pushed back |
| mid/parked | 2 | 52–87 | 703.4 | 835.4 | 763.7 | +71.7 | 128.3 | 97.1 | −93.8 | crossed |
| mid/retreat | 1 | 5–40 | 578.4 | 710.4 | 860.1 | **−149.7** | 128.3 | 45.4 | −145.5 | pushed back |
| mid/retreat | 2 | 52–87 | 750.7 | 882.7 | 1020.7 | −138.0 | 128.3 | 5.8 | −185.2 | pushed back |
| mid/retreat | 3 | 99–134 | 923.0 | 1055.0 | 1181.2 | −126.2 | 128.3 | 7.5 | −183.5 | pushed back |
| mid/retreat | 4 | 146–181 | 1095.4 | 1210.0 | 1177.5 | +32.5 | 114.6 | 62.6 | −107.8 | crossed |
| wall/parked | 1 | 5–40 | 1028.4 | 1146.0 | 1210.0 | **−64.0** | 128.3 | 91.6 | −99.4 | pushed back |
| wall/parked | 2 | 52–87 | 1149.7 | 1210.0 | 1177.4 | +32.6 | 60.3 | 41.7 | −48.0 | crossed |
| wall/retreat | 1 | 5–40 | 1028.4 | 1146.0 | 1210.0 | **−64.0** | 128.3 | 122.8 | −68.1 | pushed back |
| wall/retreat | 2 | 52–87 | 1149.7 | 1210.0 | 1177.5 | +32.5 | 60.3 | 41.6 | −48.1 | crossed |

(`−X` rows are the mirror and are in the JSON/CSV; they behave identically.)

## Where a failed crossing stops, and why

**Every first jump fails, and it fails at the descent tick (t = 41), not at a wall.** The crossing
test is not "did I pass the body", it is "is my centre past his centre on the tick my sole drops
back under 0.30 m". The arc only buys 128.3 px, so a jump started from the shipped 160 px face-off
arrives **13.3 px short of his centre**; from the wall it arrives exactly **64.0 px short** — the
pushbox face.

On that tick the pushboxes re-engage while still overlapping, and the separation sends the lander
back to the side he came from. `mid_right/parked`, tick 41, in one tick:

| | tick 40 | tick 41 | change |
| --- | --- | --- | --- |
| Feedback x1 | 706.7 | **683.2** | −23.5 |
| L!ckshot x2 | 720.0 | **747.2** | +27.2 |
| gap | 13.3 | 64.0 | overlap 50.7 px resolved |

So it is neither a wall clamp nor a corner: it is the **0.30 m pass window being shorter than the
distance the jump has to clear**. The wall makes it worse, because there the defender cannot be
pushed forward at all and all of the correction lands on the lander.

## Are the fighters moving while the stage looks static?

Not quite — **the opposite is what happens on screen**, and that is the cue problem:

1. **Mid-stage, in pushbox contact.** Held forward moves *both* bodies **+1.83 px/tick**
   (110 px/s each) and the camera tracks their midpoint, so their on-screen displacement is
   **0.4 px/tick**. Two bodies that move 110 px/s in the world read as statues, while the painted
   stage slides under them (the fixed stage point moves 3.4 px/tick — 208 px over one crossing).
   The player gets no sense of closing the distance because there is no *relative* motion to see.
2. **At the wall, after the failed jump.** Feedback's world X is pinned at **1146.0** and
   `dx1 = 0.00` for **18 consecutive ticks** with forward held — the input is fully absorbed by the
   separation against a defender who is already on the 1210 limit. The camera still creeps toward
   its 4.07 m clamp (3.781 → 3.809 m in the trap), so the stage drifts a few pixels while both
   fighters are literally motionless. The deployed build shows the same thing, measured
   independently: `longestStillRun = 18` with `in1 = 1`.
3. **During the arc, against a retreating defender.** Both travel 3.67 px/tick, so the gap never
   closes: screen travel over the whole pass is **5.8 px** (jump 2, mid/retreat) against 128.3 px of
   world travel. The camera has absorbed 95 % of the motion.

The failed crossing therefore *stops* where the arc runs out, and the reason you cannot see
yourself getting anywhere is that the camera removes the relative motion while you are in contact.

## The existing parallax option, tested separately

`&parallax=<px>` is the shipped prototype (default OFF). It still passes its own check on this
build: **`parallax_edges.gd` — 30 checks, 0 failed**, `qa/p29-stage/parallax_bands.json` rewritten.
Quantified on the camera travel this playtest actually produces (worst case 3.81 m of the 4.07 m
travel, `parallax_layout(3.809)`):

| tier | weight | shift at 3.81 m |
| --- | --- | --- |
| far: sky, palms, water | 0.0 | 0.00 painted px |
| mid: sea strip, cabinets, booth | 0.5 | **3.81 painted px** (0.23 % of the 1670 px art) |
| near: sand | 1.0 | **7.62 painted px** (0.46 %) |

**Verdict: parallax does not help this.** It moves the painting by at most ~8 painted px across an
entire crossing — noise next to the 128–160 px that decide the crossing — and it shifts the
*backdrop*, which is not the thing that is missing. The missing cue is relative motion between the
two bodies, which parallax cannot create. It should stay OFF for this problem.

## Limitations of this pass

- The cloud browser renders the deployed page at **~1.1 s/frame** (`perf=1`: 1717 ms). There the
  camera updates only on rendered frames, so it pans in ~0.19 m (~26 px) steps every ~7 ticks, and
  the per-frame screen deltas are **not** what the owner sees on a machine running at 60 fps. All
  screen-motion numbers above come from the 60 fps headless probe; the browser was used for the
  constants, the 18-tick dead zone and the still.
- On the deployed page the opponent was the shipped **Counter-Puncher** sparring AI, not a parked
  or retreating defender, so its rows are not a controlled A/B; the probe supplies the controlled
  comparison.
- No manual hand-played session was possible in this environment (keys reach the canvas, but at
  ~1 fps the select screen needs several seconds per key). The auto-driver and the probe both drive
  the same `InputMap` actions / `Command` a held key produces.
- `godot/tools/jumpover_matrix.gd` (PART XXVII) still reproduces on this SHA and agrees: gap 160 at
  the shipped speed is `pushbox_block`/`arc_too_short`, gap 120 crosses.

## Evidence files

- `qa/p33-move/jump_over_probe.json` — every trial plus all rows and the parallax arithmetic.
- `qa/p33-move/jump_over_rows.csv` — one line per physics tick, all four placements × both defenders.
- `qa/p29-stage/parallax_bands.json` — the prototype's 30-check result on this build.
- `artifacts/p33-move/live_2d_wall.png` — the deployed build, 2D billboard, Night Wide, `&qa_trace`
  run live.

# PART XXXVI B — `&qa_capture=open`: the first 10 seconds of a normal round

Owner report: the opening idles look **soft and choppy** on the Chromebook. This hook records a
normal round and says whether a visible step follows an **animation update**, a **change in the
drawn body**, or a **slow rendered frame**.

## Status of this page

| what | label |
| --- | --- |
| the recorder, its parse and its numbers below | **measured headless** in the cloud Linux VM (`Godot 4.5`, 2D match, 60 fps cap) |
| the deployed build with this hook in it (`666ccd7`) | **seen live, signed out** — block and `SC_CAPTURE` both present; see the last section |
| Chromebook pacing (p95 / p99 / over 33 ms on the real machine) | **PENDING** — needs the owner's own capture |

## Live check on the deployed build (`666ccd7`) — cloud numbers

Signed out, `?fighter=2d&shot=night_painted&stage=wide&qa_capture=open`, window driven to
1366 × 768, round started through Character Select. The block appeared after the window closed and
`SC_CAPTURE` was readable. Cloud browser only — **these are not Chromebook numbers**:

| | value |
| --- | --- |
| frames observed | 88 over 10.02 s (8.8 fps) |
| p50 / p95 / p99 / max | 127.78 / 143.94 / 144.44 / 145.24 ms |
| over 20 / 33 / 50 ms | 88 / 88 / 88 |
| `p1_frames_per_anim` | **1** (single drawing) |
| `p1_anim_steps` / `p1_draw_steps` / `p1_pos_steps` | 0 / 0 / 24 |
| `p1_bob_range_px` | 1.86 |
| `source` | `mostly rendered frames (88 over 33 ms, 1 kind(s) of change)` |

The **same link without the flag** ran a normal round with `SC_CAPTURE` undefined and no block:
the hook is inert in the deployed build. Evidence: `../p36-browser/`.

The cloud VM is a Linux container drawing with llvmpipe. Its frame times say nothing about a
Chromebook. Only the owner's capture does.

## The manual link (one link, normal speed, manual controls)

```
https://geefense.github.io/Sound-Clash-Brawl-Preview/?fighter=2d&shot=night_painted&stage=wide&qa_capture=open
```

It is the same manual link as PART XXXV with one extra parameter. No autoplay, no freeze, no slow
motion, no scripted presses. The match runs at normal speed with normal controls; the flag only
reads presentation state and draws one text block **after** the 10 s window closes.

Screenshot steps on the Chromebook:

1. Open the link. Pick both fighters on Character Select (`J` locks P1, `L` locks P2, `Enter`
   starts the fight).
2. Play or stand still for **10 seconds** after the clock shows 60. The block appears top-left,
   under the HUD, at the moment the window closes.
3. Take one screenshot that includes the clock, both fighters and the block.
4. Optional exact numbers: `Ctrl+Shift+J` opens the console; type `SC_CAPTURE.summary` and copy the
   line. `SC_CAPTURE.cols` holds the whole trace, one array per column.

## What it records, once per rendered frame

| column | meaning |
| --- | --- |
| `t_ms` | milliseconds since the round clock started |
| `frame_ms` | that frame's wall time (the number `&perf=1` shows) |
| `ticks` | physics ticks since the start (60/s on a healthy machine) |
| `p1_anim` / `p2_anim` | index into `SC_CAPTURE.anim_names`: the animation the sprite is playing |
| `p1_frame` / `p2_frame` | the sprite's current frame inside that animation |
| `p1_frames` / `p2_frames` | how many frames that animation has (**1 = a single still drawing**) |
| `p1_state` / `p2_state` | the fighter's FSM state id |
| `p1_bob` / `p2_bob` | the idle groove lift on the 2D sprite node, px (`sprite.position.y`) |
| `p1_squash` / `p2_squash` | `sprite.scale.y / _anim_base_scale.y`, the squash half of that groove |
| `p1_drawn_y` / `p2_drawn_y` | the drawn billboard quad's centre y, in world metres |
| `p1_sx` / `p1_sy` / `p1_h` | that quad's centre on screen and its drawn height, in screen px |

`-1` in a screen column means that fighter is not drawn as a billboard (a 3D body), never a real
screen position of zero.

The on-screen block is five lines:

```
CAPTURE  10.0 s  596 frames  59.6 fps
frames  p50 16.7  p95 16.7  p99 16.7  max 65.0 ms
over 20 ms 3   over 33 ms 2   over 50 ms 1
p1 idle: 0 frame changes · 0 drawing changes · bob range 1.93 px
step source: still image, no drawing change: steps are rendered frames only
```

## Inert by default — proven

`MatchQaCapture.make()` returns the node only for the exact pair `qa_capture=open`. Every other
value is off, and `TestArena._ready` adds nothing:

| URL | recorder |
| --- | --- |
| (none) | off |
| `?fighter=2d&shot=night_painted&stage=wide` | off |
| `?qa_capture=1` | off |
| `?qa_capture=true` | off |
| `?qa_capture=` | off |
| `?qa_capture=Open` | off |
| `?qacapture=open` | off |
| `?qa_capture=open` | **on** |

With the flag off there is no node, no label, no per-frame call and no JavaScript object. The
headless check proves each of those.

## Measured headless (cloud VM, not a Chromebook)

`tools/p36_capture_check.gd` — **37 checks, 0 failures**:

* parse: all 10 URL cases above
* shipped build: no `QaCapture` node in the tree; `make()` is null
* flag on: one node, readout hidden until the window closes, then shown with 5 lines
* window: **596 frames over 10.01 s**, p50 16.67 ms, p95 16.67 ms, p99 16.67 ms, max 65.03 ms,
  3 frames over 20 ms, 2 over 33 ms, 1 over 50 ms
* rows: physics ticks advance, both fighters' animation indices and screen columns are real
  numbers, the drawn height is measured in screen px
* no gameplay value written: round length still 60.0 s, the clock drained 60 → 50 over the window
  (normal speed), p1 walk speed 220 and jump forward speed 220 unchanged

`tools/sprite_stage_check.gd` — **599 checks, 0 FAIL** (baseline was 599/0, so nothing regressed).

## What this pass already found

In the `&fighter=2d` match Feedback's idle animation has **one frame** (`scenes/BaseFighter.tscn`,
`idle`, speed 1.0), and `FighterBillboard3D` lays its quad out only when the animation, the frame,
the flip or the tuner changes. `BaseFighter._apply_visual_polish()` does compute an eighth-note
idle groove — the trace measures **1.93 px** of `sprite.position.y` travel over the window — but it
is written to the 2D `AnimatedSprite2D` that the billboard hides. The drawn quad does not move:
**0 drawing changes, 0 position changes** in the whole 10 s window.

So on this path the opening idle is a still drawing with no groove at all, and any visible step can
only come from rendered frames. That is the thing the Chromebook capture has to confirm or refute.
Nothing was changed about it here: an idle that moves is a rendering change and belongs in review.

## Files

* `godot/scripts/sprite_test/QaCapture.gd` (+ `.uid`) — the recorder, new
* `godot/scripts/TestArena.gd` — 4 added lines in `_ready`, flag-gated (the only edit to an
  existing runtime file; no value, hitbox, timer, input or camera code touched)
* `godot/tools/p36_capture_check.gd` (+ `.uid`) — the headless check, new
* `godot/tools/qa_match.gd` — `boot()` gained an optional `two_d` parameter so a check can ask for
  the Web build's 2D fighters. Default `false`; every existing caller is unchanged.

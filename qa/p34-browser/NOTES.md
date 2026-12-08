# PART XXXIV — the browser A/B on the deployed build (2026-12-08)

Deployed build: `preview/sprite-test` at **`4a52548`** (CI `Deploy Sprite Preview` success,
`index.pck` 93,195,172 B, served `content-length` and download both exactly that size). Signed out,
cold, cache cleared through CDP before every load. Night Stage Wide
(`?fighter=2d&shot=night_painted&stage=wide`), fountain unchanged.

**Why these links.** A 160 px parked gap cannot be staged by hand at the Cloud browser's ~1 fps, so
each run used the build's own replay harness: `&qa_park=582` stands L!ckshot as a DUMMY on x 582,
`&qa_auto=right` holds forward and presses jump through the real InputMap at round start,
`&qa_trace=1` publishes `window.SC_JUMPS` from inside the match, and `&qa_slow=0.25` slows the wall
clock (never a tick) so a capture can catch the arc. This is the same instrument the previous pass
used for the "held forward and jump" read-out.

Feedback's takeoff lands on x **421.86–422.03** in every run, so the gap to the parked L!ckshot is
**160.06–160.14 px** — the face-off in question, reproduced in the shipped build.

## Jump-over, one flag at a time (first jump of round 1, parked defender)

| setting | takeoff x1 | land x1 | airborne travel | gap at land | crossed |
| --- | --- | --- | --- | --- | --- |
| shipped (no flag) | 421.86 | 551.06 | **129.20** | 64.00 | **no** |
| `&jump_pass=0.10` | 421.86 | 551.05 | 129.19 | 64.00 | no |
| `&jump_pass=0.05` | 421.86 | 551.05 | 129.19 | 64.00 | no |
| `&jump_pass=0.02` | 421.86 | 616.89 | 195.03 | 66.75 | **yes** |
| `&jump_fwd=240` | 421.94 | 558.47 | 136.53 | 64.00 | no |
| `&jump_fwd=250` | 421.99 | 637.64 | 215.65 | 85.88 | **yes** |
| `&jump_fwd=260` | 422.03 | 641.81 | 219.78 | 86.75 | **yes** |

`window.SC_BOOT` confirms each value reached the fighter (`jump_pass_override`, `jump_forward_speed`
240/250/260), so these are the shipped code path, not a parse failure.

## What this changes about the headless minima

The probe reported the first crossing at **0.13 m** (pass height) and **236 px/s** (forward speed)
with the same 160 px takeoff gap. In the shipped build those two settings do **not** cross:
`&jump_pass=0.05` and `0.10` land exactly where the shipped jump lands, and `&jump_fwd=240` falls
**0.06 px** short of L!ckshot's centre at the tick the pass window closes.

The reason is arithmetic and it is worth stating plainly. A crossing needs

```
forward_speed / 60  x  pass_window_ticks  >  takeoff gap
220 / 60            x  40                 = 146.7   (shipped window, 160 px gap)
```

and at `jump_pass=0.10` the window grows by only three ticks (`43`), which is 157.7 px — still under
160. Only at `0.02 m` does the window reach the whole arc (`44` ticks, 161.3 px) and cross, by about
1 px. So **pass height alone cannot fix a 160 px parked gap at 220 px/s** without being driven to
essentially zero, and `&jump_pass=0` is already known to leave the pushbox un-armed on the ground
(the bodies finish 12.4 px apart).

Forward speed is the axis with usable margin: `240` is on the knife edge, **250** crosses with
~56 px of travel to spare and **260** with ~60 px.

So the honest minimums are **`&jump_fwd` ≈ 245 px/s** (the smallest value that clears 160 px with
tick margin) or **`&jump_pass` ≈ 0.02 m** (a window that is the entire arc — fragile, and adjacent
to a value that is broken). Neither is a "small" change in feel: 250 px/s is +13.6 % of forward air
travel, and the crossing lands the jumper ~56 px past the defender's centre rather than ~64 px short.

## Captures

| file | what it shows |
| --- | --- |
| `crouch_sheet.png` | shipped C vs `&crouch_cand=1`, same camera/scale, 1.6x crop of the canvas |
| `jump_sheet.png` | shipped jump vs `&jump_fwd=250`, mid-arc, same camera, from the 160 px parked gap |

Both are crops of 1280x800 canvas captures, scaled once for legibility; no compositing of game art.
Raw frames of every run are in the chat workspace under `qa_shots/p34/`.

## Limits

- The Cloud browser renders at roughly 1 fps here, and the harness runs at `qa_slow=0.25`, so these
  are tick-accurate outcomes read from `window.SC_JUMPS`, not eyeballed positions.
- The defender is the parked DUMMY; the retreating-defender and near-wall cases remain headless-only
  (see `qa/p34-jump/NOTES.md` §5) — they were not re-run in the browser.
- One browser run recorded a second jump that crosses at the shipped 220 px/s once the jumper is
  already close (takeoff 551, land 712). That is the shipped rule working at a short gap, not the
  flag; the first jump in each run is the comparable one.

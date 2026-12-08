# PART XXXV B — the corner, made readable (Worker B)

Branch `freebuff/p35-edge`, based on the deployed baseline **`230e79a`**.
Nothing here changes a gameplay value: not the walk speed, `BODY_GAP`, `STAGE_LEFT/RIGHT`, the
jump arc, the camera follow/clamp, a hitbox, a hurtbox or a move. The only runtime addition is a
presentation node that is **never built unless the URL says `&edge_cue=1`**.

| added | what it is |
| --- | --- |
| `godot/scripts/stages/EdgeCue.gd` | `MatchEdgeCue`: two soft additive light columns standing just outside the two movement limits, plus `window.SC_EDGE` for a signed-out capture |
| `godot/scripts/TestArena.gd` | `&edge_cue=1` parse (`should_show_edge_cue`), `start_edge_cue()`, `qa_enable_edge_cue()` for probes, `edge_cue` in `window.SC_BOOT` |
| `godot/tools/p35_edge_probe.gd` | six controlled runs, one row per physics tick: world/screen X, camera X and dolly, the clamp, both projected boundaries, pushbox correction, cue strength, band screen geometry |
| `godot/tools/p35_edge_flag_check.gd` | 23 assertions: the parse, the inert default, the band geometry, and "the cue writes no position" |
| `godot/tools/p35_edge_compose.py` | projects the band onto the real deployed frame (see §5) |
| `godot/qa/p35-edge/edge_probe.json`, `edge_rows.csv` | the full per-tick record (1 200 ticks over 6 cases) |
| `godot/qa/p35-edge/right_pin_off.png`, `right_pin_on.png`, `right_corner_ab.png` | the A/B still |

Run:

```
cd godot
/tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . --script res://tools/p35_edge_probe.gd
/tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . --script res://tools/p35_edge_flag_check.gd
.venv/bin/python godot/tools/p35_edge_compose.py      (from the workspace root)
```

---

## 1. What the owner is seeing, in numbers

`pin_right` reproduces his report exactly: L!ckshot parked on the right limit, forward held.

| tick | P1 world x | P2 world x | P1 screen x | right limit, screen x | camera x | stage point slide |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 1050.0 | 1210.0 | 531.4 | 687.6 | 3.751 m | — |
| 28 | 1146.00 | 1210.00 | 592.5 | 687.6 | 3.826 m | −12.1 px |
| 60 | 1146.00 | 1210.00 | 592.4 | 687.6 | 3.841 m | −18.6 px |
| 240 | 1146.00 | 1210.00 | 592.4 | 687.6 | 3.843 m | −19.3 px |

* He is **pinned 213 ticks** (t28 → t240, the run ended, not the pin) at **1146.00**, which is
  **64.0 px (0.457 m) inside** the 1210 limit — the `BODY_GAP` to a defender who is himself on
  the limit. This is the PART XXXIV finding, unchanged.
* **The frame centre is 640.** He is drawn at **592.4**, i.e. **47.6 px left of the middle of the
  screen**; the limit he cannot pass is at **687.6**, **47.6 px right of it**. `edge − body` is
  **95.2 px** — under one body-width. That is the whole complaint: a 64 px pushbox gap looks like
  nothing, and nothing on the sand says "the walkable area ends here".
* The camera sits at **3.843 m** against a clamp of **4.071 m** — it is **not** at its limit. It
  tracks the pair's midpoint, so the pair can never be drawn "against the wall"; both are drawn
  around the middle by construction. While he is pinned the camera still finishes its pan and the
  stage point slides **19.3 px** — the "sliding while I'm not moving" half of the report.

`pin_left` is the mirror: pinned at **131.39** (61.4 px inside the 70 limit), drawn **45.7 px
right of centre**, limit **45.7 px left of it**, 205 still ticks, 8.3 px of stage slide.

## 2. (a) or (b)? — (b), with one exception

| case | final P1 x | distance to the limit | drawn at | verdict |
| --- | --- | --- | --- | --- |
| `pin_right` | 1146.00 | **64.0 px / 0.457 m** | 592.4 (47.6 px left of centre) | **(b)** stopped against a defender already pinned on the limit |
| `pin_left` | 131.39 | **61.4 px / 0.439 m** | 685.7 (45.7 px right of centre) | **(b)**, mirrored |
| `solo_right` | 1209.98 | **0.0 px** | 1218.6 (578.6 px right of centre) | **(a)** his own boundary — and he is drawn at the frame edge, which reads correctly |
| `solo_left` | 70.02 | **0.0 px** | 61.4 (578.6 px left of centre) | **(a)**, mirrored |
| `push_mid` (control) | 828.00 | 382.0 px | 614.7 | neither; the pair is mid-stage |

So: **in the owner's corner case it is (b)** — he is not at his own boundary, he is 64 px short
of it because L!ckshot is standing on it, and the camera draws the pair in the middle. When
nobody is in the way he does reach the limit and is drawn hard against the frame edge, so the
"stuck mid-screen" look needs a defender to exist.

## 3. 1280×720 and 1366×768

The project draws into a fixed **1280×720** canvas with `stretch/mode="canvas_items"` and
`stretch/aspect="keep"` (`content_scale_mode` 1, `content_scale_aspect` 1 at runtime). A
1366×768 window is therefore the *same picture*, uniformly scaled, not a different crop:

| window | uniform scale | letterbox | frame centre |
| --- | --- | --- | --- |
| 1280×720 | 1.000 | 0 px | 640 |
| 1366×768 | **1.06667** | 0.33 px horizontally | **683** |

Every canvas number above maps by ×1.06667 at 1366×768: he would be drawn at **631.9** against a
centre of **683**, the limit at **733.4**, the same 47.6 canvas px apart. Nothing about the
corner changes with the window size — only the physical size of the pixels.

## 4. The cue

`&edge_cue=1` builds `MatchEdgeCue`: one soft additive light column **outside each limit**.

| value | setting | why |
| --- | --- | --- |
| band inner edge | **0.30 m outside** the limit | a body standing exactly on the limit is ~0.25 m each side of its centre, so it can never cover the band |
| band width | **0.65 m** outward | ≈ 91 px at the corner framing — wide enough to read, narrow enough to stay a light spill |
| band height | **1.55 m** | taller than a 1.54 m fighter, so the column still reads above a head on the limit |
| depth | **z −0.30 m** | behind the fighting plane, so bodies occlude it like any prop |
| peak alpha | **0.62**, additive | a light, not a wall; additive keeps it from darkening the sand |
| proximity | **1.0 at 0 px, 0.0 at 170 px** (`smoothstep`) | 170 px ≈ 1.21 m ≈ **0.77 s** of walk at 220 px/s: it is fully lit before the input stops |
| pulse | 0.80 Hz, ±8 % | reads as light rather than as a painted decal |
| at rest | **strength 1.000** | while anyone is pinned on that limit it stays at full |

Where it draws, at the two pins (live camera, `unproject_position`):

| case | band, screen x | rows | strength |
| --- | --- | --- | --- |
| `pin_right` | **745.2 → 874.6** | 316.2 → 624.7 | **1.000** |
| `pin_left` | **536.6 → 407.3** | 316.2 → 624.7 | **1.000** |

In `pin_right` that is **57 px to the right of L!ckshot's silhouette** and 95 px right of
Feedback: on empty sand between the pair and the right speaker stack, clear of both bodies, and
well clear of both HUD bands (top band ends at row ~150, the key bar starts at ~650; the band
occupies 316…625).

The controls prove it is not a permanent decoration:

| case | cue max L / R | at rest L / R |
| --- | --- | --- |
| `push_mid` (mid-stage contact) | 0.000 / 0.000 | 0.000 / 0.000 |
| `leave_right` (walks away from the right limit) | 0.000 / **0.898** | 0.000 / **0.000** |
| `solo_right` | 0.000 / 1.000 | 0.000 / 1.000 |
| `pin_right` | 0.000 / 1.000 | 0.000 / 1.000 |

`solo_right` also shows the approach ramp: first visible at **t100 at 0.066**, full by the stop —
he starts 510 px away and walks in.

## 5. Captures — and exactly what they are

The base frame is a **real 1280×720 screenshot** of the deployed build (`230e79a`) taken signed
out in the cloud browser at normal speed, after holding forward into a parked L!ckshot:
`feedback 1144.9 px`, `lickshot 1208.9 px`, `camera 3.835 m`. That is the bug, photographed.

The **cue-on** image is a **projection composite, not a rendered frame**: this sandbox has no
display (no Xvfb, no sudo) and the chat's own preview origin is sign-in gated, so a build
carrying `&edge_cue=1` cannot be opened here. The composite places the band using the engine's
own measured screen geometry and strength from `edge_probe.json`, with the mesh's exact
per-vertex alpha profile over an additive blend. It shows **where and how strongly** the cue
draws; the final look still has to be judged on the deployed build.

**Not captured:** a left-corner still (the one surviving left capture turned out to be a
round-announce frame, not the pin, so it is not published), and a continuous in-browser approach
strip (the browser draws roughly one frame per second and the walk takes 3.3 s). The
approach-to-stop record is the **per-tick table** in `edge_rows.csv` instead — 240 rows per
case, 60 Hz, every value read from the live bodies and the live camera.

## 6. Checks run

| check | result |
| --- | --- |
| `p35_edge_flag_check.gd` | **23 checks, 0 failed** |
| `live_match_check.gd` | **935 checks, 0 FAIL** — ALL LIVE MATCH CHECKS PASSED |
| `billboard_quad_check.gd` | **22 checks, 0 failed** |
| `load_clock_check.gd` | **17 checks, 0 failed** — round still 60.0 s, clock drains 1:1 |
| `sprite_stage_check.gd` | **599 checks, 0 FAIL** — ALL SPRITE STAGE CHECKS PASSED |

The flag check asserts, in particular, that the shipped build never builds the node, that both
bands lie **entirely outside** their limits (left −5.021…−4.371 m vs the −4.071 m limit; right
4.371…5.021 m vs 4.071 m), and that with the cue on neither body moves a pixel without input.

## 7. Caveats

* The cue makes the boundary **visible**; it does not change what happens at it. Feedback is
  still pinned 64 px short of the limit while L!ckshot stands on it — that is the separation
  rule working as shipped, and changing it is a gameplay decision for the owner, not this pass.
* In the `solo_*` cases the body is drawn at 1218.6 of 1280, so the band (1246.7 → 1353.5) is
  partly off-frame. The eye already reads that as an edge; the cue is doing its work where the
  complaint actually is, in the push.
* Strength is driven by the **nearest** body. A pinned defender therefore holds the band at full
  even while the player is still walking in — deliberate: the camera has already panned onto the
  corner, and the band is the thing that says why the walk will stop.
* `edge_rows.csv` is ~268 KB of measurement, committed because the approach is the deliverable
  the stills cannot carry here.

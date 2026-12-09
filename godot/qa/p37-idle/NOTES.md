# PART XXXVII · Agent 2 — smooth idle movement and frame pacing

Branch `freebuff/p37-idle`, based on `66f2d0f` (the verified deployed tip of
`preview/sprite-test`, PART XXXVI). Nothing here is adopted: the whole candidate sits behind
`&groove=1` and every other run is byte-for-byte the shipped layout.

## What the investigation found

**The visible body never had the groove.** In a `&fighter=2d` match `BaseFighter` hides its
`AnimatedSprite2D`; `FighterBillboard3D` draws a textured quad instead. The groove is written in
`BaseFighter._apply_visual_polish()` into `sprite.position`, `sprite.scale` and `sprite.rotation`,
and `FighterBillboard3D._refresh_match_2d()` reads only `sprite.offset` and the frame texture.
So the shipped idle groove ran every frame on a node the camera never sees. This confirms the
PART XXXVI note in code terms.

**Why it would still judder if it were shown.** The shipped pop is a sawtooth on the eighth-note
grid: `pop = exp(-phase * 3.4)` is 1.0 on the beat and 0.033 at the end of the eighth note, then
jumps back to 1.0. At the 2 px lift that is a **1.93 px step in one frame**, every beat. The
`tools/p37_groove_check.gd` output prints that number next to the new curve's 0.07 px wrap step.

**Frame timing vs physics cadence.** Physics runs at 60 Hz and picks the drawing; `_process`
runs once per rendered frame and used to refresh the quad only when (animation, frame, flip,
tune) changed — a latch, so a poll could never carry motion. The idle is one drawing, so the
visible body was genuinely static between state changes. The cloud panel drew 8.8 fps in PART
XXXVI (p50 127.78 ms, p95 143.94, p99 144.44, max 145.24; 0 animation steps, 1 frame per anim,
bob range 1.86 px on the hidden sprite). That 8.8 fps is the panel's compositor, not the game
clock — but at 8.8 fps any motion, however smooth its math, is sampled ~7 frames apart. This pass
cannot measure Chromebook pacing; that stays pending.

**Can the groove reach the visible presentation?** Yes, and without a new drawing: the quad is
laid out every frame from `_place()`, so one more vertical scale factor is enough. The catch is
the anchor. A whole-body lift would take the shoes off the sand, and the previous crouch
candidate was rejected for wavy feet, so this candidate moves the **vertical scale only**, about
the measured sole row.

## What changed

| File | Change |
| --- | --- |
| `scripts/IdleGroove.gd` | new: `CYCLE_SQUASH` (0.012), `cycle_scale()`, `cycle_phase()`, `scale_for()`. The curve first landed in `BaseFighter.gd` and `animation_feel_audit` refused it — that audit pins `BaseFighter.gd` byte-for-byte to prove the combat body was not touched — so it was moved out and `BaseFighter.gd` is back to its shipped bytes. |
| `scripts/fighters/FighterBillboard3D.gd` | `_groove_on` / `_groove_scale`; the flag read in `bind()`; `_step_groove()` from `_process`; `_place()` scales Y about the sole row and leaves X alone; `drawn_sole_m()` uses the same factor. |
| `scripts/QaFlags.gd` | Shared opt-in reader for the three PART XXXVII candidates (pre-placed by the lead, unedited here). |
| `tools/p37_groove_check.gd` | New headless check, 29 assertions + the two JSON evidence files. |
| `tools/p37_idle_clips.py` | New offline clip builder (reads the engine's own 60 Hz samples). |
| `qa/p37-idle/` | `NOTES.md`, `curve_60hz.json`, `live_billboard.json`, `clips/`. |

The curve is one smooth cycle per **beat** (0.4545 s at 132 BPM), phase-locked to the same
`BeatService` the game judges input with: `p = 0.5 + 0.5·cos(2π·phase)`, `scale = 1 − 0.012·p^1.4`.
Compression peaks exactly on the beat, the half-beat is fully up. No horizontal motion, no
rotation, no lift. IDLE and CROUCH only; guard (a flag, not a state), walk, attacks, stun and KO
return exactly 1.0, as does a frozen engine clock (`&qa_freeze=hit1`).

## Evidence (label: HEADLESS unless stated)

`tools/p37_groove_check.gd` — **29 checks, 0 failed**:

- Curve: peaks at 1 − 0.0120 on the beat; 1.0000 at the half-beat; all 241 samples inside
  `[0.988, 1]`; steepest 60 Hz step 0.001549 scale = **0.50 px** of a 319 px body; **beat wrap
  0.000221 = 0.07 px** (the shipped pop's wrap is 1.93 px).
- Layout, flag off: the quad transform is identical on all 30 sampled frames, sole row at
  y = 0.000000 m.
- Layout, flag on: 83 distinct vertical scales in 90 frames, inside `[0.988, 1]`; **sole row
  stays on y 0.0 to 6e-8 m every frame**; x drift 0.00000000 m; body travel 0.0147 m.
- CROUCH grooves inside the same band (0.98803–1.00000); held guard sits at exactly 1.000000.
- P2 (L!ckshot) has the same flag and is off by default; forced on, his billboard travels 0.0112
  of the 0.0120 amplitude.

Existing suites on this branch: `p36_capture_check` **37 checks / 0 failures**, the `&qa_capture`
hook is unchanged and still inert without its flag; `billboard_quad_check` **22 / 0** (J 8, K 15,
L 15 damage baselines, six hitstop frames, plant/palm/follow-through drawings); `live_match_check`
**935 / 0**.

Head pull at 720p: 0.0147 m × 208.3 px/m ≈ **3.1 px** of head travel; at 1366×768 (222.2 px/m)
≈ 3.3 px. Sub-pixel: 0.5 px per frame at 60 fps, and the quad's position is a float, so no
stair-stepping is introduced.

## Clips (label: OFFLINE composite)

`qa/p37-idle/clips/` — each is the shipped drawing at the live 208.3 px/m match scale, squashed
by the engine's own 60 Hz samples, over the Night Stage Wide plate with a ground line:

- `feedback_idle_ab.gif`, `lickshot_idle_ab.gif` — 4 s, 30 fps, 1:1 match scale, flag off (left)
  vs `&groove=1` (right).
- `*_idle_still.png` — the compressed extreme, 1:1.
- `*_idle_closeup_3x.png` — the same left/right pair at 3× nearest neighbour.

The plate is a flat stand-in: the plate has no 3D camera perspective and no contact shadow.

## Limitations

- **No browser was run by this worker.** Every runtime number above is headless. The live link
  is for the owner and the lead to verify signed out.
- **Chromebook pacing is pending.** Cloud panel numbers are PART XXXVI's, not this pass's, and
  this candidate cannot add frames in a browser that draws 8.8 fps.
- The groove is a single-drawing scale cycle, not new animation: it cannot bend knees or shift
  weight inside the drawing. If the owner wants more movement, the next step is two approved
  drawings on the beat, not a larger scale.
- Amplitude (1.2 % ≈ 3.1 px head travel at 720p) is a judgement call and is one constant,
  `GROOVE_CYCLE_SQUASH`.

## Candidate links

- Baseline: `?fighter=2d&shot=night_painted&stage=wide`
- Candidate: `?fighter=2d&shot=night_painted&stage=wide&groove=1`
- Deployed host: `https://geefense.github.io/Sound-Clash-Brawl-Preview/`

# PART W — K's plant hold, measured in the playable Night match

Branch `freebuff/p31-box-hold`, worktree `wt_box`, started from **`8a0434f`**
(`origin/preview/sprite-test`, the commit the preview site is published from). Owner request:
hold the plant on BOX ticks 5–8, show the palm on 9–12, start the follow-through at 13, keep all
eight drawings, and keep 9 / 4 / 18, the hitbox, damage and hitstop untouched.

## 1. Where K's art actually comes from

The playable match does **not** use `BaseFighter.tscn`'s `box_startup/box_active/box_recovery`
triple any more (those are the fallback: `12_backhand_windup`, the foot-off upload,
`14_followthrough`). At `8a0434f` K reads `FighterRoster.PITCHER_BOX_*` through
`BaseFighter._apply_box_chain_frame()`: eight Night-graded PNGs in
`assets/sprites/legacy_feedback/night_grade/`, with `Match2DArt` holding the preload table.

| # | Drawing | Old start | New start |
|---|---|---|---|
| 0 | `box_01_knee_lift.png` | 0 | 0 |
| 1 | `box_01_knee_lift_lean50.png` | 1 | 1 |
| 2 | `box_01_knee_lift_lean100.png` | 2 | 2 |
| 3 | `box_02_stride_out.png` | 3 | 3 |
| 4 | `box_03b_precontact.png` | 7 | **4** |
| 5 | `box_03_plant.png` | 5 | **5 (holds to 8)** |
| 6 | `box_04_contact.png` | 9 | 9 |
| 7 | `box_05_followthrough.png` | 13 | 13 |

The pre-contact drawing steps in one tick earlier so the plant owns ticks 5–8. `PITCHER_BOX_FILES`,
`PITCHER_BOX_PIVOTS` and `PITCHER_BOX_FIGURE_PX` were re-ordered together (and mirrored in
`Match2DArt.PITCHER_BOX_FILES` / `PITCHER_BOX_TEXTURES`), so index N still names drawing N's
texture, pivot and scale. No PNG was edited or removed.

## 2. The freeze bug the baseline reproduced

`ATTACK_ACTIVE` is entered with `state_frame` 0, so the tick the hitbox goes live reports
`attack_tick() == 9` and `attack_tick() - 1 == 8`. The chain drew authored 8 (pre-contact) on that
frame, the hit resolved on the same tick, and hitstop then returned before
`_apply_box_chain_frame()` ran again — so the whole freeze held the pre-contact drawing.

Measured baseline (`qa/p31-box/baseline_hit.json`, strip `baseline_hit_ticks5-13.png`):
`RESULT hit=true damage=15 hp 100→85 frozen_rows=6 first_frozen=tick 8 box_03b_precontact.png`.

Fix, in `BaseFighter._apply_box_chain_frame()` only — the drawing selection now lands on the state
boundary instead of one frame behind it:

* `ATTACK_ACTIVE`: `tick = maxi(tick, startup)` → the first active tick draws authored 9 (palm);
* `ATTACK_RECOVERY`: `tick = maxi(tick, startup + active)` → combat 13 draws authored 13
  (follow-through), so the palm holds exactly combat 9–12.

Timing is untouched: `startup 9 / active 4 / recovery 18`, hitbox `108×54 @ (96, −125)`,
damage 15 / 4 blocked, hitstun 22, knockback (260, −60), hitstop 6 — all still the shipped values,
and `animation_feel_audit`'s frozen frame-data table still passes.

## 3. The two results (ticks 5–13)

Probe: `tools/box_hold_probe.gd --case=hit|whiff`. It boots `TestArena.tscn`, locks
`night_painted`, parks the defender with no input/AI, pins the spacing (160 px hit / 196 px whiff,
the drill's own two gaps) and presses the shipped K command; every outcome is the shared combat
resolver's. Raw logs: `hit.json`, `whiff.json`.

**HIT** (`box_hit_ticks5-13.png`) — 15 damage, hitstop 6:

| combat tick | 5 | 6 | 7 | 8 | 9 | 9 | 9 | 9 | 9 | 9 | 10 | 11 | 12 | 13 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| drawing | precontact | plant | plant | plant | **palm** | palm | palm | palm | palm | palm | palm | palm | palm | follow |
| hitstop | 0 | 0 | 0 | 0 | 6 | 5 | 4 | 3 | 2 | 1 | 0 | 0 | 0 | 0 |

The palm is the first frozen frame, and every frozen frame holds it.

**WHIFF** (`box_whiff_ticks5-13.png`) — 0 damage, no hitstop: precontact on 5, plant 6–8, palm
9–12, follow-through from 13, and no frame ever carries a hitstop counter.

## 4. Checks

* `live_match_check` **795 / 0** (was 794 / 0; +2 assertions for the boundaries, −1 superseded one).
* `animation_feel_audit` **444 / 0**, with `BaseFighter.gd` / `FighterRoster.gd` re-pinned for the
  two clamps and the table order — the frozen frame-data table itself is unchanged.
* `sprite_stage_check` **598 / 0**.
* `headless_roster_check` no failures.
* `box_hold_probe` hit + whiff: the table above.

## 5. Deliberate divergence: the drill keeps A · 3222

`sprite_stage_check` used to demand that the practice drill's tick table equal the match's. It now
compares **art identity by file name** (same eight PNGs, same authored pivot per drawing, same
crown-to-sole scale) and pins the match's PART W layout separately. Reason: the match now clamps
two combat state boundaries, which a looping preview timeline cannot express, and the drill's
`3222 / 4212 / 4311` timing study is an owner-reviewed preview control that this request did not
ask to re-time. If the drill should show the held plant too, its variant split has to become
`3 / 1 / 1 / 4` (knee / stride / pre-contact / plant) — a separate, visible change to the preview.

## 6. Limits

* Every image here is a **review composite of the drawing the match selected** (real PNGs, labels
  from the probe's own log), not a rendered arena frame: this host has no GPU, Xvfb or EGL.
* Spacing is set by the probe; the attack, hit, miss, hitstop and damage are the shipped systems'.
* Verified headless only. Nothing was deployed; the branch is `freebuff/p31-box-hold` for review.

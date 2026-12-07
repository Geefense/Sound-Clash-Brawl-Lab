# PART W — K's plant hold, measured in the playable Night match

Branch `freebuff/p31-box-hold`, worktree `wt_box`, cut from **`8a0434f`** (`origin/preview/sprite-test`,
the commit the preview site is published from). Owner request, in two steps: hold the plant on BOX
ticks 5–8, palm 9–12, follow-through from 13, keep 9 / 4 / 18 and every combat value; then remove
`box_03b_precontact.png` from the playable playback while keeping the PNG and the drill's copy, so
the plant is what is actually on screen on ticks 5–8.

## 1. What the playable K draws

K reads `FighterRoster.PITCHER_BOX_*` through `BaseFighter._apply_box_chain_frame()`; the
`BaseFighter.tscn` `box_startup/box_active/box_recovery` triple is only the fallback. The match now
plays **seven** Night-graded drawings (the pre-contact shoulder turn is out of playback):

| # | Drawing | Authored start | Drawn on attack tick |
|---|---|---|---|
| 0 | `box_01_knee_lift.png` | 0 | 1 |
| 1 | `box_01_knee_lift_lean50.png` | 1 | 2 |
| 2 | `box_01_knee_lift_lean100.png` | 2 | 3 |
| 3 | `box_02_stride_out.png` | 3 | 4 |
| 4 | `box_03_plant.png` | **4** | **5, 6, 7, 8** |
| 5 | `box_04_contact.png` | 9 | **9, 10, 11, 12** |
| 6 | `box_05_followthrough.png` | 13 | 13+ |

`box_03b_precontact.png` stays on disk in `assets/sprites/legacy_feedback/night_grade/`, and the
practice drill's A · 3222 timeline still plays all eight drawings. It is out of `PITCHER_BOX_FILES`,
`PITCHER_BOX_PIVOTS`, `PITCHER_BOX_FIGURE_PX`, `PITCHER_BOX_STARTS` and `Match2DArt`'s preload
table only. Every remaining index still owns its own texture, pivot and crown-to-sole figure.

## 2. The palm-first hitstop fix (carried from `6d77ec0`)

`ATTACK_ACTIVE` is entered with `state_frame` 0, so the frame the hitbox goes live reports
`attack_tick 9` while the table index is one behind it; the hit resolves on that same tick and
hitstop freezes the body before the visual update runs again. `_apply_box_chain_frame()` therefore
clamps the drawing selection to the state boundary:

* `ATTACK_ACTIVE`: `tick = maxi(tick, startup)` → the frame the hitbox goes live draws the palm;
* `ATTACK_RECOVERY`: `tick = maxi(tick, startup + active)` → the palm ends on combat 12 and the
  follow-through starts on combat 13.

That is the only code change in `BaseFighter.gd` (13 added lines). `startup 9 / active 4 /
recovery 18`, hitbox `108×54 @ (96, −125)`, damage 15 / 4 blocked, hitstun 22, knockback
(260, −60) and hitstop 6 are unchanged; `animation_feel_audit`'s frozen frame-data table still
passes.

## 3. Traces (probe: `tools/box_hold_probe.gd`)

Real `TestArena.tscn`, `night_painted` locked, defender parked with no input/AI, spacing pinned by
the probe (160 px hit / 196 px whiff), K pressed through the shipped command; hit, miss, damage
and hitstop are the shared resolver's. Raw logs: `hit.json`, `whiff.json`; review strips
`box_hit_ticks5-13.png`, `box_whiff_ticks5-13.png`.

**HIT** — 15 damage, hitstop 6. `RESULT ... first_frozen=combat tick 9 (authored 8) box_04_contact.png`

| attack tick | 5 | 6 | 7 | 8 | 9 | 9 | 9 | 9 | 9 | 9 | 10 | 11 | 12 | 13 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| texture | plant | plant | plant | plant | **palm** | palm | palm | palm | palm | palm | palm | palm | palm | follow |
| hitstop | 0 | 0 | 0 | 0 | 6 | 5 | 4 | 3 | 2 | 1 | 0 | 0 | 0 | 0 |

**WHIFF** — 0 damage, no hitstop, no frozen row: plant 5–8, palm 9–12, follow-through from 13.

Baseline for comparison (`baseline_hit.json`, `baseline_hit_ticks5-13.png`, measured on pristine
`8a0434f`): the freeze held `box_03b_precontact.png` for all six frames and the palm only appeared
at tick 10.

## 4. Checks

* `live_match_check` **796 / 0** (including a new assertion that the plant is the drawing on
  every attack tick 5-8 and that `box_03b_precontact.png` never appears on any tick)
* `animation_feel_audit` **444 / 0** (both combat files re-pinned for the table change; the frame
  data itself is untouched)
* `sprite_stage_check` **599 / 0**
* `headless_roster_check` no failures
* `box_hold_probe` hit + whiff: the tables above

## 5. Deliberate divergence: the drill keeps the pre-contact drawing

The drill's A · 3222 timeline is an owner-reviewed preview study and still plays all eight
drawings, pre-contact included; the match plays seven. `sprite_stage_check` now asserts exactly
that split (7 / 8), that `box_03b_precontact.png` is still on disk, that every drawing the match
plays is the drill's own copy of the same file with the same pivot and scale, and it pins the
match's new start table. If the drill should drop the pre-contact beat too, its variant split
becomes 3 / 1 / 1 / 4 (knee / stride / pre-contact / plant) — a separate, visible change.

## 6. Limits

* Every image is a **review composite of the drawing the match selected** (real PNGs, labels from
  the probe's own log), not a rendered arena frame: no GPU, Xvfb or EGL on this host.
* Verified headless only; nothing was deployed. Branch `freebuff/p31-box-hold`.

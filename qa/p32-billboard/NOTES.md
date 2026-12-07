# PART XXXII — the 2D billboard's drawing (QA)

Branch `freebuff/p32-qa`, based on the deployed `8d50d9d0048b3fdb1bfda9309500c02333ae429a`
(`preview/sprite-test`).

## What this checks

`godot/tools/billboard_quad_check.gd` asks the question the owner's report actually asks: **what
drawing is on the fighter on screen?** It runs the real Night match with the `&fighter=2d` switch
on (`arena.fighter_2d = true`), confirms P1 is drawn by `FighterBillboard3D` in `match_2d` mode,
and then asserts on the texture bound to the **quad's material** (`mat.albedo_texture`) — not on
the sprite's animation name — for every relevant tick.

Run from `godot/`:

```
godot --headless --path . --script res://tools/billboard_quad_check.gd
godot --headless --path . --script res://tools/billboard_quad_check.gd -- --case=k_hit
```

Cases: `k_hit`, `k_whiff`, `j`, `guard`, `walk`, `baseline`. Exit status 1 with one named line per
failed assertion.

## Result on `8d50d9d` — 22 checks, 0 failed

| case | result |
| --- | --- |
| K hit (160 px) | quad shows `box_03_plant.png` on ticks 5-8, `box_04_contact.png` on 9-12 **including all six frozen hitstop frames**, `box_05_followthrough.png` from 13; damage 15; exactly 6 frozen frames |
| K whiff (360 px) | the same pose sequence with 0 frozen frames; defender stays IDLE; 0 damage |
| J | quad leaves `idle_01.png` for `03_open-palm-slap_df.png` |
| guard | quad leaves idle for the mic-defence drawings (`03.png`, `04.png`) |
| walk | 3 distinct drawings over the hold |
| quad-vs-sprite | **zero** disagreements on every sampled tick of all five cases |

So on `8d50d9d` the headless 2D path is already correct: the billboard copies the sprite's frame
texture, including the palm that a hit freezes on. The owner's browser symptom was **not**
reproduced headlessly, which narrows the divergence to something a headless run cannot exercise
(see "What is not verified").

## The check does catch a stale quad

Temporarily removing the per-frame refresh (`FighterBillboard3D._process` →
`_refresh(false)`) and running `--case=k_hit` produced exactly the reported symptom and a named
failure:

```
FAIL  k_hit: the quad draws the sprite's own drawing on every tick — 37 disagreement(s),
      first frame 4 (ATTACK_STARTUP, tick 0): sprite box_01_knee_lift.png
      but quad holds idle_01.png
```

The file was restored immediately (`git diff` clean). The failure mode is therefore covered.

## Combat baseline (pinned, damage per one press, L!ckshot at 160/190.31/250.94 px)

| move | 160 | 190.31 | 250.94 |
| --- | --- | --- | --- |
| J | 8 | 0 | 0 |
| K | 15 | 0 | 0 |
| L | 15 | 0 | 0 |

K's three numbers agree with `live_match_check._check_heavy_reach()`, which pins the same
spacings against every defender; this table adds J and L at 190.31 and 250.94.

## Browser captures (signed out, deployed `8d50d9d`, pre-fix)

- `browser/03_state.png` — Night Stage Wide, `?fighter=2d`, round running. Both fighters are the
  2D paintings.
- `browser/06_my_tab_state.png` — the same match during the ROUND 1 announce.
- `browser/tk_04.png`, `browser/tk_09.png` — 0.45 s apart: L!ckshot's drawing changes, Feedback's
  does not. These two were captured on a panel tab that had been re-pointed at
  `?qa_scale=1&v=p32a` by the parallel billboard agent, so a debug overlay is visible.

**P1 input could not be delivered in this shared browser panel**, so no capture shows a confirmed
K. Evidence: with `&qa_trace=1` the per-tick `s1` labels stayed `IDLE` for real held presses of
`j`, `k`, `w` and `s`, and under `&qa_slow=` the round announce never cleared, so the match was
still gated. That is a test-harness limitation, not a finding about the game.

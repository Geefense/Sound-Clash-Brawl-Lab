# PART XXXIII — the round clock started behind LOADING

Branch `freebuff/p33-clk`, based on the deployed `416d704ac11d311164b0d3b5af1870a705fd43d2`
(`preview/sprite-test`). Manual link under test:
`?fighter=2d&shot=night_painted&stage=wide` on the Night Stage Wide 2D match.

## What was measured on the deployed build (before any change)

Cold load in a real browser, ENTER pressed on Character Select as t = 0:

| event | when | HUD clock on screen |
| --- | --- | --- |
| LOADING overlay up | ~1 s | (covered) |
| LOADING still up | 13.08 s | (covered) |
| **first frame with the arena visible** | **13.1 – 14.1 s** | **50** |
| 1 s later | 15.1 s | 49 |
| 15 s later | 30.8 s | 32 |

So the clock started about 1.8 s after the match scene's `_ready()` — behind the black overlay —
and had already drained **~10 s of round 1** by the first frame the player could see. The player
lost time before the fight was on screen.

## Cause

`TestArena._ready()` calls `RoundController.start_match()` (line 838-839) and then `run_warmup()`
(line 852). The overlay is put up inside `run_warmup()`, so the 1.8 s ANNOUNCE elapsed unseen,
`_start_fighting()` unlocked both fighters and the 60 s clock — which correctly only runs during
`Phase.FIGHTING` — ran for the whole rest of the load. On this VM the overlay is up ~12 s; it is
longer on a cold Chromebook, so the loss there is worse.

## Fix (two files, no timing constants touched)

- `scripts/match/RoundController.gd`: new `boot_hold: bool` and one extra condition in `_process`
  (`if not enabled or phase == Phase.IDLE or boot_hold: return`). While it is set, neither the
  announce timer nor the round clock advances, and nobody is unlocked.
- `scripts/TestArena.gd`: sets `rounds.boot_hold = true` immediately before `start_match()`, so
  round 1 is still *prepared* at boot (Night lighting, both start positions, the round banner),
  and releases it in `_process` on the first frame where `warmup_done` is true and `_loading_layer`
  is null — i.e. the frame the overlay is gone. Headless never shows the overlay and sets
  `warmup_done` in its warm-up branch, so the release happens there too.

Round length (60 s), `announce_seconds` (1.8 s), the 9/4/18 BOX table, hitstop, hitboxes, key
bindings and the camera are untouched. The fix does not shorten the load; it stops the round from
being consumed by it.

## Proof

Headless, `godot/tools/load_clock_check.gd` (new): **17 checks, 0 failed**. It fakes a real
`CanvasLayer` named `LoadingOverlay` held as the arena's `_loading_layer`, then drives
`RoundController._process(1/60)` itself so the measurement is in ticks, not in headless frame
pacing:

- 240 ticks (4 s) behind LOADING: clock 60.00 → 60.00, still ANNOUNCE, both fighters locked;
- overlay cleared: the arena releases the hold on the next frame;
- announce runs 109 ticks (1.8 s, unchanged) and FIGHTING begins with the clock **exactly 60.00**,
  both fighters unlocked, no LOADING layer;
- 60 more ticks: 59.00 s — the clock still drains 1:1 in live play.

In the browser, the same patched export served locally and loaded cold:

| event | HUD clock |
| --- | --- |
| LOADING | (covered) |
| **first frame with the arena visible** | **60**, `ROUND 1 — NIGHT CLASH` banner up |
| announce ends, controls ready | **60** (first frame of live play) |
| ~2 s later | 58 |

`qa/p33-clock/strip_load_clock.png` is the labeled before/after strip (`f11.png` is the deployed
build's first visible frame at 50; the `fixf*.png` frames are the patched build at 60/60/58).

Regression: `godot/tools/billboard_quad_check.gd` still **22 checks, 0 failed** on this branch, so
the verified BOX pose/hitstop fix (`900badf`) is intact.

## Limits of this pass

- The local patched build was reached through this VM's preview proxy, which strips the query
  string, so it ran on the Web build's own defaults (2D fighters and the painted Night plate are
  both the default) rather than the literal four parameters. The boot path measured is the same
  `TestArena._ready()` → `run_warmup()` ordering; the stage/plate choice does not touch it.
- The deployed build still has the bug until this branch is integrated and republished.
- Sibling agents were running in the same browser session; only the frames listed above were used.

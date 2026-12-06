# PART XXIX C — the two-fighter move review (2026-12-06)

Branch `freebuff/p29-combat`, baseline `6badc1f` (the signed-out-verified `60da951` behaviour).
Everything below was run in the real `TestArena.tscn` through the shipped input actions; nothing
assigns a state, calls `change_state` or edits a hitbox by hand.

- Runner: `tools/move_exchange.gd` → `qa/p29-combat/move_exchange.json` (28 baseline cases + a
  20-case `&p29_move=1` pass + the chosen gap with per-tick rows).
- Gate: `tools/p29_flag_check.gd` — 13 URL shapes, 0 FAIL, default off.
- Attack-table probe: `tools/p29_attack_table_probe.gd`.

## How each move was exercised

P1 is the attacker, driven by `Input.action_press("p1_light" | "p1_heavy" | "p1_tump" |
"p1_upper_box" | "p1_grab" | "p1_taunt")`; P2 is the shipped Workshop Dummy, either standing or
holding guard through the real `SparringController.manual_guard` toggle (the G key), and both are
placed symmetrically about the stage centre at the neutral **160 px** separation the live suite
measures (whiff cases at **260 px**, throw at **80 px**, inside `GRAB_RANGE` 96).

Per tick the run records the attacker's state / `state_frame` / latched attack id, the live strike
volume from `attack_volume()`, whether that volume overlaps `hurt_rect()`, the defender's state,
guard flag and health, both bodies' positions and the gap, and every `strike_resolved` result.

Damage varies with beat judgement (on-beat = ×1.15), so a total can read 7 or 8 for the same move.
The invariants quoted below are **hit count, overlap rows and which hitbox fired**.

## Ready / unfinished

### Feedback (P1)

| move | key | frame data (s/a/r, dmg/hit) | art | measured at 160 / guard / 260 | status |
| --- | --- | --- | --- | --- | --- |
| Jab | J | 4/3/9, 8/14 hitstun | `open_slap` ×3, present | 8 dmg / 2 blocked / whiff | **ready** |
| BOX | K | 9/4/18, 15/4 | `box_startup`/`box_active`/`box_recovery`, present | 17 / 4 / whiff | **ready** — the 2026-11-15 foot-off contact frame's unverified reach (AGENTS §6 item 6) is now measured: 5 overlap ticks at neutral |
| Tump | L | 12/4/12, 15/4 | `sparta_startup`/`clarks_kick`/`sparta_recovery`, present | 15 / 4 / whiff | **ready** (timing is hand-set to the art) |
| Upper Box | I | 8/4/16, 15/4 | `sky_fist` ×3, present | 15–17 / 4–5 / whiff | **ready** — the `BaseFighter` comment "no art and no ported frame data" is stale |
| Grab → throw | U | hold 16, rec 12, fwd 14 | `hand_reach` → `palm_shove` | grab t27, forward throw t43, 14 dmg, victim **KNOCKDOWN** | **ready** |
| Taunt | T | 1.13 s | `lean_back` → `skank` | **0 hype off-beat**, +15 on-beat | **unfinished** — no `taunt_hype` in his roster entry, so the default 0 applies; L!ckshot 12, L!kkle Moore 10 |

### L!ckshot (P2)

| move | key | frame data (s/a/r, dmg/hit) | art | measured at 160 / guard / 260 | status |
| --- | --- | --- | --- | --- | --- |
| Jab | J | 3/3/7, 7/2 | **`open_slap` ×3 — Feedback's animation, absent from his frames** | 7 / 2 / whiff (contact fine) | **unfinished — chosen gap** |
| BOX | K | 11/3/22, 10/3 + wave 16/4 | `sonic_clap_windup`/`sonic_clap_impact`, present | **close clap 0 overlap ticks**; only the travelling wave lands (16 / 4 / 16 at 260) | **unfinished** — the close hitbox reaches 157 px and neutral is 160 |
| Tump | L | 10/3/16, 14/4, advance 900 | `high_kick`, present | 16 / 4 / whiff, 9 overlap ticks | **ready** |
| Upper Box | I | 14/4/20, 18/5 | `upper_box`, present | 18 / 5 / whiff | **ready** |
| Grab → throw | U | hold 14, rec 16, fwd 16 | **`celebration`** (wide-open arms) | grab t27, forward throw t41, 16 dmg, **KNOCKDOWN** | **mechanics ready, art unfinished** — no dedicated collar-grab pose |
| Taunt | T | `skank` | — | 12 hype off-beat, 27 on-beat | **ready** |

## Which gap can close independently of the jump fix

The jump fix is only the 64 px landing separation (`TestArena._separate_fighters` /
`_resolve_landing_overlap`). Everything in this table lives in the attack data
(`FighterRoster` `attack_anims` / `moves`, `BaseFighter.attacks`); the exchange never jumps and
places both bodies at a fixed gap, so none of it touches that code path.

1. **L!ckshot's jab plays an animation he does not own** (chosen). His `attack_anims` has no
   `jab` entry, so the entry keeps `BaseFighter`'s default names — `open_slap`, Feedback's
   drawing. His SpriteFrames has no `open_slap`, so `_play_state_anim()` falls through to
   `_fallback_anim()` (idle → walk → jump → block) and the whole 3 + 3 + 7 tick jab is drawn as
   his **standing idle**, with `no_strike_tell` also suppressing the generic strike smear for
   `jab`. The drawn jab pose already exists in his frames and was never reachable. Zero new art.
2. L!ckshot's BOX close clap is 3 px short of neutral (measured above) — one number, but it
   changes point-blank damage from 16 to 26. Owner call, not an agent call; left untouched.
3. Feedback's taunt pays nothing off-beat — one roster key, but it changes the risk/reward
   economy. Owner call; left untouched.
4. L!ckshot's grab reuses the celebration drawing — needs a new pose, excluded by "keep the art
   untouched".

## The gap that was closed: L!ckshot's J drawing

`&p29_move=1` (default **off**) adds `"attack_anims": {"jab": {anim_startup/active/recovery:
"jab"}}` to his profile, via `FighterRoster.profile()` returning a deep copy. Animation names
only.

| case | hits | overlap rows | damage | art | frames present |
| --- | --- | --- | --- | --- | --- |
| J, 160, standing — **before** | 1 | 3 | 7 | `open_slap`/`open_slap`/`open_slap` | **false / false / false** |
| J, 160, standing — **after** | 1 | 3 | 7 | `jab`/`jab`/`jab` | **true / true / true** |
| J, 160, guard — before | 1 | 3 | 2 | `open_slap` ×3 | false |
| J, 160, guard — after | 1 | 3 | 2 | `jab` ×3 | true |

The exchange itself (first contact on the 3rd active tick at gap 160, one hit, 7 / 2 damage,
knockback, hitstop 6, defender back to IDLE) is **identical** before and after: this closes a
drawing, not a hit. The 20-case `&p29_move=1` pass repeats the whole suite and differs from the
baseline only in beat-multiplied damage totals (e.g. 8 = 7 × 1.15 on-beat); hit counts and overlap
rows match in every case.

## Checks actually run

| check | result |
| --- | --- |
| `tools/move_exchange.gd` | 28 baseline cases + 20 `&p29_move=1` cases + chosen gap with rows; every attack connects once at 160, whiffs at 260 (except BOX, whose wave is a ranged move), throws land and knock down |
| `tools/p29_flag_check.gd` | 13 URL shapes, **0 FAIL** — `?p29_move=1` arms it; `0`, `11`, `yes`, bare, `p29_movex`, `P29_MOVE` and absent all leave it off |
| `tools/live_match_check.gd` (flag off) | **933 checks, 0 FAIL** |
| `tools/p29_attack_table_probe.gd` | the two attack tables are separate objects (`is_same` false for all four ids); L!ckshot's `jab` anim names are `open_slap` while his own `jab` animation is present and unused |

## Browser-only remainder

There is no renderer in this VM (no Xvfb/EGL), so no pixel was captured here. Still to see in the
browser: that L!ckshot's J now draws his jab pose instead of his idle, with
`?v=<sha>&p29_move=1`. Recipe: enter a match (Feedback vs L!ckshot, Counter-Puncher or Riddim
Rusher), let L!ckshot open with J at close range, and compare with the same run without the flag.
A frame strip at the contact tick is the capture this needs.

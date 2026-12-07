# PART XXXIII — C, the crouch (Agent 2, read-only)

Branch `freebuff/p33-cr`, based on **`416d704ac11d311164b0d3b5af1870a705fd43d2`** (`preview/sprite-test`,
deployed). Nothing about gameplay, art, scale, pivot or timing is changed by this pass; the only
additions are `godot/tools/crouch_probe.gd`, this note and the strip.

## 1. What C does, and what triggers it

| item | value | evidence |
| --- | --- | --- |
| input | **C** (`KEY_C`), held | `godot/scripts/BaseFighter.gd:397` (`"crouch": [KEY_C]`) |
| guard | still **S / Down**, unchanged | same table, `"guard": [KEY_S, KEY_DOWN]` |
| state | `State.CROUCH`, entered on the next physics tick | `godot/scripts/BaseFighter.gd:977-979` (`if command.crouch: change_state(State.CROUCH)`) |
| drawing | `07_crouch_full.png` | `godot/scripts/fighters/Match2DArt.gd:48,66` |
| attack | **none bound** | `godot/scripts/BaseFighter.gd:415-416` — `State.CROUCH: [IDLE, HITSTUN, KNOCKDOWN, KO, GRABBED]  # low moves [TODO]` |

**There is no crouching attack.** `LEGAL[State.CROUCH]` has no `ATTACK_STARTUP` edge, so
`_tick_crouch()` only watches for the key being released (`BaseFighter.gd:1005-1010`). Measured, not
inferred: with C held, J, K, L, I, S, W, T and U were each pressed for two ticks and
`crouch_probe.gd --case=attack` reports **states seen `["CROUCH"]`, live `attack_tick()` on 0 ticks,
one drawing on the quad (`07_crouch_full.png`)**. So C-ing into an attack is impossible in this
build: the player must release C first. `S` (guard), `W` (jump), `T` and `U` are equally ignored
while C is held.

This is the honest reading of the owner's "oversized crouching move": what he is pressing produces
one big lunge drawing and cannot be cancelled into anything, because the low-move slot is still a
`[TODO]`.

## 2. The drawing the billboard shows

`crouch_probe.gd --case=hold` reads the texture bound to the **quad's material**
(`mat.albedo_texture`), not the animation name — the same assertion style as
`tools/billboard_quad_check.gd`:

| ticks | state | quad drawing | sprite drawing |
| --- | --- | --- | --- |
| 0-2 | `IDLE` | `idle_01.png` | `idle_01.png` |
| 3-12 (C held) | `CROUCH` | `07_crouch_full.png` | `07_crouch_full.png` |
| 13-17 (C released) | `IDLE` | `idle_01.png` | `idle_01.png` |

Sprite and quad agree on every tick; the quad is visible with a live texture throughout. There is no
startup/contact/recovery to capture — C switches pose in **one** tick (tick 3 here) and holds it —
so the strip records **entry / held / release** instead.

## 3. Landmarks at the same scale (the match's 316.4721 px/m)

`crouch_probe.gd --case=landmarks`, alpha measured at the material's 0.22 scissor:

| | drawing | canvas | body px | body m | crown | widest row |
| --- | --- | --- | --- | --- | --- | --- |
| idle | `idle_01.png` | 1536x1024 | **242 x 488** | 0.765 x **1.542** | 1.542 m | 198 px (0.63 m) at 96 % of body |
| crouch | `07_crouch_full.png` | 572x411 | **505 x 390** | **1.596** x 1.232 | 1.232 m | 421 px (1.33 m) at 44 % of body |

* **px/m is identical** — 316.4721 for both (`Match2DArt.LOCKED_PX_PER_M`; `anim_scale_table.gd`
  prints the same number for `feedback.crouch`).
* Height: crouch is **0.80x** idle (1.232 m vs 1.542 m) — he does crouch, by 31 cm.
* Width: crouch is **2.09x** idle (1.596 m vs 0.765 m), with a single row carrying 1.33 m of solid
  body — the forward fist plus the splayed stance.
* Sole: idle's `SOLE` row 899 is its alpha bottom, seated at **0.000 m**; crouch's row 402/411 is
  2 px below its 0.22-scissor alpha bottom, so the thresholded sole sits **+0.003 m (3 mm)** above
  the sand — the same sub-pixel figure the earlier crouch pass measured (0.63 cm on the old canvas).

## 4. Verdict — the DRAWING, not the scale, not the pivot

* **Not scale.** Both drawings are divided by one locked metres-per-pixel, and the quad's node scale
  is `texture size x that px` (`FighterBillboard3D._place()`), so there is no per-pose re-fit left
  to be wrong. The number the eye calls "too big" is this drawing's own 505 px width, not a
  multiplier.
* **Not pivot.** The sole row is the drawing's measured alpha bottom (within 2 px) and the crop is
  symmetric about the source canvas's centre column, so `offset.x` still maps the drawing's pivot
  column to the fighter's origin. Nothing floats, slides or hangs.
* **The drawing.** `07_crouch.png` is a wide side-lunge — extended forward fist, rear leg thrown
  back — not a compact guard-height crouch. At the same scale as idle it is as wide as he is tall
  standing. If the owner wants a crouch that reads as *crouching*, that is an art retouch of the
  pose (or a different pack drawing), and the `[TODO]` low move is the FSM gap that makes this
  lunge the only thing C can show.

The two things worth deciding are therefore: **(a)** redraw/tighten the crouch pose (art), and
**(b)** whether C should get a real low attack (`State.CROUCH -> ATTACK_STARTUP`), which is a design
decision and out of scope for this read-only pass.

## 5. Files

* `godot/tools/crouch_probe.gd` — measurement tool (`--case=hold|attack|landmarks|all`); exit 0 always.
* `qa/p33-crouch/probe_output.txt` — full output on `416d704`.
* `qa/p33-crouch/make_strip.py` — builds the strip at the match's own px/m.
* `qa/p33-crouch/strip.png` — the labelled strip (also copied to `artifacts/p33/crouch_strip.png`).

## 6. What was not verified

A browser screenshot of the crouch on the Night Stage Wide was **not** obtained from this chat: the
Cloud browser is shared with the sibling agents, another agent's tab held visibility
(`document.visibilityState == "hidden"` on this tab), and a hidden tab suspends Godot's web loop, so
the character-select ENTER never processed. The quad readings above come from the real 2D match
headlessly (`arena.fighter_2d = true`, the same switch `&fighter=2d` sets) and are the stronger
evidence anyway; the strip is composited from the exact drawings at the exact px/m the quad uses.

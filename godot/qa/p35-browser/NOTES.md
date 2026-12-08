# PART XXXV — what was actually seen in the deployed browser

Deployed build: **`88bb2d8`** on `preview/sprite-test`, served `index.pck` **93 204 800 B**
(baseline `230e79a` served 93 195 172 B; the +9 628 B is `scripts/stages/EdgeCue.gd` and its `.uid`).
Loaded signed out at `https://geefense.github.io/Sound-Clash-Brawl-Preview/`, normal speed, Night
Stage Wide, `&fighter=2d`, in the Cloud browser. Character Select was driven with its own keys
(`J` locks P1, `L` locks P2, `Enter` starts the fight) — the same three presses a player makes.

## Seen

| what | evidence |
| --- | --- |
| the shipped link draws the **original C** | `01_original_c_live.png` — hold `C`: the wide low stance, mic in the right hand, cord to the sand, Wallabees with a clean sole line. No shear, no stretched rows. This is `07_crouch.png`, not the candidate; `&crouch_cand=1` was not in the URL. |
| the round starts at **60** | `02_match_start_60s.png` — "ROUND 1 — NIGHT CLASH", clock **60**, FEEDBACK vs LICKSHOT, both illustrated, HUD bands and key bar intact |
| the jump flag reaches the fighter | `SC_BOOT` from the deployed page: `jump_forward_speed 250`, `jumpfwd_override 250`, `plate res://assets/stages/stage_night_wide.png` |
| the 160 px crossing still works from the URL | `SC_JUMPS` first jump: takeoff x1 **421.99**, x2 **582** (gap **160.01**), `crossed: true`, travel **215.65 px**, `gap_at_land` **85.88**, `sep_ticks` 1 |
| the edge cue renders | `04_edge_cue_pinned.png` — a warm column on the sand just outside the right limit, clear of both bodies and the HUD; `SC_EDGE` at that moment: `right_strength 1.000`, `right_px 1210`, `right_screen_x 686.9`, `camera_x_m 3.843`, `p1_x 1209.95`, `p2_x 1145.95` |

The staged runs used the build's own harness (`&qa_park=`, `&qa_auto=`, `&qa_trace=`, `&qa_slow=0.25`)
because the Cloud browser draws at roughly one frame per second. **Those flags are not in the three
manual links**; they are how the numbers above were read out of a live match.

## Not seen — stated plainly

* The **live-AI crossing was not played in the browser**. `&qa_park` forces the Workshop Dummy, so
  the browser run reproduces the parked 160 px case, and a real match at ~1 fps cannot be driven by
  hand. The rule's effect against the Counter-Puncher is proven headless instead: 30 seeds per gap
  per direction, 60–260 px, `jump_cross=1` 30/30 up to 140 px and `+ jump_fwd=250` 30/30 at 160 px
  in both directions.
* The **left corner** was not captured with the cue on. The right corner shows the cue where the
  owner's complaint is; the left is the mirror by construction and is covered by
  `p35_edge_probe`'s per-tick rows, not by a picture.
* The cue's look was judged from one 1280x720-class frame at the deployed build. It reads as a soft
  light column; whether the strength (0.62 peak, 0.8 Hz breath) is right is the owner's call.

# Feedback — knockdown and grounded reactions: redraw brief

Status: **reference only.** No candidate, no scale change, nothing wired. Evidence: OFFLINE
MEASUREMENT of the active PNGs (`knockdown_landmarks.json`, `knockdown_comparison.png`).

## The two drawings the match binds

| pose | file | canvas | alpha bottom | what touches the sand |
| --- | --- | --- | --- | --- |
| knockdown (seated landing) | `assets/sprites/feedback/aligned/17_seated_landing.png` | 1536x1024 | row 900 | the lower back / hip, x 427–810 |
| KO | `assets/sprites/legacy_feedback/night_grade/move_hit_knockout.png` | 1536x1024 | row 922 | the near shoe's crepe heel, x 443–635; the back rests at about row 906 |

The billboard seats the **alpha bottom row** on the sand, so those rows are the contact points.
The arena's contact shadow is a 32 px radius patch (64 x 20 px at game size) centred under the
body; the sheets draw it.

## Measured against the idle (same 316.47 px/m)

| landmark | idle | knockdown | KO |
| --- | --- | --- | --- |
| hat brim width | 74 px | 121 px (**1.64x**) | 118 px (**1.60x**) |
| head crown to chin | 85 px | 138 px (**1.62x**) | 75 px (chin hidden by the brim) |
| shoe length | 60 px | 107 px (**1.78x**) | 101 px (**1.69x**) |
| body height | 488 px | 338 px (0.69x) | 172 px (a lying body) |
| mic grille above sole | 369 px | 372 px | 267 px |

The parts are consistently 1.6x–1.8x the idle's while the body is 0.69x. That is the same
pattern as the C crouch, and it is why **no uniform scale candidate is offered**: scaling the
seated landing by 1/1.64 to match the brim would leave a 0.65 m body.

The brim and the shoe are also presented more flat-on to the camera in these poses, so part of
the ratio is projection, not drawing error. The brief below therefore asks for the idle's part
scale **at the same camera**, not for a multiplier.

## What to draw

- Keep each canvas and its alpha bottom row (900 / 922) so the game's seating stays valid.
- Hat brim 74–85 px, head 85–98 px, shoe 60–69 px, measured on the same landmarks as the idle.
- Keep the pose expressive and grounded: the seated landing's weight on the hip and lower back,
  the KO's weight on the back and the near heel, both soles readable.
- Keep the microphone in the right hand with the cable continuous into the jacket (both poses
  raise the arm; the cable must still read as one cord).
- Keep the jacket, denim, Wallabee and ink treatment identical to the idle.

## What not to do

- No whole-drawing scale multiplier, no row shifting, no warped soles, no stretched limbs.
- Do not move the contact point off the alpha bottom row, and do not add a second shadow.
- Do not re-grade the jacket; the KO is already a Night-graded copy and must not be graded twice.

## Acceptance checks

1. Brim <= 85 px, head <= 98 px, shoe <= 69 px on the marked landmarks.
2. Alpha bottom row unchanged (900 / 922), contact band still under the body's mass.
3. One mic, right hand, one continuous cable.
4. At game size the body reads as the same man as the idle, lying or seated on the sand.

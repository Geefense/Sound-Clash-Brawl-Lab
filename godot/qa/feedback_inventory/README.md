# Feedback art inventory — every existing drawing, on four review sheets

Read-only audit of the Feedback artwork that exists in this repository as of **2026-12-01**
(`preview/sprite-test`). Nothing in here is a playable frame, nothing is imported by a scene, and
nothing is mounted in a Web export: `qa/*` sits in the `exclude_filter` of **both** presets in
`godot/export_presets.cfg`, so the Web / Web Preview `.pck` is byte-for-byte unaffected by this
folder.

## What is in the folder

| File | What it is |
| --- | --- |
| `01_walk-swagger.png` | Walk / swagger / skank cycles, 32 drawings |
| `02_sway-dodge-guard.png` | Dodge / sway / guard, 10 drawings |
| `03_hit-reactions-other.png` | Hit reactions and knockdowns (8), then idle / taunt / mic-point / other strikes (56) |
| `04_walk-video-study-frames.png` | 35 frames extracted from the unapproved walk MP4 — extractions, not drawings |
| `inventory.json` | Every scanned image: path, SHA-256, canvas, alpha verdict, alpha bbox, figure px, committed m/px, own-scale height, category, mic/cord note, note, all byte-identical copies |
| `inventory.md` | The same drawing table as Markdown (this is what `AGENTS.md` carries) |
| `build_feedback_inventory.py` | The generator. Re-run it; do not hand-edit the sheets |

Every cell prints the **filename**, its **canvas size** and — where the project has committed a
scale for that set — the drawing's **own-scale standing height** as a percentage against Feedback's
1.542 m. Thumbnails are cropped to the drawn figure over a checkerboard, so clean alpha and a baked
background are told apart at a glance.

## Regenerate

```sh
python3 godot/qa/feedback_inventory/build_feedback_inventory.py
```

Pillow is required (the same dependency `godot/tools/box_pose_measure.py` already uses). The script
exits non-zero and names the file if a scanned image has no classification, so a drawing added later
cannot silently escape review — add it to the `DRAWINGS` table and re-run.

## What the numbers mean

* **px** — the file's own canvas, from the header.
* **Alpha** — `clean` means an alpha channel *and* four transparent corners. A file can be RGBA and
  still carry a baked background, so the corners are tested rather than the mode string.
* **Figure px** — the height of the alpha bounding box. Where `tools/sprite_stage_check.gd` already
  declares a drawing's crown-to-sole height (`BOX_FIGURE_PX`), that declared number is used and the
  row says so: the alpha box of a pitcher frame includes the coiled cable above the crown, so it is
  an upper bound on the standing height, not a standing height.
* **Own-scale height** — `figure px × m/px`, using only the scales the project has committed:
  1.542 m / 488 px for the 17-pose pack and the four-key walk panel, 1.542 m / 1204 px for the
  pitcher set, 1.542 m / 433 px for the pre-contact drawing, and the declared heights for the BOX
  frames. Art-source studies, 512 crops and candidate redraws are drawn at no declared scale, so
  they show `fig N px` and no metre claim.
* **Mic / cord** — what the pixels show about the microphone and its cable. It deliberately does
  **not** name an anatomical hand: `AGENTS.md` records cross-set mic handedness as unresolved, and
  imposing "right hand" on every row would report a decision the project has not made.

## Limits

The alpha, canvas and scale numbers are measurements. The mic/cord column is a **visual** pass at
sheet size (236 px thumbnails) plus the routes already documented in `AGENTS.md`; it is not a
full-size pixel audit, and the BOX / walk continuity audits in `godot/qa/README.md` remain the
full-size authority for those sequences. Nothing in this folder was rendered through the engine, so
it says nothing about how any of these drawings look at gameplay scale.

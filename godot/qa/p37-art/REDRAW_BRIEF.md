# Feedback — artwork pack for an outside artist (Gemini / Nano Banana, ChatGPT)

This folder is the complete, exact set of PNGs the 2D match draws for Feedback, with the numbers
the engine uses. Nothing here is a mock-up: every file is the repository file, byte for byte
(SHA-256 in `manifest.json`).

## Read these first

1. `contact_sheet.png` — all 29 drawings at game size (222.2 px/m), ground-aligned, labelled.
2. `manifest.json` — per drawing: path, canvas, authored px/m, sole row or pivot, animation and
   tick assignment, drawn height in metres, on-screen height, SHA-256.
3. `C_REDRAW_BRIEF.md` — the crouch redraw, with targets and acceptance checks.
4. `KNOCKDOWN_BRIEF.md` — the grounded reactions, with contact points and targets.

## The locked visual standard (from the approved standing idle)

- Charcoal/black bucket hat, eyes hidden under the brim, readable lower face, confident grin
  with one gold tooth.
- Black dreadlocks, consistent thickness, clean outlines.
- Microphone in the right hand, natural black cable entering the jacket.
- Burgundy/plum jacket with cream piping; dark slate denim; cream/tan Wallabee shoes.
- Crisp black ink contours, clean transparent edges (the material cuts alpha at 0.22).

## How the game draws a drawing (do not fight it)

- One locked scale: **316.47 authored px per metre** (488 px body = 1.542 m). The K chain
  drawings carry their own 1204 px figure and are drawn at 780.8 px/m.
- The billboard seats each drawing's **measured sole row** on the sand, and mirrors the drawing
  about the fighter's own origin when he faces the other way. Keep the sole row and the pivot
  column, or the drawing floats or slides.
- On a 1366x768 canvas the camera is 222.2 px/m, so a 1.542 m figure is 343 px tall.

## Rules for any returned drawing

- Same canvas size, same pixel density, same sole row, same pivot column as the file it replaces.
- One microphone, right hand, one continuous cable into the jacket.
- No row shifting, no warped soles, no distorted ankles, no stretched anatomy, no oversized
  boots or hat, no extra digits, no second mic, no background.
- Do not re-grade the jacket. The idle is the approved colour reference; the KO is already a
  Night-graded copy and must not be graded twice.
- Deliver a new file in a new folder. The original is never overwritten, and nothing reaches the
  match until Garfield approves it after the Chromebook eye test.

## What is NOT in this pack

- L!ckshot (P2) is a 3D skinned model in the shipped build, not 2D art.
- The 3D Feedback body (`FighterModel3D`) is a separate presentation and is not part of the
  illustrated `&fighter=2d` path these PNGs belong to.
- No drawing exists for a 2D walk-in/out, a 2D throw, or a 2D taunt beyond the skank set; those
  states reuse the drawings listed in `manifest.json`.

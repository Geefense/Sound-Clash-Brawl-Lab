
## 10. Addendum — the same sweep in the shipped browser build (2026-12-08)

Run after integration, on the deployed build at `4a52548` (`qa/p34-browser/NOTES.md`, raw JSON in
`window.SC_JUMPS`). The takeover gap was 160.06–160.14 px, staged with `&qa_park=582` +
`&qa_auto=right`, so it is the same barrier this note sweeps.

| setting | airborne travel | gap at land | crossed |
| --- | --- | --- | --- |
| shipped | 129.20 | 64.00 | no |
| `&jump_pass=0.10` | 129.19 | 64.00 | **no** |
| `&jump_pass=0.05` | 129.19 | 64.00 | **no** |
| `&jump_pass=0.02` | 195.03 | 66.75 | yes |
| `&jump_fwd=240` | 136.53 | 64.00 | **no** |
| `&jump_fwd=250` | 215.65 | 85.88 | yes |
| `&jump_fwd=260` | 219.78 | 86.75 | yes |

**The minima in §3 and §4 are edge cases that do not reproduce in the shipped build.** `0.13 m`
and `236 px/s` were measured on a barrier the probe's own `pass_end_tick` just cleared; in the
browser, 0.05/0.10 m and 240 px/s all land exactly where the shipped jump lands. The arithmetic: a crossing needs `speed/60 x window_ticks > gap`, so at
220 px/s and a 160 px gap the window would have to be the whole 44-tick arc — 0.02 m crosses by
~1 px and 0 m is the broken value — while forward speed needs ~245 px/s to clear it with margin.
Treat `&jump_fwd` as the usable axis and the pass-height axis as "cannot fix 160 px alone".

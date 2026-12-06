# Sound Clash Brawl — Master Blueprint

Last updated: 2026-11-25. Owner and final creative approver: Garfield Connell.

This is the project instruction and handoff document for all agents. It records verified repository work, recovered design decisions, and the owner's Godot migration direction. **Implemented**, **asset available**, **planned**, and **[TODO]** are different statuses. Never present a concept, imported illustration, successful upload, or old test report as a working or approved feature.

Working repository for this blueprint: `Geefense/Sound-Clash-Brawl-Lab`, root `AGENTS.md`. Original development repository: `Geefense/Sound-Clash-Brawl`. Keep both histories intact. [TODO] Explicitly choose the long-term production repository before migration merges across repositories. This document does not authorize deleting or replacing either project.

**Companion documents (cross-referenced):**

- `INDUSTRY_REFERENCE_ANALYSIS.md` — the citable reference analysis behind the visual layer
  (Dragon Ball FighterZ, Guilty Gear -Strive-, Tekken 8, Street Fighter 6, Fatal Fury: City of
  the Wolves, the Zweifuss 3rd Strike archive and the Stefan Iverson Makoto breakdown). Each
  section has confirmed findings with a named source, an **OWNER TO FILL** footage prompt list,
  and a Godot 4.5 proposal split into "now on Web/Compatibility" and "console scaling path".
  Created 2026-11-25; see the PART 1 section at the end of this file for what was implemented
  from it.
- `CONSOLE_READINESS.md` — the Web/Compatibility baseline, the measured budgets, the console
  tier plan and the platform gates that are still **[TODO]**; Part 2 records the ten long-term
  technical preparation areas and the "Guardrails now" list. It cross-references this file and
  `INDUSTRY_REFERENCE_ANALYSIS.md`.
- `BUSINESS_AND_RETENTION_STRATEGY.md` — the evolving-game vision (Brawlhalla benchmark), the
  cultural event calendar with the **Carnival Clash** flagship, the twelve research-only revenue
  streams (all **NOT APPROVED FEATURES**), six monetization principles, thirteen KPIs, cultural
  identity and IP protection, co-director proposals and the open legal questions.
- `ASSET_LICENSES.md` — the per-asset licence ledger. It records only what the repository proves;
  every other cell is **OWNER TO FILL**, and it flags that the Web build ships an extractable pack.

These four documents are documentation only. None of them approves an asset, a console port, a
purchase, a revenue stream or a monetization feature.

## 1. Project Overview & Creative Vision

**Sound Clash Brawl** is a 2D *Street Fighter II*-style rhythm-fighting game rooted in Jamaican **sound system culture**. Sound clash is the competitive side of that culture: selectors, DJs, MCs, dubplates, crews, towering speaker stacks, dances, musical rivalry, and crowd response. Combine Dancehall-inspired fighting stances, rhythm-synced strikes, DJ selectors, towering sound systems, and slapstick party comedy.

The fighters must feel like personalities at a dance, not interchangeable boxers. Skanking, a rude-boy swagger, exaggerated footwork, head held high, mic beef, taunts, sudden head snaps, body folds, and ridiculous knockdowns define the feel. Comedy comes from performance, timing, impact, Patois, and reactions. Preserve responsive arcade control underneath the exaggeration.

### Curated reference direction

- *Street Fighter II*: immediate 2D readability, distinct silhouettes, readable attacks, spacing, and character identity. Analyze principles; do not copy proprietary assets.
- Realistic fight inspiration previously discussed: Bruce Lee versus Kareem and Tyson versus Ali; weight transfer, hip/shoulder rotation, convincing contact and stagger.
- Saved venue/animation reference: `https://www.instagram.com/techiebysa/`. The owner's described examples include Muhammad Ali versus Mike Tyson, Bruce Lee, Jean-Claude Van Damme versus Chuck Norris, John Wick versus 007, and Mr Bean; connected environments such as a bar into a car. These are visual references, not reusable animation frames.
- Later stylization direction: Calvin & Hobbes-like exaggeration, including a slap hand as big as the body. Preserve Feedback's identity while exploring expressive squash, stretch, recoil, and comic silhouettes. [TODO] Consolidate the final style sheet and exact reference clips/timecodes.
- Future connected venue ideas: dance floor, bar, speaker stacks, tables, parked cars, and crowd reactions. These remain backlog until the core fighter works.

### Fighter identity

**Feedback is Fighter #1.** Lean/slim build; burgundy/maroon bucket hat and track jacket, cream sleeve stripes, original dreadlock texture/colour under the hat, fitted trousers, consistent Clarks Wallabees, concealed eyes/face, and a single gold tooth when visible. No extra thumbs, unexplained white hair streaks, braids replacing the locks, oversized boots, or unwanted back pockets. Separate shadows and effects from source art.

**Mic continuity requires version-specific care.** Earlier pose work used the left hand; the later four-key walk study explicitly uses the right hand. Never silently flip or normalize one set into the other. Each sequence must keep one mic in its declared anatomical hand and one continuous cable, including forearm wraps. A mic cannot disappear while adjusting the hat or reappear in another hand. [TODO] Owner resolves the canonical cross-set hand before final fighter integration. Mirroring art changes apparent handedness and is provisional only.

**Other concepts:** **Lickshot is now Fighter #2's display name** (renamed from Dubplate, 2026-11-17 — §9 item 26); `Disc Jock Lickshot` and `Booyaka Lickshot` stay recorded alternates and the owner says the name may still evolve. The off-screen selecta record-theft gag belongs to Fighter #2 accordingly. The Godot migration gate for Fighter #2 is passed — he is in the roster with his own four-pose set since 2026-11-17 (§9 item 27): mic stance, high kick, Sonic Clap windup and Sonic Clap impact. **Working name pool for the future roster (owner, 2026-11-17; expanded 2026-11-19): FL!NG STONE, RUM PUNCH, SKY JU!CE** — the on-screen spelling under the I → ! rule (§9 item 32); their internal ids would stay clean (`fling_stone`, `sky_juice`) — **joined on 2026-11-19 by POPPY SHOW, SUGAR KANE and JUNE PLUM** (owner direction; Sugar Kane and June Plum are female fighter name candidates — the first female slots in the pool). Working names only, with no slot assigned and no design implied (§2, §9 items 26, 32 and 38).

### Owner clarification — cross-animation consistency (2026-11-13)

Garfield is the visual lead and final visual approver. The same slim Feedback, fitted trousers, Clarks Wallabee construction/size, hat/hair, face concealment, one gold tooth, microphone and cable setup must carry through idle, walking, attacks, defence, hit reactions, falling and KO. Approving a movement rhythm does not approve appearance drift or automatically approve other frames.

**Cable origin: inside the jacket.** This owner instruction supersedes earlier pocket-origin concept descriptions for the current continuity pass. Maintain a connected route from the microphone, through any established forearm wrap, into the jacket; an entry can be occluded by clothing, but it must be spatially plausible. No dangling disconnected plug, unexplained endpoint, duplicated cable, hand switch, disappearing mic, or topology change when walking transitions into attacks/guard/falling. Retraction and slack must follow the same setup. Do not treat the current dangling-connector walking candidate as final. Cross-set anatomical mic handedness still needs reconciliation against the approved source pack; do not solve this by silently mirroring art.

**Idle cable approval — November 13, 2026:** Garfield approved `cable-candidates/01_idle-jacket-entry-v1.png`, preferring its clean concealed treatment over v2's more explicit visible route. The source remains inside the jacket, but the cord does not need to visibly show where it goes unless the action requires it. Do not add exposed cable merely to demonstrate topology. Use v1, not v2, as the approved idle-cable reference; this does not approve every other character detail or pose. Keep original files and both candidates. Next narrow batch: cable-only candidates for 08_block and 12_backhand_windup/13_box_palm/14_followthrough, then review against v1 before propagation. Preserve mic hand, pose, clothing, shoes and anchors; record existing hand/design failures separately rather than silently fixing them in the cable pass.

**BOX cable approval — November 13, 2026:** Garfield approved `12_backhand_windup-cable-v2.png` with the lead entering the sleeve and `14_followthrough-cable-v2.png` with the return around the arm. This approves those cable treatments only; existing cross-pose handedness and character-detail issues remain separate. Do not replace these approved routes with the earlier open-air cut endpoints.

**Optional BOX leg-lift concept — November 13, 2026:** Owner proposed borrowing the right-knee lift/weight transfer of a left-handed pitcher, not the actual baseball throwing-arm motion, to heighten the BOX windup and follow-through. Test one isolated pose first (right knee raised, left support foot planted), preserving the established mic/cord and attack identity. Do not overwrite the current windup, change combat timing or add a full sequence automatically. This is a candidate idea, not an approved replacement or committed launch-scope expansion.

**Clarks: match approved artwork, not a new shoe design.** Tan suede Wallabees must retain their approved moccasin/apron seam, toe shape, lacing, crepe sole, size and proportions through all poses. An isolated improved shoe redraw is only a candidate until compared with the existing pack. Do not bulk-regenerate the approved pose pack or replace files to match an unapproved new candidate.

**Preserve work and audit before replacement.** The existing 17-pose asset pack was re-located on `assets/feedback-transparent-poses`; manifest and README inspected, not a fresh full pixel audit. Its README explicitly says the cable is baked into poses and acknowledges detail drift. Imported assets are recoverable/versioned, but this does not make correction automatic or free of rework. Keep originals and anchors, make a comparison inventory by pose, and apply only necessary local repairs. Recheck idle → walk → BOX windup/contact/recovery → guard → hurt/landing/KO as transitions, not only isolated illustrations.

**Current walk approval:** owner approved the four-pose swing–bop movement reference at approximately 132 BPM with the rear free-arm swing. Added neutral-arm return pose was rejected for limp-looking arm and rushed timing. Appearance consistency remains open: cable origin/continuity, unified slim proportions, Wallabee matching and exactly one gold tooth. Recent generated tooth edits still show excess gold and are not approved. Review videos/candidates created in this chat have not been transferred into this repository by this update. No runtime or asset correction is claimed.

### Core creative identity — permanent manifesto (2026-11-19)

The owner's permanent creative direction is recorded in `artifacts/sound-clash/SOUND_CLASH_CULTURE.md` (§9 item 37). It is the standing reference for every future development, character, animation, sound and gameplay decision, and it states the foundation this section summarises: **Sound Clash Brawl is an original fighting game built around authentic Jamaican sound clash culture — not a generic fighter with reggae aesthetics pasted on top.** Competing sound systems, selectors, MCs, exclusive dubplates, DJ tags, musical strategy, crowd participation and intense rivalry are the base layer. Every fighter is their own sound system, and the objective is to outclass, embarrass, overpower and defeat the opposing sound through superior ammunition, performance, timing and crowd response. Fighters carry different generations of that history through fashion, swagger, movement rhythm and performance — Kangol and bucket hats, gold chains, long button-up shirts, Rasta mesh string vests, corduroy and olive cargo pants, Travel Fox, Clarks Wallabees, early-2000s streetwear and contemporary dancehall fashion — drawing research inspiration from Stone Love, Bodyguard, Silver Hawk, Bass Odyssey and Mighty Crown without implying affiliation. Established designs (Feedback, Lickshot, Likkle Moore — shown on screen as L!CKSHOT and L!KKLE MOORE under §9 item 32) stay consistent unless the creator explicitly approves a change, including the mic-hand, jacket-origin cable, Wallabee and one-gold-tooth rules above. Animation stays creator-led: the owner and the creative AI tools approve original walks and pose references first and Freebuff does not invent a character's initial walk. **[TODO] Cultural direction is not implemented mechanics:** echoing character DJ tags, a "Plenty of Dubs" bass-dizzy stun with a tune-fi-tune counter, musical-note swing trails, 2.5D rim light and impact flashes, Hype-reactive and toppling speaker stacks with an "UNPLUG THAT SOUND!" finish, and "Lightah!" crowd-judge finishes are recorded ambitions only (§9 item 37); nothing of that kind exists in `/godot` today.

## 2. Target Milestone & Production Roadmap (Goal: April 21, 2027 Launch / May Jamaica Trip)

### Commitment and release target

**Target launch: April 21, 2027 — Garfield's birthday launch, ahead of the May 2027 trip to Jamaica.** Minimum commitment: **10 hours/week**, planned as **~225+ total hours over ~22.5 weeks**. Deliver **6 playable DJ selectors**; **8 fighters is a stretch goal**, never a reason to destabilize the six-fighter build or move the target date. This commitment supersedes earlier weekly-hour/countdown assumptions.

Calendar clarification: November 13, 2026 to April 21, 2027 is 159 days (~22.7 weeks), or roughly 227 hours at 10 hours/week. The owner's date ranges below are authoritative; the final “Weeks 21–22” block is actually 20 days and includes the closing partial week. Keep the requested phase labels, but schedule against the explicit dates. These are capacity estimates, not completed hours or a guaranteed effort estimate.

| Phase | Dates | Planned work | Exit evidence |
| --- | --- | --- | --- |
| **Weeks 1–2** | **Nov 13 – Nov 26, 2026** | Lock `AGENTS.md`; finish Fighter #1's basic TypeScript 3-hit rhythm combo; install Godot, set up `.gitignore`, and port Fighter #1. Claude joins as soon as the TypeScript reference is wrapped, including during this phase. | Pinned web reference; Godot opens/imports cleanly; Feedback moves, jumps, guards and demonstrates the combo in the port. Record remaining parity gaps explicitly. |
| **Weeks 3–6** | **Nov 27 – Dec 24, 2026** | Claude leads the GDScript FSM, visual hitboxes/hurtboxes, rhythm beat-sync window, risk/reward taunts, four-stage party crowd loop and crowd interference: bottles, folding chairs, fire extinguisher. | One small playable systems slice with working beat judgement, all four party phases, and minimal versions of all three hazards. Use simple crowd/art placeholders to keep scope feasible. |
| **Weeks 7–9** | **Dec 25, 2026 – Jan 14, 2027** | Stabilize Fighter #1 as the reusable `BaseFighter`; build Fighter #2 from shared logic; add basic CPU AI and Crowd Hype / Dubplate meters. | Playable two-fighter demo; shared code confirmed; AI can complete rounds; meters have visible, documented rules. **Core mechanics lock: Jan 14.** |
| **Weeks 10–17** | **Jan 15 – Mar 11, 2027** | Roster assembly line: ~two weeks each for Fighters #3–#6, using Flow animations/exports, unique Dancehall stances, special moves and Patois voice lines. | Four additional approved playable selectors, each integrated and checked through the same content pipeline. No copied movement/rhythm systems. |
| **Weeks 18–20** | **Mar 12 – Apr 1, 2027** | Build 2–3 distinct Sound Clash venues, Character Select and Arcade mode. Add stretch Fighters #7–#8 only if genuinely ahead. | Six-fighter roster selectable; Arcade run completes and restarts; venues work with hazards/party transitions. Stretch scope cannot consume final QA time. |
| **Weeks 21–22 / closing partial week** | **Apr 2 – Apr 21, 2027** | Final balance, audio mixing, input/beat responsiveness checks, regression fixes, clean export and birthday launch. | Versioned release build tested on the chosen target; no critical blocker; credits/controls included; reproducible export instructions. |

Roster slots: #1 Feedback; #2 **L!CKSHOT** on screen, key `lickshot` (renamed from Dubplate on 2026-11-17, §9 item 26; I → ! styling rule, §9 item 32 — the name may still evolve); #3 **Likkle Moore**, on screen **L!KKLE MOORE** (renamed from Young Selecta on 2026-11-19, §9 item 35; the roster key `young_selecta` and the sprite folder stay unchanged, and the name may still evolve) (§9 items 22–25); #4–#6 **[TODO]** assign final names/order from the owner's working **name pool: FL!NG STONE, RUM PUNCH, SKY JU!CE** (2026-11-17, styled per §9 item 32), **expanded 2026-11-19 with POPPY SHOW, SUGAR KANE and JUNE PLUM** (owner direction; Sugar Kane and June Plum are female fighter name candidates — §9 item 38). Those six are working names, not assignments: nothing says #4 is Fling Stone, and a name is not a design — do not build a fighter from a name alone or treat the pool as final. The owner named #1–#3 explicitly; #4–#6 remain open. #7–#8 remain optional.

Suggested content slots within the supplied eight-week roster block: #3 Jan 15–28; #4 Jan 29–Feb 11; #5 Feb 12–25; #6 Feb 26–Mar 11. Each slot covers stance/move definition, approved exports, data/hitboxes, voices, integration and a playable check. Templates and placeholders should be prepared before the slot, not used to claim finished art.

### Production rules that protect the date

- Establish the `BaseFighter` skeleton **during the first port**; Weeks 7–9 harden it and validate reuse with Fighter #2. Do not build throwaway fighter-specific movement/rhythm code and refactor it only in January.
- Freeze shared core mechanics by **January 14, 2027**. After that, fix defects and tune existing data; defer new universal systems unless essential to release. Content variation belongs in fighter resources and animations.
- The Weeks 3–6 systems list is ambitious within ~40 minimum hours. Build the smallest complete versions, not production crowds/cinematics. Flag any slip promptly with remaining work and hours; the roadmap is a target, not proof that work fits.
- At each session/milestone, record estimated versus observed time, completed exit criteria, remaining hours and the next date gate. Track useful debugging as development; distinguish avoidable tool/setup churn. Never subtract unverifiable hours or count the same session twice. Maintain the ledger without requiring manual data entry when activity is visible; ask only for missing session duration.
- Protect April 2–21 for stabilization. If behind, remove #7–#8 first, target two venues within the 2–3 range, and defer elaborate cinematics/extra polish. If six complete fighters or another committed feature is still at risk, present the concrete tradeoff to Garfield; do not silently reduce the six-fighter target, mislabel unfinished content, or move the date.
- **[TODO]** Pin launch platform(s), distribution location, minimum target hardware, export format and release acceptance checklist during Weeks 1–2. The Chromebook/phone workflow needs a verified zero-cost way to run and export Godot; do not assume desktop/mobile/web parity. *(Partly resolved 2026-11-15: the committed Web export in §9 item 16 builds headless and runs in a plain browser tab with no paid service — see its verification section for what is still unverified.)*
- **[TODO]** Record exact May trip dates if they affect post-launch availability. No travel dates beyond May 2027 are established here.
- **[TODO]** Define the minimum unique move/animation/voice set per selector and confirm free Flow allowance/export throughput before promising six fully animated rosters. Batch approved outputs; generation failure must not consume unbounded time or credits.

## 3. Multi-Agent Team & Zero-Cost Workflow

| Role/tool | Responsibility | Handoff boundary |
| --- | --- | --- |
| **ChatGPT (Creative Director & Reference Analyst)** | Organize design, analyze visual inspiration/references, maintain this blueprint and the Patois/comedy lexicon, review visual continuity. | Supply concrete references, acceptance criteria, and honest approval status. Garfield retains final creative approval. |
| **Freebuff (Local Repo Builder & Heavy Lifter)** | Work directly in the local GitHub folder; write scripts, wire up exported Flow animations, organize/verify files, run checks, and handle commits. | Inspect the actual branch and files first; preserve combat work and source art. Wiring exports is not permission to spend animation credits. |
| **Claude (Lead Systems & Godot Architect)** | Join immediately after Fighter #1's basic TypeScript prototype is wrapped up. Lead the Godot migration, translate the TypeScript FSM behavior into GDScript, and architect the reusable `BaseFighter` template, multi-fighter systems and crowd interference. | Port the accepted reference behavior before expanding the game. This is the intended team assignment, not a claim that Claude is already connected or has completed work. |
| **Flow** | Character animation testing, visual sequence ideation and batching sprite exports. | Outputs are candidates until checked. Flow does not define combat timing, collision truth, or final voice lines. |
| **Spriteriffic (2D Sprite & Sheet Artist)** | Generates and formats game-ready character sprite sheets, Dancehall combat frames, background crowd animations, and hazard sprites—including bottles, chairs and fire extinguishers—with consistent grid framing for direct import into Godot’s `AnimatedSprite2D` nodes. Paired with **Flow** for motion testing. | Garfield approves visual consistency. Freebuff verifies sheet dimensions, transparency, frame order and import behavior before integration. Outputs remain candidates until reviewed. |

### Spriterrific role clarification — November 13, 2026

Spriterrific was omitted from the initial team table, not deliberately rejected. Retain it alongside manual keyframes and Flow as a candidate source of animation frames. Proposed workflow: approved Feedback appearance reference → one short animation test → visual consistency review → Freebuff preparation/testing → playable integration. This does not establish support for arbitrary in-between frames, per-part controls, rigging, blending or transparency.

Finish the current appearance/cable review first. Then choose one bounded walk or attack test with the owner and verify current input/export capabilities before generation. Preserve the approved slim proportions, Wallabees, one gold tooth, mic hand and jacket-origin cable. No generation, purchases or credit spending are authorized by this documentation update. Spriterrific supplies candidate visuals; Freebuff implements/tests; Godot runs the game. Keep the April 21 target and existing work intact.

### Zero-cost operating rules

1. No new spending: use Godot, local Git, existing assets, free tools, and available free allowances. AI assistants, Flow, Codespaces, hosting, and storage are not inherently unlimited/free. If an allowance is exhausted, continue with local scripts/placeholders and queued work; do not purchase credits, upgrade plans, or enable billable services automatically.
2. GitHub is the shared production record. Prefer direct repository delivery for Freebuff; do not make Garfield repeatedly download and re-upload assets that are already accessible.
3. One owner per task and one clear branch/commit handoff. Specialist work can be split when the active task authorizes delegation. Avoid simultaneous edits to the same file and avoid multiple agents rebuilding the same system.
4. Each handoff states repository, branch, commit, changed paths, what works, checks actually run, approval status, and next blocker. Never say an upload, build, or integration succeeded without evidence.
5. Log design, reference analysis, art preparation, animation review, coding, and testing as Sound Clash development time. [TODO] Maintain a consolidated session-hours ledger; do not invent totals or promise a fixed percentage reduction.
6. Make narrow, reviewable changes. Preserve originals; keep rejected art and candidates distinguishable from approved production assets.

## 4. Current TypeScript Prototype & Asset Inventory

### Verified web baseline and branch boundaries

Inspected Lab `main` at `993d7bfda627bd5018401f2b4d0d7e4ee6d84e2e`. Phaser 3 (`^3.90.0`), TypeScript, React/TSX, Vite, HTML, CSS/Tailwind, and pnpm workspaces form the web prototype. Canvas: 1280 × 720. This is a preservation inventory, not a fresh test certification.

| Location | Existing work / migration treatment |
| --- | --- |
| `artifacts/sound-clash/src/game/simulation/SimulationEngine.ts` | Fixed-step combat, fighter updates, AI, separation/facing, attacks, damage/blocking, combos, knockdown, rounds/KO handling, event generation, seeded randomness. Port rules independently from visuals. |
| `artifacts/sound-clash/src/game/simulation/types.ts` | Serializable fighter/game/input/event shapes; 60 Hz, `FIXED_TIMESTEP = 1 / 60`. Preserve a comparable replay/state contract. |
| `artifacts/sound-clash/src/game/combatRules.ts` | Attack profiles, startup/active windows, reach, strike geometry, rectangle/circle contact, directional blocking, combo helpers, damage, winner decision. |
| `artifacts/sound-clash/src/game/GameScene.ts` | Phaser input adapter, fixed-step accumulator, procedural/vector fighter rendering, arena/background, combo labels, sparks, shake, and simulation-to-presentation bridge. |
| `artifacts/sound-clash/src/game/visualReactions.ts` | Presentation-only jab/head/body recoil and knockdown curves. These offsets must not feed gameplay collisions. |
| `artifacts/sound-clash/src/game/SoundEffects.ts` | Web Audio oscillator effects for hit, block, jump, round, KO; user-enabled sound. Placeholder tones, not a finished music/voice library. |
| `artifacts/sound-clash/src/game/types.ts` | Match/UI snapshot, touch actions, dimensions. |
| `artifacts/sound-clash/src/App.tsx` | Phaser mounting, health bars, clock, round-win indicators, intro/KO/result overlays, rematch, sound toggle, keyboard guide and pointer-based touch controls. SIDEWINDER/BASSLINE are existing placeholder UI names, not a replacement roster decision. |
| `artifacts/sound-clash/src/index.css`, `index.html`, `src/main.tsx` | Responsive web shell, styling and bootstrap; retain as reference rather than translating DOM/CSS literally into Godot. |
| `artifacts/sound-clash/tests/*.test.mjs` | Combat, simulation and visual-reaction tests. Preserve regression cases and expected behavior during port. |
| `artifacts/sound-clash/art-source/feedback/` | Source art, imported pose studies, walk tests, review reports, extraction/alignment scripts and comparison players. Keep source and derived assets distinct. |
| `artifacts/api-server/`, `lib/`, `scripts/`, `artifacts/mockup-sandbox/` | Existing workspace scaffolding. Retain; do not make backend/database infrastructure a requirement for the local Godot fighter. |

### Controls and combat already represented

- Move: A/D or left/right arrows. Jump: W/up. Block: S/down. Touch equivalents exist. **S currently means block; CROUCH is a planned distinct state and must not silently replace it.**
- J: jab (`light`), including extended reach; L: heavy body TUMP (`heavy` internally); K: heavy head/backhand BOX (`head` internally); I: rising Upper Box (`upper`). UI/touch action labels differ from some internal names: map deliberately.
- Current geometry includes a body rectangle, head circle, fist/strike circle, forward-facing checks, active windows and one hit per attack. Current damage: jab 8 / blocked 2; other attacks 15 / blocked 4.
- Mixed combo helpers and the **Three Piece J → L → I** are present. Three Piece requires connected, unblocked hits inside its windows, launches/knocks down on completion, and uses **HIM DUN! only when that finisher causes KO**. Ordinary KO uses **KO!**. [TODO] Audit head/body alias acceptance in Three Piece before declaring the L-specific sequence exact.
- Current Lab `main` combat constants: combo window 0.72 s; buffer opens at 0.14 s. Older reports mention other values: do not overwrite current values from memory.
- Match: first to two round wins; 90-second rounds, KO/timeout/draw handling, round reset and rematch. KO sequence constants: 9 impact-freeze ticks, 36 knockdown/fall ticks, 72 announcement ticks. Preserve the grounded KO presentation.
- Historical hardening work includes snapshot-based simultaneous hit resolution/trades, counterhits, committed blocking and explicit state cloning. **Branch-specific:** `lab/combat-engine-hardening` at `3e663efda6a8c9203a4823f4395ae30fd62567d9` differs from Lab `main`, which still shows JSON cloning and a different resolution path. [TODO] Compare and select the accepted combat baseline before porting; do not assume every historical improvement is merged.

### Rhythm/audio status — important distinction

Combat timing windows and input buffers exist. They are **not yet evidence of music-synced beat judgement**. No BPM chart, authoritative beat clock, input-to-beat grading, calibration, or beat-synced damage/hype logic was verified in the inspected baseline. The UI's rhythm wording does not establish implementation.

**[TODO] Before the TypeScript exit milestone:** implement or locate a minimal beat clock and demonstrate the basic three-hit rhythm combo against it. Record BPM, beat offset, early/late window, latency handling, pause/restart behavior, and what on-beat versus off-beat means. Use a local generated click track if no approved music exists. Keep attacks responsive; do not make inputs wait for a beat without an explicit design decision.

### Feedback asset pack — available on a separate branch

Verified branch `assets/feedback-transparent-poses`, commit `ed34fa6fa581e9414bfbe2327339a13ab2eeb854`; also present on inspected `feat/combat-animation-refinement` at `6d091754ec9702376854f9df2e39280d6ba9da70`. Path: `artifacts/sound-clash/public/assets/feedback/`. **Not present on inspected Lab `main`.**

Support files: `README.md`, `feedback.poses.json`, `feedbackPose.ts`, `pose-preview.html`. The 17 RGBA PNGs under `aligned/` are:

| # | Filename | Intended content |
| --- | --- | --- |
| 01 | `01_idle.png` | Idle |
| 02 | `02_knockout.png` | KO |
| 03 | `03_c_recoil.png` | C-shaped recoil/launch |
| 04 | `04_inverted_c.png` | Inverted tumble |
| 05 | `05_dizzy_bogle.png` | Bogle dizzy |
| 06 | `06_rear_salute.png` | Rear salute |
| 07 | `07_crouch.png` | Crouch/low attack |
| 08 | `08_block.png` | Guard |
| 09 | `09_point.png` | Point/poke |
| 10 | `10_fire_airborne.png` | Airborne fire pose |
| 11 | `11_fire_grounded.png` | Grounded fire pose |
| 12 | `12_backhand_windup.png` | BOX startup |
| 13 | `13_box_palm.png` | BOX contact |
| 14 | `14_followthrough.png` | BOX recovery |
| 15 | `15_skank.png` | Skank |
| 16 | `16_gut_punch.png` | Body-hit reaction |
| 17 | `17_seated_landing.png` | Seated landing |

Manifest canvas: 1536 × 1024; common grounded anchor `(768, 900)`, airborne pelvis anchor `(768, 610)`, with per-pose metadata and exceptions. Anchors are visually estimated and require gameplay tuning. These are **pose illustrations, not finished interpolated animation clips**. Render origins are not hitboxes. Preserve separate procedural shadows/effects and source references.

Six additional imported studies under `art-source/feedback/imported-poses/`: `01_point_swagger.png`, `02_swagger_step.png`, `03_skank_bounce.png`, `04_swagger_challenge.png`, `05_skank_point.png`, `06_come_here_swagger.png`. Transparent-background cleanup and gameplay comparisons exist; preserve them.

### Walk work and immediate next task

- `art-source/feedback/feedback-walk-flow-test.mp4` and `walk-video-review/`: original motion test and inspection reports. Known continuity failures in generated clips include two mics, hand switching, disconnected cord and disappearing props; no automatic approval.
- `walk-cycle-preview/`: extracted frame studies, manifest, JS data, HTML player, seam comparison and `feedback-walk-loop-unapproved-6x.mp4`.
- `walk-four-keys/`: original `source-sheet.jpeg`, four `poses/` keys, `extract_keys.py`, `trace_legs.py`, `verify_four_keys.py`, JSON measurements, crossing/grip/cable review images, HTML loops and notes. Prepared splices and rejected/redrawn candidates remain comparison material.
- Latest isolated candidate: `walk-four-keys/candidates/targeted-pass-b-test.html`, committed on Lab `main` as `993d7bf`. Self-contained player keeps original CONTACT A, PASS A, CONTACT B and replaces **only PASS B**. Original files under `poses/` remain untouched.
- New PASS B has a straighter support leg and lifted boot behind. At the existing 0.902 scale/floor alignment: lift B ≈42 px versus A ≈43 px; boot-centroid spacing B ≈93 px versus A ≈81 px. These are image measurements, not a completed gait/phase verdict. Opposite leg identity at hip/knee overlap remains unresolved.
- **Status: unapproved movement test.** Upload approval was permission to save it, not animation approval. Next: step through the full loop with Freebuff, trace anatomical near/far legs across contacts and passes, check phase/bop/arm counter-swing/mic/cable/floor contact. Correct only failed details, then seek creative approval and test at gameplay scale.
- Align by support sole, use one justified scale, preserve natural bob; never normalize each pose's total height to hide phase errors. Similar screen-space boot positions do not prove the same anatomical leg is leading. Report uncertainty rather than guessing.


### Appearance audit checkpoint — November 13, 2026

All 17 aligned PNGs on `assets/feedback-transparent-poses` were retrieved, decoded and inspected in a comparison sheet; idle, block, BOX startup/contact/recovery and KO received enlarged inspection. Multiple stored poses have floor-trailing cables that conflict with the owner’s jacket-origin requirement. This is not only a walk issue. No original PNGs or runtime files changed. See `artifacts/sound-clash/art-source/feedback/APPEARANCE-CONSISTENCY-AUDIT-2026-11-13.md` for evidence, open checks and Freebuff’s next task. Build the appearance comparison before further broad generation or integration. The stored idle is a proposed working appearance reference; owner approval remains required for any replacement art.

### Interference and audio inventory gaps

The owner identifies bottles, chairs, fire extinguishers and Flow sprite/audio exports as migration inventory. No matching bottle/chair/extinguisher directories or finished soundtrack/voice asset tree was found on inspected Lab `main`, pose, animation-refinement, sprite-pipeline or combat-hardening snapshots. **[TODO] Freebuff locates any local/unmerged files and records exact paths, filenames, status and source before copying.** Do not claim missing files exist or replace them with silently invented assets.

Historical reports include 98 and later 109 passing tests plus typecheck/build success. These apply to their historical branches/runs. [TODO] Run and record the current selected baseline checks; no fresh test run is certified by this documentation milestone.

## 5. Godot Engine Migration & Repo Setup Strategy

### Why Godot

Godot is 100% free/open-source under the MIT license, with no engine license fee or royalty. Its plain-text `.gd` scripts, `.tscn` scenes, `.tres` resources and `project.godot` work well with GitHub and local agent edits. Git works externally without an editor plugin; Git inside the editor uses a plugin.

Reusable `BaseFighter` scenes, visual collision-shape placement over Flow-derived sprites, animation tools, Camera2D plus small shake/impact scripts, and scene composition should cut repetitive work versus a fully manual pipeline. **Beating the earlier 190-hour manual estimate is a goal, not a validated schedule or guarantee.** [TODO] Re-estimate after the first Godot parity slice. Godot does not repair bad source animation or synchronize gameplay to music automatically.

Official references:

- License: `https://godotengine.org/license/`
- Git/ignore guidance: `https://docs.godotengine.org/en/stable/tutorials/best_practices/version_control_systems.html`
- Audio timing: `https://docs.godotengine.org/en/stable/tutorials/audio/sync_with_audio.html`

Pin one Godot 4.x version at project creation and use its matching documentation; [TODO] record version, renderer, installation steps and Chromebook execution/export feasibility. Do not silently depend on paid remote machines. Include engine attribution/license information in release documentation.

### Transition milestone and order

1. Finish **Fighter #1 core movement and a basic three-hit rhythm combo in TypeScript** as a playable reference. Approve the walk and demonstrate beat judgement; preserve jump, guard, collision, hit reactions, grounded KO and rematch behavior.
2. Capture the exact baseline commit, controls, numeric tuning, short reference recordings, accepted art/anchors, deterministic input traces, expected state/events and test results. Resolve branch-only combat improvements deliberately.
3. Claude leads the direct port into Godot with Freebuff implementing locally. First target: Feedback versus a Feedback dummy/self-match in one simple arena, preserving movement/combo feel.
4. Validate TypeScript/Godot behavior parity. **Then** build Fighter #2, stage production, match-party transitions and full crowd mechanics. Do not finish the whole game twice in different engines.

### Quick Tip & Mandatory Repo Setup When Starting Godot

When creating a Godot project or adding `/godot` inside the existing GitHub repository, ask Freebuff to do all of the following:

1. **Generate a standard Godot `.gitignore`**, preserving the existing web rules. Ignore the project's `.godot/` cache and imported `*.translation` outputs according to the pinned engine version. Generate `.gitattributes` for consistent text line endings. Never broadly ignore original PNG/audio files or required resource sidecars/UIDs.
2. **Copy this `AGENTS.md` and the organized sprite/audio folders directly into the Godot project directory**, including **Spriteriffic sprite sheets**, located bottles, chairs, fire extinguishers and Flow exports, so Freebuff and Claude see them immediately. Preserve approved originals, filenames, anchors, licensing/source notes and manifests. Verify copies by count/hash. Missing assets remain `[TODO]`; do not copy broken candidate files as approved art.
3. Keep repository-root `AGENTS.md` authoritative. The `/godot/AGENTS.md` copy must match it after milestones; do not create conflicting nested instructions.
4. Commit `project.godot`, source scenes/scripts/resources and required Godot metadata; exclude generated cache, temporary renders and exported builds. Inspect `git status` before committing. No nested Git repository inside `/godot`.
5. Retain the TypeScript prototype as a runnable reference throughout the port. This request creates the blueprint; it does **not** start the engine migration now.

**Godot folder created — November 15, 2026.** `/godot` now exists with `project.godot` (minimal; `config/features` is added the first time the project is opened), `.gitignore` (`.godot/`, `*.translation`, exports, no art ignored), `.gitattributes`, a byte-identical `AGENTS.md` copy, empty `scenes/` and `scripts/`, and `assets/` holding the verified art copies: `sprites/feedback/aligned/` (17 pose PNGs + `feedback.poses.json`), `sprites/feedback/imported-poses/` (6 studies), `sprites/feedback/walk-four-keys/poses/` (4 keys, still an unapproved movement test) and `flow_exports/walk/` (walk flow test and the approved 132 BPM reference). All 30 copies verified byte-identical by `cmp`/SHA-256; candidate and comparison-only art was deliberately left in `art-source/`. Still **[TODO]**: no audio file exists anywhere in the repository, no Spriteriffic sprite sheets, and no bottle/chair/fire-extinguisher art — so `assets/sprites/{bottles,chairs,fire_extinguishers}/` and real audio content are not created yet. Engine version, renderer and Chromebook export path remain unpinned and unverified; no scene, script or gameplay rule exists in `/godot`.

### Character & art prompt templates — locked (2026-11-19)

`artifacts/sound-clash/prompt-templates/README.md` holds the locked, copy-pasteable image-generation
appearance blocks for every fighter, so a character description is never rewritten from scratch:
**Feedback**, **L!ckshot** and **Likkle Moore**, each with its outfit, props, declared mic hand and the
"pure #FFFFFF background, zero floor shadow" output rule. Paste the character block verbatim and append
only the pose line. Registered here and in §9 item 36. Documentation only: it approves no art, and a
generated frame still goes through background keying, the 512 px cap, the y 592 floor alignment and the
owner's visual review before it is wired.

### Design documents stay beside the art, never inside the build (2026-11-19)

The permanent creative manifesto lives at `artifacts/sound-clash/SOUND_CLASH_CULTURE.md` (§1, §9 item 37),
alongside the other design records under `artifacts/sound-clash/` and the prompt templates registered
above. Do **not** copy Markdown documentation into `/godot` or `/docs/`. `/docs/` is reserved strictly for
the exported WebGL2 game (`index.html`, `index.js`, `index.wasm`, `index.pck` and their runtime
assets), rebuilt with `--headless --path godot --export-release "Web" ../docs/index.html`; a design
document added there would ship as a stray asset in the playable build. The one exception this section
already mandates is `godot/AGENTS.md`, which stays a byte-identical mirror of this root file and must be
refreshed whenever this document changes.

## 6. Finite State Machine (FSM) Architecture (TypeScript -> GDScript Blueprint)

These explicit FSMs are the **target architecture**. Current TypeScript behavior is distributed across action fields, timers, flags and match statuses; it is not already a one-to-one implementation of every state below.

### Fighter States

| State | Responsibilities / transitions |
| --- | --- |
| `IDLE` | Dancehall bounce stance. Accept movement, jump, crouch, guard, attacks and taunt when allowed. |
| `WALK` | Preserve acceleration/speed/spacing/facing feel; select forward/back animation without changing leg/mic identity. Return to idle when released. |
| `JUMP` | Deterministic airborne motion and landing; explicit rules for air attacks and side switches. [TODO] Final air move set. |
| `CROUCH` | Separate low posture/hurtbox and low-move rules. [TODO] Input distinct from existing S guard. |
| `ATTACK_STARTUP` | Latch move and attack-facing, run startup ticks, record eligible buffered inputs. Hitbox disabled. |
| `ATTACK_ACTIVE` | Enable authored visual hitbox frames, perform collision plus rhythm beat-window judgement, prevent repeated contact from the same strike. Collision and beat quality are separate results. |
| `ATTACK_RECOVERY` | Disable hitbox, run recovery/cancel/buffer rules, then idle/next allowed action. |
| `TAUNT` | Risk/reward crowd hype builder; beat-synced rewards, interruptibility and exposure. [TODO] Exact values/cancel policy. |
| `HITSTUN` | Apply accepted hit/block response; clear incompatible attack buffers; return when stun ends. |
| `KNOCKDOWN` | Launch/fall/ground contact/get-up path. Nonlethal knockdowns recover; lethal ones proceed to KO. |
| `KO` | No fighter control; freeze/fall/grounded announcement/result sequence, then round/match orchestration. |

**Guard/block is still mandatory.** The requested fighter-state list has no `BLOCK`: model guard as an explicit defensive substate/flag with directional/grounded rules and blockstun, or add a clearly documented state during implementation. Never remove blocking to fit the enum. Use one transition authority and legal-transition rules; no scattered scene scripts assigning conflicting states.

### Match Phase States

| State | Party behavior |
| --- | --- |
| `PARTY_INTRO` | Crowded dance floor, selectors, dancing and mic beef; combat disabled. |
| `CROWD_SCATTER` | Crowd clears into a circle; establish safe fight bounds and opening cue. |
| `RHYTHM_BRAWL` | Active fight, rhythm judgement and scheduled thrown hazards. |
| `DANCE_FLOOR_RETURN` | Winner celebration; combat/hazards stop and crowd floods back. |

These phases sit above the preserved round lifecycle (`pre-round`, `playing`, `impact-freeze`, `knockdown`, `ko-announcement`, `round-transition`, `finished`). A party phase is not a substitute for round scoring. [TODO] Define whether each new round repeats the crowd-clear sequence or remains inside the circle; celebration after match versus round must be explicit.

### Port contracts and scene ownership

| TypeScript concern | Godot target |
| --- | --- |
| `FighterInput` / keyboard/touch | Input adapter producing one frame/tick command; configurable InputMap and touch UI. |
| Fighter state/timers | Typed GDScript state model and fighter FSM; integer tick deadlines where practical. |
| `simulateTick`, collision/combo rules | Engine-independent combat rules stepped at 60 Hz. Preserve snapshot simultaneous resolution where accepted. |
| Attack profiles | Data-driven move resources: startup/active/recovery, damage, reach, hitstun, knockback, cancel windows, beat rules, hitbox tracks. |
| `GameScene` / pose renderer | Reusable `BaseFighter.tscn` with Sprite2D/AnimatedSprite2D or AnimationPlayer, separate hurt/hit/push boxes and debug visualization. |
| Game events | Signals/event queue for UI, audio, sparks, camera shake and crowd reactions; presentation never changes collision outcomes. |
| Match snapshot / React overlays | Match controller plus Control/CanvasLayer HUD and results UI. |
| Web Audio tones | AudioStreamPlayer/SFX adapter; approved local audio assets later. |

Use one common `BaseFighter` scene plus fighter-specific data/assets, not copied combat scripts for each character. Visual hitbox tools author data; the simulation owns when it is active. Do not let variable render FPS, animation callbacks, camera shake, or Godot physics callback order decide who hits first. Ordinary Godot physics is not automatically bit-for-bit deterministic across platforms.

**Beat service:** provide BPM/offset, nearest-beat error, judgement window and latency calibration. Timestamp inputs against the audio clock and pass recorded judgement/input data into the combat tick; keep rendering separate. [TODO] Decide whether the beat window judges input time, active-frame contact, or both; define on-beat reward/off-beat behavior and hitstop/music behavior. No guessed BPM or invented timing windows. Do not drive a long song with a drifting visual timer.

Replay parity must preserve seeded RNG explicitly; Godot's default RNG is not a drop-in replacement for the current seeded algorithm. [TODO] Port the algorithm with matching unsigned behavior or document a deliberate replay-version break. Test same inputs/seed and mirrored fighter-order scenarios.

## 7. Crowd Interference & Party Mechanics

**Planned after Godot fighter parity.** Shared `ThrowableHazard` design: one reusable scene/controller with type-specific data, not three unrelated systems.

| Hazard | Motion/impact personality | Planned consequence |
| --- | --- | --- |
| Bottle | Fast throw; quick shatter | Brief hit response and shatter visual/audio; [TODO] damage and whether fragments are cosmetic. |
| Folding chair | Heavy readable arc; metallic clang | Strong impact/knockdown; [TODO] trajectory, telegraph and recovery values. |
| Fire extinguisher | Canister throw/activation; foam burst | Foam cloud and slip hazard; [TODO] cloud duration, area, movement effect and cleanup. |

Proposed shared fields: hazard ID/type, source crowd member, target/aim, spawn tick, position/velocity/gravity, collision mask, hitbox, damage/knockback, lifetime, impact effect/audio, remaining hit count and spawned floor-effect data. States: queued/telegraphed → airborne → impact → spent; extinguisher may create a separate timed floor area. Keep arcs and contacts in the authoritative simulation if they affect combat; use scene visuals for presentation.

Crowd hype or successful beat-synced taunts enqueue throws through a crowd director. Use seeded choices, bounded frequency, readable warnings and recorded events. Crowd hostility may arise for no good or fair reason, independently of skill or performance; bias and unpredictable dislike are part of the intended feel. One bottle may trigger a cascade of more bottles. Do not require every throw to be earned by hype or a taunt. Telegraphing, frequency limits and avoidance rules are implementation proposals to tune in playtesting, not settled restrictions on the cultural concept. [TODO] Hype thresholds, target bias, cooldowns, simultaneous hazard cap, player avoidance/blocking rules, and exact taunt risk/reward. No spawn during intro/transition/KO unless explicitly authored as harmless presentation.

Keep crowd visuals, navigation, hype calculation, throw scheduling and hazard resolution modular. Clean hazards/foam at round reset and stop new gameplay hits when the round ends. First prototype one bottle and one readable warning before adding the chair/extinguisher. Future bar/speaker/car interactions remain backlog.

**Music interruption gag:** Lickshot steals the playing record and the tune stops. [TODO] Define beat-clock pause/rebase/new-track policy before making this affect rhythm judgement; continue deliberate combat/SFX behavior during the gap. A gag must not accidentally desynchronize input timing.

### Additional owner-requested interference objects — November 13, 2026

The owner added a **crate of records** and a **big pot of `Cawn soup` (corn soup)** as objects thrown for crowd interference. These are distinct additions to the interference backlog; they are not implemented assets or new mandatory work in the initial bottle/chair/extinguisher slice. Keep the April 21 target unchanged. The throwable crate is separate from Lickshot's existing record/crate-stealing gag, although they may share an eventual prop design. [TODO] Define visual design, trajectory, impact, contents/reaction, cleanup and gameplay effects with the owner; do not invent damage, stun or spill/slip rules as settled decisions.

### Crowd Hype / Dubplate meters — planned two-fighter demo scope

Use shared match/fighter data and HUD bindings; no per-fighter copies of meter code. Crowd Hype represents crowd response and can influence taunt rewards and interference scheduling, while preserving independent biased hostility. The Dubplate meter is a requested mechanic whose gameplay meaning is not yet specified. **[TODO]** Define whether it is per-fighter or shared, gain/spend rules, maximum, persistence across rounds, special-move relationship, HUD feedback and reset behavior. Do not invent a super-move economy as settled design. Wire and document both meters for the Dec 25–Jan 14 demo gate.

## 8. Authentic Patois & Comedy Lexicon

**STRICT RULE FOR ALL AGENTS: Preserve all Patois spellings, slang, capitalization variants and comedic phrasing verbatim. Never rewrite or “correct” them into standard English.** English glosses belong in a separate field. These spellings encode pronunciation and comic timing. The owner reiterated that phonetic spelling is pronunciation help; keep the English meaning separate rather than correcting the spoken spelling. Do not silently merge variants, substitute a dictionary spelling, invent a translation, or turn an assistant suggestion into an owner-approved line.

This register includes all phrases recoverable from the visible conversation, supplied project history and retrieved project notes. [TODO] Audit older unavailable conversations/voice notes for additional entries; completeness beyond accessible records is not certified. `[TODO]` means the owner's exact gloss or intended usage still needs recovery.

### Owner-taught phrases, pronunciation and cultural context

| Exact phrase / recorded variant | Meaning / cultural note |
| --- | --- |
| `Yuh too Bod Mine!!` | Owner's gloss: “You're to Bad Mind”; intended meaning: “you're evil.” Preserve the phonetic spelling. Trigger/performance not yet specified. **Approved as a playful, family-friendly comedic voice taunt (2026-11-15).** |
| `Yuh Betta stop-pit` | You better stop it. Owner-supplied wording; preserve exact spelling and capitalization. |
| `Cawn soup` | Corn soup. Owner's spelling guides pronunciation; retain it in performance notes/dialogue. A big pot is also a proposed crowd-interference throwable. |
| `Outta Awduh` | Out of Order. |
| `Klawk ah Strike` | Clock is striking. [TODO] Exact game trigger. |
| `Wah mi seh` | What did I say? |
| `Ghett Tup` | Get up. |
| `Stop-pit!` | Stop it. |
| `Yam dat` | Eat that. |
| `Hole Lawn deh` | Hold on there. |
| `Shut-Tup!` | Shut Up! Owner's favourite phrase to sprinkle throughout: flexible recurring crowd/announcer/fighter interjection, without overusing it. **Approved as a playful, family-friendly comedic voice taunt (2026-11-15).** |
| `Shut-Tup Mon!` | Shut Up, Man; preserve exact wording. |
| `Shut tup Mon!` | Separately recorded variant; do not normalize automatically. |
| `Mon` | Man. |
| `Levll` | Level; turn down the sound so the performer can talk on the mic. Owner also described it as a sneaky/polite way to say shut up. |
| `Bruk Awf him foot!` | “break off his foot”; intended meaning: break his leg. Cartoon combat phrase. |
| `Genaral` | General; a good friend or someone you respect. |
| `Wrispek` | Respect. Pronunciation matters. |
| `everyting` | Everything. |
| `Zeen` | Scene; conversational “Cool?” / acknowledgement. |
| `Brudda` | Brother, friend, or broadly any male. |
| `My Yout` | My Youth; child, kid, or someone much younger. |
| `Wrispek Brudda Zeen?` | Owner's corrected phrase order. Preserve it. |
| `Wawk Good` | Walk Good; be safe; can replace goodbye. |
| `Eat good` | Taste good. |
| `Tase` | Taste. |
| `Heeeyaut!` | Idiot. **Approved as a playful, family-friendly comedic voice taunt (2026-11-15).** |
| `Likkle` | Little. |
| `Heeed` | Pronunciation component; owner specified silent D. |
| `Yaut` | Pronounced like the boat “yacht”; retain the owner's spelling. |
| `Heeed and Yaut like the boat` | Exact pronunciation explanation. More e's help, “but not too long”. |
| `Likkle Heeeyaut` | Owner's comic combination. |
| `Likkle heeeyaut sound!` | Exact recorded sound-clash jab. |
| `Yuh likkle heeeyaut!` | Accepted taunt recovered from prior conversation. |
| `Mash` | Written form with owner-directed spoken pronunciation `Mosh`; do not confuse spelling with performance. |
| `Mash up him geometry!` | Perform as `Mosh up him geometry!`; exaggerated combat callout. |
| `Mosh up him geometry!` | Owner's phonetic performance direction for the preceding line. |
| `Stay one place!` | Stay in one place; owner specifies pronunciation `Stay wun place!`. |
| `Stay wun place!` | Exact phonetic direction for `Stay one place!`; fighter taunt/callout. |
| `Keep still!` | Owner-supplied taunt/callout; original message also records `keep Still!`. Preserve context-specific capitalization. |
| `LEAD OUT!` | Take charge, step forward, dominate, act as leader; potential momentum callout. [TODO] Confirm pronunciation. |
| `Cum mout ta mi vishaun` | Come out of my vision. |
| `Gweh!` | Go away! |
| `Tump` / `TUMP` | Hard fist punch/strike; heavy body-shot vocabulary. Preserve variants by context. |
| `BOX` | Jamaican box/slap language; project heavy backhand/open-hand head strike, not a fist punch. |
| `Upper Box` | Rising backhand/open-hand slap, not a fist uppercut. Standalone causes head snap/stumble without automatic knockdown; Three Piece finisher launches. |
| `Butt weight` | But wait; surprise when something did not happen as expected. Owner's example: promised chocolate bar, returned with rotisserie chicken. |
| `Cum Again` | Abbreviated from “wheel and cum again”: rewind/spin the tune back and start over. |
| `wheel and cum again` | Recorded cultural explanation; preserve wording/case in its original context. |
| `Beg You Won Stop Drivuh` | Next stop, driver, please. Comedic dizzy/disoriented reaction after a hit; candidate voice line, not implemented. |
| `Beg You Won Stop` | Ground-hand/pleading gag variant; [TODO] Exact owner gloss. |
| `See it Deh` | See it there. Candidate fighter/announcer reaction. |
| `Woy!` | Whoa! Exclamation of hurt, surprise or shock; preserve all meanings. |
| `Give Tanks` | Give Thanks / You're lucky. Taunt or reaction according to context. |
| `Mossive` | Saved crowd/announcer phrase; [TODO] Exact owner gloss. |
| `Nuh Bodda wit Dot!` | Saved phrase; [TODO] Exact owner gloss. |
| `CHAMPION SOUND!` | Saved announcer/crowd callout. [TODO] Trigger/recording. |
| `More Fiya!` | Saved hype callout. [TODO] Exact gloss/trigger. |
| `Fiya fi Dat!` | Saved hype callout. [TODO] Exact gloss/trigger. |
| `HIM DUN!` | Implemented Three Piece KO callout; only when the finisher causes KO. |
| `THREE PIECE!` | Implemented successful nonlethal Three Piece feedback. |
| `KO!` | Implemented ordinary KO overlay. |
| `Lighter!` | Requested lighter taunt shout. |
| `LIGHTAH!` | Shouted form of the existing `Lighter!` request; one of the owner's family-friendly callouts (2026-11-15). |
| `FORWARD!` | Owner's family-friendly hype callout; the implemented 100 % Hype Surge banner (§9 item 10). |
| `PULL UP!` | The second half of the owner's `FORWARD! / PULL UP!` surge callout (recorded in the 2026-11-20 2.5D brief, §9 item 38): wheel the dub back and run it again. `TestHud` has shipped it in the 100 % Hype banner since item 10; the 2.5D pass (§9 item 41) rides its camera punch and comic impact frame on that same banner, leaving the subtitle to the rotating Patois pool (item 38). |
| `WHEEL AND COME AGAIN!` | Shouted banner/voice form of the existing `wheel and cum again`. A separately recorded capitalization variant — do not normalise the two into one. |
| `BIG TUNE!` | Owner's family-friendly crowd/hype callout. Implemented as the rotating Patois subtitle on a Record Static Parry (2026-11-19, §9 item 38); voice delivery still unset. |
| `WHOLE-AWN-DEH!` | Owner gloss: “Hold on a second!” Owner-approved callout added 2026-11-19 (§9 item 38) and wired as a Patois subtitle on the Record Static Parry and on a throw break — the moments the tune gets interrupted. Preserve the spelling and the exclamation. |
| `PLAYAH NEX TUNE!` | Owner gloss: “Play another song!” Owner-approved callout added 2026-11-19 (§9 item 38) and wired as a Patois subtitle on the 100 % Hype Surge and on a round win. Preserve the spelling and the exclamation. |
| `POPPYSHOW!` | Owner gloss: “Show-off! / Clown!” Owner-approved callout added 2026-11-19 (§9 item 38) and wired as a Patois subtitle on a taunt (T) and on a punish hit (a strike that interrupts an attack or a taunt). One word, no space — do not split it. |
| `Feedbackhand` | Proposed backhand pun. |

### Owner callouts added 2026-11-21

| Exact phrase | Meaning / trigger | Status |
| --- | --- | --- |
| `TEK WEH HIM MIC!` | “Take away his microphone!” Crowd shout when the opponent is stunned, dizzied or knocked down. | Implemented as the `&"stun"` pool in `TestArena.CALLOUTS` (fires on `KNOCKDOWN`). Owner wording, verbatim; gloss kept separate. |
| `TUMP OUT HIM TEET!` | “Knock out his teeth!” Heavy punch / Upper Box / counter-hit callout. | Implemented as the `&"heavy"` pool (unblocked `upper_box` / `tump` or a counter-hit). Owner wording, verbatim; gloss kept separate. |

### Jamaican Patwa proverbs & expressions — the owner's 31-entry collection (2026-11-22)

Owner-supplied on `feature/3d-cel-shaded` (commit `c7e408c`). Preserve every spelling and
punctuation mark verbatim; the pronunciation column is a learner aid, never a replacement
spelling, and the English gloss is a separate subtitle field only. **Implemented** in
`TestArena.gd` as `PATWA_COLLECTION` (the 31 entries), `CALLOUTS`, `CALLOUT_GLOSSES` and
`PROVERB_BANNER`, and the headless suite asserts all 31 resolve to a gloss and a live trigger.
`TEK WEH HIM MIC!` and `TUMP OUT HIM TEET!` were already approved and wired on 2026-11-21; they
are entries 7 and 8 of this collection, not duplicates. `BRUK POCKET` is **not** one of the 31;
it is logged in the **[TODO] B15** promoter line pool only.

| # | Phrase (verbatim) | Learner pronunciation | Clean English subtitle gloss (V key) | Wired trigger |
| --- | --- | --- | --- | --- |
| 1 | `WHO CYAAN HEAR, MUS FEEL` | “hoo kyaan hear, mos feel” | Those who refuse warnings must learn through consequences. | `&"heavy"` |
| 2 | `COCK MOUTH KILL COCK` | “kok mout kill kok” | Careless talking exposes your own downfall. | `&"heavy"` |
| 3 | `WEN YUH A DIG HOLE, DIG TWO` | “wen yuh a dig hole, dig two” | A trap set for someone else can backfire on you. | `&"counter"` |
| 4 | `NOBODY NEVA KICK DEAD DAWG` | “no-bah-dee neh-vah kick ded dawg” | Criticism only targets people who are active and making waves. | `&"round_win"` |
| 5 | `SAME KNIFE TICK DI SHEEP, TICK DI GOAT` | “same knife tick di sheep, tick di goat” | What hits one rival can hit you next. | `&"counter"` |
| 6 | `YUH NUH FI EAT HOT RICE` | “yuh nuh fi eat hot rice” | Don't react blindly in anger; stay cool. | `&"parry"` |
| 7 | `TEK WEH HIM MIC!` | “tek weh him mike” | Take away his microphone! | `&"stun"` |
| 8 | `TUMP OUT HIM TEET!` | “tump out him teet” | Knock out his teeth! | `&"heavy"` |
| 9 | `MI NUH TEK CHAT` | “mi nuh tek chat” | I don't tolerate disrespect or foolishness. | `&"taunt"` |
| 10 | `BOASY` | “boh-see” | Showy, flashy, proudly showing off. | `&"taunt"` |
| 11 | `FALLA FASHION` | “fah-lah fah-shun” | Stop copying the crowd; think for yourself. | `&"taunt"` |
| 12 | `YUH ZIMMI?` | “yuh zim-mee?” | Do you understand me? Are you following? | `&"taunt"` |
| 13 | `GINNAL` | “gin-nahl” | Trickster or con artist. | `&"taunt"` |
| 14 | `TEK SET PON MI` | “tek set pon mi” | Repeatedly targeting or pressuring me. | `&"taunt"` |
| 15 | `NUH WAIT TILL DRUM BEAT BEFORE YUH GRINE YUH AXE` | “nuh wait till drum beat before yuh grine yuh axe” | Prepare early before the clash begins. | `&"taunt"` |
| 16 | `NUH PUT YUH SELF IN A BARREL WHEN MATCHBOX CAN HOL YUH` | “nuh put yuh self in a barrel when matchbox can hol yuh” | Stay grounded; don't overreach. | `&"taunt"` |
| 17 | `GWAAN SUH!` | “gwaan suh!” | Keep going! Keep up the pressure! | `&"hype"` |
| 18 | `EVERY MIKKLE MEK A MUKKLE` | “ev-ree mikk-le mek a mukk-le” | Every small hit and effort adds up to victory. | `&"hype"` |
| 19 | `CHAIR DROP A GRUNG AN BENCH GIT UP` | “chair drop a grung an bench git up” | When one steps down, another steps up. | `&"hype"` |
| 20 | `COCKROACH NUH BUSINESS INNA FOWL FIGHT / COWS HAVE NO BUSINESS IN HORSEPLAY` | “kok-roach nuh biz-ness in-na fowl fight / cows have no biz-ness in horse-play” | Stay out of a heavy clash that isn't yours. | `&"throw_break"` |
| 21 | `WASH-BELLY` | “wash-bel-lee” | The youngest prodigy in the crew. | `&"wash_belly"` — L!kkle Moore only |
| 22 | `NICE UP YUHSELF` | “nice up yuh-self” | Carry yourself sharp and strong. | `&"hype"` |
| 23 | `EMPTY YUH PURSE INNA YUH HEAD` | “emp-tee yuh purse in-na yuh head” | Spend on your mind before your pocket; knowledge is the best investment. | match-intro banner |
| 24 | `SORRY FI MAWGA DOG, MAWGA DOG TURN ROUND BITE YUH` | “sor-ree fi maw-ga dawg, maw-ga dawg turn round bite yuh” | Misplaced pity can be repaid with betrayal. | match-intro banner |
| 25 | `IF WIND NUH BLOW, FOWL BATTY NUH SHOW` | “if wind nuh blow, fowl bat-ty nuh show” | What is hidden is only exposed when circumstances stir. | match-intro banner |
| 26 | `PUSS NO AVE HAND, IM USE IM FOOT WIPE IM FACE` | “puss no ave hand, im use im foot wipe im face” | Work with what you have and make a way. | match-intro banner |
| 27 | `FOWL DRINK WATER BUT FOWL NUH PEE` | “fowl drink water but fowl nuh pee” | What goes in does not always come back out. | match-intro banner |
| 28 | `BEFORE DAWG GO WIDOUT SUPPA, IM NYAM COCKROACH` | “before dawg go wid-out sup-pa, im nyam kok-roach” | People will do what they must to survive. | match-intro banner |
| 29 | `IF YUH WANT GOOD, YUH NOSE HAFFI RUN` | “if yuh want good, yuh nose haf-fi run” | Nothing worthwhile comes without hardship. | match-intro banner |
| 30 | `SEE AND BLIND, HEAR AND DEAF` | “see and blind, hear and deaf” | Discretion: see and hear without repeating it. | match-intro banner |
| 31 | `WHEN PUSS BELLY FULL, HIM SEH RAT BATTY BITTER` | “when puss bel-lee full, im seh rat bat-ty bit-ter” | A satisfied person dismisses what others still need. | match-intro banner |

**Wiring, 2026-11-22.** The in-match pools rotate so a phrase leads the first time and every
approved line keeps coming back: `heavy` (1, 2, 8), `counter` (3, 5), `stun` (7), `parry`
(`YUH NUH FI EAT HOT RICE` joins the existing parry lines), `throw_break` (20 joins
`WHOLE-AWN-DEH!`), `taunt` (9–16), `hype` (17–19, 22), `round_win` (4). `WASH-BELLY` (21) is
weighted to **L!kkle Moore**: `_impact_callout()` returns `&"wash_belly"` for his unblocked heavy
or counter contact, and a round he wins uses it instead of the generic round-win line. The nine
traditional proverbs (23–31) rotate on the match-intro wisdom banner, one per match, under a
`YARD WISDOM` heading; the Patwa stays visible with subtitles off and the English gloss follows
the **V** key. Counter hits now get the counter pool instead of the heavy line.

**Translation provenance.** Rows 1–22 use the owner's supplied meanings. The nine banner
glosses are clean English subtitle readings written for this pass and marked **[TODO]** for the
owner's wording check; they are subtitles, not new Patwa lines or cultural claims. Do not
"correct" any Patwa spelling while reviewing them. The display-title **I → !** rule still applies
to character names (`L!CKSHOT`, `L!KKLE MOORE`); the proverb body is preserved verbatim, so no
proverb is rewritten to force the style, and the `YARD WISDOM` heading deliberately contains no I.

### Comedy, taunt and move register

- **`cricket box`**: owner-proposed name for a cricket-bowling-inspired BOX/slap, potentially for another character. No fighter assigned; concept/backlog only, not an implemented move or added launch requirement. Preserve the owner's name. Keep separate from Feedback's current BOX direction: original rear three-quarter camera, right-knee lift, plant/turn into the existing slap/follow-through. The earlier raised-knee illustration changed the camera/build and is not approved production art.

- `Rum Punch`: candidate fighter name, powerful move/hit name, or both; Caribbean punch/fighting wordplay. Now one of the three names in the owner's working pool for Fighters #4–#6 alongside `FL!NG STONE` and `SKY JU!CE` — the on-screen spellings under the I → ! rule (§2, §9 items 26 and 32). Keep options open, not finalized.
- Later Three Piece polish: launched opponent lands comically on their head (stylized, non-graphic), with hard landing/dust/shake; defer until the working baseline is stable.
- Mr. Bean versus Mike Tyson reference backlog: exaggerated recoil/stagger, humorous personality contrast and venue knockdowns such as stumbling into a speaker stack. Not immediate implementation.
- UI feedback: avoid oversized `ROUND OVER` lettering; it was called out as too huge/weird. Preserve readable, restrained overlays.
- Skanking fight-opening stance; lighter raised with `Lighter!`; two-finger forehead poke; skanking point/rear view; mic swing; mic-cord throw; “hand off and slap” using the mic cord; `Feedbackhand` pun.
- Dizzy/Bogle reaction; gut-punch fold; seated bounce/landing; upside-down airborne, C-shape, upside-down J, E, Superman and slanted I silhouettes; shoe almost off; face-slide knockdown/slide mark; hat-cover KO variation. Availability varies: the manifest contains some illustrated poses, while others remain ideas. [TODO] Approve animation timing and missing sequences separately.
- Ground-hand `Beg You Won Stop` idea. Do not replace the Patois with a generic pleading line.
- Oversized slap hand and exaggerated recoil must preserve readable contact and the lean Feedback silhouette. A front-facing salute was rejected; a stance with the front of the shoe off the ground was also rejected.
- Lickshot's proposed vinyl projectiles: casually reach off-screen while watching the opponent, steal records from the unseen selecta, escalate to stealing the entire crate, and occasionally remove the currently playing record so music cuts out. Keep the selecta unseen; reveal the gag through a hand, stolen objects and an annoyed off-screen voice.
- Owner's exact selecta dialogue: `A my record dat?` and `No, no, no, no—stop it!`. Source: `Lickshot-Offscreen-Selecta-Gag.md`, saved 2026-11-09; proposed, not implemented. [TODO] Final performance/trigger without silently rewriting the lines.
- Earlier concept speaker gags: belt speaker, concealed jacket speaker and rear speaker, recorded label `Talking Out Your Ass Gag`; retractable mic cord for `Performance / Taunt / Special`. [TODO] Confirm which concepts survive into Feedback's final move set.
- Contextual commentary may remember prior-round embarrassment/comebacks; pullback, crowd roar and bass return after major hits remain ideas, not implemented audio logic.

### Recovered assistant suggestions — keep separate from approved owner wording

| Suggestion | Status |
| --- | --- |
| `Heeed-yaut!` | Derived pronunciation form from prior assistant context; [TODO] Confirm canonical use. |
| `BUTT WEIGHT!` | Suggested surprise-recovery/contradiction callout; [TODO] Owner approval. |
| `BUTT WEIGHT! Mi thought yuh seh yuh a buy chocolate!` | Prior assistant example, not established dialogue. |
| `CUM AGAIN!` / `Wheel and Cum Again!` | Suggested rewind cues, including vinyl rewind/alternate-angle KO replay; [TODO] Owner approval and scope. |
| `Lick him again!` | Prior contrast example meaning strike again; do not confuse with rewinding the tune. |
| `Put down mi box!` | Optional assistant suggestion for the stolen crate gag; not confirmed owner dialogue. |

Generated Flow speech such as `yo, check this out`, `I'm bringing it to the stage`, and `You know how we do, ha ha ha` was rejected. Do not recycle it as approved dialogue. Visual animation tests should not invent voice performances; use controlled audio later.

## 9. Coding & Project Guardrails

### Mandatory behavior

1. Read this file at task start; inspect repository/branch/current code before editing. Preserve the distinction between Lab and original development repo, and between `main`, combat-hardening and asset branches.
2. Build one reusable `BaseFighter` scene with shared movement, rhythm, input/combat rules and FSM code. Fighter-specific data/resources/animations provide variety; duplication means instancing/inheriting the template, never copying the systems. **Lock core mechanics by Jan 14, 2027** so Jan 15–Mar 11 is content assembly. Keep scripts modular: input, combat rules, FSM, fighter data, beat service, renderer, audio, crowd director, hazards and UI have clear ownership. Avoid a single all-purpose scene script or fighter-specific copies of shared combat.
3. Never break core movement feel, input buffering, beat-sync responsiveness, directional guard, simultaneous contact rules or grounded KO presentation to simplify a port. Match behavior first; rebalance only as an explicit change.
4. Do not confuse combat active windows with rhythm windows, pose origins with hitboxes, screen-left with anatomical left, imported poses with animation, or save approval with creative approval.
5. Preserve verbatim Patois. Append new owner phrases with exact spelling, separate gloss/context, source and approval status. Keep rejected lines and assistant suggestions distinguishable.
6. Validate art at full size and gameplay size: one mic, correct declared hand, continuous cable, consistent face concealment/gold tooth/hair/hat/build/clothing/boots; no extra digits, trapped backgrounds, broken transparency, or cut-off PNG rows. Check anchors, foot contact, leg identity, walk phase and animation seam. Never hide an error with per-frame scale changes or mark uncertain details passed.
7. Keep original sources immutable where practical; put comparison splices, redraws and generated candidates in clearly labeled locations. Do not overwrite approved assets as a side effect of running an extractor.
8. No paid dependencies/services or automatic credit spending. No speculative multiplayer/backend expansion before the local fighter and Godot parity gate. Keep large temporary exports/caches out of Git; avoid duplicate binary/base64 transfer packs when normal local Git can carry verified bytes.
9. Use small commits with concrete messages. No force-push, destructive history rewrite, deletion of old prototypes, or broad branch merging as routine cleanup. Reconcile upstream changes before writing; preserve unrelated work.
10. **Update `AGENTS.md` after every completed milestone.** Record date, commit/path, status, validation, creative decisions, resolved `[TODO]` items and next task; synchronize the Godot copy once it exists. Keep factual inventory current rather than accumulating contradictory “done” claims.

11. **Keep Spriteriffic sprite sheet grid dimensions consistent across all fighters for fast Godot slicing.** Use a shared cell width/height, consistent margins and spacing, and documented row/column layouts. Preserve each fighter’s intended proportions and frame anchors within that grid. Record frame order and animation timing for import into `AnimatedSprite2D`/`SpriteFrames`; do not stretch characters to fit cells.

12. **Ask about reasoning effort before heavy multi-file work.** Before starting a multi-file combat state change, a physics refactor, or a new fighter integration that would benefit from Max reasoning effort, tell the owner **“Recommend switching to Max for this step”** first, so they can flip the reasoning-effort selector manually if needed.

### §9 Owner Decisions Log

Decisions the owner approved on 2026-11-16, recorded so the port stops re-litigating them. Nothing
here is gameplay-verified; implementation status is stated per item.

1. **On-beat reward policy — approved.** Judged on the attack *input* inside the judgement window:
   **+15 Crowd Hype** (0–100) and **1.15× damage**. Contact is judged separately. Hype is awarded
   only when the on-beat attack **connects** (hit or block), so mashing cannot farm it; the export
   flag `hype_requires_connect` flips it to award on trigger instead. The 1.15× applies to chip
   damage too, blocked hits still get hitstop, and a taunt that completes on-beat awards the same
   +15. [TODO] The ±70 ms window, both +15 amounts, taunt length and risk/reward rules remain
   placeholders; blocked chip multiplier and taunt amount are owner-visible defaults.
2. **Canonical mic hand — approved; display turnaround amended 2026-11-17.** The pack stays
   right-handed and its cross-set handedness is still [TODO]. A left-facing fighter still looks for
   `<anim>_left` first. **Changed by the 2026-11-17 playtest** (item 23): with no left-facing art the
   sprite is now mirrored at run time, because both fighters were drawn facing right while the CPU was
   logically facing left — the owner called that out as a fight-breaking defect. Mirroring stays
   provisional and presentation-only: it flips the *rendered* mic hand and cable, it never mirrors or
   rewrites a PNG, and a real `<anim>_left` sheet switches the mirror off automatically.
3. **Skank taunt — approved.** `State.TAUNT` plays the `skank` pose (`15_skank`) and an on-beat
   completion awards hype. This resolves the §5 taunt-animation TODO.
4. **Move keys as wired in the workshop arena:** J jab, K box, L tump, I upper box, T taunt,
   C crouch, guard on S/Down, move on WASD/arrows. `tump` and `upper_box` are runnable placeholders
   with no art and no ported frame data.

5. **Selected 512×512 frames adopted as working gameplay art — approved (2026-11-15).** The 20
   frames in `art-source/feedback/selected-frames-2026-11-15/` are copied unchanged into
   `godot/assets/sprites/feedback/selected-frames-2026-11-15/` and treated as their own animation
   group: every animation keeps its natural sole baseline (rows 488–494) through its own
   `ANIM_OFFSET` entry and renders at 0.257, which matches the pose pack's on-screen height without
   resampling the pixels. The 17-pose pack, the walk keys and everything in `art-source/` stay
   untouched. Wiring: `skank/01–05` replaces the single-frame taunt as a beat-timed loop (`06`
   duplicates `01` and is not animated); `mic-defence/01–02` is guard entry, `03–04` the held block
   and blockstun, `05–06` guard release; `sparta-kick/01–06` is the `tump` (L) sequence with the
   contact box at stomach height; `lightah/03–04` sit in `SpriteFrames` as a flagged prototype only.
   BOX (K) stays on poses 12/13/14 at that point, superseded by item 6 for its contact frame.
   [TODO] The 0.257 scale, the guard phase lengths (8/8 ticks),
   the tump timing (12/4/12), the 1.13 s taunt length, and the unclipped-lightah and separate-flame
   VFX work are all hand-set defaults awaiting a Godot playtest.

6. **Foot-off-ground BOX contact frame — approved and wired (2026-11-15).**
   `Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png` (1024×1536; rear
   three-quarter view, right knee lifted, left support foot planted, microphone in the right hand) is
   copied byte-identically into `godot/assets/sprites/feedback/box-footoff-ground-2026-11-15/` and is
   now the `box_active` frame of BOX (K), between the `12_backhand_windup` startup and the
   `14_followthrough` recovery. It gets its own placement instead of being resampled: `ANIM_OFFSET`
   (479, −638) with `ANIM_SCALE` 0.1013, derived from a planted-sole row of 1406 in a 1536-tall canvas
   (`768 − 1406 = −638`) and a 1202 px crown-to-sole height, which renders 121.9 px against the pack
   idle's 121.75 px at 0.25. The x offset puts the planted foot at +37.4 px forward of the origin, the
   same screen position the pack's 12/13/14 feet already occupy (+34…+40 px), so the K sequence does
   not slide sideways. Pose `13_box_palm` stays in the pack untouched but is no longer animated. The
   Baseball-pitch lean comparison video stays at the repository root as a reference only: it was not
   decoded here (no ffmpeg available) and no gameplay decision rests on it. [TODO] The BOX contact
   rectangle is still the old 108×54 at x 96; the new frame's raised-palm silhouette has no forward
   extension, so its reach is unverified and needs a playtest.

7. **Sound Clash Sand Stage direction — approved (2026-11-15).** The owner's 1672 × 941 beach
   sound-yard background (uploaded to the repository root as
   `3DFAD58B-2779-4DA7-B37E-9CF15C480341.png`) is the arena: two sound-system stacks framing an open
   sand yard, surf and sky. The untouched original now lives at
   `art-source/stages/sound-clash-sand/sound-clash-sand-stage-1672x941.png` (same bytes; the root copy
   was removed so the root stays a drop zone) and the game reads a 1280 × 720 Lanczos export at
   `godot/assets/stages/sound_clash_sand_stage_1280x720.png`. It is the `Stage` sprite in
   `TestArena.tscn` at **z_index −10**. The fighting floor line stays **y = 600**: the sand yard starts
   at world y ≈ 505 in that export, so both fighters stand inside the sand lane with sand front and
   back, and no crop, offset or repaint was needed. **Direction approved:** sand foot particles,
   ground contact shadows, gentle coastal wind, a warm-sun/cool-shade gradient and a 132 BPM speaker
   thump are wanted, but subtle — the centre fighting lane must stay crisp and readable, and nothing
   may wash out the fighters (the atmosphere layer sits behind them). **No crowd sprites yet**; the
   crowd/party work stays on its own §7 milestone. **Rare bird interference approved as a stage
   gag:** ~5 % chance every 15 s plus the **B** workshop key, a fly-by across the upper screen dropping
   one splatter that gives a standing fighter a brief comedic flinch (no damage) or lands on the sand
   when dodged. Values (5 %/15 s, 12-tick flinch, thump amount, particle rates, speaker-ring centres)
   are hand-set defaults awaiting a playtest, not approved tuning.

8. **Round-based day → sunset → night progression — approved (2026-11-15).** Match lighting follows
   the round: **Round 1 — Afternoon Sun** (`Color(1.0, 0.98, 0.94)`), **Round 2 — Golden Hour /
   Sunset Clash** (`Color(1.0, 0.78, 0.58)`), **Round 3 / final — Late-Night Sound Clash**
   (`Color(0.48, 0.55, 0.80)`). The late round pairs the night tint with a subtle warm arena
   floodlight over the **centre fighting lane** so both fighters stay crisp and readable against the
   night sky. Implemented with Godot's built-in modulation and **zero new art**: a `CanvasModulate`
   over the world canvas (the HUD lives in a `CanvasLayer`, so it is never tinted), a warm additive
   `Floodlight` gradient sprite over the lane that only rises at night, and the existing `SunGlow`
   dimmed with it. Transitions cross-fade with a 3 s sine tween via
   **`TestArena.set_time_of_day(phase, duration = 3.0)`**; **N** cycles Afternoon → Sunset → Night for
   playtesting and the HUD legend lists it. Round 1 is applied instantly on load.
   [TODO] The phase-to-round mapping is an **API, not a driven rule**: the workshop arena still has no
   round lifecycle, so the future round controller must call `set_time_of_day(round - 1)`. The night
   tint and floodlight strength are hand-set defaults awaiting a playtest.

9. **Smart Sparring AI modes for P2 — owner-requested workshop tool, implemented (2026-11-15).**
   `godot/scripts/ai/SparringController.gd` drives the sparring dummy by writing
   `BaseFighter.Command` only. It never assigns FSM state, calls `change_state`, moves a hitbox or
   skips frame data, so every AI attack takes the same startup/active/recovery path, input buffer
   and input-time beat judgement as a human press. `TestArena.gd` cycles the modes with **Y** and
   `TestHud.gd` draws the active mode in a banner under the beat pulse. **0 Workshop Dummy** is the
   old behaviour exactly: no input at all, guard while **G** is toggled. **1 Counter-Puncher** holds
   the mic-defence guard inside 190 px and punishes P1's recovery — a whiff and a blocked hit both
   end there — with Jab (≤150 px) or Sparta Kick (≤166 px). **2 Riddim Rusher** takes a beat-step in
   on every 132 BPM beat and throws a two-bar on-beat string (Jab → Sparta Kick → BOX) from
   `RUSH_PATTERN`, stepping instead of swinging when out of reach. **3 Spacing & Skank Baiter** runs
   two-beats-in / two-beats-out footsies, skank taunts above 330 px and throws the heavy BOX on a P1
   dash-in. **G stays an instant manual guard override in every mode** (ORed into the command).
   [TODO] Every range, cooldown, punish window and `RUSH_PATTERN` itself are hand-set lab defaults
   with no playtest; the controller is a test partner, not shipping opponent AI.

10. **Dancehall crowd line + 100% Crowd Hype Surge — owner request, implemented (2026-11-15).**
    The two owner uploads (`B6BD1902-…` = 3 characters + both crates, `DFBF74CC-…` = 3 more
    characters) are moved unchanged out of the repository root into `art-source/crowd/` and keyed
    with `art-source/crowd/slice_crowd_sheets.py` into six 1:1 character PNGs in
    `godot/assets/sprites/crowd/` plus `crate_01_red.png` / `crate_02_black.png` in
    `godot/assets/sprites/crates/`. The key is a magenta flood fill plus a tight fringe cut (the
    queen's pink shorts survive; no pixel is recoloured or resampled), the two men that overlap in
    projection are split by connected component rather than a column cut, and the touching crates
    are split at their emptiest column. `CrowdLine` in `TestArena.tscn` sits at **z_index −5** with
    the **Dancehall Queen at centre (640, feet 556)** flanked by the flag-waver, bucket-hat hypeman,
    cheering woman, arms-crossed man and clapping elder along the crowd line; the crates stand at
    (300, 592) and (1025, 592) beside the left and right speaker stacks. Nothing crosses the
    foreground sand lane below y = 600. Each 132 BPM beat bobs the line ~4 px with a 20 ms stagger;
    when a fighter's meter reaches 100 %, `BaseFighter.hype_surge_started` fires, the crowd jumps on
    a 0.16 s loop, `TestHud` flashes a **FORWARD! / PULL UP!** banner, and that fighter gets
    **1.20× damage and 25 % faster attack recovery for 300 ticks (5 s)**; the meter holds at 100 and
    resets to 0 when the boost ends. The surge multiplier applies before the on-beat 1.15×.
    [TODO] Crowd scales/positions, bob depth, the 1.20 / 0.75 multipliers and the 5 s length are
    hand-set defaults; none of this has been seen on screen or played.

11. **15-character rotating crowd: two rows, real depth, contact shadows — implemented (2026-11-15).**
    Nine further owner uploads (`02FCC31C-…`, `D1EB3EF0-…`, `E5C3A8F8-…`) are moved unchanged into
    `art-source/crowd/` as crowd-sheet-c/d/e and keyed with the same committed script
    (`slice_crowd_sheets.py`, now manifest-driven) into `crowd_07`…`crowd_15`, bringing the pool to
    **15 characters**. The mane-queen sheet proves the key is safe on genuine magenta clothing: her
    hair and shorts sit at |r−b| ≈ 136 while the backdrop is |r−b| ≈ 2, so nothing is eaten, and no
    pixel is recoloured or resampled. `CrowdLine` now runs two rows — a **Front Rope Row at y 556
    (scale 1.0, untinted)** and a **Back Crowd Row at y 516 (scale 0.85, tinted 0.80/0.84/0.94)** —
    five front and six back, with the other four off-stage in the pool. The **Dancehall Queen stays
    pinned to the centre front slot** and is never swapped out. Every 12–18 s, on 50 % hype (a new
    `hype_milestone_reached` signal on `BaseFighter`) and on the 100 % surge, one to two members fade
    out and are replaced by pooled characters, so the line keeps reshuffling. Row z-indexes keep the
    back row behind the front row, and every crowd member plus both crates carries a `GroundShadow`
    at its own feet (crowd shadows are created by `CrowdLine` from sprite width and re-grounded per
    row). [TODO] Row spacing, the 12–18 s cadence, the 0.85 depth scale/tint and the shadow radii are
    unplayed defaults; the full 15-character pool has not been seen on screen.

    **Owner creative direction — crowd (recorded 2026-11-15, not implemented):** classic **Dancehall
    dances** should feed the fighters' movesets (the skank already does), and **breakout crowd
    characters can be promoted to playable fighters**. The crowd pool is a casting bench as well as
    decoration. [TODO] Which dances map to which fighter or move, and what "breakout" means before a
    crowd member is promoted, are undecided; the §2 six-selector commitment, the Jan 14 mechanics
    lock and the April 21, 2027 target are unchanged.

12. **Family-friendly Patois & crowd policy — approved (2026-11-15).** Every shipped voice callout,
    HUD banner and arena line must stay strictly clean and family-friendly — the owner's examples are
    `LIGHTAH!`, `FORWARD!`, `WHEEL AND COME AGAIN!` and `BIG TUNE!` — and no offensive profanity may
    ship. The policy governs performance: §8 keeps every Patois line verbatim, and no existing entry
    is deleted, softened or "corrected". `FORWARD!` already ships in the 100 % Hype banner (item 10).
    **Resolved 2026-11-15:** `Heeeyaut!`, `Shut-Tup!` and `Yuh too Bod Mine!!` are **approved as
    playful, family-friendly comedic voice taunts**. Any explicit spelling variants of those lines
    stay **text-archive only** — never spoken and never displayed in the HUD or arena copy.

13. **Locked-in combat & sound-system roster — approved starting names, not implemented
    (2026-11-15).** Approved starting Dancehall moves: **The Bogle**, **Log On**,
    **Signal Di Plane**. Approved sound-system mechanics: **Pull-Up / Rewind Finisher**,
    **Needle Skip Dash**, **Mic Feedback / Dub Echo Shockwave**, **Record Static Parry**. With them
    the owner restates the direction to **promote standout crowd characters into playable fighters**
    (item 11). These are names and creative intent only: no startup/active/recovery frames, hitboxes,
    damage, meter cost, input motion, animation or audio exists for any of them and none is wired in
    `/godot`. [TODO] Frame data, input motions, which fighter owns which move, how the four mechanics
    spend Hype/Dubplate, and the promotion criteria all remain open. Nothing here moves the Jan 14,
    2027 core-mechanics lock or the April 21, 2027 six-selector target, and none of it authorises new
    art or audio spend.

14. **Record Static Parry — implemented (2026-11-15).** Guard pressed inside `BeatService`'s ±70 ms
    judgement window arms a 10-tick parry window; if the opponent's strike connects inside it the hit
    is negated entirely — no chip damage and no blockstun for the defender. The defender gains **+20
    Crowd Hype**, `static_parry_triggered(defender, attacker)` fires, `TestArena` spawns an electric
    vinyl-static `ParrySpark` between the fighters, and the attacker is stunned for 18 ticks so the
    defender can punish. The guard's beat quality is judged at the press (`_guard_beat`) and the parry
    resolves inside `receive_strike`, so it never bypasses the strike pipeline. [TODO] The ±70 ms
    window, +20 hype and 18-tick stun are unplayed values, and the parry has no art or audio yet.

15. **Best-of-3 round lifecycle — implemented (2026-11-15).** `RoundController` (active by default;
    `enabled` export) runs announce → fight → K.O. → next round → result, best of three. Round 1 is
    **Afternoon Sun** (`set_time_of_day(0)`), Round 2 **Golden Hour** (`set_time_of_day(1, 3.0)`),
    Round 3 / final **Late-Night Sound Clash** (`set_time_of_day(2, 3.0)`). Banners are
    `ROUND 1 — AFTERNOON CLASH`, `ROUND 2 — SUNSET HEAT`, `FINAL ROUND — LATE-NIGHT DUBPLATE`,
    `K.O.!` and `WHEEL AND COME AGAIN!` — all clean under item 12. Between rounds both fighters reset
    through `BaseFighter.reset_for_round()` (health, hype, state, buffered inputs, hitstop, position
    420 / 860), and input is locked during announce and result phases. After the rematch banner the
    match restarts from Round 1. **R** still reloads the scene for a clean match and **N** still
    overrides the lighting by hand (the next round start sets it back). [TODO] There is no round
    timer, time-out or draw path — the TypeScript 90 s rule is not ported — and the HUD banner boxes
    and round-win pips are unplayed.

16. **Chromebook Web export — implemented (2026-11-15).** `godot/export_presets.cfg` is now committed
    (it used to be git-ignored) and holds one **Web** preset: GL Compatibility via
    `renderer/rendering_method.web="gl_compatibility"` (the desktop renderer is unchanged), **single
    threaded** (`variant/thread_support=false`, so no COOP/COEP headers and it runs on plain static
    hosts such as GitHub Pages), **VRAM compression off** (`vram_texture_compression/*=false` plus
    `textures/vram_compression/import_etc2_astc=false`) so it never needs ETC2/ASTC support on Intel
    Chromebook GPUs, and extension support off. It exports to the repository-root **`/docs`** folder —
    `index.html`, `index.js`, `index.wasm`, `index.pck` and icons — which is the ready-to-publish
    GitHub Pages source; the full build is ~53 MB (38.1 MB wasm + 17.1 MB pck). Rebuild without an
    editor: `godot --headless --path godot --import && godot --headless --path godot --export-release
    "Web" docs/index.html` (needs the 4.5.stable web export templates). Nothing under `art-source/`
    changed and no art was resized: `exclude_filter` leaves the nine PNGs no scene references out of
    the packed build (the six `imported-poses` studies, `aligned/08_block`, `aligned/15_skank` and
    `selected-frames-2026-11-15/skank/06`), which holds the `.pck` at **17.1 MB instead of 20.9 MB**.
    [TODO] A plain static host serves the 38 MB `.wasm` uncompressed with no loading progress or
    compression polish; GitHub Pages is not enabled; and the build has not been run on the actual 4 GB
    Dell Chromebook.

17. **Chromebook crash/freeze safeguards — implemented (2026-11-15).** Three guards for long demo
    sessions in a browser tab on a 4 GB Chromebook. None of them touches art bytes.
    **Import-cache cap:** every texture larger than 512 px now carries `process/size_limit=512` in
    its **committed** `.import` file (those files are tracked from this milestone on), so a
    1536 × 1024 fighter frame decodes at 512 × 341 instead of 6.29 MB of RGBA. Measured from the real
    scene graph, the textures the arena loads dropped from **149.6 MB to 50.0 MB (−67 %)** and the
    `.pck` from 17.1 MB to 10.3 MB; the source PNGs are byte-identical and `art-source/` is untouched.
    Sprites stay sharp because a 512 px frame still renders ~4× oversampled at the ~122 px on-screen
    height. Because the cap changes the decoded pixel size, `BaseFighter` (`ANIM_SOURCE_MAX`) and
    `CrowdLine` (`ART_MAX_SIDE`) compensate by dividing `offset` and multiplying `scale` with
    (original side ÷ decoded side); without that the fighters and the crowd line render at a third of
    their size. Verified: P1's idle draws 255.8 world px tall and the pinned Queen 123.6 px, exactly
    the pre-cap sizes.
    **Pre-warm:** `TestArena._prewarm_effects()` spawns an invisible (alpha 0) off-screen
    (`x = −4000`) `ParrySpark` and `CPUParticles2D` puff during `_ready`, behind the round announce
    banner, so the driver compiles the effect shaders and allocates the particle buffers there rather
    than on the first footstep, hit or parry; both free themselves.
    **Hard caps:** `MAX_ACTIVE_BIRDS` = 1 (enforced in `_spawn_bird()` through
    `BirdHazard.is_flying()`), `MAX_PARRY_SPARKS` = 4 (the oldest spark is recycled) and
    `MAX_PARTICLE_AMOUNT` = 16, applied at start-up to every `CPUParticles2D` in the arena (the wind
    motes drop from 34 to 16).
    [TODO] **50.0 MB is short of the 40 MB goal:** the 19 hand-selected frames are already 512² and
    account for ~20 MB of the total, so only a smaller cap on those frames (or downscaled copies)
    goes lower. The stall that the pre-warm targets has not been measured on the real Chromebook, and
    the two ratio tables must be extended whenever a new art group is added.

18. **Grab / directional throw / throw break / Speaker-Stack Bounce — implemented (2026-11-15).**
    Def Jam-inspired close-range chain with **no new art**: the victim is thrown into the existing
    `launched` → `tumble` → `knockdown` (17_seated_landing) poses. New FSM states `GRAB`, `GRABBED`
    and `THROWN` are in the single transition table; `BaseFighter.Command.grab` is bound to **U**
    (`p1_grab`) and joins the HUD legend as `U grab/tech`.
    **Grab:** inside 96 px and in front, a 5-tick reaching grab holds the defender for 16 ticks. It
    never enters `receive_strike`, so a held guard (S) has no answer. **Throw Break ('Tech'):** the
    defender pressing Grab inside an **8-tick** window shoves both fighters apart for zero damage and
    fires `throw_broken`; `TestArena` answers it with the shared spark flash.
    **Directional throws:** forward/neutral hurls the victim across the sand for **14 damage and +15
    Crowd Hype**, and holding back spins them behind the attacker for **12 damage and +18 Hype** plus a
    `crowd.celebrate()` cheer pop. Both fire `throw_connected(attacker, defender, &"forward"|&"back")`.
    **Speaker-Stack Bounce:** an airborne forward-thrown fighter that reaches a stack (the 40-wide
    walls at x 20 / 1260, so a 60-wide body stops at centre 70 / 1210) takes **+4 bonus damage**,
    emits `speaker_slam_triggered(victim, side)`, gets a heavy camera shake and bounces back onto the
    sand. The bounce is driven off *which side* was hit, because the wall collision has already zeroed
    `velocity.x` by the time the check runs.
    **AI:** `SparringController` now grabs a turtling (guarding or crouching) P1 in Mode 1 and Mode 2,
    and presses Grab inside the defender's window on ~55 % of the grabs it takes (measured 5–6 of 10
    in the harness).
    [TODO] All values (96 px, 5/16/12/8 ticks, 14/12/+4 damage, 15/18 Hype, the 55 % tech rate, the
    55 % forward-throw arc and the 220 px/s minimum bounce) are hand-set defaults awaiting a playtest;
    there is no throw animation art (the grab uses the jab frames and the held victim the hitstun pose),
    no air grab, no grab invulnerability and no throw whiff punish window beyond the 12-tick recovery.

19. **Arcade typography + Patois callout subtitles — implemented (2026-11-15).** Four genuine SIL
    Open Font License faces live in `godot/assets/fonts/` beside their licence texts
    (`OFL-bungee.txt`, `OFL-bungeeshade.txt`, `OFL-chakrapetch.txt`): `Bungee-Regular.ttf`,
    `BungeeInline-Regular.ttf`, `BungeeShade-Regular.ttf` and `ChakraPetch-Bold.ttf`. `TestHud.gd`
    no longer touches `ThemeDB.fallback_font`; every label goes through one `_text()` helper that
    draws a drop shadow, a dark outline (`max(2, 16 % of the size)`) and then the crisp face.
    **Face map:** Bungee **Shade** for the huge `K.O.!` banner, Bungee **Inline** for the Hype Surge
    (`FORWARD!` / `PULL UP!`) and rematch (`WHEEL AND COME AGAIN!`) banners, Bungee for the fighter
    tags inside the health bars, the round announce headers and the Patois shouts, and Chakra Petch
    Bold for the deadpan translations, the Hype readout, the AI-mode banner and the key legend.
    Bungee is a very wide face, so `_fit_size()` shrinks a string to its box instead of letting it run
    off the viewport.
    **Callouts:** big moments only — an **on-beat** skank taunt (`BaseFighter.taunt_finished(true)`,
    so an off-beat taunt stays silent) shows `YUH TOO BOD MINE!!` / `(Translation: You're way too
    jealous!)`; `speaker_slam_triggered` shows `HOLD DAT!` / `(Translation: Take that to the
    speakers!)`; `static_parry_triggered` shows `BIG TUNE!` / `(Translation: Cleanest block in the
    dance!)`; and `hype_surge_started` shows `WHEEL AND COME AGAIN!` / `(Translation: Rewind the
    track — rematch!)`. They render in a translucent pill at bottom centre (y 655, under the sand
    lane), fade out over the last 0.45 s of a 1.8 s life, share a **4.0 s cooldown** and hold **one
    line at a time** — a trigger inside the cooldown is dropped, never queued. **V** toggles the
    subtitles (`TestArena._unhandled_input` → `TestHud.toggle_subtitles()`) and joins the legend as
    `V subtitles`. Patois is preserved verbatim, in the uppercase shout form the owner specified.
    [TODO] All sizes, the 1.8 s / 4.0 s values and the pill geometry are hand-set defaults awaiting a
    look on the real Chromebook; there is no queue (a second callout inside 4 s is simply lost) and
    the rematch line reuses the round-banner slot rather than its own animation.

20. **60-second round clock — approved (2026-11-16).** Owner decision: a round lasts **60 seconds**
    of live play, not the TypeScript prototype's 90 s — shorter rounds keep the clashes intense and
    cycle faster. The clock drains only in `RoundController.Phase.FIGHTING`, so the announce, the K.O.
    banner, the rematch banner and a future pause never consume it. At zero the higher remaining health
    wins the round under a `TIME!` banner; an **exact HP tie** replays the round with the
    `WHEEL AND COME AGAIN!` banner and awards **no** win pip (`round_ended(round, -1)`), keeping the
    same round number and lighting with a fresh clock. Implementation and evidence: backlog item B6 and
    its verification section below. [TODO] The `TIME!` wording, the red-under-10 s styling and the
    tie-replay length are agent defaults; only the 60 s length and the time-out/tie rules are owner
    decisions.

21. **Crowd staging + impact juice from the screen-recording review — implemented (2026-11-16).**
    Owner direction: apply the 2026-11-16 reference findings directly to the live Godot build, on top
    of the existing 15 sliced Dancehall crowd characters and 2 vinyl milk crates, without touching the
    approved Feedback art. Everything below is presentation-only.

    - **Reference relocation.** The three screen recordings moved out of the repository root into
      `artifacts/sound-clash/art-source/references/2026-11-16-scr-review/` beside
      `CROWD-AND-MOVEMENT-REVIEW-2026-11-16.md` and five evidence stills, under their real names
      (`ScreenRecording_11-15-2026-{17-34-45,23-25-15,23-26-04}_1.mov`; byte-identical to the blobs
      delivered in `596ae3a`, now filed under `artifacts/sound-clash/art-source/references/`). They live
      outside `/godot` and `/docs`, so the Web pack never carries
      them: `docs/index.pck` is **10,648,048 B (10.16 MiB)** after this build, still under the 11 MB
      budget, and `index.wasm` is unchanged at 38,057,390 B.
    - **`YardBarrier.gd`** draws a low wooden/zinc yard barrier with primitives across y **524–558**
      at **z −4** — over the crowd rows (−5 front, −6 back), under the fighters (0) — so the 15
      sprites stand behind something instead of being cut off onto the sand. No texture, no export
      weight. The pinned Dancehall Queen and both milk crates are untouched and stay crisp; the crates
      sit at y 592, in front of and below the barrier band.
    - **`ForegroundSpectator.gd`** puts one cropped shoulder/bucket-hat silhouette in its own
      `Foreground` **CanvasLayer (layer 1, below the HUD's)** at **z +10**, bottom-left, alpha 0.85.
      It is screen-space, so the tracking camera never drags or scales it, and it sits below the
      fighters' feet band so it cannot hide the lane. This is the fifth depth plane the arena was
      missing.
    - **`CrowdLine` ambient sway + proximity ebb.** Each member gets its own phase and rate
      (0.15–0.29 Hz, ±2.6 px, 1.3° tilt) written into `position.x` only, so the existing beat bounce,
      surge hop and 12–18 s reshuffle keep owning `position.y`/`rotation` unchanged. `flinch(at_x,
      strength)` pulls spectators within **240 px** away from a body (9 px, 6°, 0.55 s decay);
      `TestArena` fires it when a fighter is **THROWN / KNOCKDOWN** (strength 1.25) or moving at
      **≥ 320 px/s** (0.55 — walking is 220, so walking never triggers it), rate-limited to one per
      fighter per **0.85 s**. This is the live-action yard-brawl beat: they lean out of the way and
      close back in.
    - **Impact juice (closes backlog item B4).** `BaseFighter.flash_impact(on_beat)` brightens the
      struck `Sprite` for **2 physics ticks** — `(2.10, 1.94, 1.52)` off the beat, `(1.55, 1.92,
      1.30)` on it — counted before the hitstop early-return so a frozen contact still releases it,
      and cleared in `reset_for_round()`. `ParrySpark` gained `parry` / `hit` / `hit_onbeat` styles:
      the existing electric static plus a crisp four-point contact burst (white/gold, or vibrant
      green/gold when the **input** was judged on-beat), primitives only, 0.24 s life. `TestArena`
      spawns the burst from `_on_strike_resolved`, and the speaker-stack slam uses the `hit` style.
      Caps unchanged: **4 sparks, 16 particles**, no per-hit allocation, no new texture group.
    - **Checks actually run** (Godot 4.5.stable, headless, temporary harness created then deleted):
      `--import` clean; an 18-check run of `TestArena.tscn` passed **18/18** — barrier present at
      z −4, `Foreground` CanvasLayer with the spectator at z +10, crowd 15 / front 5 / back 6 /
      pooled 4, crowd line y 556, ambient sway moved **9 of 11** visible members off their home x,
      flinch reached **7** members and set a visible lean, the flash tinted `(2.1, 1.94, 1.52)` and
      cleared to white after 2 ticks, an on-beat contact produced a `hit_onbeat` burst **and** the
      green flash `(1.55, 1.92, 1.3)`, and six forced sparks still capped at **4**.
      `--export-release "Web"` rebuilt `docs/` successfully.
    - **Looked at on screen (one still, Web build).** The rebuilt `docs/` export was served and
      captured in a browser: `artifacts/sound-clash/art-source/references/2026-11-16-scr-review/frames/06-godot-build-after-upgrade.png`.
      It confirms the five-plane composition, the barrier occluding the crowd's ankles along the
      whole line, the front/back rows at the right scale, and the corner silhouette sitting below
      both fighters' feet. The first capture also showed the barrier reading as a bright straw band
      that pulled the eye, so every plank/rail value was dropped roughly 30 % and the bright rail
      highlight removed; the shipped plank is **rgb(77, 50, 31)** against **rgb(234, 167, 78)** sand,
      the zinc cap **rgb(58, 54, 48)**. That is a sampled pixel measurement, not an impression.
    - **[TODO] Still unverified:** motion and feel — the sway, the proximity flinch, the two-tick
      flash and the on-beat burst cannot be judged from one still, and the crowd/flash colours have
      not been seen under the Round 2 sunset or Round 3 night tint. Sway, flinch, speed threshold,
      cooldown, flash colours and burst life remain hand-set agent defaults for Garfield's eye on the
      Chromebook build.

22. **Framing + visual-polish pass — implemented (2026-11-16).** Second owner-directed pass on the
    sand arena after the first screenshot. Zero new art credits: everything is code, primitives and
    existing sprites. Presentation only — no combat rule, hitbox, hurtbox or movement value changed.

    - **Camera framing.** `CAMERA_FIT_DISTANCE = 820` replaces the inline `1100`: at the neutral
      440 px fighter spacing the zoom is now **1.041** (was ~1.39) and the visible world is
      **x 25…1255**, so the left flag stack (82–204) and the right lion stack (1075–1201) both sit
      fully inside the frame. The 1.0 floor is unchanged, so the single-layer stage art still always
      covers the view.
    - **Milk crates.** Both scaled to **55 %** (0.22 and 0.209 from 0.4/0.38) and tucked against the
      inner speaker bases at **(215, 568)** and **(1065, 568)**; the `offset` values were already
      exactly half the texture height, so the base still sits on the sand with no re-authoring. Their
      `GroundShadow`s follow (radius 19 / 18 at ground y 568).
    - **Anchored leaning member.** `crowd_05_arms_crossed_man` (`ArmsCrossed`) now owns a dedicated
      **edge slot** at **x 1032, slot −1**, with a permanent **7° lean**, and is excluded from
      `_random_visible()`, so no rotation can ever drop him mid-line leaning on air. `YardBarrier`
      grew a **corner post** at the same x (top y 492) for him to lean on. The front line is
      therefore **6 bodies** (5 slots + the post) and the pool holds 3; the crowd is still 15.
    - **Key legend** moved out of the sky to `LEGEND_Y = 698`, below the subtitle pill (630–680).
    - **Depth and fighter pop.** New `CrowdHaze.gd` lays a cool wash (12 strips, sine falloff, peak
      alpha 0.26) over **y 404–566** at **z −4**: the crowd and midground lose a value step while the
      fighters keep full contrast. Fighter contact shadows widened to **radius 46** and
      **strength 1.35** (from the 32 default), so both leads sit on a heavier grounded shadow.
    - **Foreground corner.** The flat hat-and-shoulders primitive is gone: the corner is now an
      **existing illustrated spectator** (`crowd_03_hypeman_bucket_hat`) at 0.34 scale, darkened to
      `(0.26, 0.28, 0.36, 0.92)`, in the screen-space `Foreground` CanvasLayer at **z +10**, with
      `ForegroundCorner.gd` drawing a soft radial wash behind it. The card's top sits at screen y
      ≈ 620, below the fighters' feet band (576–600 at every zoom), so it still cannot cover the lane.
    - **Idle groove and squash/stretch.** `BaseFighter` gains a presentation-only `_process` polish
      layer that composes on `_anim_base_scale`: IDLE/CROUCH pop **2 px** up with **1.8 % squash** on
      every **eighth note at 132 BPM** (exponential settle, so it breathes on the grid instead of
      drifting); attacks get a **0.93 squash + 2.5 px** wind-up during startup, a **1.055 stretch +
      6 px** micro-lunge at the active frame and an eased return through recovery; JUMP stretches on
      the way up and compresses on the way down. `BeatService.beat_phase()` was added for the grid
      position only — judgement still reads the input, per item 1.
    - **Checks actually run** (Godot 4.5.stable headless, temporary harness deleted after the run):
      **25/25** — zoom 1.041 with the view at 25…1255 (both stacks inside), crates at (215,568) and
      (1065,568) at 55 % with matching shadows, the leaner on row 0 / slot −1 / x 1032 / 0.122 rad
      lean, front line 6 of 15, eight forced rotations never moved him, haze and corner post present,
      foreground card using the real texture at z +10 and darkened, legend at 698, idle groove bobbing
      **1.86 px** with a **3.4 %** squash ratio. `--export-release "Web"` rebuilt `docs/` at
      **10,651,400 B**.
    - **Looked at on screen:** `…/frames/07-godot-build-framing-polish.png` — both full stacks framed,
      knee-high crates beside them, clear sky, bottom-edge legend, illustrated corner spectator and
      heavier fighter shadows all confirmed in the running Web build.
    - **[TODO] Still unverified / open:** motion at speed (groove snap, lunge, squash on a real
      exchange), whether a sixth front-line body crowds the right end once the stack is in frame, and
      none of this has been seen under the Round 2 sunset or Round 3 night tint. The 820 fit
      distance, 6 px lunge, 2 px groove, 0.26 haze and card tint are agent defaults for Garfield's eye.

23. **Owner playtest pass — facing, visible strikes, crowd acting, lighting, framing — implemented
    (2026-11-17).** Owner feedback from the Chromebook build, worked in the order the owner asked for.
    Presentation only: no combat rule, hitbox, hurtbox, frame data, beat window or movement value was
    changed, and **no new art was generated, purchased or mirrored on disk**.

    - **Fighter facing (fixed first).** `BaseFighter` gained `duel_opponent` and `_face_opponent()`;
      `TestArena` wires P1 to P2 at start-up. Both fighters turn toward each other on every neutral,
      crouch and airborne tick, an attack keeps the facing latched by `_configure_hitbox()`, and
      walking away backs up instead of turning your back. `face_toward()` now also accepts JUMP, so a
      cross-up lands facing the opponent. With no `<anim>_left` sheet the sprite is mirrored
      (`flip_h`) — see the item 2 amendment; that mirror is the port's only deviation from the old
      "no flip_h" rule and it is provisional.
    - **Invisible CPU attacks (fixed second).** Root cause was the roster, not the FSM: the CPU
      defaults to **Dubplate** (now **Lickshot**, item 26), whose art at the time was one portrait, so every attack state played no frame
      at all while the hitbox still resolved damage. Three changes: `_play_state_anim()` falls back
      through `idle/walk/jump/block` instead of silently keeping the previous frame; attack states lean
      the body through the swing (`LEAN_WINDUP` 0.055 rad back, `LEAN_STRIKE` 0.115 rad through
      contact) on top of the existing wind-up, lunge and squash; and every `ATTACK_ACTIVE` entry spawns
      a `StrikeTell` smear (`StrikeTell.gd`, primitives, z 3, capped at 4 like the sparks) drawn over
      exactly the rect `BaseFighter.attack_volume()` resolves contact with — same shape, same tick.
      **Resolved 2026-11-17 (§9 item 27):** Lickshot now has drawn attack poses — the high kick on L
      and the Sonic Clap windup/impact on K — so those two attacks suppress the smear and play their own
      art. His jab still has no drawing and still uses the smear. Each move is one held pose, not an
      interpolated startup/contact/recovery sheet.
    - **Stray bottom-left character (removed).** The `Foreground` CanvasLayer, its `CornerWash` radial
      wash and the cropped `BottomCard` spectator are gone, together with `ForegroundCorner.gd`/`.uid`.
    - **Unsupported leaning spectator (removed).** `ArmsCrossed`'s only drawing is a lean and there is
      nothing at the crowd line to lean on, so he is retired from the line (`CrowdLine.RETIRED_NAMES`:
      never placed, never rotated, never returned by the pool) and the `YardBarrier` corner post that
      existed only for him was deleted. His sprite, texture and scene node stay in the repo. Rows are
      still 5 front / 6 back. [TODO] A redrawn standing pose would let him return.
    - **Crowd acts instead of unison bouncing.** Each member is cast into an act from its node name —
      `FlagWaver` waves the flag, `TowelWaver` waves the rag, `AirhornHypeman` raises and blows,
      skankers skank, the queen and hypemen dance, the rest cheer — and performs it from its own seeded
      phase and rate (0.20–1.05 Hz per act). The beat only drops a small accent on each member's own
      beat of the bar (`beat_div` 1–3, `beat_offset` 0–2), so the line no longer hops in lockstep.
      Motion is whole-sprite lift, tilt and volume-preserving squash, because each character is one
      frozen drawing. [TODO] Real waving, a raised horn and dance cycles need **multi-frame crowd
      sheets** (2–4 frames per active character) — art preparation, not code.
    - **Time of day is a scene change, not a filter.** Added `SunsetWash` and `NightWash` (1280×720
      vertical gradients at z −9), a directional `SunShaft` at z −8 and a per-phase sun bloom position
      and scale. **Afternoon:** clean daylight, no washes, compact 0.95× shadows. **Sunset:** 0.62
      orange wash, sun down at y 300 and 3.1×, 0.36 shaft, long 1.95× shadows cast to the right.
      **Night:** 0.74 deep-blue wash over sky, clouds and surf, floodlight 0.46 over the centre lane, no
      sun, crowd at a 0.85 silhouette through `CrowdLine.set_night()` (written on `self_modulate`, so it
      never fights the swap fades). `GroundShadow` gained `light_dir`/`stretch`, applied to fighters and
      crowd together, so the cast direction can never disagree.
    - **Scale, framing and props.** `BaseFighter.FIGHTER_ART_SCALE = 1.24` renders every fighter about
      24 % larger (~151 px against 121.75 px) with the feet still planted, since the sprite offset is in
      texture pixels. The camera ceiling dropped **1.6 → 1.12** and the minimum follow distance rose
      420 → 620, so close-range fights keep the yard in frame; the neutral zoom stays ~1.04 and both
      speaker stacks stay inside the view at 1.12. Both record crates shrank to 0.128/0.124, moved onto
      the sand line at (192, 606) / (1090, 606), z −3, with matching shadows.
    - **Sand interaction.** Beside walking footfalls, takeoff, landings and knockdowns, a body skidding
      on the sand (blockstun shove, hitstun, thrown landing, knockdown) now trails sand puffs through
      `BaseFighter._slide_puff()`, rate-limited to one every 7 ticks.
    - **Checks actually run** (Godot 4.5.stable headless, Linux: `--import`, then
      `--script res://tools/headless_roster_check.gd`): **47/47** — P1 facing right and the CPU facing
      left and mirrored, both turn after a forced side swap, Dubplate at the enlarged adult scale,
      Feedback's figure over 140 px, each phase's washes / floodlight / sun, 1.95× sunset and 0.95×
      afternoon shadows, crowd silhouette 0.85 at night, crates at 0.128 / y 606, front 5 / back 6 with
      the leaner invisible, flag/rag/horn acts assigned, 11 distinct crowd phases, and a real jab
      reaching `ATTACK_ACTIVE` with a live `StrikeTell` in the tree.
    - **Not verified:** there is no GPU renderer in the authoring environment, so **nothing in this
      pass has been looked at on screen** — colour and contrast per phase, the mirrored mic hand,
      whether the acts read as dancing at speed, and the strike smear at full frame rate all need
      Garfield's eye on the Chromebook build.
    - **Still needs art (Sprite Arific / Flow prep):** left-facing Feedback, so the mirror can be
      retired; Lickshot attack frames; a standing replacement for `ArcsCrossed`; multi-frame
      flag/rag/horn/dance crowd loops; and a dedicated night sky/cloud plate if the gradient wash is
      not enough.

24. **Default matchup is Feedback vs Feedback; reaction poses aligned to the sand — owner decision,
    implemented (2026-11-17).** Two follow-ups from the same playtest, landed before this branch merges
    into `stage/sound-clash-sand`.

    - **Default matchup.** `MatchSetup.p2_fighter` now defaults to `feedback`, so the game opens on
      **Feedback vs Feedback**; Lickshot (named that since item 26) and Young Selecta stay fully selectable on the title screen and
      `FighterRoster.ORDER` is unchanged. Owner rationale: refine combat, visible blocks, hit reactions
      and the upcoming Dancehall move set — **The Bogle**, **Log On**, **Signal Di Plane** — with full
      animation on both sides before building the other fighters' unique movesets. This supersedes item
      23's note that the CPU defaults to Dubplate; the portrait-fighter problem found there (missing
      attack frames) is unchanged and still needs art.
    - **Ground alignment.** `16_gut_punch` (hitstun) is a folded body whose art ends at row 835, far
      above the pack's 900 sole row, so the old pelvis anchor (-98) pushed Feedback ~70 px below the
      sand; `04_inverted_c` (tumble) and `03_c_recoil` (launch) had the same problem. Hit-reaction,
      launch, tumble, knockdown and KO offsets are now derived from each pose's own measured
      alpha-bottom row and place it at `BaseFighter.REACTION_FLOOR_Y = 592` — on the sand, never
      through it (8 px above the fighter origin / floor line at y 600). Idle keeps its authored sole
      anchor and still measures 600.2 on the floor.
    - **Checks actually run** (Godot 4.5.stable headless, same harness): **49/49** — P2 default and the
      three-cycle wrap are Feedback, idle sole at 600.2, and the lowest of
      hitstun/launched/tumble/knockdown/ko measured at **591.2** (above the 592 line) from the real
      texture alpha bounds rather than from the offset table.
    - **Still not verified:** none of the reaction alignment has been seen on screen. The check proves
      the art cannot cross the sand line; it does not prove the poses look planted in motion.

25. **Fighter #3 — Likkle Moore's (L!KKLE MOORE) signature moveset, designed by the owner's son — recorded,
    not built (2026-11-17; renamed 2026-11-19, item 35).** Documentation only: **no code, scene, input
    action, frame data, hitbox, SFX cue or art was added for this entry.** It exists so the design survives
    the current combat work, not as a claim that any of it runs. The fighter was renamed Young Selecta →
    **Likkle Moore** on 2026-11-19 (item 35); his roster key and asset folder remain `young_selecta`. Apart
    from the name, this design record is unchanged. The owner's production order puts it behind Feedback:
    refine Feedback's combat, blocking and hit reactions and build his **Dancehall dance-move attacks — The
    Bogle, Log On, Signal Di Plane** — first, then Likkle Moore's projectiles and bat swings, then
    Lickshot's unique moveset.

    - **Attribution.** The moveset was designed directly by the owner's **10-year-old son**, a named
      co-designer of Fighter #3. Preserve his move names and props (`Mic Toss`, the microphone-stand
      baseball swing, the school backpack). Do not silently rename, merge or reassign one of his moves to
      another fighter when implementing.
    - **1. Mic Toss (`J`) — fast projectile.** Throws a microphone horizontally across the arena: a fast
      straight shot with a short cooldown. Open: cooldown length, travel speed, whether an on-beat throw
      earns a rhythm bonus, and **mic continuity** — §1 requires one mic in one declared hand on one
      continuous cable, so a thrown mic needs either a tether/recovery or a written exception (the cable
      unplugs and a fresh mic is drawn). `/godot` has **no player projectile system** yet — crowd hazards
      and the bird are stage-side — so this is new code, not a data row.
    - **2. Microphone-stand bat swing (`K`) — heavy line drive.** Swings the mic stand horizontally like a
      baseball bat, knocking the opponent back with heavy hitstop and a metallic bat clang. `Sfx` already
      synthesises a `clank` cue (backlog B8) that can be reused or retuned; hitstop and knockback are
      unset and must be deliberate written values, not a copy of the jab's.
    - **3. Uppercut mic-stand swing (`I`) — anti-air pop-fly.** Swings the stand upward in a steep rising
      arc to launch airborne or close-range opponents skyward. Needs two hit volumes (a close-range scoop
      plus a rising column), an explicit decision on whether it genuinely beats a jump-in, and a launch
      arc that comes back down to the sand — any new launch art must honour item 24's floor alignment.
    - **4. Textbook & dictionary backpack throw (`L`) — arcing heavy projectile.** Reaches into his blue
      backpack and lobs an oversized hardcover dictionary or textbook in a high arc across the sand, with
      heavy impact and fluttering page particles. Open: which book (the design allows either), arc and
      flight time, whether it is a real thrown object with a landing hazard or a single impact, and a
      particle budget for the pages — the existing Chromebook caps (4 sparks, 16 particles, item 17)
      were sized for contact bursts, so page flutter needs its own measured allowance.
    - **Key collision to settle before coding.** `J`, `K`, `L` and `I` are already the live attack keys in
      `BaseFighter.KEY_LAYOUT`: `light`/jab (J), `heavy`/BOX (K), `tump` (L) and `upper_box` (I). The design
      above reassigns all four on Likkle Moore. Decide explicitly whether these four moves **replace** his
      normals, are **held-modifier or stance** variants, or take new keys; do not silently overwrite the
      shared layout, because P1, P2 and the CPU all read it.
    - **Art and audio needed.** Likkle Moore ships **three frames today** — `idle.png`, `thrust.png` and
      `slam.png` in `assets/sprites/young-selecta/` — so none of these moves has a frame. Required art:
      the mic stand in both swing arcs (startup/contact/recovery), a mic projectile with a readable spin,
      an oversized hardcover book, page-flutter frames or a particle, and the backpack reach. Nothing here
      is drawn, generated or purchased yet, and every open value above stays **[TODO]** until the owner
      approves art.
    - **Design intent worth keeping.** All four moves share one identity: a schoolyard kid using what a
      young selecta actually carries — a mic, a mic stand and a school bag — so he reads as comically
      dangerous without a martial-arts sheet. Keep the props literal and the arcs exaggerated.
    - **Production order (owner, 2026-11-17).** 1) Feedback's combat, blocking and Dancehall move attacks
      (The Bogle, Log On, Signal Di Plane). 2) Likkle Moore's projectiles and bat swings. 3) Lickshot's
      unique moveset. This is the owner's sequence, not a build order of convenience.
    - **Status:** design recorded, **nothing implemented, nothing verified**; no headless or on-screen
      check exists for any of it.

26. **Fighter #2 renamed Dubplate → Lickshot, and the roster name pool recorded — owner decision,
    implemented (2026-11-17).** Unlike item 25, this one reaches code, so it was carried through the
    roster table, the UI and the checks rather than only the docs.

    - **What changed.** Roster key `dubplate` → **`lickshot`** and display name `DUBPLATE` →
      **`LICKSHOT`** in `FighterRoster.ORDER` and `FighterRoster.FIGHTERS`, so nothing stale can resolve to a
      dead key; the art folder moved `assets/sprites/dubplate/` → `assets/sprites/lickshot/` (`git mv`,
      `.import` `source_file` updated, texture UID unchanged, `process/size_limit=512` and his per-frame
      offset untouched); the title-screen line now reads **FEEDBACK · LICKSHOT · YOUNG SELECTA**;
      `project.godot`'s description and the comments in `MatchSetup.gd`, `BaseFighter.gd`, `StrikeTell.gd`
      and `FighterRoster.gd` follow. `TestHud.gd` needed no edit — it draws `display_name()`, so the name
      plate follows the table by itself.
    - **The name may still evolve.** The owner records it with that caveat; `Disc Jock Lickshot` and
      `Booyaka Lickshot` stay recorded alternates. If it changes again, change the key, display name, art
      folder and guards together — a display-name-only rename leaves saved keys pointing at a fighter that
      no longer exists.
    - **Deliberately not renamed: the music term.** "Dubplate" the record/mechanic survives in §7's
      **Dubplate meter** and in `RoundController.gd`'s `FINAL ROUND — LATE-NIGHT DUBPLATE` banner. Those are
      about an exclusive dub, not the fighter; that banner is not a missed rename. Changing it would be a
      separate decision.
    - **Provenance kept.** `art-source/fighters/dubplate/…` and the 2026-11-16 cut-out notes keep the old
      name: they record the uploaded file's original identity and are cited by the asset-inventory table.
      The game asset moved; the art's source trail did not.
    - **Checks actually run** (Godot 4.5.stable headless: `--import`, then
      `--script res://tools/headless_roster_check.gd`): **50/50 assertions, exit 0**, including a new rename
      guard that fails if `dubplate` returns to `FIGHTERS` or `ORDER`, P2 resolving to `LICKSHOT` with his
      frames built, and his enlarged adult render height intact (0.2992 = 0.2378 × 1.24). Counts here are
      measured by counting `PASS` lines: the figures recorded in items 23 and 24 (45 and 47) were undercounts
      by two, and those same runs print **47** and **49** — corrected in place.
    - **Roster name pool for Fighters #4–#6 (owner, 2026-11-17): FL!NG STONE, RUM PUNCH, SKY JU!CE.**
      Those are the on-screen spellings under the I → ! styling rule (item 32); internal ids would stay
      clean (`fling_stone`, `sky_juice`). Working names for the open slots, recorded in §2 and
      cross-referenced in §8. They are **not
      assignments** — nothing says #4 is FL!NG STONE, #5 RUM PUNCH or #6 SKY JU!CE — and not designs: no
      silhouette, stance, move set, height, voice or art exists behind any of the three. `Rum Punch` also
      stays a possible move/hit name. Do not start a fighter from a name, and do not promote one of them into
      a slot without the owner.
    - **Still unverified:** there is no GPU here, so the renamed lettering has never been seen on screen. The
      checks prove the table, the frames and the HUD name plate resolve; they cannot prove the longer word
      fits the title layout without clipping, and nobody has looked.

27. **Lickshot's four-pose set: mic stance, high kick and the Sonic Clap — owner upload, prepared and
    wired (2026-11-17).** This supersedes the single-portrait placeholder and the "no attack art" TODO in
    item 23's strike-smear note.

    - **The uploads.** Four new owner images arrived with UUID filenames and are now stored with descriptive
      names under `art-source/fighters/lickshot/`: `01_mic-stance-idle_original.png`,
      `02_high-kick_original.png`, `03_sonic-clap-windup_original.png`,
      `04_sonic-clap-impact_original.png`. The originals are untouched.
    - **The updated design.** Red/yellow/green Rasta mesh string vest, olive cargo trousers, tan Clarks
      Wallabees, dark flat cap over the locks, gold chain, gold watch and rings, corded mic in the right hand
      with the cable running down to the sand. This replaces the older rasta-stripe track jacket / green
      trousers portrait, which is archived rather than deleted.
    - **The four poses.** *Mic stance / idle* — mic in the right hand, left hand raised with a motion arc.
      *High kick* — mic still held, extended high left kick. *Sonic Clap windup* — arms spread wide with
      oversized hands, mic tucked in the right cargo pocket. *Sonic Clap impact* — the oversized hands clapped
      together in front inside golden shockwave rings.
    - **Preparation.** `art-source/fighters/prep_lickshot_poses.py` keys the plum studio backdrop, drops the
      soft cast shadow and the vignette pocket sealed off by the mic cable, cuts the lit sand floor while
      protecting the cable and the tan leather, crops to alpha, caps the longest side at 512 px and reports
      the measured alpha bounds (`art-source/fighters/lickshot/prep-report.json`). Outputs in
      `godot/assets/sprites/lickshot/`: `idle.png` (307×512), `high_kick.png` (429×512),
      `sonic_clap_windup.png` (457×512), `sonic_clap_impact.png` (512×307).
    - **Placement rule.** Every pose's measured alpha bottom sits on world **y 592**
      (`BaseFighter.REACTION_FLOOR_Y`), so the Wallabees stay planted on the sand line with zero sinking, and
      every character is authored at 121.75 px crown-to-sole — the shared adult reference, × 1.24 =
      **~151 px**, matching Feedback. Offsets and scales live in `FighterRoster.FIGHTERS[&"lickshot"]`.
    - **Wiring.** K (BOX / `strong`) plays Sonic Clap windup → impact → impact, L (TUMP) plays the high kick,
      and both are listed in the roster's `no_strike_tell`, so `TestArena` no longer paints the generic
      `StrikeTell` smear over drawn art (`BaseFighter.shows_strike_tell()`). The jab still has no drawing and
      keeps the smear. Every neutral, movement, guard and reaction state shows the mic stance — there is no
      walk, jump, hit-reaction or KO drawing for him yet. The `FighterRoster` tagline used by Character Select
      now reads "Fighter #2 · rasta mesh vest, Wallabees and a corded mic"; the HUD name plate already follows
      `display_name`. `RoundController.gd`'s `FINAL ROUND — LATE-NIGHT DUBPLATE` is the music term and is
      untouched.
    - **Archive.** The placeholder portrait moved to
      `godot/assets/sprites/lickshot/_archive/portrait_2026-11-17_placeholder.png` (with its `.import`), and
      the Web preset excludes `assets/sprites/lickshot/_archive/*` so it never ships. `prep_fighter_art.py`'s
      first job now writes to that archive path, so rerunning it cannot resurrect a `dubplate/` sprite folder.
    - **Checks actually run** (Godot 4.5.stable headless: `--import`, then
      `--script res://tools/headless_roster_check.gd`): **58/58 assertions, exit 0**. New assertions: all four
      poses registered; every pose's real alpha bottom at **592.0**; the three full-body frames at 152.5 /
      151.6 / 151.9 px; the impact character at 151.0 px with its shockwave frame taller; the smear
      suppressed for K/L and still present for the jab. The pre-existing Dubplate-rename regression guard
      still passes. `/docs/index.html` was rebuilt with
      `godot --headless --path godot --export-release "Web" ../docs/index.html`.
    - **Still unverified.** There is no GPU here, so the four poses have never been seen in the running game:
      silhouette, cut-out edges at gameplay size, the kick's new head-height hitbox, the clap's reach, timing
      feel and the mirrored left-facing version all need the owner's on-screen pass. Each pose is one drawing,
      not an interpolated sequence, and the cable is drawn per pose rather than animated.

28. **Consolidated onto `stage/sound-clash-sand`, with Lickshot merged — done (2026-11-19).**

    - **The merge.** `work/lickshot-art` (`88c7275`) was a straight fast-forward onto stage's `04db5ec`
      (6 commits): the Dubplate → Lickshot rename, his four wired poses, `prep_lickshot_poses.py`, the
      roster/title-screen updates and its rebuilt Web export. No conflict resolution was needed and no
      commit was rewritten.
    - **Roster state.** `FighterRoster.ORDER` is **Feedback, Lickshot, Young Selecta**, and the title screen's
      Character & Match Setup lists those three. `MatchSetup` still defaults to **Feedback vs Feedback**
      (`p1_fighter = p2_fighter = &"feedback"`, AI mode 1), so the default sparring setup is untouched and
      Lickshot and Young Selecta stay selectable.
    - **Engine verification (real, not static).** Godot **4.5.stable.official.876b29033** was installed in the
      cloud workspace with the matching export templates. A first `--headless --path godot --import` pass
      built the import cache and the `class_name` registry, then
      `--headless --path godot --script res://tools/headless_roster_check.gd` printed **ALL CHECKS PASSED** —
      roster order, title-screen setup, shared FSM, Lickshot's Sonic Clap and high kick, Young Selecta's
      reach/height, crowd acts, facing and mirroring, the y 592 sand line, the three lighting phases, the AI
      modes, and the Esc round trip. No GPU, no audio device and no on-screen look, so this proves the
      project imports and those code paths execute — **not** that anything looks or feels right.
    - **Note for the next agent.** A bare `--headless --script` run on a fresh checkout fails with
      `Identifier "FighterRoster" not declared`; that is only the missing class cache, not a code fault.
      Run the `--import` pass first. The `libfontconfig.so.1` warning at startup is non-fatal headless.
    - **`/docs` was rebuilt from this commit** with `--headless --path godot --export-release "Web"
      ../docs/index.html`, so the playable build and the source are the same revision. The export produced
      `index.pck` **11,726,228 B (11.18 MiB)**, `index.wasm` 38,057,390 B, `index.js` 305,185 B and
      `index.html` 5,449 B — byte-identical to the pack the Lickshot branch shipped, which is the expected
      result of exporting the same code.

29. **Next-generation visual & combat direction — approved direction (2026-11-19).**

    Scoped to the **Godot 4.5 project only**. The Phaser/TypeScript prototype is archived reference and is
    not the target: nothing here is ported from it, and no TS/Phaser file is revived. The two documents
    salvaged from `freebuff/20c43fa8…` and kept at `artifacts/sound-clash/VISUAL-DIRECTION-2026-11-18.md`
    and `artifacts/sound-clash/FEEDBACK-ART-INTEGRATION-2026-11-18.md` are the **Phaser-era audit that
    produced this direction** — historical evidence for the reasoning, never a specification for the port.

    - **A. Character polish — *Marvel Tōkon* reference.** Bold, readable silhouettes first; dimensional
      lighting (warm key, core shadow, rim on the near edge, head/jaw highlights) painted or lit per pose;
      exaggerated anticipation → impact → recoil punctuation. Constraint: Feedback's identity is fixed —
      slim build, bucket hat and locks, burgundy jacket with cream stripes, fitted trousers, Clarks
      Wallabees, one gold tooth, face concealed — and item 2's mic-hand rule applies unchanged: one mic, the
      declared anatomical hand, no `flip_h`, no invented left-facing art.
    - **B. Stage polish — *Street Fighter 6* reference.** Layered depth between far scenery, crowd and the
      fight lane; bass-vibrating speaker cones on the cosmetic beat pulse; dynamic lighting and floor/rail
      reflections against the three existing day/sunset/night phases; a fighting lane that stays legible
      above all of it (the arena's readability is a hard requirement, not a nice-to-have).
    - **C. Arcade energy — *Fatal Fury: City of the Wolves* reference.** Immediate hit feedback at contact,
      directional speed lines that follow the strike, layered impact bursts (core → ring → rays) that never
      cover the contact, and crowd reactions with individual personality and phase rather than one shared
      loop.
    - **Boundaries.** Presentation only: no change to hitboxes, startup/active/recovery, damage, guard
      rules, AI, the beat clock or the seeded simulation. Effects and shadows stay separate from source art
      (no baked-in VFX, no re-exported sprites), and the mic/cable continuity audit still gates any new
      Feedback pose that is drawn.
    - **[TODO] Nothing here is implemented yet.** No shader, particle or lighting pass exists in `/godot`;
      this item records the direction so new frames and stage work are judged against one target.

30. **Future 2v2 / 3v3 Sound-Clash Crew tag-switching — [TODO], architecture note only, not implemented
    (2026-11-19).**

    **Do not implement yet.** One-on-one stays the only playable mode and Feedback vs Feedback stays the
    default test setup (item 24). This records where the seams are so the crew mode can be added later
    without rewriting the fighter.

    - **`FighterRoster`** already is the data layer: per-fighter frames, offsets, scales, `anim_source_max`,
      attack-anim mapping and the shared adult/kid height rules. A "crew" can later be nothing more than an
      ordered list of roster keys plus a side owner — no new art pipeline, no per-fighter scripts.
    - **`MatchSetup`** already owns the match choices as plain state (`p1_fighter`, `p2_fighter`, `ai_mode`,
      `subtitles`). Extending it to two crews with an active index per side is an additive change to that
      autoload and the Character & Match Setup screen; the arena keeps reading the same contract.
    - **`BaseFighter`** stays the single shared FSM. A tag would add an explicit `TAG_IN` / `TAG_OUT` state
      pair and a `tag` command beside `jump`/`guard`/`attack`, entered through the existing
      `change_state()` authority — never a parallel state machine and never a scene-level swap.
    - **Match layer.** A round ends when a side has no runnable fighter left, not when one body's health
      hits zero; the KO → knockdown → announcement sequence stays per body, checked after the announcement.
    - **Only the two active bodies are simulated.** Bench fighters are data: no off-screen physics, no spare
      hurtbox, no assist hitbox.
    - **[TODO] Decide before any code:** tag-in invulnerability, cooldown, whether hype/combo carries across
      a swap, entrance camera framing, HUD treatment for a full crew, and how a swap is recorded so a replay
      stays deterministic.
    - **Explicitly not built:** no tag input, no assists, no bench bodies, no simultaneous multi-fighter
      fights, and no change to the current 1v1 rules.

31. **Loose root reference files relocated into `artifacts/sound-clash/art-source/references/` — housekeeping
    (2026-11-19).** The three UUID-named `.mov` screen recordings
    (`6B29EBF9-…`, `7CEDC855-…`, `BC9199CE-…`), `Feedback_Forward_Prepared_Transparent.zip`,
    `Feedback_Crossed_Arms_Import.py`, `Feedback_Walk_Video_Import.py`, the foot-off-ground BOX contact PNG
    and the Baseball-pitch lean comparison MP4 were moved with `git mv` (byte-identical, history kept) so the
    repository root holds only `AGENTS.md`, `FREEBUFF-HANDOFF.md`, the two source trees, `godot/`, `docs/`
    and the workspace config. The in-game copy of the BOX frame stays at
    `godot/assets/sprites/feedback/box-footoff-ground-2026-11-15/`; only the loose reference moved, so item 6's
    offset/scale numbers are unaffected. `Feedback_Walk_Video_Import.py` reads `part-*.b64` files that sit
    beside it and are not in the repository, so it remains a record of how the video was delivered rather
    than a runnable tool — true before the move and after it.

32. **Global fighter-name styling rule — an I renders as ! on screen (owner, 2026-11-19).**

    - **The rule.** Any fighter whose name contains the letter I is shown with **!** instead of **I** on
      screen: Character Select, the HUD health-bar name plate, round/result announcements and every
      roster display. It is a **display-time transform, never a rename** — roster keys, asset folders,
      sprite filenames, script ids and `FighterRoster.FIGHTERS` keys stay clean ASCII.
    - **Implementation.** `FighterRoster.styled_name()` applies `String.replace("I", "!")` and
      `FighterRoster.display_name()` — the single funnel the title screen and the HUD already use —
      returns the styled result. `BaseFighter.apply_fighter_profile()` sets `display_name` through it, so
      any future screen reading the fighter's own name inherits the rule automatically. Applying the rule
      twice is idempotent (`!` is not `I`).
    - **Fighter #2 is L!CKSHOT on screen.** The roster entry still stores `"name": "LICKSHOT"`; the key is
      `lickshot`, the asset folder is `godot/assets/sprites/lickshot/`, the prep script and every code id
      remain `lickshot`. The title-screen splash line is now built from `FighterRoster.ORDER` through
      `display_name()` instead of a hard-coded string, so a rename cannot leave a stale label behind.
    - **Future name pool.** The Fighters #4–#6 working pool renders **FL!NG STONE, RUM PUNCH, SKY JU!CE**
      (§2, §8, item 26). RUM PUNCH contains no I and is unchanged. Still working names, still unassigned.
    - **Font check.** All three Bungee faces shipped in the project (`Bungee-Regular`, `BungeeShade-Regular`,
      `BungeeInline-Regular`) contain the `!` glyph (fontTools cmap check), and the headless roster check
      asserts the Bungee face gives `!` and `L!CKSHOT` non-zero measured advances. That proves the glyph
      and the metrics; it does not prove the name plate looks right at gameplay size, because nothing was
      seen on screen in this environment (no GPU).

33. **Feedback's six 2026-11-18 poses — prepared, wired, headless-verified (2026-11-19).**

    - **Sources.** The six owner uploads were moved with `git mv` (byte-identical) into
      `artifacts/sound-clash/art-source/feedback/selected-frames-2026-11-18/` and join a `PROVENANCE.md`
      plus the script's `prep-report.json`. Original filenames are kept as provenance.
    - **Preparation.** `artifacts/sound-clash/art-source/feedback/prep_feedback_poses_2026-11-18.py` drops
      border-connected near-white background (enclosed highlights are kept), protects the thin black mic
      cord and the cream Clarks soles from the one-pixel edge erosion, crops to the alpha bbox, caps the
      longest side at **512 px**, and measures each pose's crown row, alpha bottom and stance centre.
    - **Floor rule.** Every processed frame's drawn alpha bottom lands on world **y 592**
      (`BaseFighter.REACTION_FLOOR_Y`), the same 8 px above the y 600 origin line the Lickshot set uses.
      Offset y is `frame centre − alpha bottom − 8 / (scale × FIGHTER_ART_SCALE)`; scale is
      `121.75 / crown-to-sole`, so every pose renders at the adult ~151 px height and the cable is the
      lowest drawn pixel rather than an estimate.
    - **What each frame is wired to** (new `BaseFighter.tscn` animations, `ANIM_OFFSET`/`ANIM_SCALE`
      entries and the Feedback roster entry):
      1. `01_double-palm-shove` → **throw break** (both fighters; the breaker uses the hitstun override,
         the attacker's still in GRAB during recovery so it uses the grab override) and the
         **forward-throw release** pose through grab recovery.
      2. `02_lean-back-groove` → first half of the **T (skank) taunt**, then the existing skank loop:
         `taunt_sequence = [lean_back, skank]`.
      3. `03_open-palm-slap` → **jab (J)** startup/active/recovery.
      4. `04_clarks-kick` → **Sparta kick (L / tump) active frame**; the existing Sparta frames keep the
         windup and the recovery.
      5. `05_sky_fist` → **upper box (I)**, and the **round-win / 100 % Hype Surge** celebration.
      6. `06_hand_reach` → **collar grab (U) startup**.
    - **No combat change.** Only `anim_startup/anim_active/anim_recovery` names were remapped. Startup,
      active and recovery ticks, damage, chip, hitstun, knockback, hitbox position/size and the shared FSM
      are untouched. Because jab, kick and upper box now carry drawn contact poses, they join
      `no_strike_tell` so the arena stops painting the generic smear over them.
    - **New shared presentation hooks, all data-driven.** `BaseFighter` gained the optional roster keys
      `state_anims` (`grab`, `throw_break`, `throw_release`), `taunt_sequence` and `celebrate_anim`; a
      fighter without them keeps the old jab/hitstun/skank behaviour. `play_celebration()` shows the pose
      only in IDLE/WALK/CROUCH, so it can never hide an attack drawing; `TestArena` calls it for the round
      winner (`round_ended`) and `BaseFighter` for a Hype Surge (60 ticks).
    - **Verified headless (Godot 4.5).** All six animations registered, every drawn bottom on y 592 within
      0.75 px, every frame ≤512 px, the animation remap applied, the old timings unchanged, the
      grab/throw/taunt/celebration wiring present, and the jab/kick/upper-box smears retired. **Not**
      verified: how the drawings look in motion, whether the high kick's untouched stomach-height hitbox
      still reads against a high kick, or how the shove reads against the throw timing — those need a
      playtest.

34. **L!CKSHOT's seven 2026-11-18 poses — prepared, wired, headless-verified (2026-11-19).**

    - **Sources.** The seven uploads are the untouched originals
      `art-source/fighters/lickshot/05_left-jab_original.png` through
      `11_arms-open_celebration_original.png`, beside the first four. They are pure-white-background
      exports, not the dark studio backdrop of the 2026-11-17 set.
    - **Preparation.** `art-source/fighters/prep_lickshot_poses.py` gained a `white` keying mode: background
      is near-white that touches the frame border **or** forms a large enclosed pocket (a loop of mic
      cable seals a white hole behind the legs in three poses), while sub-1000-px enclosed highlights —
      the silver mic grille, the chain — are kept, and the cream Wallabee soles sit far below the white
      floor so they are never keyed. The four approved 2026-11-17 outputs were **not** rewritten: the new
      pass ran with `--only` and merged its entries into the existing `prep-report.json`.
    - **What each frame is wired to** (Lickshot roster entry; same y 592 floor rule and 121.75 px
      crown-to-sole authoring height as the first four):
      1. `jab` (left-hand straight jab) → **jab (J)**, retiring the placeholder strike smear.
      2. `upper_box` (heavy right-hand mic cross) → **upper box (I)** heavy strike.
      3. `guard_stance` (defensive mic and open palm) → **guard** entry, held block, blockstun and release
         (S). One drawing covers all three guard phases; the phase timing is unchanged.
      4. `hitstun_recoil` (chin snap) → **hitstun** reaction.
      5. `launched_recoil` (head-back groove / heavy recoil) → **launched** pose.
      6. `skank_point` (wide gun-finger / mic-point lean) → **taunt / Dancehall skank (T)**.
      7. `celebration` (wide-open arms, mic in the cargo pocket) → **collar grab (U)** and the **round-win /
         Hype Surge** celebration.
    - **Unchanged.** His existing idle, high kick, Sonic Clap windup and Sonic Clap impact frames stay
      byte-identical to item 27, and knockdown/KO/tumble still fall back to the mic stance.
    - **Verified headless (Godot 4.5).** All seven registered, every drawn bottom on y 592 within 0.75 px,
      every frame ≤512 px, the guard/hitstun/launch/taunt/grab/celebration wiring present, the jab and
      upper-box smears retired, and the celebration pose actually becoming the drawn animation. **Not**
      verified: the in-motion look, how one guard drawing reads across entry→hold→release, or whether the
      mic cross's untouched upper-box hitbox matches the drawing. Those need a playtest.
    - **`/docs` rebuilt from this commit** with `--headless --path godot --export-release "Web"
      ../docs/index.html` after the 13 frames were imported. `index.pck` grew from **11,726,228 B** (item 28)
      to **13,842,592 B**, `index.wasm` 38,057,390 B, `index.js` 305,185 B and `index.html` 5,449 B, so the
      playable build and the source are the same revision.

35. **Fighter #3 renamed Young Selecta → Likkle Moore, displaying as L!KKLE MOORE — implemented
    (2026-11-19).**

    - **What changed.** `FighterRoster.FIGHTERS[&"young_selecta"]["name"]` is now **`LIKKLE MOORE`**. The
      I → ! rule (item 32) renders **L!KKLE MOORE** in the title-screen roster line
      (FEEDBACK · L!CKSHOT · L!KKLE MOORE), Character & Match Setup, the HUD health-bar plate, and any
      future round/result announcement that reads `display_name`.
    - **What deliberately did not change.** The roster key stays `young_selecta`, the sprite folder stays
      `godot/assets/sprites/young-selecta/`, the source originals stay in
      `art-source/fighters/young-selecta/`, and every texture path and UID stays as it was. This is a
      display-name change only, so nothing is re-imported or re-pointed.
    - **Comments and copy.** `FighterRoster.gd`, `MatchSetup.gd`, `BaseFighter.gd`, `godot/README.md`, §2,
      §9 item 25 and Backlog B11 now say Likkle Moore / L!KKLE MOORE. Historical items (26, 28) and the
      milestone rows keep the old name where they describe what shipped at the time.
    - **The name may still evolve** — recorded with the same caveat as Lickshot.
    - **Verified headless (Godot 4.5):** P2's `display_name` is `L!KKLE MOORE` while `fighter_key` is
      `young_selecta`, and the walk-speed, +25 px reach and 82 % height checks still pass unchanged. Not
      verified: the longer name on the real HUD plate and title layout — no GPU here. One stale assertion
      was replaced while doing this: the check used to expect Feedback's jab to draw the generic strike
      smear, which item 33 retired. It now asserts the drawn jab draws **no** smear and that an attack the
      roster does not list still gets one, so the smear path stays covered without depending on CPU timing.
    - **`/docs` rebuilt from this commit** with `--headless --path godot --export-release "Web"
      ../docs/index.html`: `index.pck` **13,842,752 B**, `index.wasm` 38,057,390 B, `index.js` 305,185 B,
      `index.html` 5,449 B.

36. **Locked character & art prompt templates — folder registered (2026-11-19).**

    - **Location.** `artifacts/sound-clash/prompt-templates/README.md`; registered in §5.
    - **Contents.** One locked appearance block each for **Feedback** (bucket hat pulled over the eyes,
      dreads, red striped track jacket, brown trousers, tan Clarks Wallabees, right-hand corded silver
      mic), **L!ckshot** (brown Kangol flat cap low over the eyes, short dreads, goatee, gold tooth,
      red/yellow/green Rasta mesh string vest with no jacket, gold chain, olive cargos, tan Clarks
      Wallabees, right-hand corded silver mic) and **Likkle Moore** (10-year-old Black boy, crisp low fade,
      dark-blue rectangular glasses, patterned durag/bandana, cream school-uniform button-down shirt, navy
      trousers, crisp white sneakers, oversized blue DJ/school gadget backpack), plus the shared output
      rules: pure #FFFFFF background, flat white, **zero floor shadow** and no scenery, one full-body
      figure, no text or watermark.
    - **How it is used.** Paste the character block verbatim and append one pose line. The block is the
      consistency contract: changing an outfit word changes the fighter. Do not generate a pose that
      already has an approved drawing.
    - **Status.** Documentation only. It adds no art, approves no art and changes no pipeline: an upload
      is still a candidate until the owner reviews it and it passes keying, the 512 px cap and the y 592
      floor alignment.

37. **Core Creative Identity & Development Guidelines — permanent creative direction (2026-11-19).**

    The owner set the project's permanent creative foundation in
    `artifacts/sound-clash/SOUND_CLASH_CULTURE.md`, and it now governs every future development,
    character, animation, sound and gameplay decision. **Documentation only:** no Godot scene, script,
    resource, hitbox, timing value or `/docs/` export file was touched for this entry, no art was added or
    approved, and nothing in the document is a claim that a listed system exists.

    - **Foundation.** Authentic Jamaican sound clash culture — competing sound systems, selectors, MCs,
      exclusive dubplates, DJ tags, musical strategy, crowd participation and intense rivalry — is the base
      layer, not a skin on a generic fighter. Every fighter is their own sound system; the objective is
      outclassing and embarrassing the opposing sound through superior musical ammunition, performance,
      timing and crowd response.
    - **Generations.** Stone Love, Bodyguard, Silver Hawk, Bass Odyssey and Mighty Crown are research
      inspiration only, never an implied affiliation. Fighters represent different eras through fashion,
      swagger, movement rhythm and performance: Kangol/bucket hats, gold chains, long button-up shirts,
      Rasta mesh string vests, corduroy and olive cargo pants, Travel Fox, Clarks Wallabees, early-2000s
      streetwear and contemporary dancehall fashion.
    - **Established designs stay fixed.** Feedback, Lickshot and Likkle Moore keep their approved designs
      unless the creator explicitly approves a change — the same rule as §1's appearance, mic-hand,
      jacket-origin cable, Wallabee and one-gold-tooth requirements, and item 36's locked prompt blocks.
    - **Presentation references.** Marvel Tōkon (bold silhouettes, dimensional lighting, exaggerated
      anticipation/impact/recoil), DC team-fighting concepts (long-term 2v2/3v3 crew switching), Street
      Fighter 6 (layered stage depth and lighting) and Fatal Fury: City of the Wolves (arcade energy,
      expressive crowd reactions). These extend item 29's direction; analysing them never licenses copying
      proprietary assets (§1).
    - **[TODO] Recorded ambitions — none implemented:** echoing character DJ tags on major hits and
      counter-attacks; a "Plenty of Dubs" sub-bass dizzy stun (wobbly knees, spinning musical notes)
      unless answered by a timed parry or counter-dub ("WHEEL AND COME AGAIN!"); multicolored, varied-size
      musical-note swing trails on heavies, specials and on-beat strikes while light jabs stay clean; 2.5D
      warm rim light and brief comic-ink impact flash frames; speaker cones flexing harder as Hype rises,
      and a knocked-out fighter's stack smoking, sparking, tilting/toppling and being unplugged with a
      power-down cue while a crew member packs up (resetting cleanly between rounds); and "Lightah!"
      crowd-judge finishes with raised lighters, waving rags, airhorns and individualized crowd reactions
      instead of uniform bouncing loops. **Do not implement these yet.** Item 29's presentation-only
      boundary applies unchanged: no hitbox, damage, startup/active/recovery, guard, AI, beat-clock or
      seeded-simulation change.
    - **Team switching stays unbuilt.** The 2v2/3v3 crew idea is still item 30's architecture note; this
      entry adds no tag input, assist, bench body or simultaneous multi-fighter fight.
    - **Creator-led animation (strict workflow rule).** The owner plus Google Flow, Spriteriffic, Gemini and
      ChatGPT develop, generate, review and approve original walking animations and pose references first.
      **Freebuff must not invent or independently generate a character's initial walk.** Once frames are
      approved and uploaded, Freebuff imports them, aligns baselines (y = 592), refines transitions and
      timing, and verifies gameplay behaviour. Feedback keeps his established skanking-inspired walk,
      132 BPM rhythmic bounce, right-hand corded mic and approved identity. L!ckshot's own signature walk
      is the next creator-led animation task, approved by the creator and the AI tools before sprites are
      handed to Freebuff.
    - **Sound design is a major priority.** Original dubplate-inspired recordings, echoing character DJ
      tags, selector/MC callouts, 132 BPM dancehall/reggae riddims, sound-system sirens and power-downs,
      crowd forwards/whistles/laughter and character-specific voice expressions — strictly original,
      licensed or creator-approved recordings. No paid service and no automatic credit spend (§9 item 8);
      the existing procedural SFX and the dev 132 BPM click track are unaffected.
    - **The 10 Permanent Development Principles.** (1) Sound clash culture is the foundation; (2) epic
      fighting is the primary gameplay; (3) character designs stay consistent; (4) original animations are
      creator-led; (5) cultural authenticity informs gameplay, sound and personality; (6) existing Godot
      4.5 systems are not unnecessarily replaced; (7) major creative changes require creator approval;
      (8) new features are added incrementally and verified; (9) preserve humour, Jamaican expressions and
      competitive swagger; (10) avoid superficial stereotypes.
    - **Cultural accuracy.** Primary cultural references and the creator's lived cultural knowledge come
      first; never reduce sound clash culture to superficial stereotypes. §8's verbatim Patois rule still
      governs every line, including the DJ tags and callouts listed above.
    - **Where it lives.** The document sits under `artifacts/sound-clash/` with the rest of the design
      record and is deliberately **not** copied into `/docs/` (exported WebGL2 build only) or `/godot`
      (code and assets), per §5.

38. **L!CKSHOT's 2026-11-19 batch — 6-frame walk loop, 8-pose skank groove, 12-pose hit/launch/knockdown sheet and the C-recoil prepared, wired and headless-verified; three Patois callouts and an expanded name pool recorded (2026-11-19).**

    - **Uploads.** Four creator-approved files were moved off the repository root with `git mv`
      (byte-identical) into `art-source/fighters/lickshot/batch-2026-11-19/` and recorded in its
      `PROVENANCE.md`: the 2.97 s / 89-frame walk video (stored as `15_bossy-walk_original.mov`, uploaded
      as `lickshot_bossy_walk_phone.mov`), the 2 × 4 lean-back / skank sheet
      (`12_skank-leanback-sheet_original.jpeg`, uploaded as `IMG_6636.jpeg`), the 3 × 4 hitstun / airborne /
      knockdown sheet (`13_hitstun-launch-knockdown-sheet_original.jpeg`, uploaded as `IMG_6643.jpeg`) and the
      single C-recoil pose (`14_c-recoil-launch_original.jpeg`, uploaded as `IMG_6644.jpeg`). Each upload is
      byte-identical to what the owner posted; only the path and the descriptive filename changed. The root
      carries no upload left over from this batch.
    - **Preparation.** `art-source/fighters/prep_lickshot_poses.py --batch 2026-11-19` (measurements in
      `art-source/fighters/lickshot/prep-report-2026-11-19.json`) keys the white background including the
      pocket sealed inside the mic-cable loop, protects the thin black cord, the silver grille and the cream
      Wallabee soles, and crops each drawing as its own connected blob — a straight grid cut chopped the
      poses because the sheet rows touch. Every animation group is then composed onto **one shared canvas**
      (sole row and stance centre aligned, group downscaled once to the **512 px** cap), because
      `FighterRoster` stores one offset/scale per animation name; that is what keeps a sequence from bobbing
      or sinking frame to frame. Measured sole spread inside every group: **0 px**.
    - **Floor rule.** Every frame's drawn alpha bottom lands on world **y 592**
      (`BaseFighter.REACTION_FLOOR_Y`), the same 8 px above the y 600 origin the earlier poses use. The 0.5 px
      feather is re-cut at the sole line, because Godot's `used_rect` counts any non-zero alpha and the
      feather tail would have set a sole two pixels low (it did: 592.7–592.9 before the fix).
    - **Art-scale calibration.** The standalone C-recoil is drawn ~2.7× larger than a sheet pose. The mic
      grille — the only rigid prop in every drawing — calibrates it onto the sheet scale (measured ratio
      **2.682**, `art_scale_match` in the report), so the C-recoil reads at the same body size as the
      airborne poses beside it.
    - **Wiring (presentation only; no combat value changed).** `walk` = the 6 stride frames drawn from the
      walk video (10 fps, looping — the recycled idle walk is retired); `skank` = the 8-pose lean-back
      groove (the T taunt, 7 fps over the 68-tick taunt); `hitstun` = the sheet's 3 standing recoils; `launched` =
      C-recoil + row-1 pose 4 + the first airborne pose; `tumble` = the 4 airborne poses; `knockdown` = the
      seated → sprawled pair; `ko` = the two face-down frames. `FighterRoster.build_frames()` gained optional
      `anim_fps` / `anim_loop` tables (defaults unchanged, so every single-frame pose behaves exactly as
      before) and the knockdown/KO hold their last drawn frame. The three replaced single poses
      (`skank_point.png`, `hitstun_recoil.png`, `launched_recoil.png`) stay in the repo but are no longer
      referenced; idle, jab, upper box, Sonic Clap windup/impact, high kick, guard and celebration are
      untouched.
    - **Walk upload — wired with a source-crop caveat.** The clip is a phone-framed close-up: the hat crown
      is cut by the top edge in all 89 frames and **every frame clips one boot** at a side edge. Six of the
      video's own drawings are sampled evenly across the clip (one per step, never an invented in-between),
      each pick nudged by at most one frame towards the less-clipped drawing, then keyed, capped and
      floor-aligned into `godot/assets/sprites/lickshot/walk/` with `review/walk-strip.png`. The phone crop
      also leaves a chopped boot piece floating beside the fighter once the 1 px stalk that tied it to the
      body is lost in the downscale; `compose_group()` now drops detached specks under 2 000 px so no stray
      fragment ships. All six frames land on y 592 in the headless check. **Superseded later the same day by
      the full-body sheet in item 39** — the crown and one boot were missing from the drawings themselves, and
      no processing could restore pixels the phone never framed.
    - **Patois callouts (§8).** `WHOLE-AWN-DEH!` (Record Static Parry, throw break), `PLAYAH NEX TUNE!`
      (100 % Hype Surge, round win) and `POPPYSHOW!` (taunt, punish hit) are wired through one rotating pool
      in `TestArena.CALLOUTS`: the new line leads its trigger and the lines that already played there
      (`BIG TUNE!`, `WHEEL AND COME AGAIN!`, `YUH TOO BOD MINE!!`) rotate back in. `receive_strike()` now
      records a `punish` flag (the strike interrupted an attack or a taunt) so the punish callout has a real
      trigger. Every line keeps its English gloss in its own field; no spelling was normalised.
    - **Future roster name pool (§2).** POPPY SHOW, SUGAR KANE and JUNE PLUM join FL!NG STONE, RUM PUNCH and
      SKY JU!CE. Sugar Kane and June Plum are **female fighter name candidates**. Still working names with no
      slot assigned and no design implied — do not build a fighter from a name.
    - **One check made deterministic.** `StrikeTell` now carries its `source` fighter, so the headless
      smear check asks whether **P1's own** drawn jab spawned a smear instead of whether *any* smear is
      alive — the CPU (Likkle Moore) draws real smears, and that made the old form flip depending on when
      the AI attacked. Two consecutive runs now both pass.
    - **Checks actually run** — Godot **4.5.stable.official (876b29033)** headless, Web templates installed
      locally (never committed): `--import`, then `--script res://tools/headless_roster_check.gd` →
      **99 assertions, `ALL CHECKS PASSED`, exit 0**, including per-frame floor checks on all 28 sequence
      frames, the 512 px cap, the full frame counts (6/8/3/3/4/2/2), the walk's 10 fps loop, the taunt rate
      and loop flags, the retired single poses, the six-name pool and each new callout's text and rotation.
      The Web export was rebuilt (`docs/`).
    - **Not verified.** No GPU or display here: nothing was watched running, so the groove's feel, the
      frame-to-frame continuity at gameplay size and the punch of the new callout timing are unjudged. The
      frames are **UNAPPROVED** art pending the owner's review; the C-recoil scale match is arithmetic from a
      prop measurement, not an eye check. The walk loop is wired from the drawings the upload contains, so
      the missing crown and boot edge are visible in motion until a full-body re-export arrives.
    - **Next.** Owner review of the four review strips; device playtest of the walk loop, the taunt groove,
      the hit responses and the callout rotation. The walk re-upload arrived the same day — see item 39.

39. **L!CKSHOT's clean 4-pose walk sheet — the clipped phone-crop stride retired, re-sliced, floor-locked and wired at 9 fps (2026-11-19).**

    - **Upload.** `IMG_6654.jpeg` (1792 × 2390, pure `#FFFFFF`, 2 rows × 2 poses, full Kangol cap crowns,
      complete Clarks Wallabee toes and generous margin on all four sides) was uploaded by Garfield to the
      root of `stage/sound-clash-sand` in commit `db85686`. It was moved off the root to
      `art-source/fighters/lickshot/batch-2026-11-19/16_walk-sheet-clean_original.png`, stored as PNG
      (lossless decode of the JPEG; no pixel retouching), and `PROVENANCE.md` records the mapping. The
      3 s phone video `15_bossy-walk_original.mov` stays archived as provenance for the superseded walk and
      is no longer referenced by the roster.
    - **Preparation.** `prep_lickshot_poses.py --batch 2026-11-19 walk` slices the sheet in the owner's order
      (top-left → top-right → bottom-left → bottom-right) by **connected drawing**, not a straight 2 × 2 crop: the
      top row's boots pass below the vertical midpoint and neighbouring drawing boxes overlap, so a quadrant cut
      chopped a Wallabee. Pure white is keyed with the same threshold as the other 2026-11-19 sheets, keeping the
      black cord loop, silver mic grille and cream soles. The four drawings are composed onto **one 454 × 512
      shared canvas** with every sole on row 510 — measured spread **[510, 510], 0 px vertical bobbing** — then
      capped at 512 px. Frames: `godot/assets/sprites/lickshot/walk/01..04.png`; review strip
      `batch-2026-11-19/review/walk-strip.png`; measurements in `prep-report-2026-11-19.json`
      (`anim_scale 0.23873`, `anim_offset [-5.2, -281.0]`, `anim_source_max 512`).
    - **Scale correction (same day).** The first pass derived `anim_scale` from the **median** crown-to-sole of
      the four poses (485 px). Two of those are leaning pass poses, so the upright stride frames rendered about
      **4 % taller than idle**. The walk is now calibrated on the tallest standing frame (510 px, giving
      **0.23873**, offset **-281.0**), matching idle's 507 px reference. A new headless assertion measures
      crown-to-sole with the prep script's crown rule (a thin motion arc cannot be mistaken for the hat) and
      requires walk and idle to agree within 0.5 px: **150.68 vs 150.97 px**. A labelled 2× review loop with
      idle beside the stride is at `batch-2026-11-19/review/walk-loop-preview.gif`.
    - **Wiring (presentation only).** `walk` = those four frames at **9 fps, looping**; `anim_scale`,
      `anim_offset` and `anim_source_max` refreshed from the report, so the single shared offset holds the whole
      stride on world y 592. `walk/05.png` and `walk/06.png` plus their `.import` sidecars are removed. Every other
      L!ckshot pose and sequence, and every combat timing, hitbox, damage value and FSM rule, is untouched.
    - **Checks actually run** — Godot **4.5.stable.official (876b29033)** headless, Web single-thread templates
      installed locally (never committed): `--import`, then `--script res://tools/headless_roster_check.gd` →
      **101 assertions, `ALL CHECKS PASSED`, exit 0**, including the walk frame count (4), the 9 fps loop, the
      explicit **0.00 px** sole-bob measurement across all four frames and the walk-vs-idle height match;
      `--export-release "Web" ../docs/index.html` rebuilt `docs/` (pck 16.0 MB).
    - **Not verified.** No display or GPU in this environment: the stride was not watched in motion and the art
      remains **UNAPPROVED**. Owner review of `review/walk-strip.png` and an on-device playtest are still required.

40. **Both walks retimed with 3rd Strike-inspired uneven frame durations — zero art, speed or hitbox change (2026-11-19).**

    - **Data and engine path.** `FighterRoster` now carries an optional `anim_frame_duration` table per fighter.
      Godot's durations are **relative**: `absolute = duration / (animation fps × playing_speed)`, so the tuned
      base rates stay in charge (L!ckshot **9 fps**, Feedback **4.4 fps**). Godot **4.5** exposes
      `SpriteFrames.get_frame_duration()` but **not** `set_frame_duration()`, so
      `FighterRoster.apply_frame_durations()` rebuilds each retimed animation from its own textures with
      `add_frame(texture, duration)` — animation speed and loop mode persist — and calls the setter directly if
      a newer engine provides it. Only `walk` is retimed.
    - **L!ckshot — Coiled Veteran Strut.** `walk` 01..04 = **[0.8, 1.4, 0.8, 1.4]**: the foot-plant frames snap
      at 0.8× and the passing/coil frames hold at 1.4×, so he lingers in the selector dip before each Clarks
      shoe plants. This supersedes the even 9 fps cadence while keeping the 9 fps base rate.
    - **Feedback — Upbeat Dancehall Skank Bounce.** `walk` 01..04 (`01_contact_a`, `02_pass_a`, `03_contact_b`,
      `04_pass_b`) = **[1.3, 0.75, 1.3, 0.75]**: the grounded plant / skank dip holds at 1.3× and the mid-step
      transfer snaps at 0.75×, for a weighted 132 BPM bounce instead of an even treadmill. The 4.4 fps base
      rate is unchanged.
    - **Isolation.** Presentation data only: no PNG, `anim_scale` or `anim_offset` changed; walk speeds remain
      Feedback **220** / L!ckshot **205** px/s; every hitbox, damage value, attack timing and non-walk animation
      is untouched. Feedback's `SpriteFrames` live in `BaseFighter.tscn`, so
      `BaseFighter.apply_fighter_profile()` duplicates that resource per instance before writing durations and
      never mutates the packed scene resource; L!ckshot's built frames are already per-instance.
    - **Checks actually run.** Godot **4.5.stable.official (876b29033)** headless,
      `--script res://tools/headless_roster_check.gd` → **104 assertions, `ALL CHECKS PASSED`, exit 0**, including
      both exact duration tables, unchanged 9 / 4.4 fps base rates and 205 / 220 walk speeds, the 0 px sole bob
      and the walk-height match (**150.68 vs 150.97 px, Δ0.29**). `--export-release "Web" ../docs/index.html`
      rebuilt `docs/`; `review/walk-loop-preview.gif` was re-rendered with the 0.8×/1.4× timing.
    - **Not verified.** No display or GPU: the new bounce and strut were not watched in-engine. Owner judgement
      of the rhythm and an on-device playtest are pending; the art remains **UNAPPROVED**.

41. **2.5D arcade presentation overhaul — rim light, directional sand shadows, stage depth, impact
    juice and camera (2026-11-20).**

    Owner brief: the high-res sprites still read as flat 2D cut-outs pasted over a backdrop. This pass
    locks them into the stage's light **without changing any sprite art, PNG proportion, y = 592 floor
    alignment, or combat hitbox/timing**. Every system below is presentation-only: nothing in it is read
    by the FSM, the hit registry, damage, knockback, the beat clock or the seeded simulation.

    - **Fighter rim light** — `godot/scripts/stages/fighter_rim_light.gdshader`, a CanvasItem shader on
      the `Sprite` in `BaseFighter.tscn`, so all three roster fighters inherit it from the shared scene.
      Directional rim from the sprite's own alpha gradient: nine clamped texture taps, one pass, no
      screen/depth reads, no includes, no unbounded loops — WebGL2 / GL Compatibility safe on Intel
      Chromebooks. **Sunset** wraps golden-amber; **Night** blends cyan on one side into magenta on the
      other inside the same pass. A warm sand **bounce** tint rides the lower legs and Clarks, and
      `hit_flash` is the dynamic white/gold impact uniform the existing `flash_impact()` drives.
      `BaseFighter.set_rim_light()` pushes the palette; the `sprite_facing` uniform cancels the sprite
      mirror so the rim stays on the stage's light side when a fighter turns.
    - **Directional sand shadows** — `GroundShadow` is now a sheared ellipse stack, not a squashed
      circle: the far edge drags out along the sand away from the light (`shadow_lean()` ≈1.28 px per px
      of half-height at the Sunset 1.95× stretch, negative at Night), thinner with a low sun
      (`density` 0.85 Sunset / 0.72 Night / 1.0 Afternoon), still scaling smoothly through jumps and
      launches. Geometry rebuilds only when the light changes; the per-frame path stays a transform
      write. Fighter shadows remain on the **y 600** origin line and every drawn sole on **y 592**.
    - **Kicked-up sand** — `BaseFighter._puff()` gained a `push_x` direction bias and a hard 16-particle
      ceiling. Walking steps, jump takeoff, jump landing, heavy-strike foot plants (K/L/I), throws,
      skids, knockdowns and speaker-stack slams throw sand away from the plant instead of straight up.
    - **Layered stage depth** — `LightBeams` (z 4, additive, 3 cones × 6 stacked quads) sweeps down from
      the Sunset sky / Night trusses across the speaker stacks and fighters; `HeatHaze` (z −5) draws 11
      drifting shimmer streaks plus a 16-particle soft golden-mote emitter. Both are primitives and CPU
      particles: no shader, no screen reads.
    - **Foreground clash crowd** — `ForegroundCrowd` (z 8: in front of the fighters at 0, behind
      `BirdHazard` 20 and `ImpactFrame` 30) draws a darkened, out-of-focus band of heads, raised hands,
      waving rags and flickering lighters along the bottom screen edge, pinned to the camera's visible
      rect at any zoom so it reads as standing inside a packed yard.
    - **Impact juice** — heavy hit-stop is now **4 frames** on the jab and **6** on `strong`, `tump` and
      `upper_box`, inside the owner's 4–6 frame request. A counter-hit is detected before the strike
      mutates state (`BaseFighter.is_counterable()` → `result["counter"]`) and keeps the 6-frame freeze,
      paying its extra weight in a 1.4× shake, a micro-zoom and the comic frame. `NoteTrail` arcs
      varied-size multicoloured ♩ ♪ ♫/♬ notes along heavy and on-beat strikes (light jabs stay clean);
      `ImpactFrame` draws three frames of black-and-gold comic ink with a gold star burst. Both are
      capped (3 trails, 1 frame) and both are primitives — no texture or font atlas.
    - **Camera** — the framing zoom now eases instead of snapping (`CAMERA_ZOOM_SMOOTH`), still zooming
      in as fighters close and out as bodies are thrown apart, plus `_zoom_punch_burst()` on counters and
      on the 100 % Hype Surge, where `TestHud`'s banner already reads **FORWARD! / PULL UP!**
      (item 10, §8); the subtitle keeps rotating the approved Patois pool from item 38.
    - **Phase palette** — `TestArena.TIME_PHASES` gained `rim_a` / `rim_b` / `rim_strength` / `light_uv` /
      `bounce` / `shadow_density` / `beam` / `haze` / `fg`. `set_time_of_day()` cross-fades all of them
      with `_vis_tween` alongside the existing sky, floodlight and crowd tween, so a round change reads
      as one lighting change rather than five.
    - **Chromebook budget** — every emitter is ≤16 particles and the whole scene is 64 (two fighters +
      heat motes + the existing wind motes), asserted headlessly. No multi-pass post-processing, no
      `SCREEN_TEXTURE`, no threads, no new textures beyond one generated 32×32 radial gradient.
    - **Deliberately unchanged** — no sprite PNG, import cap, scale, offset, `y = 592`
      (`REACTION_FLOOR_Y`) or `y = 600` floor line, hitbox position/size, startup/active/recovery,
      damage, hitstun, knockback, guard, AI, beat window, round flow or roster data.
    - **Verified headless (Godot 4.5.stable, 876b29033):** `tools/headless_roster_check.gd` now prints
      **155** checks and ends `ALL CHECKS PASSED`. The shader is genuinely compiled: headless
      `Shader.get_shader_uniform_list()` returns 11 uniforms, and a syntax error returns 0 (verified by
      deliberately breaking a probe shader). See the verification section at the end of §9.
    - **Not verified — no render happened.** This environment has no GPU or display, so the actual rim
      colour, shadow softness, beam density, foreground silhouettes, note shapes and impact frames have
      **not been seen**. They need a look at `docs/index.html` on the target Chromebook.

42. **3D cel-shaded fighter presentation — the two uploaded models, the Node3D 2.5D plane and the ink/toon pass (2026-11-21).**

    Branch `feature/3d-cel-shaded`, created from `stage/sound-clash-sand` at `3f13116` (the
    `f5eb926` 2.5D presentation pass plus its two asset-upload commits). The stage branch and
    its 2D build are untouched. **Presentation only:** the authoritative fight still runs in
    the 2D `CharacterBody2D` fighters, so every hitbox, hurtbox, attack timing, damage value,
    input buffer, beat window, round timer and Patois callout below is unchanged.

    **Upload inspection.** The two files at the repository root were opened in Godot 4.5:

    | Upload | Bytes | Format | Mesh | Rig | Clip | Texture |
    | --- | --- | --- | --- | --- | --- | --- |
    | `Fighting Idle (1).fbx` | 4,788,128 | Kaydara FBX Binary | **40,000 tris** / 26,215 verts | Mixamo, **25 bones** | `mixamo_com`, 3.30 s, 21 tracks | embedded 4096² atlas |
    | `c534c936-46ff-4878-8dc5-e96053704264 (2).zip` → `output.fbx` | 16,760,749 (4,142,476 FBX) | FBX Binary | **40,000 tris** / 26,215 verts | **none** | **none** | 4096² albedo JPEG + 4096² roughness PNG |

    Both files are the **same Feedback mesh** — identical triangle/vertex count, AABB and
    material name. One export keeps the Mixamo rig and its single idle clip; the other is a
    static bake. There is no second distinct character and no Walk/Attack/Block/Hit/Knockdown
    clip in this upload. **Do not describe them as two different fighters in owner-facing copy.**

    **Files and paths.** Moved byte-identically into `godot/assets/models/fighters/` and removed
    from the repository root (root is spotless again):
    - `feedback_fighting_idle_rigged.fbx` — SHA-256 `c590259b…e273d2c6`
    - `lickshot_placeholder_static.fbx` — SHA-256 `8ea6acb8…ca606322` (archived reference only;
      no fighter slot loads it)
    - `feedback_fitted_jacket_albedo.jpg` — SHA-256 `c4cb0ff4…30c1cb7c`
    - roughness PNG kept as provenance only at
      `artifacts/sound-clash/art-source/models/feedback_upload_roughness.png`.
    Full inventory, import contract and checksums: `godot/assets/models/fighters/MODELS.md`.
    `fbx/embedded_image_handling=0` for both; the shared albedo imports at 2048² with mipmaps
    (`process/size_limit=2048`, `detect_3d/compress_to=0`) to stay inside Chromebook/iPhone
    WebGL2 texture memory. Godot's extracted `*_0.png` images are not committed.

    **Cel shading.** `godot/assets/shaders/toon_cel.gdshader` is a spatial material with
    `diffuse_toon, specular_toon` banding, a rim term and the hit-flash uniform;
    `toon_outline.gdshader` is the inverted-hull `cull_front` `next_pass`, expanded in clip
    space so the ink edge is a constant ~2 px at any camera distance or model scale. Both are
    single-pass, unshaded/forward, with no screen/depth reads, no includes and no unbounded
    loops — WebGL2 / GL Compatibility safe. `FighterModel3D.gd` builds one `ShaderMaterial` per
    model, assigns the outline as `next_pass`, and measures the model's own skeleton/AABB to
    normalise it to **1.55 m** (Feedback, feet at world y 0), independent of the FBX's authored
    centimetre-ish unit scale. Directional rim + the Scene's 3D lights do the lighting; the
    material is not baked flat.

    **Facing.** Undeformed rest bones put Mixamo's left hand on +X and the face on +Z, so the
    model yaw is `facing × 90°` about Y; a fighter facing right shows its +X side, and the
    turn is a rigid yaw (no art mirroring, preserving §9 item 2).

    **State wiring.** The rigged upload plays its baked `mixamo_com` idle clip as the base, and
    `FighterModel3D._animate_rig()` layers the fight states additively on the skeleton after the
    AnimationPlayer has written the frame (process priority 100): walk leg/arm swing, guard
    arms, attack wind-up/lunge/recoil, spine and head hit recoil, crouch, taunt arm and
    celebration. `_animate_pose()` adds the whole-body procedural layer for both uploads:
    Dancehall bob, forward/back lean, strike lunge, hit-recoil, jump/crouch squash, tumble spin
    and a knockdown/KO fall about the feet. This is the clean procedural fallback the brief asked
    for while per-state Mixamo tracks are pending; the combat timing is not driven by it.
    The procedural layer is retained for any future rig that arrives without state clips; the
    current Feedback rig uses it together with the additive skeletal stances.

    **Default mirror showcase (2026-11-21).** `MatchSetup.DEFAULT_P1` and `DEFAULT_P2` are both
    `feedback`, so the untouched title screen boots **FEEDBACK vs FEEDBACK** on the rigged model.
    `Arena3D._apply_mirror_variants()` checks that both fighter keys match and then calls
    `FighterModel3D.set_mirror_variant(true)` on P2 only: a cool jacket tint
    `Color(0.80, 0.90, 1.10)`, `hue_shift` 0.030 and a gold rim `Color(1.0, 0.70, 0.26)`, against
    P1's warm cream rim `Color(1.0, 0.88, 0.62)`. P1 keeps the owner's neutral material; a
    non-mirror opponent is never tinted. Presentation only.

    **Lickshot is a billboard again (2026-11-21).** The static second upload is no longer
    assigned to him: `MODEL_SOURCES` has no `lickshot` entry, so `Arena3D._make_fighter()` falls
    through to `FighterBillboard3D`, which mirrors his approved `AnimatedSprite2D` frames onto a
    camera-facing `Sprite3D` at **1.57 m**. `lickshot_placeholder_static.fbx` stays archived in
    `assets/models/fighters/` for reference and must not be assigned to a fighter. Replace it
    with his own rigged upload when it arrives; no combat or billboard code changes.
    **Superseded 2026-11-22 by item 49:** L!ckshot now renders from the uploaded `lickshot.fbx`
    as a `FighterModel3D`; the billboard remains only as the fallback for a missing upload.

    **L!kkle Moore fallback.** He has no 3D upload, so `FighterBillboard3D.gd` mirrors his
    current approved `AnimatedSprite2D` frame onto a camera-facing `Sprite3D` on the 3D plane,
    normalised to his 82 % relative height (1.27 m). His shared FSM, y 592 art and +25 px reach
    are untouched.
    **Superseded 2026-11-22 by item 49:** he now renders from `likkle_moore.fbx` as a
    `FighterModel3D` at the same 82 % height; the 2D art stays as the fallback.

    **Combat preservation.** `BaseFighter.set_3d_presentation(true)` hides only `Sprite`,
    `Shadow` and `Dust`; the body, hurtbox, hitbox, collision shapes and every numeric table stay
    alive. `TestArena.presentation_3d` (default true) installs the 3D layer; setting it false
    restores the previous 2D drawing path without a code change.

    **Verified headless.** `tools/headless_roster_check.gd` now prints **210** checks and ends
    `ALL CHECKS PASSED` (200 before the mirror pass), including: the default **FEEDBACK vs
    FEEDBACK** arena with both sides on the **40,000**-triangle **25-bone** rig, both baked idle
    clips playing, only P2 carrying the cool/gold mirror accent with a distinct rim, Lickshot on
    the `Sprite3D` billboard at 1.57 m with no `FighterModel3D` proxy, the archived static FBX
    still present but unassigned, Feedback's 1.55 m height and feet offset, the outline
    `next_pass`, the toon and outline shaders **compiling** (uniform lists non-empty) and being
    WebGL2-safe, the 2D stage/sprites hidden, both hitboxes alive, and the 55–65 % camera framing
    (measured **60.3 %**). No GPU/display exists here, so the actual rendered cel bands, ink
    weight, silhouette, mirror tints and model identity have **not been seen**.

43. **3D Sound Clash yard, real lights, camera and music-note impact bursts (2026-11-21).**

    `godot/scripts/stages/Arena3D.gd` is a `Node3D` presentation layer added by `TestArena`. It
    maps the fighting plane as **140 px = 1 m**, world y 0 = the 2D floor line (y 600), world x 0
    = stage centre (x 640); fighters stay on z 0 and only inherit the 2D x/y, so movement remains
    classic 2.5D and collisions never enter 3D.

    - **Yard geometry** — real perspective sand floor, damp-sand discs, a deep sky-gradient
      backdrop, a low horizon band, a metal crowd barrier, two **3D speaker stacks** (plinth,
      three cabinets each, Rasta stripe insets, 16 subwoofer/tweeter/horn cones, a sub-bass
      chimney), a truss with four fixtures, and 26 low-poly crowd figures with unsynchronised
      sway. No wooden crates and no 2D circles.
    - **Lighting** — a real `DirectionalLight3D` sun (shadow-casting, 2-split), two overhead
      `SpotLight3D` pools on the fighters, a warm `OmniLight3D` rim behind them, a cool camera
      fill, depth fog, and a visible additive light pool on the sand. **Afternoon** is a bright
      high sun with the spots resting (sun 1.35 / spot 0.35); **Sunset** drops the sun warm and
      low (spot 0.70, orange sky, sun disc low on the right); **Night** kills the sun (0.12) and
      carries the yard on the spot rig (2.60, cool white/cyan rim, thick fog, no sun disc). The
      arena's existing `set_time_of_day()` drives `Arena3D.apply_phase()` and cross-fades every
      value; this is scene light, not a full-screen tint. The 2D phase nodes remain alive but
      hidden so the older checks and the fallback still work.
    - **Contact shadows** — a soft `contact_shadow.gdshader` quad under each fighter, following
      x/z, shrinking and fading with jump height. It is not a real-time shadow map, so it stays
      cheap on Intel Chromebooks.
    - **Camera** — a steady `Camera3D` (fov 30, 4.8 m, height 1.0) that follows the fighters'
      midpoint horizontally, clamped to the yard. **60.3 %** screen height at neutral play,
      inside the requested 55–65 %. Heavy counters/knockdowns/KOs call `hit_kick()` for a brief
      zoom-in (fov −3.2°) plus decaying shake; the combat hit-stop itself is untouched.
    - **Music-note bursts** — `MusicNoteBurst.gd` replaces generic hit sparks with real 3D
      geometry: eighth notes, sixteenth notes and a stylised treble clef generated as `ArrayMesh`
      triangles in Rasta green/yellow/red, plus an expanding `TorusMesh` bass shockwave ring on
      significant hits. No font glyph or texture atlas, so no missing-glyph risk in the Web
      build. Capped at **4** simultaneous bursts (oldest recycled); each self-frees in 0.72 s.
      Sparks, smears and the old 2D `NoteTrail` route into this system while the 3D layer is on.
    - **Speaker reaction** — `pulse_speakers()` is called on every 132 BPM beat, on heavy
      contacts, tags, throws, K.O.s and round starts; the cones punch out along their local
      depth and settle.
    - **Verified headless** — the `Camera3D` is current, framing 55–65 %, both stacks
      expose 16 cones and the first cone moves >1.0× on a pulse, fog is on, the three lighting
      phases produce the expected sun/spot energies and sky/fog values, `set_time_of_day(2)`
      drives the 3D rig, and note bursts cap at 4 with generated glyph geometry. **No render
      happened:** the actual cel banding, ink weight, speaker stack silhouette, shadow softness,
      note shapes and camera feel have not been viewed on screen.

44. **Event-driven Sound Clash audio engine — tape-delay DJ tags, priorities and crowd layers (2026-11-21).**

    `godot/scripts/audio/SoundClashAudio.gd` is an autoload (`SoundClash`) plus
    `godot/assets/audio/default_bus_layout.tres` and the `[audio]` project setting. No mandatory
    pull-up and no combo gate: *any* strike that lands significant damage, knockback, stun or a
    knockdown triggers the attacker's DJ tag, including a single jab (damage 8). Blocked hits and
    parries do not.
    - **Round-start sting** — a dedicated `Stinger` slot, **6.00 s**, started on
      `RoundController.round_started` (the 1.8 s announce). "Step up!" call + accelerating snare
      roll through the announce, then a single guitar stab and sub drop at **1.8 s = FIGHT!**,
      then a clean tail to 6.0 s. Player control still opens on the RoundController's own clock;
      the audio never gates input.
    - **Native tape-delay chain** — buses `Master / Music / SFX / Crowd / DJTag / Selector /
      Stinger`. `DJTag` carries `AudioEffectDelay` (dry 0.55, taps 265 ms / 530 ms, feedback
      300 ms at −9.5 dB with a 3.6 kHz feedback low-pass) → `AudioEffectLowPassFilter` (4.2 kHz)
      → `AudioEffectReverb` (0.62 room, 0.32 wet, 28 ms pre-delay). Tags play **dry** into that
      bus, so one call cascades under the crowd instead of stacking dry clips. `Selector` has its
      own short echo. The layout is a real `.tres` and the runtime `_ensure_buses()` guard is
      idempotent, so a stripped project still builds the chain.
    - **Priority / anti-overlap** — three tag voices, per-fighter cooldown **1.1 s**, global tag
      cooldown **0.45 s**, selector 3.2 s, horn 4 s. Equal-or-lower priority is rejected while a
      tag is ringing; K.O. (priority 4) force-preempts. `SoundClashAudio.trigger_tag()` is the
      public path used by the arena and the headless checks, so tests cannot bypass the rules.
    - **Crowd intensity** — three looping layers (murmur → cheers → eruption) driven by a 0–1
      level that decays at 0.055/s and reaches **true silence** below 0.01. Tags, heavies,
      knockdowns, throws, parries, Hype Surge and K.O. raise it; the tag also ducks Music
      (−8 dB at full duck) and Crowd (−4 dB) so the selector sits on top instead of mud.
    - **Placeholders, clearly labelled** — the repository still has no approved recordings, so
      every slot synthesises a deterministic 22.05 kHz mono placeholder in memory (voice-like
      formant calls, snare roll, guitar chord, horn, crowd noise). No research clip, sample pack
      or copyrighted recording is loaded from `artifacts/` or the web. `placeholders/` is empty
      by design; `production/` documents the exact override filenames and buses. Placeholders
      prove timing/routing/mixing only and are **not owner-approved sound design**.
    - **Verified headless** — buses and the three effect classes present in order, sting length
      **6.00 s** with its FIGHT marker equal to `RoundController.announce_seconds`, a single
      significant hit firing one tag and the cooldown rejecting the repeat (1 fired / 1
      rejected), equal-priority anti-overlap dropping a duplicate, the answer passing once clear,
      a landed throw firing its own `tag_played` event, crowd level rising from silence, and K.O.
      outranking a ringing tag (horn + selector). The arena listens for `tag_played` and punches
      the 3D cones on the tag itself, not only on the contact that caused it; the old procedural
      airhorn is no longer layered under the engine's horn.
      **Not heard:** headless has no audio device, so the actual cascade, mix balance, crowd
      layers and sting sync have not been listened to on the target device.

45. **New owner Patois callouts — TEK WEH HIM MIC! and TUMP OUT HIM TEET! (2026-11-21).**

    Added verbatim to `TestArena.CALLOUTS` and §8, with separate English glosses:
    - `TEK WEH HIM MIC!` = "Take away his microphone!" — `&"stun"`, fired when a fighter enters
      `KNOCKDOWN` and on a heavy stunned contact.
    - `TUMP OUT HIM TEET!` = "Knock out his teeth!" — `&"heavy"`, fired on an unblocked
      `upper_box` / `tump` contact or a counter-hit.
    Both ride the existing subtitle pill and its cooldown, so a burst cannot stack banners. They
    do not change damage, hitstun or any combat value. Headless checks cover the exact spellings,
    the trigger wiring and the separate glosses.

46. **Backlog recorded, not implemented: B13 Toronto Selector Party & Jukebox, B14 World Clash tour, B15 Panicking Promoter & crowd shout-outs (2026-11-21).**

    Recorded in the backlog below and in `artifacts/sound-clash/SOUND_CLASH_CULTURE.md` as
    **[TODO] — record only, do not implement yet**. No title-menu mode, jukebox, ladder,
    commentator or shout-out system was built in this branch.

47. **FEEDBACK vs FEEDBACK 3D showcase is the default; Lickshot's static clone retired (2026-11-21).**

    Owner request: make the mirror match the default 3D showcase and stop presenting the static
    Feedback bake as Lickshot.
    - `godot/scripts/MatchSetup.gd` now exposes `DEFAULT_P1` / `DEFAULT_P2`, both `&"feedback"`,
      and the title screen already renders those values, so P1 **FEEDBACK** vs P2 **FEEDBACK**
      is what a fresh boot shows with no selection changes.
    - Both slots load `feedback_fighting_idle_rigged.fbx` through `MODEL_SOURCES`; the arena
      verifies both proxies have the 25-bone skeleton and 40,000 triangles.
    - `FighterModel3D.set_mirror_variant(true)` is applied to **P2 only** when both fighter keys
      match. It swaps the material tint to `Color(0.80, 0.90, 1.10)`, raises `hue_shift` to
      0.030 and changes the rim to gold `Color(1.0, 0.70, 0.26)`; P1 stays on the owner's
      neutral tint and cream `Color(1.0, 0.88, 0.62)` rim. No shader/material value enters the
      combat simulation; `BaseFighter` is untouched by the variant.
    - `lickshot_placeholder_static.fbx` is **archived**: the `lickshot` entry is gone from
      `MODEL_SOURCES`, so `Arena3D._make_fighter()` selects `FighterBillboard3D` and mirrors his
      approved 2D frames at 1.57 m. The FBX remains in `assets/models/fighters/` for reference
      and must not be assigned to a fighter again.
    - Headless: **210 PASS / 0 FAIL**, `ALL CHECKS PASSED`. New checks cover the default
      FEEDBACK vs FEEDBACK arena, both rigs and their bones/triangles, P1-vs-P2 mirror accent and
      gold rim, both baked idles playing, Lickshot's billboard texture/height, the absence of a
      `FighterModel3D` proxy for him, and the archived-but-unassigned static file.
    - `/docs/index.html` rebuilt: `index.pck` **24,183,692 B** (24,181,004 B before this pass),
      `index.wasm` 38,057,390 B, `index.js` 305,185 B, `index.html` 5,449 B.
    - **Not verified:** no GPU/display, so the rendered mirror tints, gold rim, billboard art
      alignment and the two-model mirror framing have not been seen on screen. The static bake
      stays in the asset tree only to preserve provenance; it is not part of any match.


48. **Menu / victory beat bed — the owner's three production beats, with active rounds kept music-free (2026-11-21).**

    Three creator-owned reggae hip-hop uploads were moved off the repository root and wired to a
    new `MusicBed` bus through the `MusicBed` autoload. The fight itself is deliberately
    **music-free** so the 6 s round sting, tape-delay DJ tags, selector, horn and crowd layers
    are never muddied.
    - **Files** — `godot/assets/audio/production/beats/`:
      | Slot | Clean file | Original upload | Decoded length |
      | --- | --- | --- | --- |
      | Beat 1 | `beat_01.mp3` | `Buck Shots (2) wonder productions .mp3` | **23.38 s** |
      | Beat 2 | `beat_02.mp3` | `Easy Rider.mp3` | **262.84 s (4:22.8)** |
      | Beat 3 | `beat_03.mp3` | `Lonely Gyal wonder productions.mp3` | **90.04 s** |
      A fourth upload, `Wonder Production.mp3`, has no song title and the same 90.04 s duration
      as Beat 3 but a different audio payload. It is preserved (not deleted) at
      `artifacts/sound-clash/audio-source/beats/Wonder Production (untitled upload,
      same duration as beat_03).mp3` and is **not** in rotation. The owner can promote it if it is a distinct mix.
      Full provenance and policy: `production/beats/README.md`.
    - **Bus** — `MusicBed` added to `default_bus_layout.tres` (−4 dB, → Master). `Music` remains
      the 132 BPM metronome click. The bed is a separate autoload (`scripts/audio/MusicBed.gd`)
      so it survives scene changes, loops each MP3, and fades between screens.
    - **Title / Character Select** — `TitleScreen._ready()` and `_enter_setup()` call
      `MusicBed.play_title()`; the active beat fades in over 0.8 s at −7 dB. `_enter_setup()` also
      restarts the bed on the first gesture so browser autoplay unlock cannot swallow it. The
      setup screen prints `BEAT n — TITLE · M TO CYCLE`.
    - **Match start** — `TitleScreen._start()` calls `MusicBed.stop_for_fight()` before the scene
      change, and `TestArena._ready()` calls it again, so the bed fades to −60 dB and stops during
      the 1.8 s announce. It stays off through FIGHT!, every round and the final blow.
    - **Victory** — the final-round K.O. hook in `TestArena._on_round_ended()` calls
      `MusicBed.play_victory()` immediately (rotation advances Beat 1 → 2 → 3 → 1), and
      `rounds.match_ended` guarantees it without advancing twice. The winner poses out at −4 dB.
    - **M key** — on Title/Character Select and the post-KO/victory screen, M cycles
      Beat 1 → Beat 2 → Beat 3 → Off → Beat 1 for auditioning. During a fight M keeps its old
      meaning (global mute) and never starts the bed.
    - **Verified headless** — **231 PASS / 0 FAIL**, `ALL CHECKS PASSED` (210 before this pass).
      New checks confirm all three files load and loop, decoded lengths (23.38 / 262.84 / 90.04 s),
      the `MusicBed` bus and autoload, Title/Select starting Beat 1, the full M cycle on Title and
      on the post-KO screen, stop-to-silence on match start, MusicBed still silent at
      `RoundController.Phase.FIGHTING`, M acting as mute during the fight, the final K.O. advancing
      to Beat 2, and the victory screen not advancing twice.
    - **`/docs` rebuilt** with `--headless --path godot --export-release "Web" ../docs/index.html`:
      `index.pck` **30,243,396 B** (24,183,692 B before the beats), `index.wasm` 38,057,390 B,
      `index.js` 305,185 B, `index.html` 5,449 B. Export log errors are the known non-fatal
      fontconfig warnings only.
    - **Not heard:** this environment has no audio device, so the actual mix, fade feel, loop
      points and browser/iPhone playback have not been listened to. The bed is intentionally
      absent from combat; if it is ever heard mid-round, that is a regression.


49. **Three uploaded 3D fighters — Feedback v2, L!ckshot and L!kkle Moore playable in the cel-shaded arena (2026-11-22).**

    Owner request on `feature/3d-cel-shaded`: inspect, organise and wire the three new `.fbx`
    uploads that landed at the branch root, replacing L!ckshot's and L!kkle Moore's `Sprite3D`
    billboards with real geometry, and export Mixamo-ready copies. **Implemented and checked
    headlessly; the rendered look is not verified (no GPU/display).**
    - **Files** — the three uploads were moved to `godot/assets/models/fighters/` as
      `feedback_v2.fbx`, `lickshot.fbx` and `likkle_moore.fbx` and removed from the repository
      root. Full inventory, import contract and checksums: `assets/models/fighters/MODELS.md`.
      | File | Mesh | Rig | Face | Embedded albedo |
      | --- | --- | --- | --- | --- |
      | `feedback_v2.fbx` | **29,025 tris** / 23,612 verts | none (static) | +Z | 1024² PNG **RGBA** |
      | `lickshot.fbx` | **270,074 tris** / 151,028 verts → **28,000** after item 50 | none (static) | +X | 1024² PNG RGB |
      | `likkle_moore.fbx` | **246,654 tris** / 139,168 verts → **28,000** after item 50 | none (static) | +X | 1024² PNG RGB |
    - **Texture fix / WebP audit** — every embedded `Video/Content` blob is a standard PNG
      (`\x89PNG`), 8-bit 1024 × 1024, **no WebP/RIFF data**; the earlier WebP concern does not
      apply to this set. The albedos were extracted to `feedback_v2_albedo.png`,
      `lickshot_albedo.png`, `likkle_moore_albedo.png`, alpha-normalised to **RGBA8**, and
      imported lossless with mipmaps and `detect_3d/compress_to=0`, so Godot keeps standard RGBA
      instead of a VRAM-compressed texture. The FBXs import with
      `fbx/embedded_image_handling=0` so the PCK does not carry a second copy of each atlas.
    - **Wiring** — `FighterModel3D.MODEL_SOURCES` maps `feedback`, `lickshot` and `young_selecta`
      (L!kkle Moore's stable roster key) to the three files; `Arena3D._make_fighter()` therefore
      builds a `FighterModel3D` for every slot, and `FighterBillboard3D` is only a missing-upload
      fallback now. Heights are 1.55 m / 1.58 m / **1.27 m** (82 % kid proportion). Yaw offsets
      put each authored face on the fighting axis (Feedback +Z; the Tripo exports +X).
    - **Static-rig limit** — the uploads contain no skeleton, skin or Mixamo clip, so all fight
      motion is the existing whole-body procedural layer: idle bob, walk lean, strike lunge,
      forward/back tilt, hit recoil, crouch squash, throw spin and the knockdown/KO tip. The
      additive skeletal layer is retained for a future rigged upload but idles out.
    - **Normalisation bug fixed** — the GLB→FBX bakes carry a ×1000 root `Lcl Scaling` with
      `UnitScaleFactor 0.1`. `_normalize()` now measures the AABB **through the node transform
      chain**, not the raw mesh AABB, then scales to the authored height and seats the lowest
      bound on world y 0. The raw-AABB path would have scaled these models 1000× too large.
    - **Cel presentation** — every surface gets the Spatial Toon shader plus the inverted-hull
      ink `next_pass` and directional rim band. In a mirror match P2 keeps the cool jacket tint
      (`0.80, 0.90, 1.10`), 0.030 hue shift and gold rim (`1.0, 0.70, 0.26`); P1 keeps white and
      the warm cream rim. Presentation only; no combat value changes.
    - **Mixamo-ready copies** — `models-for-mixamo/` (repository root, outside the game build)
      holds `feedback_mixamo_ready.fbx`, `lickshot_mixamo_ready.fbx` and
      `likkle_moore_mixamo_ready.fbx`. Geometry, UVs and the embedded 1024² PNG atlas are
      byte-identical to the uploads; only the root `Lcl Scaling` and `UnitScaleFactor` were
      rewritten, so the adults open at **180 cm** and the kid at **128 cm** (1 unit = 1 cm).
      README there records the procedure and checksums.
    - **Verified headless** — **256 PASS / 0 FAIL**, `ALL CHECKS PASSED` (231 before this pass).
      New checks cover each model/albedo existing on disk, all three loading as cel-shaded
      `FighterModel3D` nodes with the expected triangle counts, 1024² albedos, Feedback's albedo
      decoding as `FORMAT_RGBA8`, both heights/feet offsets, the ink `next_pass`, the procedural
      lunge following facing and the knockdown tipping the mesh, L!ckshot/L!kkle Moore no longer
      being billboards, and the archived placeholder still present but unassigned.
    - **`/docs` rebuilt** with `--headless --path godot --export-release "Web" ../docs/index.html`:
      `index.pck` **55,143,080 B** (30,243,396 B before these models), `index.wasm` 38,057,390 B,
      `index.js` 305,185 B, `index.html` 5,449 B. Export log has only the known non-fatal
      fontconfig noise; FBX import logs non-fatal ufbx `Bad UTF-8 string` warnings.
    - **Not verified** — no GPU/display here, so the cel bands, ink weight, rim, on-screen texture
      orientation, mirror tint and actual frame rate have not been seen. The 270k/247k-triangle
      meshes are wired exactly as uploaded; Godot's generated LODs are enabled, but a real
      Chromebook frame-time measurement is still required before treating them as shipping-safe.


50. **Three tournament-ready movesets, signature 3D motion and 28k meshes (2026-11-22).**

    Owner request on `feature/3d-cel-shaded` at `f98244b`: give Feedback, L!ckshot and L!kkle Moore
    complete, distinct movesets with readable 3D differentiation, decimate the two large uploads to
    ~28k triangles, assert it headlessly, rebuild `/docs`, document and push. **Implemented,
    headlessly verified; rendered 3D and device frame rate are not verified (no GPU/display).**

    - **Feedback keeps 100 % of his combat data.** `FighterRoster` has no `moves` entry for him, so
      `jab 4/3/9`, `strong 9/4/18`, `tump 12/4/12`, `upper_box 8/4/16`, every damage, knockback and
      hitbox value, hitstop and grab timing are unchanged. His differentiation is presentation:
      J open-palm lunge, I rising launch with lift/pitch and Rasta note burst, K bass surge with a
      1.75× speaker-cone punch and note trail, L high Clarks kick with 0.20 m lift and 0.40 rad
      twist, U collar lunge, T lean-back groove, S gold-rim/vinyl parry.
    - **L!ckshot's own numbers** (`FighterRoster.moves`): J mic snap `3/3/7`, 7 dmg, 96×34 box;
      I heavy cross `14/4/20`, 18 dmg, 124×58 box, 380 px knockback, 6-tick hitstop and heavy
      camera shake; K Sonic Clap `11/3/22` plus a travelling **ProjectileWave** — 16 dmg, 4 chip,
      24 stun, 560 px/s for 1.35 s, 78×110; L advancing knee `10/3/16`, 14 dmg, 96×84, 900 px/s
      advance (~190 px through active + recovery). Throw: hold 14, recovery 16, 16 dmg, launch
      540 px/s, big sand burst + the existing tape-delay DJ tag. T builds 12 Hype and always fires
      a Patois callout.
    - **L!kkle Moore's own numbers**: J `3/3/6`, 7 dmg, 109×32 (keeps the +25 px reach);
      I home-run swing `13/5/20`, 18 dmg, **150×78** box, 340 px knockback, note trail; K dictionary
      `12/3/20` plus a short **ProjectileWave** — 17 dmg, 5 chip, **30 stun**, 470 px/s for 0.52 s;
      L sweep `10/3/14`, 11 dmg, 124×38 low box, `low_profile` (crouch hurtbox 79 px) and
      `knockdown`, 500 px/s advance. Throw: hold 9, recovery 8, 10 dmg. T builds 10 Hype and always
      calls out. A counter-hit with I or K routes to **TEK WEH HIM MIC!** instead of the generic
      heavy line.
    - **3D differentiation** — `FighterModel3D.MOVE_STYLES` gives each fighter a startup coil and
      contact drive per attack (lean, forward lunge, lift, depth pitch, yaw twist, squash). The
      static uploads still have no skeleton, so this remains whole-body procedural motion; no
      hitbox, hurtbox or timing reads it. `GRAB` now lunges forward, and the three taunts differ:
      Feedback leans back, L!ckshot drops into a deeper selector lean with a slow shoulder turn,
      the kid bounces with 0.42 rad footwork twist.
    - **Signature effects** — `BaseFighter` emits `attack_became_active` and `projectile_spawned`;
      `TestArena` stages per-move flourishes through `Arena3D`: a spinning gold-rimmed dubplate or
      school dictionary, CPUParticles3D sand bursts, Rasta note trails, cone punches and a
      black-vinyl/gold parry disc. Projectiles live in the `projectiles` group and are cleared at
      round start/end. `ProjectileWave` is authoritative combat: it tests the live hurtbox and
      calls the shared `receive_strike`, so guard/parry/damage/KO rules stay in one place.
    - **Decimation to 28,000 triangles** — `godot/tools/decimate_fbx.py` parses the FBX, sends
      per-corner UVs through pymeshlab's texture-preserving quadric collapse, then rewrites only
      the `Geometry` children of the original node tree. L!ckshot: 270,074 → **28,000 tris /
      20,797 verts / 3,003,222 B**. L!kkle Moore: 246,654 → **28,000 tris / 20,825 verts /
      2,888,610 B**. Boundary locking was disabled because it plateaued at ~31.8k; the embedded
      1024² PNG is byte-identical (1,418,402 B / 1,299,084 B), the root ×1000 scale is untouched,
      and Godot still measures 1.58 m / 1.27 m. The `models-for-mixamo/` copies were regenerated
      from the decimated files at 180 cm / 128 cm with `UnitScaleFactor 1.0`.
    - **Verified headless** — **276 PASS / 0 FAIL**, `ALL CHECKS PASSED` (256 before this pass).
      New assertions: twelve unique move signatures; Feedback's original timings; L!ckshot's
      fast jab, heavy cross and advancing knee; the 150 px home-run box; the low sweep's live
      crouched hurtbox (top 521, height 79) whiffing a standing jab; dubplate/dictionary specs;
      every model under **35,000** tris (29,025 / 28,000 / 28,000); two signature moves per fighter
      producing different 3D pivots; the dubplate spawning both a combat wave and its 3D proxy and
      landing 100 → 84 hp through `receive_strike`; and accelerated kid throw timing.
    - **`/docs` rebuilt** with `--headless --path godot --export-release "Web" ../docs/index.html`:
      `index.pck` **38,626,932 B** (55,143,080 B before decimation), `index.wasm` 38,057,390 B,
      `index.js` 305,185 B, `index.html` 5,449 B. Only the known fontconfig/ufbx warnings.
    - **Not verified** — no GPU/display/audio here, so the actual 3D move silhouettes, disc/book
      props, sand bursts, gold parry rim, cel look and the **60 FPS on Chromebook / iPhone Safari**
      target have not been seen or measured. The triangle budget and the headless hit logic are
      verified; Safari playback still needs a real-device check.
    - **Files changed** — `godot/scripts/BaseFighter.gd`, `godot/scripts/fighters/
      FighterRoster.gd`, `FighterModel3D.gd`, new `ProjectileWave.gd`, `godot/scripts/TestArena.gd`,
      `godot/scripts/stages/Arena3D.gd`, new `godot/tools/decimate_fbx.py`,
      `godot/tools/headless_roster_check.gd`, both decimated FBXs, `models-for-mixamo/`,
      `MODELS.md`, `docs/`, `AGENTS.md` and `godot/AGENTS.md`.


51. **Active 3D DJs and a staggered, zone-loyal silhouette crowd (2026-11-22).**

    Owner request on `feature/3d-cel-shaded` at `0a5eac1`: give the arena an active 3D DJ booth
    between the mid-ground speaker stacks, replace the placeholder crowd with 16–24 varied
    dark-silhouette spectators carrying flags, lighters and airhorns, wire both to the combat
    events on staggered, side-loyal clocks, keep the whole addition under **15,000 triangles**, and
    leave the existing audio engine completely untouched — no crowd voice audio was added, and the
    custom Patois voice clips remain the owner's later upload. **Implemented, headlessly verified;
    the rendered look and the 60 FPS target are not verified (no GPU/display).**

    - **DJ booth and rig (`DJBooth3D`)** — a 2.5 m deck with plinth, cabinet, Rasta-striped front
      panel, two turntables (platter, spinning vinyl + gold label, tonearm), a centre mixer with
      three channel faders, a sliding crossfader and four knobs, booth monitors, and a small gantry
      sign. It stands at world `(0, 0, -3.2)` — centred between the ±2.55 m speaker stacks and
      behind the barrier — in the bay both crowd banks leave open.
    - **Two rim-lit DJs** work it: bucket-hat selector and headwrapped/dreadlocked partner, each a
      hips/torso/head/shoulder rig with a chain detail and forward `reach` so the hands sit over the
      deck instead of behind the cabinet. Acting states: **neutral** (beat nod + skank), **fader**
      (right hand riding the channel faders), **point** (arm out at the side that just connected on
      a heavy hit), **airhorn** (horn lifted on a knockdown, K.O. or DJ tag) and **celebrate**
      (both arms up, records spinning faster). They nod on every 132 BPM downbeat, because
      `Arena3D.beat_pulse()` is called from the existing `_on_beat`.
    - **Silhouette crowd (`CrowdController3D`)** — the 26-capsule placeholder bank is gone. **20**
      spectators (inside the requested 16–24) stand in **two loyalty banks of 10** across three
      rows, each with a varied height (1.55–1.90 m), build, yaw, hat / headwrap / locks / cap /
      beanie, and an articulated waist-plus-torso, head and two two-bone arms with hands. Props:
      **3 waving Jamaican flags** (green / gold / black cloth, whipping harder when excited),
      **6 raised lighters** whose warm flame quads flicker and spark up on heavy hits and Hype
      moments, and **2 airhorn operators** at the inner edge of each bank beside the speaker stacks.
    - **Staggered, zone reactions** — `Arena3D.notify_combat_event(kind, side)` fans one cue to the
      booth and the crowd. Every spectator's delay is its row base (0.12 s per row back) plus
      0.028 s per metre out along the bank plus a seeded jitter, so ringside answers first and the
      ripple reaches the back rows last; nobody moves on the impact frame itself. The scoring bank
      erupts (jump, arms overhead, flags up) while the rival bank throws both hands on its head in
      disbelief; DJ tags, Hype surges and a 0–0 tie lift both banks. Knockdowns, K.O.s and DJ tags
      put the airhorns up. **HIT_LANDED / HEAVY_HIT / KNOCKDOWN / KO / VICTORY** are the cues, sent
      from the handlers `TestArena` already had (`_on_strike_resolved`, the knockdown state change,
      `_on_fighter_died`, `_on_round_ended`), plus `_on_tag_played` and `_on_hype_surge`.
    - **Cost, not a look claim** — one shared `silhouette_rim.gdshader` `ShaderMaterial` per layer
      (a WebGL2-safe single pass, no screen/depth reads), shared primitive meshes cached per size,
      and **13,644 triangles measured from the built meshes** (crowd 11,520 / booth 2,124) against
      the 15,000 budget. `Arena3D.atmosphere_triangles()` reports the real number; the shader's rim
      colour is pushed from the same afternoon/sunset/night palette as the fighters.
    - **Presentation only** — the cues never write to `BaseFighter`, and the headless suite asserts
      health and fighter state are byte-identical before and after a K.O. cue. No audio node,
      bus, synthesised cue or crowd-voice slot was added or changed.
    - **Verified headless** — **302 PASS / 0 FAIL**, `ALL CHECKS PASSED` (276 before this pass).
      The 26 new checks boot the real arena and assert: two DJs, the booth's centred/behind-barrier
      placement, two vinyl turntables + mixer + three faders, the shader compiling (6 uniforms) and
      passing the WebGL2 static lint, 20 spectators in 10/10 banks, 3 flags / 6 lighters / 2 airhorn
      operators, the old capsule nodes being gone, front-row-only reaction at 0.14 s with the back
      rows still neutral, all 20 answering within a beat, P1's bank cheering while P2's 10 are in
      disbelief, lighters lit, a DJ pointing, faders and records still moving, the knockdown/K.O./
      tag airhorn and celebration states, a Hype surge lighting every lighter, untouched health and
      state, the 13,644-triangle budget and the night rim palette.
    - **`/docs` rebuilt** with `--headless --path godot --export-release "Web" ../docs/index.html`:
      `index.pck` **38,664,500 B** (38,626,932 B before this pass), `index.wasm` 38,057,390 B,
      `index.js` 305,185 B, `index.html` 5,449 B. Only the known non-fatal fontconfig noise.
    - **Not verified** — no GPU, display or audio device here, so the crowd and DJ silhouettes, the
      rim, the flag cloth and lighter flames, the stagger's *feel*, booth framing behind the
      fighters and 60 FPS on a Chromebook / iPhone Safari have not been seen or measured. The
      counts, states, stagger order, palette values and triangle cost are verified; the look is not.
    - **Files added** — `godot/scripts/stages/CrowdController3D.gd`, `DJBooth3D.gd`,
      `godot/assets/shaders/silhouette_rim.gdshader`.
    - **Files changed** — `godot/scripts/stages/Arena3D.gd` (booth/crowd construction, event API,
      beat pulse, triangle budget, palette push), `godot/scripts/TestArena.gd` (six cue call sites,
      `_corner_of`), `godot/tools/headless_roster_check.gd`, `AGENTS.md` and `godot/AGENTS.md`;
      plus the rebuilt `docs/` export.


52. **Owner's 31-entry Jamaican Patwa collection wired across the game; menu/victory beats audited (2026-11-22).**

    Owner request on `feature/3d-cel-shaded` at `c7e408c`: confirm the three uploaded reggae
    hip-hop beats are wired for **Title / Character Select and post-KO victory only** (never during
    a round), give **M** a visible audition cycle on both screens, and embed the full 31-entry
    Patwa proverbs & expressions collection in `TestArena.gd` with V-key English glosses and a
    match-intro wisdom banner. **Implemented, headlessly verified; no audio device and no GPU here,
    so nothing was heard or seen.**

    - **Beat inventory (exact production filenames).** The three owner uploads already live in
      `godot/assets/audio/production/beats/`; no file was re-encoded, renamed or moved by this pass.

      | Slot | Production file | Original upload name | Decoded duration | MD5 |
      | --- | --- | --- | --- | --- |
      | Beat 1 | `beat_01.mp3` | `Buck Shots (2) wonder productions .mp3` | 23.38 s | `084e4f13d7ea61a6bc8c2460bff6bd49` |
      | Beat 2 | `beat_02.mp3` | `Easy Rider.mp3` | 262.84 s | `adfbb2b753955b1baee896cc85ed0359` |
      | Beat 3 | `beat_03.mp3` | `Lonely Gyal wonder productions.mp3` | 90.04 s | `b9a4575dc472d9c902b70f38d4534b9f` |

      The fourth upload, `Wonder Production (untitled upload, same duration as beat_03).mp3`, stays
      archived under `artifacts/sound-clash/audio-source/beats/` (MD5
      `3d5b7956a312407d0056b80defc02fcb`, 90.04 s, different payload from Beat 3); it is not in the
      playlist. Rotation is **Beat 1 → Beat 2 → Beat 3 → Beat 1** across matches.
    - **Title / Select** — `TitleScreen._ready()` calls `MusicBed.play_title()`; the bed fades out in
      `_start()` before `MatchSetup.start_match()`, so the 6 s round sting ("Step up!" → stab on
      FIGHT!) takes over with no music under it. **M** on the splash or the select screen cycles
      Beat 1 → Beat 2 → Beat 3 → Off and flashes `MUSIC · BEAT n — TITLE · M TO CYCLE` in the
      top-right corner for 2.2 s; the select screen also keeps its persistent footer line.
    - **Active rounds** — `MusicBed` is off from FIGHT! through the final blow. **M** during a fight
      remains the existing Master-bus mute toggle and cannot start a beat.
    - **Post-KO / victory** — the final-round K.O. celebration calls `MusicBed.play_victory()`,
      advancing to the next beat and fading it in under the pose; `match_ended` does not advance a
      second time. **M** on the post-KO screen cycles the audition and flashes the same corner label
      (`MUSIC · BEAT n — TITLE · M TO CYCLE`).
    - **31-entry collection** — `PATWA_COLLECTION` holds all 31 phrases; `CALLOUT_GLOSSES` is the
      single gloss field (the Patwa spelling is never folded into it). The 22 in-match lines fill
      `heavy`, `counter`, `stun`, `parry`, `throw_break`, `taunt`, `hype`, `round_win` and
      `wash_belly`; the 9 traditional proverbs fill `PROVERB_BANNER`. `WASH-BELLY` is reserved for
      L!kkle Moore through `_impact_callout()`. The match-intro banner shows one proverb per match
      under `YARD WISDOM`, Patwa always readable, English gloss only while subtitles are on.
      Full table, glosses, wiring map and the I → ! rule note: **§8**.
    - **Verified headless** — **314 PASS / 0 FAIL**, `ALL CHECKS PASSED` (302 before this pass).
      The 12 new checks assert: all three production beats load at their decoded durations
      (23.38 / 262.84 / 90.04 s) and loop; the title screen starts Beat 1 and M's corner label; the
      post-KO bed advances Beat 1 → 2 → 3 across matches; MusicBed stays silent through FIGHTING
      and M stays mute there; the final K.O. celebration starts Beat 2 and the post-KO M cycle
      shows its label; all 31 Patwa entries are unique, resolve to a `(Translation: …)` gloss and
      are wired to a pool or the banner; WASH-BELLY and the counter/heavy routing are
      character/contact correct; the intro banner rotates two different proverbs and V-off hides
      only the English subtitle.
    - **`/docs` rebuilt** with `godot --headless --path godot --export-release "Web"
      ../docs/index.html` (Godot 4.5.stable): `index.pck` **38,674,548 B** (38,664,500 B before),
      `index.wasm` 38,057,390 B, `index.js` 305,185 B, `index.html` 5,449 B. Only the environment's
      known non-fatal fontconfig warnings.
    - **Not verified** — there is no audio device, GPU or display in this sandbox. The songs' actual
      sound, the fades and loop seams, the M-key label's on-screen placement, the banner's fit over
      the 3D yard, and Web/iPhone autoplay are unverified by ear or eye. The 31 phrases were checked
      as data (spelling, gloss, trigger), not as voice performances.
    - **Files changed** — `godot/scripts/TestArena.gd`, `godot/scripts/ui/TestHud.gd`,
      `godot/scripts/ui/TitleScreen.gd`, `godot/tools/headless_roster_check.gd`, `AGENTS.md`,
      `godot/AGENTS.md`, `artifacts/sound-clash/SOUND_CLASH_CULTURE.md` and the rebuilt `docs/`
      export. `godot/scripts/audio/MusicBed.gd` and the three beat files were already in place and
      were not re-encoded.

53. **Four owner playtest fixes: music bleed into Match 2+, real sound-system stacks, arcade type,
    clean human-rig slots (2026-11-23).**

    Owner live-playtested `c74faaf` on `feature/3d-cel-shaded` and reported four high-priority
    presentation / audio problems. **Implemented and headlessly verified; not seen or heard** — the
    sandbox has no GPU, display or audio device.

    - **1. MusicBed can no longer bleed into Match 2+ (critical).** A rematch restarts inside
      `TestArena.tscn` after `RoundController.Phase.MATCH_OVER`, so `_ready()` never re-ran and the
      victory beat started on the previous match's result kept playing under the next match.
      `MusicBed.stop()` is now a new hard cut (kills the fade tween, stops the stream, forces
      −60 dB); `TestArena._on_round_started()` calls it **before** `SoundClash.play_round_start()`,
      and that hook fires for Match 1, Match 2, Match 3 and every rematch / replayed round.
      `_ready()` also hard-stops instead of fading, and `stop_for_fight()` keeps only a 0.15 s fade
      for screen changes. Round start also clears `_match_over` / `_victory_music_started`, so **M**
      returns to the mute toggle and the booth/crowd reset via `Arena3D.reset_atmosphere()`.
    - **2. Authentic Jamaican sound-system stacks.** `Arena3D._build_sound_stack()` replaces the old
      three plain boxes per side with, bottom to top: a plinth; **two stacked double-18" sub bins**
      with a recessed baffle, two 18" drivers in metal surrounds and **metallic protective corner
      brackets**; a mid/bass cabinet with two 15" drivers and a reflex port; a **radial horn tweeter
      box**; and a **rack-mount amp/EQ** with a glowing face, EQ knobs and two channels of
      green → yellow → red **VU LEDs** whose lit count follows the arena's audio-peak cue
      (`_pulse`) on hits, tags and surges. Rasta trim: a woven band across the cabinet seam plus a
      green/gold flag on each horn box. Measured **40 corner brackets**, **40 VU LEDs** (4 lit at
      rest, 40 at a peak), 4 sub bins, 2 racks.
    - **3. Arcade cabinet typography.** `TestHud._text()` now draws every label with a three-step
      extruded drop shadow, a thick black ink outline (`maxi(3, size × 0.24)`), a one-pixel gold rim
      under the face and the crisp face on top. Round / K.O. / rematch banners, `FORWARD!`, the
      `YARD WISDOM` card, fighter names, the round clock and the Patwa callout pill all use gold /
      Rasta accent faces with a **scale-pop entrance** (`POP_GAIN` 0.34 over `POP_SECONDS` 0.26,
      stamped when the banner text changes, when a callout or proverb is shown, and when a Hype
      surge starts). Banners carry a three-block green/gold/red strip along their top edge.
    - **4. Clean human-rig slots — no capsule mannequins.** The capsule/cylinder DJ and spectator
      bodies are gone. Every crowd member and DJ is now a `StageSilhouette`: one camera-facing quad
      (two triangles) wearing a mask painted at start-up by `SilhouetteArt` (signed-distance
      strokes → body coverage + dilated rim channel) through `silhouette_mask.gdshader`. Masks carry
      the bucket hat / headwrap / locks, the neutral skank, arms up, hands-on-head disbelief, the hip
      hop, the fader hand, the point, the horn and the celebration. **`CharacterModelSlots`** adds
      the drop-in slots `godot/assets/models/dj/` and `godot/assets/models/crowd/`: any `.fbx`,
      `.glb` or `.gltf` is instanced at build time, fitted to the slot's height from its own bounds,
      feet on the floor line, first animation started, and the silhouette for that slot is hidden.
      With no files delivered the silhouettes stay on screen (`using_fallback()` is true), so the
      build never depends on missing art. Both folders carry a README with the contract.
    - **Verified headless** — **332 PASS / 0 FAIL**, `ALL CHECKS PASSED` (314 before this pass). New
      coverage: the victory bed is hard-stopped with `-60 dB` before a round start;
      2 stacks / 4 double-18 sub bins / 2 racks / 40 corner brackets; the VU meters climb from 4 to
      40 lit LEDs; 20 + 2 silhouettes with 0 legacy mannequin meshes; the two model-slot folders
      exist and the fallback is active; 20 cached masks/materials; the pop constants and the ink
      outline are present. The existing 302 checks still pass, including the crowd stagger, zone
      loyalty, lighter/flame, horn and palette assertions.
    - **Measured cost** — the new atmosphere budget reads **1,400 triangles (crowd 520 / booth 880)**, down from 13,644, because the 22 articulated rigs became 22 quads. The speaker stacks are yard
      geometry outside `atmosphere_triangles()` and were not added to that budget.
    - **`/docs` rebuilt** with `godot --headless --path godot --export-release "Web"
      ../docs/index.html`: `index.pck` **38,693,836 B**, `index.wasm` 38,057,390 B, `index.js`
      305,185 B, `index.html` 5,449 B. Only the environment's known non-fatal fontconfig warnings.
    - **Not verified — no GPU, display or audio device.** Nothing was seen or heard: the new stack
      proportions, the VU meters ticking, the silhouette art itself (procedurally painted, never
      rendered here), the rim strength through the three lighting phases, the pop timing as an
      audience feels it, and whether a Chromebook / iPhone Safari holds 60 FPS. The music fix is
      verified as state (off, stopped, −60 dB), not by ear. The `.fbx` slots are verified as an
      empty-folder contract; no real Mixamo character has been dropped in or loaded yet.
    - **Files** — added `godot/assets/shaders/silhouette_mask.gdshader`,
      `godot/scripts/stages/{SilhouetteArt,StageSilhouette,CharacterModelSlots}.gd`,
      `godot/assets/models/dj/README.md`, `godot/assets/models/crowd/README.md`; removed
      `godot/assets/shaders/silhouette_rim.gdshader`; edited `godot/scripts/stages/Arena3D.gd`,
      `CrowdController3D.gd`, `DJBooth3D.gd`, `godot/scripts/audio/MusicBed.gd`,
      `godot/scripts/TestArena.gd`, `godot/scripts/ui/TestHud.gd`,
      `godot/tools/headless_roster_check.gd`, `AGENTS.md`, `godot/AGENTS.md` and the rebuilt `docs/`
      export. The audio engine, the beat clock and every combat value are untouched; no crowd voice
      audio was added (still [TODO] until the custom Patois clips arrive).


### Approved Backlog / Roadmap — master list (2026-11-16)

Recorded at build `ad27516` (`stage/sound-clash-sand`); §9 items 1–19 above are the decisions that
produced that build. **Everything below is [TODO] — none of it is implemented**, and this section is
documentation only: no code was changed for it — with the single exception of **B4**, implemented
later under decisions item 21. The order is the owner's sprint order followed by the
agent's recommendations, not a delivery promise; each item records its scope and the evidence that
would close it so a later session can pick one up without re-deciding the design. Re-read §2 before
scheduling any of it against the April 21, 2027 target, and §8 before writing any new Patois copy.

#### Owner items — approved in planning (2026-11-16)

**[DONE 2026-11-16] B1. Arcade title screen and match setup (`TitleScreen.tscn`).** Closed by
the 2026-11-16 roster/title build — see “Playable roster #2/#3 and the arcade title screen” at
the end of §9 for the files, the headless evidence and the part left open (a real 1P/2P mode
line belongs with B2’s bindings; the shipped setup picks the AI style instead).
- Bungee **Shade** start screen: `SOUND CLASH BRAWL —` over `PRESS START / CLICK TO CLASH`, then a mode
  select (**1P vs AI** / **Local 2P**), an AI-style picker for the four `SparringController` modes that
  **Y** already cycles in the workshop arena, and the Patois Subtitle on/off toggle that
  `TestHud.toggle_subtitles()` (**V**) already exposes.
- Owner-visible requirement: the title scene boots before `TestArena.tscn`, the three choices live in
  one small autoload/resource, and the arena reads them instead of hard-coding P2 as the Workshop
  Dummy. Esc returns to the title without losing the selection.
- Exit evidence: title → mode select → arena carrying the chosen mode, AI style and subtitle flag;
  keyboard-only navigation; headless boot of both scenes.

**[TODO] B2. Controller support and local 2P bindings.**
- Standard Xbox/PlayStation gamepad mappings (`InputEventJoypadButton` / `InputEventJoypadMotion`) for
  every action the FSM already uses: move, jump, crouch, guard, jab, BOX, tump, upper box, grab, taunt.
- A second keyboard layout (Arrow keys + Numpad) so two players share one Chromebook, P1 keeping
  WASD/`JKLI` and P2 on Arrows/Numpad, with no key claimed by both layouts.
- Owner-visible requirement: the same `p1_*` / `p2_*` action names, device handling kept out of
  `BaseFighter`, hot-plug/reconnect tolerated, and the stick deadzone plus axis signs written down.
- Exit evidence: headless check that every action resolves on both layouts and for a synthetic pad
  event; then a real 2P check on the Chromebook.

**[TODO] B3. Pause and move-list overlay (Esc / H).**
- **Esc** pauses (freezing the fixed-step simulation *and* the beat clock without eating buffered
  inputs); **H** opens the move list without pausing.
- The overlay lists the full set — Jab, BOX, Sparta Kick (`tump`), Upper Box, Mic Defence / Static
  Parry, Grab / Speaker Throw, Skank Taunt — with the 132 BPM on-beat rules and the Crowd Hype Surge
  rules, in Chakra Petch with Bungee headers.
- Owner-visible requirement: read-only, no combat input accepted while open, and no phantom on-beat
  judgement or Hyped damage while the clock is frozen.
- Exit evidence: headless check of the freeze/resume tick budget, a beat-clock rebase after resume,
  and that a pause during startup/active windows resumes into the same state.

**B4. Visual on-beat hit sparks — implemented (2026-11-16).** See decisions item 21.
- Distinct contact bursts: white/gold for a normal contact, vibrant Jamaican green/gold for a contact
  whose **input** was judged on-beat (§9 item 1 — contact quality is judged separately from the beat).
- Owner-visible requirement: built on the existing `ParrySpark` / `_add_spark()` path inside the
  Chromebook caps from §9 item 17 (4 sparks, 16 particles) — no per-hit allocation and no new texture
  group; the burst must stay readable with the sound muted (**M**).
- Exit evidence: headless check that an on-beat contact emits the green/gold variant and an off-beat
  contact the white/gold one, with the live spark count still capped at 4.

**[TODO] B5. Branch consolidation (`stage/sound-clash-sand` → `main`).**
- Merge only after the Chromebook playtest sign-off, not before.
- Owner-visible requirement: history preserved (no squash-rewrite of the sand branch), the TypeScript
  prototype untouched, `/docs` still rebuildable, and the import/headless/export checks re-run on the
  merged tree; record the merge commit in §9.

#### Agent recommendations — additions from this sprint's build work (2026-11-16)

**B6. Round timer and time-out rules — implemented (2026-11-16).** Owner decision: **60 seconds** of
live FIGHTING per round (not the prototype's 90 s, so clashes stay intense and rounds cycle). See
decisions item 20. `RoundController.clock` starts at `round_seconds` each round and drains only in
`Phase.FIGHTING`; on zero `_finish_round_on_time()` gives the round to the higher remaining health under
a `TIME!` banner, and an exact HP tie calls `_replay_round()` — `WHEEL AND COME AGAIN!`, no pip, the
same round number and lighting, clock back to 60. The HUD draws it top-centre between the health bars
(Bungee digits, Chakra Petch `ROUND n` caption, red under 10 s). [TODO] The `TIME!` wording, the
red-under-10 s styling and the 0.05–2.4 s transition timings are agent defaults.

**B7. Fighter push-separation — implemented (2026-11-16).** `TestArena` enforces a shared **64 px**
minimum horizontal gap after both bodies have moved each physics tick: `_physics_process` queues a
deferred `_separate_fighters()` because the arena is the parent node and would otherwise run before the
fighters. The correction splits evenly and lets the speaker-stack walls absorb what one body cannot
take, so a cornered pair still opens a full gap without pushing anyone through a stack. Separation is
skipped while either body is `GRABBED`, `THROWN`, `KNOCKDOWN` or `KO`, and while either body is
airborne — jumps over an opponent, throws, spinbacks and knockdowns pass through cleanly. Positions are
corrected, speeds are not, so walking into an opponent slides you apart instead of stopping dead.
[TODO] 64 px is an agent default; it needs checking against the 96 px grab range and the 60 px body on
the real machine.

**B8. Procedural arcade SFX — implemented (2026-11-16).** `godot/scripts/audio/SfxPlayer.gd` (autoload
`Sfx`) synthesises every cue at start-up with `AudioStreamGenerator`: four voices, 22.05 kHz mono, 0.35 s
buffers — no audio files, no samples, no extra licences and nothing added to the `.pck`. Cues: `hit`
(pitch-swept thud plus noise transient), `hit_onbeat` (the same with a 55 Hz sub-bass punch), `block`
and `clank` (inharmonic metallic knocks), `parry` (gated vinyl-static crackle over a 2.4 kHz ring),
`slam` (808 cone boom), `whoosh` (low-passed noise swell), `airhorn` (detuned saw fanfare on the 100 %
Hype Surge) and `ko` (descending arcade drop). Wiring lives entirely in `TestArena` off signals that
already existed — `strike_resolved`, `static_parry_triggered`, `speaker_slam_triggered`,
`throw_connected`, `throw_broken`, `hype_surge_started`, `died` — so no combat code knows about audio.
**M** now mutes the Master bus (click track and SFX together) instead of pausing the stream, which keeps
the 132 BPM clock running so unmuting never desyncs beat judgement. `clear_buffer()` is never called:
it asserts when no device is mixing, so a voice restarts with `stop()`/`play()`.
[TODO] Every cue is an agent default — none has been listened to, the mix balance is unset, and voice
stealing drops the oldest cue rather than ducking it.

**[TODO] B9. Web loading progress UI and a Chromebook performance readout.** The `/docs` build spends
several seconds on wasm and `.pck` before the first frame with only the bare engine splash screen, and
the 50 MB texture set has never been timed on the real machine. Proposal: a branded Bungee/Chakra
Petch loading screen driven by real download and decode progress, plus a dev-only readout (F3) for
frame time and texture memory so the playtest produces numbers instead of impressions. Exit evidence:
the loading screen advances on a throttled connection, and the readout reports frame time plus memory
while staying out of a release build.

**[TODO] B10. Patois voice-line pipeline.** Every callout is text today because no recorded audio
exists anywhere in the repository; the subtitle pill is the whole delivery. Proposal: when the owner's
lines are recorded, keep the pill as the accessibility layer and drive an `AudioStreamPlayer` from the
same `announce_subtitle()` call site, filing each line under its §8 lexicon entry (Patois verbatim,
gloss in a separate field, no film/TV samples and no generated voice). Exit evidence: one approved
line plays with its subtitle, and the callout cooldown applies to the audio exactly as it already does
to the text.

#### Owner item — Fighter #3 moveset (2026-11-17)

**[TODO] B11. Fighter #3 — Likkle Moore's (L!KKLE MOORE) signature moveset (designed by the owner's son).** Full
design, open values and attribution: decisions item 25. Four moves sitting on the four attack keys he
currently shares with every fighter — `J` **Mic Toss** (fast horizontal mic projectile, short cooldown),
`K` **horizontal mic-stand bat swing** (heavy knockback, heavy hitstop, metallic clang), `I` **rising
mic-stand uppercut** (anti-air pop-fly launch), `L` **arcing oversized textbook/dictionary throw** from
the blue backpack (heavy impact, fluttering page particles). Those keys collide with the live `light` /
`heavy` / `tump` / `upper_box` layout and must be resolved deliberately, not overwritten.
- Ordered behind the Feedback pass by the owner: Feedback's combat, blocking, hit reactions and Dancehall
  move attacks (The Bogle, Log On, Signal Di Plane) first, then this, then Lickshot's unique moveset.
- Owner-visible requirement: his four moves read as *his* — the mic, the mic stand and the school bag stay
  the weapons and his names stay the names — and the §1 mic-continuity rule is either satisfied or waived
  in writing.
- Prerequisites that do not exist yet: any player projectile or arc-throw system in `/godot`, a mic-stand
  prop sheet, a book, throwable-page particles, and startup/contact/recovery art for all four moves
  (`assets/sprites/young-selecta/` holds three frames today: `idle`, `thrust`, `slam`).
- Exit evidence: each of the four moves reaches a real active window against a live opponent, both
  projectiles spawn, travel and resolve **through** the existing strike pipeline instead of bypassing it,
  page/flutter particles stay inside their measured budget, and a headless check plus one on-screen look
  confirm the arcs and a landing that respects the y 592 sand line.

#### Owner item — mobile touch controls (2026-11-19)

**[TODO] B12. On-screen mobile & tablet touch controls — record only, do not implement yet.** Once the
three-fighter combat loop (Feedback, L!ckshot, Likkle Moore) is locked on keyboard/controller, add clean,
auto-showing arcade virtual touch buttons when the WebGL2 build runs on a phone or tablet: a D-pad /
thumb-stick for movement, jump and crouch, plus **J / K / L / I / S / U / T** (jab, box, tump, upper box,
guard, grab/tech, taunt). The set must appear only on touch devices and touch browsers, must not change the
keyboard or controller bindings, and has to stay inside the 1280×720 canvas without covering the health
bars, name plates, hype bar, round clock or subtitle pill.
- Blocked on: the combat loop being locked (§9 mandatory rule 2, January 14, 2027) and a real phone/tablet
  touch test of the exported Web build.
- Open values: button size and spacing, safe-area insets for notched phones, whether the stick is fixed or
  floating, how simultaneous multi-touch (move + attack + guard) is read from Godot's touch events, whether
  it autohides in landscape vs portrait, and whether a "touch controls" toggle belongs in Character & Match
  Setup.
- Exit evidence: on a phone and a tablet the controls auto-appear on touch and not on desktop, every listed
  action fires, a full round is playable without a keyboard, and the HUD stays legible with the buttons
  present.

**[TODO] B13 — Toronto Selector Party & Jukebox Mode (record only, do not implement yet).**
Standalone Title Menu mode celebrating Toronto's multicultural party melting pot (Reggae, Dancehall,
Hip-Hop, R&B, House and Soca). Players pick a 3D selector (Feedback, L!ckshot, L!kkle Moore) to
dance/skank behind the 3D speaker stacks and talk DJ-style over tracks, with automatic music ducking
and tape-delay mic echo, and can trigger manual **PULL UP! / WHEEL UP!** rewinds and airhorns.
Strictly creator-owned tracks may be streamed and one-click downloaded from `docs/tracks/`; users may
also load local audio files for 100% client-side, in-browser RAM playback only. **Copyright
safeguard:** user files are NEVER uploaded to any server, stored remotely, or distributed to other
players. Not built in this branch: no jukebox scene, no local-file loader, no `docs/tracks/` manifest,
no rewind/ducking UI. Open design: track licensing/provenance per file, whether B13 reuses
`SoundClashAudio`'s DJTag chain, and how a local file is kept in RAM only.

**[TODO] B14 — “World Clash” Arcade Tour & International Bookings (record only, do not implement yet).**
Classic fighting-game world ladder with lightweight promoter-booking progression — never an open
world — where winning clashes unlocks international bookings from Jamaica (Home Beach Arena) to
Toronto, Montreal, New York, London (England) and Japan, each with a distinct 3D stage atmosphere and
an international rival. Not built: no ladder data, booking UI, rival definitions, per-city stage rigs
or unlock save. Open design: bout count per city, difficulty curve, how a stage's atmosphere maps onto
`Arena3D.PHASES`, and whether travel replaces or extends the current best-of-3 Sound Clash.

**[TODO] B15 — Panicking Promoter Commentator & Personal Crowd Shout-Outs (record only, do not implement yet).**
Reactive event-promoter voice slot who panics whenever fighters collide near the speaker stacks
(“Dat coming out yuh fee!”, “Yuh nah get paid fi dat!”, “Me never booking yuh sound again!”), plus
creator-approved crowd shout-out slots dedicated to real-life friends, family and local supporters
(with their permission, avoiding unapproved celebrity names). **Line pool update 2026-11-22:** the
owner's 31-entry Patwa collection adds `BRUK POCKET` (“Short on cash”) to the promoter's panicking
lines — recorded for this future slot only, not wired to any audio or trigger. Not built: no commentator state, no
proximity trigger against the speaker stacks, no shout-out list or audio. Open design: exact
promoter lines/glosses and owner approval, voice recording source, cooldowns against the existing
DJ-tag priority rules, and a written consent record for every shout-out name.

**Dependencies worth knowing before picking these up:** B6, B7 and B8 are closed, so the two
combat-feel items now in the plan (B4 sparks and the B3 pause/beat-clock decision) land before the
January 14, 2027 core-mechanics lock (§2, mandatory rule 2). B1 and B3 still wait on B3's pause decision;
B2's P2 layout and B4's mute-readability need the Chromebook in hand; B5 waits on the playtest sign-off,
which is now also the first chance to hear B8's cues and feel B7's separation.

Implementation status: written into `/godot`; **not played**. Until 2026-11-15 the port had never
been opened in an engine. The sand-stage and round-lighting slices were then imported and run headless
in Godot 4.3.stable (no GPU, no audio device, no on-screen look), which proves the project imports
with no script/resource errors and that the stage, shadow, dust, beat-thump, bird and time-of-day
paths execute — not that any of it looks or feels right. No hitbox, guard, beat-window or HUD
behaviour was re-verified, and the port remains unapproved. Details and exact commands: "Sound Clash
Sand Stage integrated" below.

### Verification commands and acceptance evidence

Existing web package commands from the repository root:

```bash
pnpm --filter @workspace/sound-clash run dev
pnpm --filter @workspace/sound-clash run test
pnpm --filter @workspace/sound-clash run typecheck
pnpm --filter @workspace/sound-clash run build
```

Workspace checks, when relevant: `pnpm run typecheck` and `pnpm run build`. Use the existing pnpm lockfile and required Node version; the tests use Node's TypeScript stripping. Do not run database schema-push commands for fighter work.

For gameplay changes: meaningful regression checks for attacks/guard/combos/trades, round/KO/rematch, fixed-seed replay and latency/beat cases; then a short playable check on the actual target device. Test reports must identify branch/commit and actual results. Documentation-only changes require Markdown/path/status review, not fabricated runtime tests.

For Godot, once created: [TODO] pin exact import/headless launch/test/export commands and local prerequisites. At minimum verify scene/resource parsing, imports, missing-resource errors, one-fighter parity, input/beat latency, audio restart/pause, and frame-rate-independent simulation. Port critical TypeScript regression cases before expanding content.

### Milestone ledger and next handoff

| Milestone | Status / next action |
| --- | --- |
| TypeScript combat and match prototype | Existing; reconcile accepted hardened branch before freezing reference. |
| Feedback pose pack | Available on named asset branches; verify/import without replacing main blindly. |
| Targeted PASS B comparison | Saved at `993d7bf`; unapproved. Leg identity/phase and full-loop continuity are next. |
| Basic three-hit rhythm combo reference | Combat chain exists; authoritative music beat judgement/demo `[TODO]`. |
| Master Godot blueprint | Initial root document at `259833b`; expanded 2026-11-13 with nine sections, launch roadmap and recovered lexicon. Documentation milestone only. |
| Godot setup and parity port | Planned after Fighter #1 reference gate; Claude leads, Freebuff builds locally. |
| Party FSM, taunts, beat window and hazard slice | Scheduled Nov 27–Dec 24 after initial Godot port; prototype scope first. |
| Reusable BaseFighter / two-fighter demo / meters | Due Jan 14, 2027; core mechanics lock. |
| Fighters #3–#6 | Scheduled Jan 15–Mar 11; two weeks each. |
| Venues, Character Select and Arcade | Scheduled Mar 12–Apr 1; stretch #7–#8 only if ahead. |
| Birthday release / May Jamaica trip | Launch target Apr 21, 2027; final QA Apr 2–21; trip May 2027. |
| Sound Clash Sand Stage (art + foot dust + shadows + atmosphere + speaker thump + rare bird) | Implemented 2026-11-15 on branch `stage/sound-clash-sand`; headless Godot 4.3 import/run clean; **on-screen playtest [TODO]**. |
| Round-based day → sunset → night lighting | Implemented 2026-11-15 on branch `stage/sound-clash-sand`; headless checks of all three phases, tween and N cycle pass; round-controller driving and **on-screen look [TODO]**. |
| Owner playtest pass: facing, visible CPU strikes, crowd acts, stage lighting, framing, props | Implemented 2026-11-17; headless 4.5 check 49/49; **on-screen look and feel [TODO]**; left-facing frames and multi-frame crowd loops still need art prep. |
| Lickshot four-pose set (stance, high kick, Sonic Clap windup/impact) | Implemented 2026-11-17 (§9 item 27): four keyed 512 px frames wired into `FighterRoster`, the generic smear replaced on K/L, headless 4.5 **58/58**, Web export rebuilt; **on-screen look and motion [TODO]**. |
| L!ckshot 2026-11-19 batch: 8-pose skank groove, hitstun / launch / tumble / knockdown / KO sequences, C-recoil, three Patois callouts, name pool | Implemented 2026-11-19 (§9 item 38): four uploads archived off the root, sheets sliced and keyed, one shared canvas per animation, every frame on the y 592 sand line, headless 4.5 **99/99**, Web export rebuilt; **art UNAPPROVED and on-screen motion [TODO]**. The 6-frame phone-crop walk was superseded the same day by item 39. |
| L!ckshot clean 4-pose walk sheet (full crowns and Wallabee toes) | Implemented 2026-11-19 (§9 item 39): upload archived as `16_walk-sheet-clean_original.png`, four drawings sliced in reading order onto one 454 × 512 canvas, **0 px vertical sole bobbing**, wired at 9 fps looping in place of `walk/01..06`; scale corrected to match idle height (150.68 vs 150.97 px); headless 4.5 **101/101** at that milestone, Web export rebuilt; **art UNAPPROVED and on-screen stride [TODO]** (2× review loop at `review/walk-loop-preview.gif`). |
| Uneven walk timing for both fighters (3rd Strike-inspired) | Implemented 2026-11-19 (§9 item 40): relative `SpriteFrames` durations — L!ckshot plants 0.8× / coil 1.4×, Feedback skank plant 1.3× / transfer 0.75× — applied without touching art, 9 / 4.4 fps base rates, 205 / 220 px/s walk speeds or any hitbox; rebuilds frames via `add_frame` because 4.5 has no `set_frame_duration`; headless 4.5 **104/104**, Web export rebuilt; **rhythm feel and art [TODO]**. |
| Smart Sparring AI modes (P2) | Implemented 2026-11-15 on branch `stage/sound-clash-sand`: 4 modes cycle on **Y**, HUD banner, **G** guard override; headless Godot 4.5 runs pass for every mode; **on-screen/feel playtest [TODO]**. |
| Dancehall crowd line + 100% Hype Surge | Implemented 2026-11-15 on branch `stage/sound-clash-sand`: 6 sliced spectators (Queen centre) + 2 record crates at the stacks, beat bob, FORWARD!/PULL UP! banner, 5 s 1.20× / faster-recovery boost; headless checks pass; **on-screen look and balance [TODO]**. |
| 15-character two-row rotating crowd + contact shadows | Implemented 2026-11-15 on branch `stage/sound-clash-sand`: 9 new slices (pool 15), front/back rows, 12–18 s and 50 %/100 % hype reshuffles, GroundShadow on crowd and crates; headless checks pass; **on-screen look [TODO]**. |
| Family-friendly crowd policy + locked-in move/mechanic roster | Recorded 2026-11-15 in §9 items 12–13 and §8. Documentation only: no move, mechanic, voice line or banner beyond the existing surge banner is implemented. |
| Record Static Parry | Implemented 2026-11-15 on `stage/sound-clash-sand`: on-beat guard negates the hit, +20 hype, 18-tick attacker stun, ParrySpark; headless parry/block checks pass; **on-screen look and tuning [TODO]**. |
| Best-of-3 round lifecycle | Implemented 2026-11-15: RoundController announce → K.O. → rematch, day → sunset → night per round, fighter resets, HUD banners + win pips; headless three-round run passes; **no timer/draw rule, on-screen layout [TODO]**. |
| Chromebook Web export | Implemented 2026-11-15: committed Web preset (GL Compatibility, single-threaded, VRAM compression off) exporting to `/docs`; headless export clean and the build rendered on WebGL2 in a browser; **not yet tried on the 4 GB Chromebook, not deployed [TODO]**. |
| Chromebook crash/freeze safeguards | Implemented 2026-11-15: committed `.import` `size_limit=512` (149.6 → 50.0 MB decoded, pck 10.3 MB) with offset/scale compensation, off-screen effect pre-warm, and 1 bird / 4 spark / 16 particle caps; headless guard checks and WebGL2 boot pass; **on-device timing unmeasured and the 40 MB goal not reached [TODO]**. |
| Grab / throw / tech / speaker bounce | Implemented 2026-11-15: `GRAB`/`GRABBED`/`THROWN` states, 96 px grab, 8-tick throw break, forward 14/+15 and back 12/+18 throws, +4 speaker-stack bounce with `speaker_slam_triggered`, AI grabs a turtling P1 and techs ~55 %; headless chain passes and the Web build rebuilds; **values unplayed, no throw art [TODO]**. |

Next agent: finish the isolated walk review, reconcile asset/engine branches, close the minimal rhythm reference gap, freeze the TypeScript baseline and complete the first Godot port inside Nov 13–26. Then follow Section 2 date gates. Keep costs at zero; preserve the April 21, 2027 target and six-selector commitment while reporting scope risks promptly.

### Smart Sparring AI — headless verification, 2026-11-15

Written into `/godot` on branch `stage/sound-clash-sand`. Engine: **Godot 4.5.stable** headless (no
GPU, no audio device, no on-screen look), imported with
`Godot_v4.5-stable_linux.x86_64 --headless --path godot --import` (clean, 50 assets). Each mode was
then run through a **temporary** harness that instantiated `TestArena.tscn`, stopped the click so
`BeatService` used its wall-clock dev fallback, drove a scripted P1 (walk in → jab/BOX → retreat),
and ticked 480 physics frames (~8 s) per mode. The harness was deleted before the commit; it is not
part of the project. Results:

| Mode | P2 attacks started | Guard ticks | Taunts | P1 HP left | Result |
| --- | --- | --- | --- | --- | --- |
| 0 Workshop Dummy | 0 | 0 | 0 | 100 | pass |
| 1 Counter-Puncher | 5 | 83 | 0 | 34 | pass |
| 2 Riddim Rusher | 4 | 0 | 0 | 48 | pass |
| 3 Spacing & Skank Baiter | 2 | 0 | 3 | 85 | pass |

The **G manual-guard override** was checked separately (mode 2 with `manual_guard = true` → P2
guarding in `IDLE`: pass), and `TestArena.tscn` booted for 150 frames on the Dummy default. No
script, resource, missing-node or illegal-transition warning was printed by any of those runs. The
`--quit-after` main-scene run does print Godot's exit-time "ObjectDB instances leaked / 1 resources
still in use" cleanup notice; the identical notice appears with the pre-change `TestArena.tscn`,
`TestArena.gd` and `TestHud.gd` restored, so it is a forced-quit artefact and not an AI regression.

**Not verified:** frame data, hitbox reach, HUD banner placement or AI feel — nothing was watched on
screen and no mode has been played by the owner. These runs prove the modes tick, guard, punish,
step, attack on the beat and taunt without errors; they do not prove any of it feels right.

### Crowd line + Hype Surge — headless verification, 2026-11-15

Godot 4.5.stable headless; the import is clean apart from the container's missing fontconfig. A
temporary harness instantiated `TestArena.tscn` and asserted: 6 crowd sprites and both crates load
with non-null textures; a synthetic P1 jab resolves 8 damage before the surge and 10 (8 × 1.20)
while it is live; `_add_hype(100)` fires `hype_surge_started`, holds the bar at 100, drives the
crowd (peak 30.6 px of travel) and then resets hype to 0 after the 5 s boost with the crowd settled
and no residual tween. The harness was deleted before the commit and `TestArena.tscn` booted for
150 frames with no script, resource or node errors.

**Not verified:** the on-screen composition — checked only with an offline composite of the stage,
crowd, crates and one idle sprite at the same coordinates and z-order — plus the banner flash,
readability behind the fighters, and the balance of a 5 s 1.20× / faster-recovery window.

### Rotating crowd + contact shadows — headless verification, 2026-11-15

Godot 4.5.stable headless; import clean. A temporary harness on the real `TestArena.tscn` asserted:
15 members splitting 5 front / 6 back / 4 pooled; the Queen at x 640, unshaded and still centred after
36 swaps; the back-row Elder at 0.85 × its scene scale and tinted; a `GroundShadow` on every crowd
member at its own row's y (556 / 516) and on both crates at 592; `rotate_now(2)` swapping members and
emitting `crowd_rotated`; the automatic timer swapping on its own once accelerated to 0.25–0.35 s for
the test; 50 % hype firing `hype_milestone_reached` and reshuffling; and 100 % hype surging both the
fighter and the crowd, holding hype at 100 then resetting it to 0 after 5 s with row counts intact.
The harness was deleted before the commit; `TestArena.tscn` also booted for 150 frames clean.

**Not verified:** the on-screen look — the two-row composition was checked only with an offline
composite of the stage, the 11 visible members, the crates and an idle fighter at the shipped
coordinates, scales, tint and z-order. The shipping 12–18 s cadence was not waited out (the test
accelerated it), and none of it has been played.

Re-verified 2026-11-15 with the §9 owner-decision update applied (no runtime change): the import is
clean, the same harness passed again (15 members at 5/6/4, 36 swaps, Queen still at x 640, shadows at
556/516/592, the 50 % and 100 % hype paths) and `TestArena.tscn` booted for 150 frames.

### Record Static Parry + Best-of-3 rounds — headless verification, 2026-11-15

Godot 4.5.stable headless; import clean. Temporary harnesses on the real `TestArena.tscn` asserted:
**parry** — an on-beat guard press followed by a jab resolved `parried` with 0 damage, exactly one
`static_parry_triggered`, one `ParrySpark` spawned, +20 hype and the attacker left in `HITSTUN`; the
same jab against an off-beat guard stayed an ordinary block (2 chip damage, defender in blockstun).
**rounds** — Round 1 announced `ROUND 1 — AFTERNOON CLASH` on phase 0 with input locked; a K.O. gave
the `K.O.!` banner and 1-0, then Round 2 `ROUND 2 — SUNSET HEAT` on phase 1 with both fighters back
at 100 hp and their start positions; a P2 win levelled 1-1 and opened `FINAL ROUND — LATE-NIGHT
DUBPLATE` on phase 2; a third K.O. reached `MATCH_OVER` with `WHEEL AND COME AGAIN!`, after which the
match restarted at Round 1, 0-0, phase 0. Both harnesses were deleted before the commit, and the
shipping scene booted 200 frames clean.

**Not verified:** no engine render, so the banner boxes, win pips and parry spark were never seen;
the ±70 ms parry window, +20 hype and 18-tick stun are unplayed; and there is still no round timer,
time-out or draw path.

### Chromebook Web build — export verification, 2026-11-15

Godot 4.5.stable exported the **Web** preset headless (`--export-release`, exit 0) into `/docs` with no
export errors. Served from a plain `python3 -m http.server` (which returns the correct
`application/wasm` MIME type) and opened in a browser: `index.wasm` and `index.pck` both returned
200, there were **no script or engine errors** in the console (only the expected autoplay-policy
audio warning and a benign WebGL `ReadPixels` performance notice), a **WebGL2 context was live**, and
the arena, crowd, HUD and both fighters rendered inside the letterboxed frame. Build sizes: wasm
38.1 MB, pck 17.1 MB, `/docs` 53 MB.

Runtime texture budget, measured from the two scenes: **57 referenced PNGs = 149.6 MB decoded RGBA**
(22.6 MB as stored PNGs) load with `BaseFighter.tscn`; that is the bulk of the tab's texture memory,
so the large 1024×1536 / 1536×1024 fighter frames matter far more than the download size. The nine
art files no scene references (a further 62.8 MB decoded) are left out of the pack by the preset's
exclude filter. `art-source/` and every original PNG are untouched and no texture was resized.

**Not verified:** the build was never opened on the actual 4 GB Dell Chromebook or
`editor.godotengine.org`, GitHub Pages was not enabled, nothing was deployed, and the 149.6 MB figure
is computed from the source image dimensions rather than measured inside the browser tab.

### Chromebook safeguards — verification, 2026-11-15

Temporary headless harness on the real `TestArena.tscn`: the arena loads 59 textures totalling
**50.0 MB** decoded (from 149.6 MB); every `CPUParticles2D` reports amount 16; the pre-warm nodes are
gone two frames later; eight rapid parries leave exactly **4** live `ParrySpark`s; six rapid bird
triggers leave exactly **1** bird in the air; and the compensation keeps the authored sizes — P1's
idle renders 255.8 world px tall (a 3× capped 341 px frame at 0.75) and the pinned Queen 123.6 px,
both matching the pre-cap build. The harness was deleted before the commit and `TestArena.tscn`
booted 200 frames clean. The Web export rebuilt headless (exit 0, `.pck` 10.3 MB, `/docs` 47 MB) and
the browser run showed no script or engine errors, a live WebGL2 context, and the same fighter/crowd
sizes and layout as the pre-cap build.

**Not verified:** nothing was measured on the actual 4 GB Chromebook — no frame timings, no tab
memory reading, no long demo session — so the pre-warm is a structural fix rather than a demonstrated
stall removal.

### Grab / throw chain — verification, 2026-11-15

Temporary headless harness on the real `TestArena.tscn`, all six cases on the shipping scene: a grab
inside 96 px held a **guarding** P2; a Grab press inside the 8-tick window fired `throw_broken`, dealt
**0 damage** and shoved the fighters apart; a neutral hold threw forward for **14 damage, +15 Hype**,
`throw_connected(&"forward")`, the victim leaving at ~478 px/s and reaching the knockdown pose; a throw
from x 1150 into the right stack fired `speaker_slam_triggered` with side +1, total damage **18**
(14 + 4) and bounced the body back at −220 px/s; holding back threw for **12 damage, +18 Hype**,
`throw_connected(&"back")`, and dropped the victim behind the attacker (760 → 651, i.e. 700 − 46);
and in Mode 1 the AI grabbed a turtling P1 on its own and broke **5 of 10** scripted grabs. Harness
deleted before the commit; `TestArena.tscn` booted 200 frames clean; the Web export rebuilt headless
(`.pck` 10.3 MB) and the browser run had no script errors, a live WebGL2 context, and the updated
`U grab/tech` legend.

**Not verified:** no throw of any kind was watched on screen, and none of the damage, Hype, timing or
arc values have been playtested — they are hand-set defaults.


### Push separation, 60-second clock and procedural SFX — verification, 2026-11-16

Temporary headless harness on the real `TestArena.tscn` (deleted before the commit). **Separation:**
two fighters placed 8 px apart opened to exactly **64.00 px** with the midpoint held at 504.00; a pair
pinned against the left stack opened to **64.00 px** with the pinned body at 70.06 — inside the wall,
not through it; bodies in `GRABBED`, `THROWN`, `KNOCKDOWN` and `KO` each kept their 8.00 px overlap; and
an airborne body was not pushed sideways. **Clock:** the round started on 60.00 s, still read 60.00
after 0.2 s of announce, drained 60.00 → 59.70 in 0.3 s of live play, awarded the round to the higher
health (80 v 40) under `TIME!`, and on an exact 50 v 50 tie showed `WHEEL AND COME AGAIN!`, awarded
**no pip** (wins stayed `[1, 0]`) and replayed round index **1 → 1** with the clock back at 60.00.
**SFX:** all nine cues synthesised non-silent buffers with peaks inside [-1, 1] — hit 3528 frames /
0.91, hit_onbeat 6174 / 1.00, block 2205 / 0.41, parry 3969 / 0.77, slam 12127 / 1.00, whoosh 5292 /
0.39, clank 4851 / 0.71, airhorn 18742 / 0.61, ko 20947 / 1.00 — each of the seven combat signals
routed to its own cue, and **M** muted both the Master bus and the cue queue, refusing new cues until
unmuted. A 240-frame boot printed no script errors beyond the known exit-time resource notice; the Web
export rebuilt headless (exit 0, `.pck` 10.6 MB, `/docs` 47 MB) and the browser run drew the
`59 / ROUND 1` clock between the health bars with the fighters separated.

**Not verified:** nobody has heard any of these cues — headless Godot has no audio device, so
"non-silent, unclipped buffers" is arithmetic, not a listen. Separation was not felt in motion (walking
into an opponent, being cornered, grabbing at 96 px), and the browser run proved the clock's placement
but not that a full 60 s round reaches zero on a real tab. The silence of a muted build was verified by
bus state, not by ear. All three need the Chromebook playtest.

**Fixed during that run:** `AudioStreamGeneratorPlayback.clear_buffer()` asserts when no audio device is
mixing (headless), and `AudioStreamPlayer.set_stream_paused(true)` is refused while stopped — the mute
path now mutes the Master bus and a recycled voice restarts with `stop()`/`play()`.

### Arcade typography + callout subtitles — verification, 2026-11-15

Temporary headless harness on the real `TestArena.tscn` (deleted before the commit): all four faces
load as real `FontFile`s reporting their own family names — `Bungee`, `Bungee Inline`, `Bungee
Shade`, `Chakra Petch` — so nothing fell back to `ThemeDB.fallback_font`, and a 200-frame boot
printed no `fallback` / `unable to load font` warning. The subtitle state machine passed: the first
`announce_subtitle()` was accepted, a second one inside the 4.0 s cooldown was refused without
replacing the live line, the pill was gone 2.0 s after its trigger and the cooldown read 0.0 s at
4.2 s; `static_parry_triggered`, `taunt_finished(true)`, `speaker_slam_triggered` and
`hype_surge_started` each produced their exact Patois line; an off-beat `taunt_finished(false)`
stayed silent; the **V** toggle refused callouts while off and cleared the pill; and re-enabling kept
a single slot, the newest line replacing the older one. The Web export rebuilt headless (exit 0,
`.pck` 10.6 MB, `/docs` 47 MB) and the browser run drew the Bungee fighter tags and the Chakra Petch
legend and mode labels with no script errors.

**Not verified:** no callout pill was caught on screen (the browser taunt attempts landed off-beat
and headless Godot cannot draw), the banner/Shade faces and the outline weight were not judged on the
actual Chromebook, and none of the sizes or timings have been playtested.


### Newer knee-lift BOX in main handoff — November 14, 2026 (Toronto)

Garfield requested Feedback’s newer foot-off-the-ground BOX enter the GitHub flow. Root `FREEBUFF-HANDOFF.md` and ten exact source/reference media blobs from review commit `9eaeae74144e8a453034aa3ff2cf33014dd63511` are now delivered on main under `artifacts/sound-clash/art-source/feedback/box-handoff-2026-11-13/`. Selected movement: LEFT lean comparison, knee lift → stride → planted windup → BOX → follow-through. Freebuff owns corrections, preparation, verification and integration; return a preview for Garfield. First/last-frame appearance, mic-hand and cable continuity remain open; latest two-loop clip is UNAPPROVED. Verified repository source paths and exact blob reuse; no runtime change or gameplay tests. No broad merge of the review branch. Next: Freebuff fetches main and follows the root handoff while preserving local work.


### Additional Feedback animation requests — November 14, 2026 (Toronto)

Garfield requested `lightah` frames, skank frames, reverse back hand BOX, and a Sparta kick to the stomach, all with the same Feedback character. See `FREEBUFF-HANDOFF.md` → Additional Feedback frame requests for preparation/continuity criteria. Freebuff inventories/reuses existing sources, prepares missing candidate frames and returns previews. Preserve character identity, declared mic hand, continuous jacket-origin cable, Wallabees, frame anchors and shared grid. Reverse BOX stays distinct from Upper Box; do not mirror art to create it. Kick gameplay parameters are unspecified. Status: recorded request only, no new frames or runtime implementation; no gameplay tests applicable. Existing knee-lift BOX handoff remains active.


### Five-move review studies created — November 14, 2026 (Toronto)

Owner assigned ChatGPT creation and added a microphone `squeeeek` defence. Five six-keyframe animated studies now exist: Lightah, skank, reverse backhand BOX, Sparta stomach push kick, and mic-squeak guard. Root `FREEBUFF-HANDOFF.md` at `187c284` records exact owner-access video/player/source-pack links, reference identity, checks and limitations. Status: UNAPPROVED review previews, not smooth final animations or gameplay assets. H.264/AAC export and player syntax verified; no runtime tests. Same right-hand mic setup across this batch; cross-pack canonical hand remains open. Next: Garfield reviews, ChatGPT corrects art/motion and prepares in-betweens; Freebuff handles approved repo preparation/integration. No receipt or implementation by Freebuff is claimed.


### Owner move corrections — November 15, 2026 (Toronto)

Lightah must use existing massive-flame reference and jump-skank; reverse backhand BOX means spinning around into an open-hand backhand, superseding the stationary v1 interpretation. Garfield likes the Sparta kick direction; keep its drawings. Rear-facing two-finger skank original recovered for Freebuff (`libfile_95d3f14281248191821f8825ae8ef570`); preserve original but do not propagate obsolete back pockets/floor cable. Same Feedback appearance and mic/cable continuity mandatory. Root `FREEBUFF-HANDOFF.md` details source identities, screenshot identification and v2 status. V2 Lightah/spinning BOX are new six-keyframe review studies, not final approved animations; other three studies unchanged. No gameplay changes or runtime tests. Next: owner reviews v2, then targeted continuity fixes/in-betweens and Freebuff preparation.


### Sound Clash Sand Stage integrated — November 15, 2026 (Toronto)

Owner uploaded the 1672 × 941 beach sound-yard background to the root of `main`
(`3DFAD58B-2779-4DA7-B37E-9CF15C480341.png`) and asked for it to become the arena background plus a
first pass of stage mechanics and polish, recorded in §9 Owner Decisions Log item 7.

**Branch note, stated plainly:** `main` does not contain `/godot`. The Godot project —
`TestArena.tscn`, `BaseFighter`, `BeatService` — lives on `review/feedback-appearance-consistency`
(`9ad9348`), 39 commits ahead of `main` and never merged into it. This work is therefore committed on
**`stage/sound-clash-sand`**, branched from that review tip and merged with the owner's upload commit
so the source art came along. Nothing was force-pushed, no branch was rewritten, and `main` and the
review branch were not modified. The owner decides when `/godot` lands on `main`.

**Art.** Original moved, byte-identical, to
`art-source/stages/sound-clash-sand/sound-clash-sand-stage-1672x941.png` (root copy removed); notes
and the measured floor data are in that folder's `README.md`. Export:
`godot/assets/stages/sound_clash_sand_stage_1280x720.png` (1280 × 720, Lanczos, no crop, no retouch).
Sand yard measured at source row 660 → world y ≈ 505 in the export, so the floor line stays y = 600
with sand behind and in front of the fighters. Speaker thump centres from the dark-pixel centroids of
the subwoofer cabs: (169, 411) and (1099, 425).

**Scene.** `Stage` (z −10) · `Atmosphere` + `SunGlow` (z −9, gradient resources, drawn behind the
fighters so they are never tinted) · `SpeakerRings` (z −8) · sand splats (z −6) · `WindMotes`
(z −5) · per-fighter `Shadow` (z −2) and `Dust` (z −1) · fighters (0) · splatter on a hit fighter
(z 6) · bird (z 20). Because the background is one 1280 × 720 layer, `TestArena.gd` now clamps camera
zoom to **1.0–1.6** and its position to the stage rectangle; zooming in only shrinks the visible
area, so the art always covers the view and the sand line cannot drift. This is a framing change, not
a combat change — walk speed, animations, hitboxes, guard, beat windows and hitstop are untouched.

**Mechanics.** New scripts are `scripts/stages/{BirdHazard,GroundShadow,SpeakerPulse,StageSplat}.gd`;
`BaseFighter.gd` only gained presentation hooks (`_puff`, `_emit_landing_dust`,
`receive_splatter`) and the two cosmetic children — no FSM, damage, hit-resolution or beat-judgement
logic was altered. Dust fires on walking footfalls (every 8 ticks), jump takeoff, landings above
260 px/s and `17_seated_landing` knockouts. `receive_splatter` is a 12-tick flinch with no damage and
is refused when downed or airborne, so the drop then falls to the sand. The bird and every splat are
drawn with primitives — no invented art assets, no crowd sprites.

**Checks actually run** — Godot **4.3.stable.official** (Linux x86_64, headless; binary kept outside
the repository; temp harness deleted after the run):

```bash
godot --headless --path godot --import
godot --headless --path godot --quit-after 180        # main scene, no errors
```

Results: import and scene load clean (no script or missing-resource errors); `Stage` reports
1280 × 720 at z −10; a scripted run spawned the bird, which flew and dropped a splatter that hit the
standing dummy (splat parented to `P2` at head height, both fighters still at 100 health); a second run
was dodged and produced a sand decal at (820, 600); a driven walk set `dust.emitting = true` at
`amount` 11 and the shadow tracked the fighter at y = 600; `_on_beat` set the thump and started the
speaker rings; camera zoom clamped at 1.6 with the fighter on the floor.

**Not verified, and not claimed:** no GPU render and no on-screen review — colour, gradient strength,
dust/mote density, legibility of the centre lane, thump feel, bird readability and the 5 %/15 s rate
are all unjudged. The engine pin, renderer and export path remain [TODO]. Generated `*.import`
sidecars from the headless import were not committed (the repository still carries none; Godot
regenerates them on open).

**Next:** Garfield opens `/godot` on the target device, presses **B** a few times and plays a round,
then tunes or rejects the hand-set stage values above. Fixing `TestArena.gd`'s camera clamp is
reversible if the tighter framing is not wanted.


### Round-based day → sunset → night lighting — November 15, 2026 (Toronto)

Same branch and commit series as the sand stage (`stage/sound-clash-sand`). Recorded as §9 Owner
Decisions Log item 8.

`TestArena.tscn` gained two nodes and no art: **`TimeOfDay`** (`CanvasModulate`, world canvas only —
the HUD `CanvasLayer` is never tinted) and **`Floodlight`** (a radial warm gradient sprite with an
additive `CanvasItemMaterial` at z 5, i.e. above the fighters, so its soft bloom restores warmth and
contrast over the centre lane at night instead of hiding them).

`TestArena.gd` gained `TIME_PHASES` (Afternoon Sun / Golden Hour / Late-Night with tint, floodlight
aim and sun-glow aim), **`set_time_of_day(phase, duration = 3.0)`** — one parallel `TRANS_SINE`
`EASE_IN_OUT` tween over the tint, the floodlight alpha and `SunGlow`'s alpha, killed and replaced if
re-triggered, applied instantly at `duration <= 0` — plus `cycle_time_of_day()`, `time_of_day_phase()`,
`time_of_day_name()`, and the **N** key. Round 1 is applied on `_ready`. `TestHud.gd`'s legend now
lists `N time of day`.

**Checks actually run** (Godot 4.3.stable headless, temp harness deleted): phase 0 = tint
`(1, 0.98, 0.94)`, floodlight 0, sun 1; `set_time_of_day(2, 0)` = `(0.48, 0.55, 0.8)`, 0.34, 0.22;
a 0.25 s tween from night to phase 1 landed exactly on `(1, 0.78, 0.58)`, 0.1, 0.6; `cycle_time_of_day()`
advanced 1 → 2 and the name followed. The full arena then ran 240 headless physics frames with no
script, scene or resource errors.

**Not verified:** no GPU render — the night tint, floodlight strength, sunset warmth and whether the
lane still reads at phase 2 are all unlooked-at defaults. No round actually drives the phases yet:
the workshop arena has no round lifecycle, so this is an API plus a test key, not a working
"Round 2 turns orange" rule. Wiring `set_time_of_day(round - 1)` into the round controller (and
deciding whether the 3 s fade plays between rounds or under the round intro) stays [TODO].

**Note for whoever writes the next `.tscn` by hand:** the text scene format needs 4-component
`Color(r, g, b, a)`; a 3-component one is a hard scene parse error (found and fixed here), unlike
GDScript where `Color(r, g, b)` is fine.

**Next:** owner playtests **N** through all three phases on the target device and rules on tint
strength and floodlight amount before any round controller is wired to it.

### Playable roster #2/#3 and the arcade title screen — November 16, 2026 (Toronto)

`stage/sound-clash-sand`. `freebuff/scr-crowd-stage` was merged in first because the Record Static
Parry, grabs / directional throws / throw breaks / speaker-stack bounces, the 60-second round clock,
the four-mode Smart Sparring AI and the Chromebook Web export preset all lived on that branch and
not on this one. Backlog item **B1 is closed** for the AI path; see the note on the B1 entry.

**Owner uploads, 2026-11-16.** Four of the twelve files uploaded to `main` are fighters; the other
eight are crowd/dance sheets and a reference still and stay untouched at the repository root.
The originals were moved with `git mv` and no byte was modified:

| Upload | Now at | Role |
| --- | --- | --- |
| `06BF8997-254D-4975-BE48-B69AF05A3DC4.png` | `art-source/fighters/dubplate/dubplate-selector-portrait_original.png` | Fighter #2 portrait |
| `8204ED3A-0BEC-4F86-B9B7-A0A9F9787230.png` | `art-source/fighters/young-selecta/01_idle-backpack_original.png` | #3 idle |
| `69CDB409-52C0-4889-94FC-45C8D1926B98.png` | `art-source/fighters/young-selecta/02_boom-mic-thrust_original.png` | #3 jab / BOX |
| `IMG_6546.jpeg` | `art-source/fighters/young-selecta/03_mic-stand-slam_original.jpeg` | #3 heavy / upper |

`art-source/fighters/prep_fighter_art.py` is the reproducible slicer: edge-seeded flood fill for the
studio backdrop (white or the Dubplate vignette), big enclosed pocket removal, white-keyline trim,
island drop, 1 px erosion plus 0.5 px feather, crop to the alpha bounding box, then downscale to the
512 px cap. `prep-report.json` records crop box, sole row, sole centre, offset and downscale per
frame. Outputs are `godot/assets/sprites/dubplate/portrait.png` and
`godot/assets/sprites/young-selecta/{idle,thrust,slam}.png`. All four `.import` files carry
`process/size_limit=512`; because the processed frames are already ≤512 px, their
`anim_source_max` is 512 and the existing `_import_cap_ratio()` compensation resolves to 1.0, so no
scale is applied twice.

**Dubplate cut-out correction, 2026-11-16 (Freebuff).** The first pass kept the portrait's painted
cast shadow: the mic cable closes a loop around it, so the edge-seeded fill could never reach that
backdrop, and the portrait shipped with a large dark slab behind the mic hand. The pipeline now
clears such a pocket with a gradient-limited growth seeded inside it (`pocket_seeds`), drops any
remaining flat-backdrop fragment by median colour plus low deviation (never by single pixels - a
per-pixel backdrop test punches holes through the trousers' shadow tone), and re-seals the art's own
enclosed flecks smaller than 2,000 px. Regenerated output is 369x512; `FighterRoster`'s Dubplate
`anim_offset` moved from `(-124.2, -255.0)` to `(-137.8, -255.0)` because the crop changed, and
`docs/` was re-exported. The 27 headless checks were re-run after the change and still pass. The
owner's original upload is unchanged, and this is still one static placeholder portrait, not an
animation set.

**Roster** (`godot/scripts/fighters/FighterRoster.gd` — data only, one shared FSM):

| Key | Name | Walk | Reach | Body | Frames |
| --- | --- | --- | --- | --- | --- |
| `feedback` | FEEDBACK | 220 | standard | 60×160 | the existing 17-pose pack in `BaseFighter.tscn` |
| `dubplate` | DUBPLATE | 205 | standard | 62×162 | one portrait, reused by every state |
| `young_selecta` | L!KKLE MOORE | 250 | **+25 px** on every attack | 52×131 (82 %) | idle / thrust / slam mapped onto the existing animation slots |

* Adult fighters render 121.75 px tall (Feedback idle: 487 px × 0.25). Young Selecta is scaled
  to 82 % of that (≈99.8 px), per the owner's kid-prodigy direction; his hurtbox follows the
  drawing, so his spacing is genuinely shorter rather than cosmetically so.
* The +25 px boom-mic reach grows each hitbox forward only: the near edge stays put, so the spacing
  change does not move the art or the startup timing.
* `BaseFighter` gained `fighter_key`, `apply_fighter_profile()`, per-instance
  `anim_offset` / `anim_scale` / `anim_source_max`, and `_apply_reach_bonus()`. No state machine,
  frame data, parry, grab or throw logic is duplicated per fighter. Nothing mirrors art (`flip_h`
  is still never set).

**Title screen (B1).** `godot/scenes/TitleScreen.tscn` is now the main scene: a Bungee Shade
`SOUND CLASH` / Bungee Inline `BRAWL` splash with a blinking `PRESS START / CLICK TO CLASH`, then a
Character & Match Setup panel with four rows — P1 fighter, P2 opponent, AI style (Dummy /
Counter-Puncher / Riddim Rusher / Spacing Baiter) and the Patois subtitle toggle. Up/Down selects,
Left/Right changes, Enter fights, V toggles subtitles, Esc goes back to the splash. The choices live
in the `MatchSetup` autoload; `TestArena` applies them, shows the roster names in the health bars,
and **Esc returns to Character Select with the selection intact**. **Y** still cycles the AI style
mid-match and **V** still toggles subtitles in the arena.

Files: `godot/scripts/MatchSetup.gd`, `godot/scripts/fighters/FighterRoster.gd`,
`godot/scenes/TitleScreen.tscn`, `godot/scripts/ui/TitleScreen.gd`, plus edits to
`BaseFighter.gd`, `TestArena.gd`, `TestHud.gd`, `project.godot` and the rebuilt `docs/`.

**Checks actually run** — Godot 4.5.stable.official (876b29033), headless, templates installed
locally (never committed; `.tools/` is ignored):

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --export-release "Web" docs/index.html
```

`tools/headless_roster_check.gd` prints 27 checks and ends `ALL CHECKS PASSED`: title scene boots as
the main scene, MatchSetup defaults and roster cycling, the arena applies both fighters and the AI
style / subtitle flag, Dubplate's frames build and render at the adult scale, Young Selecta walks at
250 px/s with a 109 px (84 + 25) jab box and a 131 px hurtbox, the AI drives the shared FSM through
several states in 240 physics ticks, no `flip_h`, and Esc returns to TitleScreen in the setup phase
with the selection kept. The Web export completed and `docs/index.pck` grew from 10.65 MB to 11.2 MB
with the new sprites included.

**Not verified — no render happened.** This environment has no display, GPU or Xvfb, so nothing was
looked at on screen: the title layout, the 82 % kid height, the per-frame baselines and how much of
the mic-stand prop is worth keeping in frame are all arithmetic, not eyes. Dubplate has a single
portrait (every state reuses it) and Young Selecta has three poses (no walk, guard, hit or KO art);
their mic-hand and cable continuity has not been audited against §1. Owner approval of the new art
is likewise outstanding. A real 1P/2P mode line and gamepad/numpad bindings stay under B2; the pause
and move-list overlay stays B3.

**Next:** open `docs/index.html` (or the editor) on the target device, play each fighter against each
AI style, and rule on proportions, spacing and whether the stand prop reads at gameplay size.

### 2.5D arcade presentation overhaul — headless verification, November 20, 2026

Recorded on branch `stage/sound-clash-sand`; this is the build that adds §9 item 38. The owner brief
was that the high-res sprites read as flat cut-outs over a backdrop, so this pass adds stage light,
projected shadow, depth layers, impact juice and a fighting-game camera **without touching a single
sprite, PNG proportion, y = 592 floor alignment or combat hitbox/timing**.

**Commands actually run** — Godot 4.5.stable.official (876b29033), headless, Web export templates
installed locally in the user profile (never committed):

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --export-release "Web" docs/index.html
```

`tools/headless_roster_check.gd` prints **155 PASS / 0 FAIL** and ends `ALL CHECKS PASSED` (99 before the L!CKSHOT and 2.5D
passes joined the tree). The 54 checks added here cover: the rim shader loading and **compiling** (11 uniforms —
`get_shader_uniform_list()` returns 0 for a broken shader, so this is a real parse/compile check), the
WebGL2 static lint (no `hint_screen_texture`, `SCREEN_TEXTURE`, `DEPTH_TEXTURE`, `#include` or `while`),
the shared `ShaderMaterial` on both live fighters, the Sunset golden-amber and Night cyan/magenta
palettes, the shader receiving the artist-facing strength, mirror compensation (`sprite_facing`), the
`hit_flash` raise/clear lifecycle, Sunset/Night shadow lean + stretch + density, the sand-puff and
scene particle budgets (≤16 each, 64 total), heavy vs light sand kicks, the 4/6/9 hit-stop table, the
counter-hit flag and that it changes presentation only (damage identical), beam/haze/foreground
z-order and additive blending, the foreground band pinned to the camera's bottom edge, the note-trail
and impact-frame caps, the camera punch, and that `REACTION_FLOOR_Y` is still 592 and fighter shadows
still sit on y 600.

**Files added** — `godot/scripts/stages/fighter_rim_light.gdshader`, `LightBeams.gd`, `HeatHaze.gd`,
`ForegroundCrowd.gd`, `NoteTrail.gd`, `ImpactFrame.gd`.

**Files changed** — `godot/scripts/BaseFighter.gd` (rim/flash plumbing, counter flag, hit-stop table,
sand push, puff cap), `godot/scripts/stages/GroundShadow.gd` (sheared directional patch + density),
`godot/scripts/stages/CrowdLine.gd` (`set_shadow_density`), `godot/scripts/TestArena.gd` (phase
palette, camera smoothing/punch, note trails, impact frames, counter feedback, surge subtitle),
`godot/scenes/BaseFighter.tscn` (shader material), `godot/scenes/TestArena.tscn` (LightBeams,
HeatHaze, ForegroundCrowd), `godot/tools/headless_roster_check.gd` (new checks).

**`/docs` rebuilt from this commit** with `--headless --path godot --export-release "Web"
../docs/index.html`: `index.pck` **16,087,712 B** (13,883,828 B before L!CKSHOT's items 38–40 joined the tree), `index.wasm`
38,057,390 B, `index.js` 305,185 B, `index.html` 5,449 B.

**Not verified — no render happened.** This environment has no GPU, display or Xvfb, so nothing was
looked at on screen: the actual rim light, the sheared shadow, the beams, the haze motes, the
foreground silhouettes, the note glyph shapes, the comic impact frame and the camera feel are all
arithmetic and geometry, not eyes. Two Chromebook-specific risks remain unmeasured: fill-rate on the
additive full-screen impact frame (three frames, once per counter/surge) and the per-frame cost of the
foreground band at 1.12× zoom. Both are one-pass primitives with no screen reads, but they need a real
frame-time check on the target device.

**Next:** open `docs/index.html` on the Chromebook and play a Sunset and a Night round: confirm the rim
sits on the shadow side, the five depths read (stage → haze → crowd line → fighters → near-crowd), a
counter-hit's black-and-gold frame does not feel like a flashbang, and the foreground band does not
hide a fighter's feet during a corner brawl.

### 3D cel-shaded presentation + Sound Clash audio — headless verification, November 21, 2026

Branch `feature/3d-cel-shaded`, started from `stage/sound-clash-sand` tip `3f13116`; the stage
branch and its 2D build are untouched. This records §9 items 42–46.

**Commands actually run** — Godot 4.5.stable.official (876b29033), headless, export templates
installed locally in the user profile (never committed):

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --export-release "Web" ../docs/index.html
```

`tools/headless_roster_check.gd` prints **200 PASS / 0 FAIL** and ends `ALL CHECKS PASSED` (155
before this pass). The **45 new checks** cover: both uploads' 40,000 triangles, the rigged model's
25 bones and its `mixamo_com` clip, the static model having no skeleton, both normalised heights
and feet offsets, the shared 2048² texture and its mipmaps, the outline `next_pass` and both
shaders **compiling** (uniform lists non-empty) plus the WebGL2 static lint, the 2D stage and
sprites hidden with every hurtbox/hitbox still alive, the Camera3D being current at **60.3 %**
fighter height, the 16 speaker cones moving on a pulse, the afternoon/sunset/night 3D light and
fog values, note bursts capped at 4 with generated glyph mesh geometry, the bus layout and
`AudioEffectDelay → AudioEffectLowPassFilter → AudioEffectReverb` order on `DJTag`, the
**6.00 s** sting whose FIGHT marker equals `RoundController.announce_seconds`, single-hit tag
firing and cooldown rejection, equal-priority anti-overlap and release, the throw `tag_played`
event, crowd rise from true silence, and K.O. priority over a ringing tag.

**Files added** — `godot/assets/models/fighters/` (two FBX files, one albedo JPEG, `MODELS.md`),
`godot/assets/shaders/toon_cel.gdshader`, `toon_outline.gdshader`, `contact_shadow.gdshader`,
`light_pool.gdshader`, `sky_gradient.gdshader`, `sun_disc.gdshader`, `music_note.gdshader`,
`godot/assets/audio/default_bus_layout.tres`, `godot/assets/audio/placeholders/README.md`,
`godot/assets/audio/production/README.md`, `godot/scripts/fighters/FighterModel3D.gd`,
`FighterBillboard3D.gd`, `godot/scripts/stages/Arena3D.gd`, `MusicNoteBurst.gd`,
`godot/scripts/audio/SoundClashAudio.gd`, and `artifacts/sound-clash/art-source/models/
feedback_upload_roughness.png` (provenance only).

**Files changed** — `godot/scripts/TestArena.gd` (3D switch, hazard hiding, effect routing,
audio/callout hooks, new callouts), `godot/scripts/BaseFighter.gd` (`set_3d_presentation` only),
`godot/project.godot` (autoload + bus layout), `godot/tools/headless_roster_check.gd`,
`godot/assets/audio/README.md`, `artifacts/sound-clash/SOUND_CLASH_CULTURE.md` (B13–B15),
`AGENTS.md` + `godot/AGENTS.md`. The two owner uploads were removed from the repository root.

**`/docs` rebuilt from this commit** with `--headless --path godot --export-release "Web"
../docs/index.html`: `index.pck` **24,181,004 B** (16,087,712 B before this pass — the extra
~8.1 MB is the two 4.78 MB / 4.14 MB FBX models and the 2048² texture), `index.wasm`
38,057,390 B, `index.js` 305,185 B, `index.html` 5,449 B. The export log's only errors are the
environment's repeated `Unable to load fontconfig` (known non-fatal; the build uses its own
fallback fonts).

**Not verified — no render and no audio device.** This environment has no GPU, display, Xvfb or
sound card, so nothing was seen or heard: the cel banding, ink weight, model identity and
silhouette, the speaker-stack depth, shadow softness, note-glyph shapes, camera kick and the
actual tag cascade/sting sync are geometry, shader code and bus routing, not eyes or ears. In
particular the **same-mesh** situation means Lickshot is currently a tinted static copy of
Feedback, and his state animation is entirely procedural. Two device risks remain unmeasured:
fill-rate for the 16-cone speaker stacks plus 26 crowd figures on an Intel Chromebook, and
WebGL2 texture memory on iPhone Safari (the 4096² source is capped to 2048² with mipmaps, but
two 40k-tri skinned meshes at once is a real cost).

**Next:** open `docs/index.html` on the Chromebook and an iPhone, play each fighter in Afternoon,
Sunset and Night, and rule on the ink weight, cel bands, 60 % framing, note colours, speaker
pulse, tag cascade and sting sync. Then replace the Lickshot placeholder with his own rigged
model when it is uploaded, and approve or record the production audio slots.

### FEEDBACK vs FEEDBACK mirror showcase — headless verification, November 21, 2026

Owner request on branch `feature/3d-cel-shaded`: make the mirror match the default 3D showcase
and retire Lickshot's static Feedback clone. Recorded as §9 item 47.

**Commands actually run** — Godot 4.5.stable.official (876b29033), headless:

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --export-release "Web" ../docs/index.html
```

`tools/headless_roster_check.gd` prints **210 PASS / 0 FAIL** and ends `ALL CHECKS PASSED` (200
before this pass). The new checks boot the untouched default arena and confirm P1 and P2 are both
`feedback` on the **40,000-triangle / 25-bone** rig with both baked idles playing, that only P2
carries the mirror accent (cool tint `0.80, 0.90, 1.10`, gold rim `1.0, 0.70, 0.26`) while P1
keeps the cream rim, and that Lickshot resolves to `FighterBillboard3D` at 1.57 m with a live
sprite texture and **no** `FighterModel3D` proxy. The archived
`lickshot_placeholder_static.fbx` is checked to still exist on disk and to be absent from
`FighterModel3D.MODEL_SOURCES`.

**Files changed** — `godot/scripts/MatchSetup.gd` (`DEFAULT_P1` / `DEFAULT_P2`),
`godot/scripts/fighters/FighterModel3D.gd` (lickshot source removed; mirror variant),
`godot/scripts/stages/Arena3D.gd` (`_apply_mirror_variants`),
`godot/tools/headless_roster_check.gd`, `godot/assets/models/fighters/MODELS.md`, `AGENTS.md`
and `godot/AGENTS.md`.

**`/docs` rebuilt** with `--headless --path godot --export-release "Web" ../docs/index.html`:
`index.pck` **24,183,692 B**, `index.wasm` 38,057,390 B, `index.js` 305,185 B, `index.html`
5,449 B. The export log's only errors are the environment's known non-fatal fontconfig warnings.

**Not verified — no render.** The rendered mirror tint, gold rim, billboard alignment, billboard
depth sorting against both rigs and the two-model framing have not been seen. The static FBX is
retained only as archived provenance; no fighter slot loads it.

### Menu / victory beat bed — headless verification, November 21, 2026

Owner request on `feature/3d-cel-shaded`: wire the three uploaded beats for Title/Select and the
post-KO victory only, keeping active rounds music-free. Recorded as §9 item 48.

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --export-release "Web" ../docs/index.html
```

**231 PASS / 0 FAIL**, `ALL CHECKS PASSED` (210 before this pass). The new checks load
`beat_01.mp3` / `beat_02.mp3` / `beat_03.mp3` and assert their decoded lengths (23.38 s,
262.84 s, 90.04 s) and looping, then exercise the real TitleScreen input path: Beat 1 starts on
load, M cycles Beat 1 → 2 → 3 → Off → 1, and `stop_for_fight()` reaches true silence. In the
arena they assert MusicBed is off at `Phase.FIGHTING`, that M remains the mute key during the
fight, that the final K.O. starts Beat 2 under the victory pose, that `match_ended` does not
advance twice, and that post-KO M cycles Beat 3 → Off → Beat 1.

**Files changed** — `godot/scripts/audio/MusicBed.gd` (new autoload), `godot/scripts/ui/
TitleScreen.gd`, `godot/scripts/TestArena.gd`, `godot/project.godot`,
`godot/assets/audio/default_bus_layout.tres`, the three beats plus `beats/README.md` and the
archived fourth upload, `godot/assets/audio/README.md`, `production/README.md`,
`godot/tools/headless_roster_check.gd`, `AGENTS.md` and `godot/AGENTS.md`.

**`/docs` rebuilt**: `index.pck` 30,243,396 B, `index.wasm` 38,057,390 B, `index.js` 305,185 B,
`index.html` 5,449 B.

**Not heard — no audio device.** The songs' actual sound, fade shape, loop seam, loudness against
the sting and DJ tags, and Web/iPhone playback are unverified by ear. Browser autoplay is handled
by restarting the bed in `_enter_setup()` on the first gesture, but that needs a real-device check.

### Three uploaded 3D fighters — headless verification, November 22, 2026

Owner request on `feature/3d-cel-shaded`: inspect the three `.fbx` uploads at the branch root,
fix/validate their embedded textures, file them into the game, and replace L!ckshot's and
L!kkle Moore's billboards with real 3D models. Recorded as §9 item 49.

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --export-release "Web" ../docs/index.html
```

**256 PASS / 0 FAIL**, `ALL CHECKS PASSED` (231 before this pass). The new checks assert every
model and albedo exists on disk; all three instantiate as `FighterModel3D` with **29,025 /
270,074 / 246,654** triangles; each albedo decodes at 1024 × 1024 and Feedback's is
`Image.FORMAT_RGBA8`; heights are 1.55 / 1.58 / 1.27 m with feet on world y 0; every material
carries the inverted-hull ink `next_pass`; the procedural lunge moves toward the fighter's facing
and the knockdown tips the mesh; and L!ckshot/L!kkle Moore are no longer `FighterBillboard3D`
while the archived placeholder FBX is still present and unassigned.

**Texture audit.** All embedded images in the three uploads are standard 8-bit PNG at 1024² —
**no WebP data was present**. The albedos were extracted, alpha-normalised to RGBA8, imported
lossless with mipmaps and `detect_3d/compress_to=0`, and the FBXs skip their embedded images at
import so the PCK carries one atlas per fighter.

**Mixamo copies.** `models-for-mixamo/feedback_mixamo_ready.fbx`,
`lickshot_mixamo_ready.fbx` and `likkle_moore_mixamo_ready.fbx` keep the exact geometry and
embedded PNG but are rescaled to 180 cm (adults) / 128 cm (kid) with `UnitScaleFactor = 1.0`,
so they open at human scale in Mixamo's auto-rigger.

**Files changed** — `godot/assets/models/fighters/` (three FBX + three albedo PNG + updated
`MODELS.md`, old uploads archived), `godot/scripts/fighters/FighterModel3D.gd`,
`godot/scripts/stages/Arena3D.gd` (comment-only), `godot/tools/headless_roster_check.gd`,
`models-for-mixamo/` (three FBX + `README.md`), `AGENTS.md` and `godot/AGENTS.md`.

**`/docs` rebuilt**: `index.pck` **55,143,080 B**, `index.wasm` 38,057,390 B, `index.js`
305,185 B, `index.html` 5,449 B. Export logged only the environment's known non-fatal fontconfig
warnings; the FBX import logs non-fatal ufbx `Bad UTF-8 string` warnings from the ImageToStl
writer.

**Not verified — no GPU/display/audio.** The rendered cel bands, ink width, rim lighting, texture
orientation, mirror tint and the actual frame rate of the 270k/247k-triangle meshes have not been
seen on screen. Godot's import generates LODs, but these triangle counts are exactly as uploaded
and still need a real Chromebook frame-time check before being treated as shipping-safe.

### Tournament movesets, 28k meshes — headless verification, November 22, 2026

Owner request on `feature/3d-cel-shaded` at `f98244b`: complete distinct movesets for all three
fighters, per-move 3D differentiation, and 28k-triangle Lickshot/Likkle Moore meshes. Recorded as
§9 item 50.

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --export-release "Web" ../docs/index.html
```

**276 PASS / 0 FAIL**, `ALL CHECKS PASSED` (256 before this pass). The new checks assert twelve
unique move signatures; Feedback's original 4/3/9, 9/4/18, 12/4/12 and 8/4/16 timings; L!ckshot's
3/3/7 jab, 14/4/20 cross and advancing 10/3/16 knee; L!kkle Moore's 3/3/6 jab, 150 px home-run box
and tripping 124×38 low sweep with a crouched live hurtbox that a standing jab misses; the
dubplate and dictionary projectile specs; 29,025 / 28,000 / 28,000 triangles under the 35,000
budget; separate 3D pivots for two signature moves per fighter; and a live dubplate wave that
spawns its 3D proxy and lands through the shared `receive_strike` (100 → 84 hp).

**Decimation.** Both large uploads are exactly 28,000 triangles now (20,797 / 20,825 verts) with
per-corner UVs preserved, a byte-identical embedded 1024² PNG and the original ×1000 root scale;
Godot still measures 1.58 m / 1.27 m. The Mixamo-ready copies were regenerated from those files at
180 cm / 128 cm.

**`/docs` rebuilt**: `index.pck` **38,626,932 B**, `index.wasm` 38,057,390 B, `index.js` 305,185 B,
`index.html` 5,449 B.

**Not verified — no GPU/display/audio.** The new 3D poses, dubplate/dictionary props, sand bursts,
vinyl parry, cel look and the 60 FPS target on Chromebook / iPhone Safari have not been seen or
measured. The headless combat logic and triangle budgets are verified; device playback is not.


### Active 3D DJs and staggered silhouette crowd — headless verification, November 22, 2026

Owner request on `feature/3d-cel-shaded` at `0a5eac1`: add active 3D DJs behind a turntable/mixer
rig between the mid-ground speaker stacks, replace the placeholder crowd with 16–24 varied,
rim-lit dark-silhouette spectators (flags, raised lighters, airhorn operators) whose reactions are
staggered and side-loyal, and keep the whole addition under 15,000 triangles — **without adding or
changing any crowd voice audio**. Recorded as §9 item 51.

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --export-release "Web" ../docs/index.html
```

**302 PASS / 0 FAIL**, `ALL CHECKS PASSED` (276 before this pass). The **26 new checks** boot the
real `TestArena.tscn` and assert: exactly **two** DJs; the booth centred at x 0 and behind the
z −2.55 barrier; two vinyl turntables + one mixer + three channel faders; the new silhouette shader
**compiling** (6 uniforms) and passing the WebGL2 static lint; **20** spectators (in the 16–24
range) split **10 / 10** across the loyalty banks; **3** flags, **6** lighter slots and **2**
airhorn operators; the old capsule crowd nodes gone; a heavy hit queuing all 20 with **zero**
answering on the impact frame, **only ringside** reacting at 0.14 s while the back rows stay
neutral, and all 20 answering within a beat; P1's bank cheering while all 10 of P2's bank are in
disbelief; lighters lit with visible flames; a DJ pointing; faders and records still moving; the
knockdown, K.O. and DJ-tag airhorn/celebration states; a Hype surge lighting every lighter; health
and fighter state byte-identical across a K.O. cue; **13,644 measured triangles** (crowd 11,520 /
booth 2,124) under the 15,000 budget; and the crowd rim recolouring to the night cyan palette.

**`/docs` rebuilt** with `--headless --path godot --export-release "Web" ../docs/index.html`:
`index.pck` **38,664,500 B**, `index.wasm` 38,057,390 B, `index.js` 305,185 B, `index.html`
5,449 B. The export logged only the environment's known non-fatal fontconfig warnings.

**Not verified — no GPU/display/audio.** Nothing was seen on screen: the DJ poses, the stagger's
timing as an audience feels it, the flag cloth and lighter flames, the rim strength against the
three lighting phases, whether the booth reads clearly behind two 1.5 m fighters, and whether the
Chromebook / iPhone Safari frame rate stays at 60 FPS with 20 articulated rigs and 2,124 extra booth
triangles are all unmeasured. The audio engine was deliberately not touched, so there is still no
crowd voice audio — that stays [TODO] until the owner's custom Patois clips are uploaded.

### 31-entry Patwa collection + menu/victory beat audit — headless verification, November 22, 2026

Owner request on `feature/3d-cel-shaded` at `c7e408c`: verify the three uploaded reggae hip-hop
beats are used on Title/Select and post-KO only, make the M-key audition visible, and wire the full
31-entry Jamaican Patwa proverbs & expressions collection through `TestArena.gd` with V-key English
glosses and a match-intro banner. Recorded as §9 item 52; the lexicon table is in §8.

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --export-release "Web" ../docs/index.html
```

**314 PASS / 0 FAIL**, `ALL CHECKS PASSED` (302 before this pass). New coverage: the three beats
load from `assets/audio/production/beats/` at **23.38 s / 262.84 s / 90.04 s** and loop; the Title
screen starts Beat 1, M cycles 1 → 2 → 3 → Off → 1 and shows the corner label; MusicBed is silent
from FIGHT! through the active round and M stays the mute key there; the final K.O. starts Beat 2,
`match_ended` does not advance twice, the post-KO M cycle shows its label, and the victory bed
rotates Beat 1 → 2 → 3 across matches. The **31/31** Patwa checks assert the exact count, no
duplicates, a separate `(Translation: …)` gloss for every entry, a live pool/banner trigger for
every entry, WASH-BELLY restricted to L!kkle Moore, counter/heavy routing, two different rotating
intro proverbs, and V-off hiding only the English subtitle. `BRUK POCKET` is logged in the B15
promoter pool, not in the 31.

**`/docs` rebuilt**: `index.pck` **38,674,548 B**, `index.wasm` 38,057,390 B, `index.js`
305,185 B, `index.html` 5,449 B. The export log contained only the environment's known non-fatal
fontconfig warnings.

**Not verified — no audio device, GPU or display.** Nothing was heard: the songs' sound, the fade
shapes, loop seams and loudness against the round sting are unmeasured. Nothing was seen: the corner
beat label, the `YARD WISDOM` banner's fit over the 3D yard and the Web/iPhone autoplay path still
need a real-device check. The Patwa collection is verified as data and trigger wiring, not as voice
performance.

### Owner playtest fixes: music bleed, sound-system stacks, arcade type, rig slots — headless verification, November 23, 2026

Owner live-playtested `c74faaf` on `feature/3d-cel-shaded` and reported four high-priority issues:
a music bed bleeding into Match 2+, basic speaker boxes instead of Jamaican sound-system stacks,
flat on-screen typography, and capsule mannequins standing in for the DJs and crowd. All four are
implemented and recorded as §9 item 53.

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --export-release "Web" ../docs/index.html
```

**332 PASS / 0 FAIL**, `ALL CHECKS PASSED` (314 before this pass). New coverage:

- **Music bed** — `music_bed.play_victory()` starts the bed, `TestArena._on_round_started(0)` then
  leaves `MusicBed` **off**, the player **stopped** and the bus at **−60 dB**; `music_bed_silent()`
  asserts all three together. The same hook is the Match 2 / Match 3 / rematch path.
- **Stacks** — 2 towers, 4 double-18" sub bins, 2 amp/EQ racks, **40 metallic corner brackets**, and
  **40 VU LEDs** rising from 4 lit at rest to 40 at a peak when `_pulse` is punched.
- **Rigs** — 20 crowd silhouettes + 2 DJ silhouettes, **0** legacy mannequin meshes, both
  `.fbx` slot folders present, fallback active while they are empty, and 20 cached silhouette
  masks/materials.
- **Type** — the HUD's pop constants, gold ink and three-block Rasta strip are present, every label
  draws a `draw_string_outline` ink pass plus a `for step in [3, 2, 1]` extruded shadow, and both the
  round banner and the Patwa callout pill use the scale-pop entrance.

The pre-existing 302 checks still pass unchanged: crowd stagger (`ringside` first, back rows last),
zone loyalty, lighters/flames, airhorns, the night rim palette, the 15 000-triangle ceiling
(now **1 400** measured), and that atmosphere cues never touch health or fighter state.

**`/docs` rebuilt**: `index.pck` **38,693,836 B**, `index.wasm` 38,057,390 B, `index.js` 305,185 B,
`index.html` 5,449 B. Only the environment's known non-fatal fontconfig warnings.

**Not verified — no GPU, display or audio device.** Nothing was seen or heard: the new stack
proportions, the VU meters ticking, the procedurally painted silhouettes, the rim through the three
lighting phases, the pop timing, or the frame rate on a Chromebook / iPhone Safari. The music fix is
verified as state, not by ear. No real Mixamo character has been dropped into the `.fbx` slots yet,
so that path is a contract and an empty-folder fallback, not a working import. Crowd voice audio is
still untouched and [TODO].

### Mixamo upload pass: crowd/DJ characters delivered, fighter clips blocked — November 23, 2026

Owner pushed 45 Mixamo `.fbx` files to the **root** of `feature/3d-cel-shaded` (commit `a46be08`,
"Add Mixamo animations part 1") and asked for the full fighter retarget, hand-attached mics and the
crowd/DJ integration. **Only 3 of the 45 binaries reached this workspace.** `git fsck` reports the
other 42 blobs missing from the local object store; a branch refresh, a reset-to-parent re-pull and
both managed fetch paths all return the commit and trees without those blobs. The three delivered
files — `Crowd Male Angry Gesture`, `Crowd Male Cheering`, `Crowd Male Rallying` — are 68-bone
`mixamorig` **With Skin** exports with one take each. The upload contains **no DJ-specific
character** and no female crowd model (7 `Crowd …` files total).

**Implemented this pass (crowd/DJ only):**

- **Organised** the three delivered characters. Untouched owner originals are archived at
  `art-source/mixamo/crowd/`; decimated game copies are in `godot/assets/models/crowd/`, and the
  Cheering/Rallying copies fill `godot/assets/models/dj/`; the root copies were removed.
- **Decimation** — new `godot/tools/decimate_mixamo_blender.py` runs headless Blender's COLLAPSE
  Decimate, which interpolates vertex groups, so the armature, skin weights, materials, embedded
  textures and take survive. **10 220 → 3 491 tris** each, 68 bones, 1 909 verts. Textures are
  extracted to `*_0/1/2.png` and imported lossless 1024² with mipmaps. The older
  `decimate_fbx.py` only rebuilds static geometry and would drop the skin clusters.
- **Acting** — `CharacterModelSlots` builds one shared `Animation` per role from the uploaded
  filenames (cheer / disbelief / hype), installs them on every character (identical track paths
  `Armature/Skeleton3D:mixamorig_*`) and falls back to the character's own loop. `CrowdController3D`
  and `DJBooth3D` crossfade **0.12 s** on cheer, disbelief, hype, point, airhorn and celebrate.
- **Crowd** — `MODEL_ROWS = 1`: the ringside row (8 bodies, 4 per bank) is real geometry; the back
  rows keep the painted silhouettes. Flags, lighters and airhorns are reparented to
  `mixamorig_RightHand` with **BoneAttachment3D**. Left bank warm, right bank cool, per-body
  tint/hue break-up because the takes share one skin. Measured atmosphere cost **36 310 tris**
  (crowd 28 448 / booth 7 862) under the revised **40 000** cap.
- **DJ booth** — both decks animated from the same library, airhorn on the right hand, procedural
  bob disabled while a clip owns the body, and a new `disbelief` reaction to a knockdown.
- **Cel treatment** — every delivered surface carries `toon_cel.gdshader` with the upload's own
  albedo plus the `toon_outline.gdshader` inverted hull.

**Verification:** `godot --headless --path godot --import`, then
`godot --headless --path godot --script res://tools/headless_roster_check.gd` — **341 PASS /
0 FAIL** (`ALL CHECKS PASSED`). New checks: 10 delivered characters with >20 bones (68 each),
≤3 500 tris on the character mesh (3 491; hand props excluded), acting clips with real tracks
(4 clips / 79–89 tracks), cel + ink on every surface, 6 crowd + 1 booth `BoneAttachment3D` props,
left bank playing `mixamo_cheer` and right bank `mixamo_disbelief` after a heavy hit, selectors on
the hype take while pointing, and a settled yard back on the base loop. Only the environment's known
non-fatal fontconfig warning appeared.

**`/docs` rebuilt:** `index.pck` **54 007 664 B** (38 693 836 before the new characters — the five
imported copies add ~15 MB), `index.wasm` 38 057 390 B, `index.js` 305 185 B, `index.html` 5 449 B.

**NOT implemented — blocked on the 42 missing binaries:** all 38 fighter clips (10 Feedback, 11
L!ckshot, 17 L!kkle Moore), the four `Crowd female …` models and any DJ replacement art; fighter
retargeting onto `feedback_v2.fbx` / `lickshot.fbx` / `likkle_moore.fbx` (those meshes are still
static, with no skeleton); the `FighterModel3D` AnimationPlayer state machine; and the fighter
hand-attached wireless mic, mic stand and dictionary props. The 42 files remain tracked at the repo
root and were **not** deleted or overwritten. Next: re-deliver the missing binaries (zip attachment
or a fresh push), then run this same decimate + retarget pass on the fighter set.

**Not verified — no GPU, display or audio device.** Nothing was seen: the cel/ink look on real
characters, the crowd animation, the prop parenting, or the frame rate on Chromebook / iPhone
Safari. The three delivered takes share one Mixamo skin, so the ringside row is one character with
hue break-up, not seven distinct people.

### Mixamo animation pack: all 38 fighter clips bound, hand props, female crowd — headless verification, November 24, 2026

54. **All 38 uploaded Mixamo takes are bound to Feedback, L!ckshot and L!kkle Moore, with
    hand-attached mics on the right hand and four female models in the ringside crowd
    (2026-11-24).** Implemented and headlessly verified; **nothing seen, heard or timed** — this
    environment still has no GPU, display or audio device.

    - **Delivery.** The owner published all 45 binaries to the GitHub Release `mixamo-pack`. The
      42 that never reached the workspace in `a46be08` were downloaded from
      `assets[].browser_download_url` into `/tmp/mixamo_pack/` (622 MB, all valid FBX 7.4/7.7).
      The 42 root-level placeholder entries were then **removed** from the branch (`36a1ac5`) so
      `git fsck` no longer reports missing blobs; `MODELS.md` records which file became which.
    - **1. Fighter clips.** Every uploaded fighter take is not a bare animation — it is **our own
      fighter mesh skinned to a 65-bone `mixamorig` rig** (Feedback 29 025 tris, L!ckshot 270 060,
      L!kkle Moore 246 641). So no auto-retarget is needed for the body: one take per fighter
      becomes the game body (decimated back to **28 000** tris for the two Tripo uploads with
      `decimate_mixamo_blender.py`), and the other 37 are stripped to armature-plus-take files in
      `godot/assets/models/mixamo/clips/<roster key>/` (10 / 11 / 17, ~0.45 MB each).
      `MixamoClips` maps each clip file to a fight role and re-points every track at the fighter's
      own skeleton path — which is **not** the same in all three uploads (Feedback nests it at
      `Skeleton3D`, the other two at `Armature/Skeleton3D`). `FighterModel3D` mounts the library on
      the body's own `AnimationPlayer` and crossfades **0.10 s** between idles, walks, jab, hook,
      uppercut, tump, block, hit, stun, knockdown, taunt and victory.
    - **2. Hand props.** `FighterProps` builds cel-shaded geometry at run time — a wireless stage
      mic for Feedback and L!ckshot, and a mic stand **plus** the dictionary for L!kkle Moore — and
      parents each to a `BoneAttachment3D` on the right hand, so they follow every take instead of
      being animated per state. The hand bone is found by suffix, because some exports keep an
      exporter tag (`mixamorig8_RightHand`).
    - **3. Female crowd.** The four `Crowd female …` uploads are decimated to **≤3 500 tris**
      (3 393 / 3 484 / 3 399 / 3 484) with their weight-aware COLLAPSE pass, their atlases
      downscaled 4 096² → 512² (≈50 MB → ≈3 MB per model), and dropped into
      `godot/assets/models/crowd/` beside the three male spectators. The ringside row now alternates
      male and female characters across both banks, wearing the same `toon_cel.gdshader`, inverted
      hull ink and hue break-up.
    - **4. Bugs found and fixed on the way.** (a) Blender's bone-heat automatic weights report 68
      groups but write **zero** weights here, so the retargeter uses a distance-falloff solver
      (`23 612 / 23 612` vertices weighted); (b) a skinned mesh must hang off the Hips bone or
      Godot imports it with `skin=false`; (c) `_normalize()` ignored the 0.01 unit scale on the
      Skeleton3D node, which normalised two fighters **100×** too small (1.58 m → 1.6 cm) — the
      check caught it; (d) Godot caches imports, so changed FBX bytes need `.godot/imported` cleared
      before the numbers move.

    **Measured.** `godot --headless --path godot --script res://tools/headless_roster_check.gd` —
    **387 PASS / 0 FAIL, `ALL CHECKS PASSED`** (341 before). New checks: 10/11/17 take files per
    fighter, ≥10 bound roles each, a live crossfade to `mixamo/light` that moves
    `mixamorig_LeftArm`, the mic/stand/dictionary on `mixamorig_RightHand`, 4 female models with
    >20 bones and ≤3 500 tris, female slots in the front-row banks, and the crowd's 6 hand props
    restored.

    **`/docs` rebuilt:** `index.pck` **69 880 088 B** (54 007 664 before — the 38 takes, three
    rigged bodies and four female crowd models add ~16 MB), `index.wasm` 38 057 390 B,
    `index.js` 305 185 B, `index.html` 5 449 B.

    **Not verified.** No GPU/display/audio: the cel look on the animated bodies, the skin quality
    of the distance-falloff weights, whether Mixamo's Hips-space root motion makes the fighters
    drift on the 2.5D plane, the mic/stand grip angles, the downsized female atlases, and the frame
    rate on Chromebook / iPhone Safari have **not** been seen. Crossfade feel (0.10 s) and clip
    length trimming are untuned. The four female takes are still the only female acting clips; the
    shared cheer/disbelief/hype tracks are male-skeleton takes.

---

## 2026-11-24 — Playtest regressions, PART 1 (fighter facing + 2D crowd removal)

Owner playtest on `feature/3d-cel-shaded`. Two failures only: the fighters faced the wrong way,
and the crowd was a bank of dark 2D stick-figure silhouettes with one coloured body. Nothing else
in this pass: combat frame data, the FSM, `ANIM_OFFSET`, 132 BPM beat sync, hitstop and the Crowd
Hype rules are untouched, and `ANIM_OFFSET` in `BaseFighter.gd` is byte-for-byte identical.

### Issue 1 — fighter facing along X (`fix(1)`, commit `d87c5e0`)

**1. Audit (step 1).** Per fighter: root node type, visual child, rest rotation, armature rotation
and the axis the imported mesh actually faces. Measured, not assumed, with
`godot --headless --path godot --script res://tools/diag_playtest.gd`, which projects every mesh
vertex to the ground plane and compares the toe centroid to the foot centroid. The method is
validated against the one case the project already documents (Feedback at rest faces +Z): it reads
`(−0.025, 1.000)` → −1.4° off +Z.

| Fighter | Root | Visual child | Mesh authored forward (XZ) | Off by | `model_forward_yaw_offset_deg` |
| --- | --- | --- | --- | --- | --- |
| Feedback | `CharacterBody3D` (unrotated) | `FighterModel3D` | `(−0.025, +1.000)` ≈ +Z | 90° | **90** |
| L!ckshot | `CharacterBody3D` (unrotated) | `FighterModel3D` | `(+0.999, −0.036)` ≈ +X | 0° | **0** |
| L!kkle Moore | `CharacterBody3D` (unrotated) | `FighterModel3D` | `(+0.997, −0.076)` ≈ +X | 0° | **0** |

L!kkle Moore is *not* stuck facing +Z as suspected: his mesh is authored along +X like L!ckshot.
What made him look stuck was the baked Hips yaw in his takes (see step 6). The `Hips` rest axis is
**not** evidence of rendered facing — the two Tripo-derived rigs read −60°/−51° there purely as a
bind-pose convention — so the mesh-vertex measurement is the authority.

**2–5. Logic/visual split.** The fighter root stays unrotated and moves only on X. The model hangs
off `PosePivot` → **`VisualPivot`** (`FighterModel3D._visual_pivot`), and facing is the *only* thing
that ever writes `VisualPivot.rotation.y`. One function:

```gdscript
func set_facing(dir: int) -> void      # +1 = +X, −1 = −X
```

It sets `deg_to_rad(model_forward_yaw_offset_deg)`, plus `PI` for −1. No negative scale, no
`flip_h`, no mirroring: the mic stays in the same hand in both facings. `BaseFighter` seeds P1 at
`set_facing(+1)` and P2 at `set_facing(-1)` on spawn, and re-faces every tick through
`TURNABLE_STATES = {IDLE, WALK, JUMP, CROUCH, ATTACK_STARTUP}`. Facing is locked in
`ATTACK_ACTIVE`, `ATTACK_RECOVERY`, `HITSTUN`, `KNOCKDOWN` and `KO`.

**6. Baked root/hips yaw — the real cause of the "stuck" fighters.** The delivered takes carry
their own heading inside `mixamorig_Hips`: `fighting-idle-3` is −72.5°, `knocked-out-1` up to
−155°, and the melee takes 45–108°. `drunk-walk`, `bencao` and `getting-up` turn too. Fixed in three
layers, each cheaper than the last:

- `MixamoClips._strip_root_yaw()` flattens the yaw of every `Hips`/`Root` rotation track (and any
  root-node rotation track) to that bone's **rest** yaw at import — the rest yaw, not zero, because
  L!ckshot's Hips rest is −59.6° and L!kkle Moore's −51.2°; zeroing them would turn those bodies.
- `FighterModel3D._lock_root_yaw()` re-pins the Hips pose yaw to its rest yaw every frame, so a clip
  reaching the body through a cached library is caught too. Only Y is touched: pitch, roll, the
  punch twist, the topple and the get-up stay exactly as authored.
- `FighterModel3D._compensate_clip_yaw()` cancels whatever heading is left on `VisualPivot`. Facing
  is authoritative; a take keeps every degree of its topple without turning the character.

**Clips audited, all 3 fighters** (both facings, 8 samples each): `idle` (`fighting-idle-3` /
`fight-idle`), `walk` (`drunk-walk` / `strut-walking`), `light` (`jab-cross` / `lead-jab`), `strong`
(`right-hook` / `hook-punch`), `upper_box`, `tump`, `special` (`bencao`), `block`, `taunt`,
`victory`, `hitstun`/`stun`, `stumble`, `knockdown` (`knocked-out-1`), `getup` (`getting-up`).
**Fixed:** every clip that carried a baked heading — `fighting-idle-3`, `drunk-walk`, `bencao`,
`knocked-out-1`, `getting-up`, the melee takes and the stun/stumble takes.

**8. Verification.** **F3** in the arena prints, per fighter, the pivot yaw, the model's world
forward vector, the off-±X angle and the current animation name
(`TestArena.print_facing_debug()`). `godot --headless --path godot --script
res://tools/facing_audit.gd` drives all three fighters through every take at both facings and all
nine pairings: **94 checks, 0 FAIL — `ALL FACING CHECKS PASSED`**, every forward within 5° of ±X
(worst case 0.0–4.3°), and every pairing, mirror matches included, faces its opponent
(`P1=(+1.00,·) P2=(−1.00,·)`).

### Issue 2 — stick figures deleted, full crowd/DJ albedo restored (`fix(2)`)

**1. Everything 2D in the crowd is gone.** Deleted, not disabled:

- scripts: `CrowdLine.gd`, `ForegroundCrowd.gd`, `SilhouetteArt.gd`, `StageSilhouette.gd`, `CrowdHaze.gd`
- shader: `assets/shaders/silhouette_mask.gdshader`
- textures: all 15 `assets/sprites/crowd/*.png` and their `.import` files
- nodes: `CrowdLine` + its 15 `Sprite2D` children, `ForegroundCrowd`, `CrowdHaze` — removed from
  `scenes/TestArena.tscn` together with their `ext_resource` entries. No `CanvasLayer` or `Control`
  ever hosted them, so none was removed.
- references: `project.godot` never listed them (no autoload); the stale prose in `TestArena.gd`,
  `godot/README.md` and this file is corrected; no `_draw`, `draw_line`, `draw_circle`, `Polygon2D`
  or `Line2D` crowd code survives (`TestArena.gd` keeps only its stage/graphics primitives).

**2. One crowd system.** `CrowdController3D` has no 2D branch and no fallback flag. Every spectator
is a delivered Mixamo character; a slot that cannot be filled stays **empty** and logs a warning.
The yard is now **4 a side in one ringside row (8)** instead of 20, because each body is a real
~3 500-triangle rig rather than two triangles — that is what keeps the whole cast inside the
Chromebook budget with all of it textured. Props (2 flags, 4 lighters, 2 airhorns) are unchanged and
still ride `mixamorig_RightHand` through a `BoneAttachment3D`. `DJBooth3D` lost its silhouette
bodies the same way and keeps its deck, platters, mixer, faders and horn.

**3. Why only one crowd model was coloured — two real causes.**

1. **The female atlases were missing from disk.** Godot's FBX import embeds Diffuse/Normal/
   Specular/Glossiness PNGs; four female spectators (`Dancing Twerk`, `Hip Hop Dancing`, `Moonwalk`,
   `Snake Hip Hop Dance`) had `_1…_5` but no `_0`, so their albedo was `null` and `apply_cel` fell
   back to a 2×2 white texture — flat, untextured bodies. The `_0` atlas is payload index 0 of the
   same FBX (proved: the male `_0.png` is byte-identical to its payload 0, and the existing female
   `_1…_5` match payloads 1–5), so the four atlases were **extracted from the delivered FBX files**
   and their import caches cleared. This is the shipped art, not new art.
2. **Shared material instances plus a global shadow tint.** `apply_cel`'s cache key was
   `source material id + variant`, so several spectators could resolve to one `ShaderMaterial`, and
   every material carried the shader's `shadow_tint_amount = 0.20` — a cool 20 % shadow bias applied
   to the albedo. Both fixed: one material per character keyed by the character's own instance id
   (never shared between characters), `shadow_tint_amount = 0.0`, `hue_shift = 0.0`. Tints are
   sub-percent brightness nudges only. The `albedo_texture` is bound **explicitly per instance** and
   a surface with no albedo is no longer given a white stand-in — it keeps the imported material and
   the instance is reported.

**4. Energy without tint.** Crowd "energy" is animation only: which act is crossfaded in
(`CharacterModelSlots.play_act`), each person's own rate/phase, a ≤2.5 cm beat bob on the anchor,
and the props. `set_palette()` moves the rim highlight only. `CrowdLine.set_night()` — the silhouette
dimmer — is gone with its class; night is a palette change, not a darkening.

**5. DJs** follow the same rules: one cel material each, explicit albedo, `shadow_tint_amount 0.0`,
rim only from the palette.

**6. Verification — albedo.** Every build logs, per crowd/DJ instance, the model name, its material
count and the albedo path bound to every character surface
(`CharacterModelSlots.report_albedo()`, e.g. `[albedo] crowd Crowd female Dancing Twerk
materials=7 Ch07_Body#0=res://assets/models/crowd/Crowd female Dancing Twerk_0.png …`). **No path is
`<none>`**: 8 crowd + 2 DJ characters, 86 character surfaces, 0 unbound. Hand props are excluded by
construction (they are painted geometry, not character albedo).

**6. Verification — no 2D crowd node in the running tree.** `godot --headless --path godot --script
res://tools/tree_dump.gd` prints `print_tree_pretty` of the live arena. Zero matches for
`CrowdLine`, `ForegroundCrowd`, `CrowdHaze`, `Silhouette` or `stick`. The dump:

```
 ┖╴TestArena
    ┠╴Stage
    ┠╴Atmosphere
    ┠╴SunsetWash
    ┠╴NightWash
    ┠╴SunGlow
    ┠╴SunShaft
    ┠╴SpeakerRings
    ┠╴LightBeams
    ┠╴TimeOfDay
    ┠╴Floodlight
    ┠╴WindMotes
    ┠╴Floor
    ┃  ┖╴Shape
    ┠╴WallLeft
    ┃  ┖╴Shape
    ┠╴WallRight
    ┃  ┖╴Shape
    ┠╴RecordCrates
    ┃  ┠╴LeftCrate
    ┃  ┃  ┖╴Shadow
    ┃  ┖╴RightCrate
    ┃     ┖╴Shadow
    ┠╴HeatHaze
    ┃  ┖╴DustMotes
    ┠╴YardBarrier
    ┠╴P1
    ┃  ┠╴Shadow
    ┃  ┠╴Dust
    ┃  ┠╴Sprite
    ┃  ┠╴Body
    ┃  ┠╴Hurtbox
    ┃  ┃  ┖╴Shape
    ┃  ┖╴Hitbox
    ┃     ┖╴Shape
    ┠╴P2
    ┃  ┠╴Shadow
    ┃  ┠╴Dust
    ┃  ┠╴Sprite
    ┃  ┠╴Body
    ┃  ┠╴Hurtbox
    ┃  ┃  ┖╴Shape
    ┃  ┖╴Hitbox
    ┃     ┖╴Shape
    ┠╴BirdHazard
    ┠╴BeatService
    ┠╴SparringAI
    ┠╴RoundController
    ┠╴Music
    ┠╴Camera2D
    ┠╴HUD
    ┃  ┖╴Ui
    ┃     ┖╴Hud
    ┠╴Arena3D
    ┃  ┠╴WorldEnvironment
    ┃  ┠╴StageCamera
    ┃  ┠╴SandFloor
    ┃  ┠╴@MeshInstance3D@6
    ┃  ┠╴@MeshInstance3D@7
    ┃  ┠╴@MeshInstance3D@8
    ┃  ┠╴@MeshInstance3D@9
    ┃  ┠╴@MeshInstance3D@10
    ┃  ┠╴@MeshInstance3D@11
    ┃  ┠╴@MeshInstance3D@12
    ┃  ┠╴@MeshInstance3D@13
    ┃  ┠╴@MeshInstance3D@14
    ┃  ┠╴@MeshInstance3D@15
    ┃  ┠╴@MeshInstance3D@16
    ┃  ┠╴@MeshInstance3D@17
    ┃  ┠╴@MeshInstance3D@18
    ┃  ┠╴@MeshInstance3D@19
    ┃  ┠╴SkyBackdrop
    ┃  ┠╴SunDisc
    ┃  ┠╴HorizonBand
    ┃  ┠╴BarrierRail
    ┃  ┠╴BarrierLower
    ┃  ┠╴BarrierPost
    ┃  ┠╴@MeshInstance3D@20
    ┃  ┠╴@MeshInstance3D@21
    ┃  ┠╴@MeshInstance3D@22
    ┃  ┠╴@MeshInstance3D@23
    ┃  ┠╴@MeshInstance3D@24
    ┃  ┠╴@MeshInstance3D@25
    ┃  ┠╴@MeshInstance3D@26
    ┃  ┠╴@MeshInstance3D@27
    ┃  ┠╴StageLightPool
    ┃  ┠╴SpeakerStackLeft
    ┃  ┃  ┠╴Plinth
    ┃  ┃  ┠╴SubBin0
    ┃  ┃  ┠╴Baffle0
    ┃  ┃  ┠╴Surround0_0
    ┃  ┃  ┠╴Sub18_0_0
    ┃  ┃  ┠╴Surround0_1
    ┃  ┃  ┠╴Sub18_0_1
    ┃  ┃  ┠╴Bracket0
    ┃  ┃  ┠╴Bracket1
    ┃  ┃  ┠╴Bracket2
    ┃  ┃  ┠╴Bracket3
    ┃  ┃  ┠╴Bracket4
    ┃  ┃  ┠╴Bracket5
    ┃  ┃  ┠╴Bracket6
    ┃  ┃  ┠╴Bracket7
    ┃  ┃  ┠╴SubBin1
    ┃  ┃  ┠╴Baffle1
    ┃  ┃  ┠╴Surround1_0
    ┃  ┃  ┠╴Sub18_1_0
    ┃  ┃  ┠╴Surround1_1
    ┃  ┃  ┠╴Sub18_1_1
    ┃  ┃  ┠╴Bracket8
    ┃  ┃  ┠╴Bracket9
    ┃  ┃  ┠╴Bracket10
    ┃  ┃  ┠╴Bracket11
    ┃  ┃  ┠╴Bracket12
    ┃  ┃  ┠╴Bracket13
    ┃  ┃  ┠╴Bracket14
    ┃  ┃  ┠╴Bracket15
    ┃  ┃  ┠╴BassCabinet
    ┃  ┃  ┠╴BassBaffle
    ┃  ┃  ┠╴BassSurround0
    ┃  ┃  ┠╴Mid15_0
    ┃  ┃  ┠╴BassSurround1
    ┃  ┃  ┠╴Mid15_1
    ┃  ┃  ┠╴BassPort
    ┃  ┃  ┠╴BracketBass-1-1
    ┃  ┃  ┠╴BracketBass-11
    ┃  ┃  ┠╴BracketBass1-1
    ┃  ┃  ┠╴BracketBass11
    ┃  ┃  ┠╴RadialHornBox
    ┃  ┃  ┠╴HornFlare0
    ┃  ┃  ┠╴RadialHorn0
    ┃  ┃  ┠╴HornFlare1
    ┃  ┃  ┠╴RadialHorn1
    ┃  ┃  ┠╴HornThroat
    ┃  ┃  ┠╴StackCap
    ┃  ┃  ┠╴RastaBand0
    ┃  ┃  ┠╴RastaBand1
    ┃  ┃  ┠╴RastaBand2
    ┃  ┃  ┠╴RastaFlag
    ┃  ┃  ┠╴RastaFlagGold
    ┃  ┃  ┖╴AmpRack
    ┃  ┃     ┠╴RackCase
    ┃  ┃     ┠╴RackRailL
    ┃  ┃     ┠╴RackRailR
    ┃  ┃     ┠╴EqFace
    ┃  ┃     ┠╴EqKnob0
    ┃  ┃     ┠╴EqKnob1
    ┃  ┃     ┠╴EqKnob2
    ┃  ┃     ┠╴EqKnob3
    ┃  ┃     ┠╴EqKnob4
    ┃  ┃     ┠╴VuLed0_0
    ┃  ┃     ┠╴VuLed0_1
    ┃  ┃     ┠╴VuLed0_2
    ┃  ┃     ┠╴VuLed0_3
    ┃  ┃     ┠╴VuLed0_4
    ┃  ┃     ┠╴VuLed0_5
    ┃  ┃     ┠╴VuLed0_6
    ┃  ┃     ┠╴VuLed0_7
    ┃  ┃     ┠╴VuLed0_8
    ┃  ┃     ┠╴VuLed0_9
    ┃  ┃     ┠╴VuLed1_0
    ┃  ┃     ┠╴VuLed1_1
    ┃  ┃     ┠╴VuLed1_2
    ┃  ┃     ┠╴VuLed1_3
    ┃  ┃     ┠╴VuLed1_4
    ┃  ┃     ┠╴VuLed1_5
    ┃  ┃     ┠╴VuLed1_6
    ┃  ┃     ┠╴VuLed1_7
    ┃  ┃     ┠╴VuLed1_8
    ┃  ┃     ┖╴VuLed1_9
    ┃  ┠╴SpeakerStackRight
    ┃  ┃  ┠╴Plinth
    ┃  ┃  ┠╴SubBin0
    ┃  ┃  ┠╴Baffle0
    ┃  ┃  ┠╴Surround0_0
    ┃  ┃  ┠╴Sub18_0_0
    ┃  ┃  ┠╴Surround0_1
    ┃  ┃  ┠╴Sub18_0_1
    ┃  ┃  ┠╴Bracket0
    ┃  ┃  ┠╴Bracket1
    ┃  ┃  ┠╴Bracket2
    ┃  ┃  ┠╴Bracket3
    ┃  ┃  ┠╴Bracket4
    ┃  ┃  ┠╴Bracket5
    ┃  ┃  ┠╴Bracket6
    ┃  ┃  ┠╴Bracket7
    ┃  ┃  ┠╴SubBin1
    ┃  ┃  ┠╴Baffle1
    ┃  ┃  ┠╴Surround1_0
    ┃  ┃  ┠╴Sub18_1_0
    ┃  ┃  ┠╴Surround1_1
    ┃  ┃  ┠╴Sub18_1_1
    ┃  ┃  ┠╴Bracket8
    ┃  ┃  ┠╴Bracket9
    ┃  ┃  ┠╴Bracket10
    ┃  ┃  ┠╴Bracket11
    ┃  ┃  ┠╴Bracket12
    ┃  ┃  ┠╴Bracket13
    ┃  ┃  ┠╴Bracket14
    ┃  ┃  ┠╴Bracket15
    ┃  ┃  ┠╴BassCabinet
    ┃  ┃  ┠╴BassBaffle
    ┃  ┃  ┠╴BassSurround0
    ┃  ┃  ┠╴Mid15_0
    ┃  ┃  ┠╴BassSurround1
    ┃  ┃  ┠╴Mid15_1
    ┃  ┃  ┠╴BassPort
    ┃  ┃  ┠╴BracketBass-1-1
    ┃  ┃  ┠╴BracketBass-11
    ┃  ┃  ┠╴BracketBass1-1
    ┃  ┃  ┠╴BracketBass11
    ┃  ┃  ┠╴RadialHornBox
    ┃  ┃  ┠╴HornFlare0
    ┃  ┃  ┠╴RadialHorn0
    ┃  ┃  ┠╴HornFlare1
    ┃  ┃  ┠╴RadialHorn1
    ┃  ┃  ┠╴HornThroat
    ┃  ┃  ┠╴StackCap
    ┃  ┃  ┠╴RastaBand0
    ┃  ┃  ┠╴RastaBand1
    ┃  ┃  ┠╴RastaBand2
    ┃  ┃  ┠╴RastaFlag
    ┃  ┃  ┠╴RastaFlagGold
    ┃  ┃  ┖╴AmpRack
    ┃  ┃     ┠╴RackCase
    ┃  ┃     ┠╴RackRailL
    ┃  ┃     ┠╴RackRailR
    ┃  ┃     ┠╴EqFace
    ┃  ┃     ┠╴EqKnob0
    ┃  ┃     ┠╴EqKnob1
    ┃  ┃     ┠╴EqKnob2
    ┃  ┃     ┠╴EqKnob3
    ┃  ┃     ┠╴EqKnob4
    ┃  ┃     ┠╴VuLed0_0
    ┃  ┃     ┠╴VuLed0_1
    ┃  ┃     ┠╴VuLed0_2
    ┃  ┃     ┠╴VuLed0_3
    ┃  ┃     ┠╴VuLed0_4
    ┃  ┃     ┠╴VuLed0_5
    ┃  ┃     ┠╴VuLed0_6
    ┃  ┃     ┠╴VuLed0_7
    ┃  ┃     ┠╴VuLed0_8
    ┃  ┃     ┠╴VuLed0_9
    ┃  ┃     ┠╴VuLed1_0
    ┃  ┃     ┠╴VuLed1_1
    ┃  ┃     ┠╴VuLed1_2
    ┃  ┃     ┠╴VuLed1_3
    ┃  ┃     ┠╴VuLed1_4
    ┃  ┃     ┠╴VuLed1_5
    ┃  ┃     ┠╴VuLed1_6
    ┃  ┃     ┠╴VuLed1_7
    ┃  ┃     ┠╴VuLed1_8
    ┃  ┃     ┖╴VuLed1_9
    ┃  ┠╴TrussTower
    ┃  ┠╴@MeshInstance3D@68
    ┃  ┠╴TrussBeam
    ┃  ┠╴Fixture
    ┃  ┠╴@MeshInstance3D@69
    ┃  ┠╴@MeshInstance3D@70
    ┃  ┠╴@MeshInstance3D@71
    ┃  ┠╴SpotLeft
    ┃  ┠╴SpotRight
    ┃  ┠╴Sun
    ┃  ┠╴CameraFill
    ┃  ┠╴WarmRim
    ┃  ┠╴DJBooth3D
    ┃  ┃  ┠╴Booth
    ┃  ┃  ┃  ┠╴Plinth
    ┃  ┃  ┃  ┠╴Cabinet
    ┃  ┃  ┃  ┠╴Top
    ┃  ┃  ┃  ┠╴Stripe0
    ┃  ┃  ┃  ┠╴Stripe1
    ┃  ┃  ┃  ┠╴Stripe2
    ┃  ┃  ┃  ┠╴Monitor
    ┃  ┃  ┃  ┠╴@MeshInstance3D@72
    ┃  ┃  ┃  ┠╴DeckBase
    ┃  ┃  ┃  ┠╴Platter
    ┃  ┃  ┃  ┠╴Record
    ┃  ┃  ┃  ┃  ┠╴Vinyl
    ┃  ┃  ┃  ┃  ┖╴Label
    ┃  ┃  ┃  ┠╴Tonearm
    ┃  ┃  ┃  ┠╴@MeshInstance3D@73
    ┃  ┃  ┃  ┠╴@MeshInstance3D@74
    ┃  ┃  ┃  ┠╴@Node3D@75
    ┃  ┃  ┃  ┃  ┠╴Vinyl
    ┃  ┃  ┃  ┃  ┖╴Label
    ┃  ┃  ┃  ┠╴@MeshInstance3D@76
    ┃  ┃  ┃  ┠╴Mixer
    ┃  ┃  ┃  ┠╴ChannelFader0
    ┃  ┃  ┃  ┠╴ChannelFader1
    ┃  ┃  ┃  ┠╴ChannelFader2
    ┃  ┃  ┃  ┠╴Crossfader
    ┃  ┃  ┃  ┠╴Knob0
    ┃  ┃  ┃  ┠╴Knob1
    ┃  ┃  ┃  ┠╴Knob2
    ┃  ┃  ┃  ┠╴Knob3
    ┃  ┃  ┃  ┠╴SignPostL
    ┃  ┃  ┃  ┠╴SignPostR
    ┃  ┃  ┃  ┖╴SignBoard
    ┃  ┃  ┠╴DJ1
    ┃  ┃  ┃  ┖╴Crowd Male Cheering
    ┃  ┃  ┃     ┠╴Armature
    ┃  ┃  ┃     ┃  ┖╴Skeleton3D
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Pants_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_L_Eye_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Hat_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Head_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Shoes_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Jacket_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Arms_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Teeth_Down_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_R_Eye_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Teeth_Up_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Cigar_Geo
    ┃  ┃  ┃     ┃     ┠╴AirhornHand
    ┃  ┃  ┃     ┃     ┃  ┖╴Airhorn
    ┃  ┃  ┃     ┃     ┃     ┠╴HornBody
    ┃  ┃  ┃     ┃     ┃     ┠╴HornBell
    ┃  ┃  ┃     ┃     ┃     ┖╴HornCan
    ┃  ┃  ┃     ┃     ┖╴@PhysicalBoneSimulator3D@77
    ┃  ┃  ┃     ┖╴AnimationPlayer
    ┃  ┃  ┖╴DJ2
    ┃  ┃     ┖╴Crowd Male Rallying
    ┃  ┃        ┠╴Armature
    ┃  ┃        ┃  ┖╴Skeleton3D
    ┃  ┃        ┃     ┠╴mixamorig_Arms_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Teeth_Down_Geo
    ┃  ┃        ┃     ┠╴mixamorig_R_Eye_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Teeth_Up_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Cigar_Geo
    ┃  ┃        ┃     ┠╴mixamorig_L_Eye_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Pants_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Hat_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Head_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Shoes_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Jacket_Geo
    ┃  ┃        ┃     ┖╴@PhysicalBoneSimulator3D@78
    ┃  ┃        ┖╴AnimationPlayer
    ┃  ┠╴CrowdController3D
    ┃  ┃  ┠╴Spectator00
    ┃  ┃  ┃  ┖╴Crowd Male Angry Gesture
    ┃  ┃  ┃     ┠╴Armature
    ┃  ┃  ┃     ┃  ┖╴Skeleton3D
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Teeth_Down_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Arms_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_R_Eye_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Teeth_Up_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Cigar_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_L_Eye_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Pants_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Hat_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Head_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Shoes_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Jacket_Geo
    ┃  ┃  ┃     ┃     ┖╴@PhysicalBoneSimulator3D@79
    ┃  ┃  ┃     ┖╴AnimationPlayer
    ┃  ┃  ┠╴Spectator01
    ┃  ┃  ┃  ┖╴Crowd Male Cheering
    ┃  ┃  ┃     ┠╴Armature
    ┃  ┃  ┃     ┃  ┖╴Skeleton3D
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Pants_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_L_Eye_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Hat_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Head_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Shoes_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Jacket_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Arms_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Teeth_Down_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_R_Eye_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Teeth_Up_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Cigar_Geo
    ┃  ┃  ┃     ┃     ┠╴HandProp0
    ┃  ┃  ┃     ┃     ┃  ┖╴FlagPole
    ┃  ┃  ┃     ┃     ┃     ┠╴Pole
    ┃  ┃  ┃     ┃     ┃     ┖╴FlagCloth
    ┃  ┃  ┃     ┃     ┃        ┖╴Cloth
    ┃  ┃  ┃     ┃     ┖╴@PhysicalBoneSimulator3D@80
    ┃  ┃  ┃     ┖╴AnimationPlayer
    ┃  ┃  ┠╴Spectator02
    ┃  ┃  ┃  ┖╴Crowd Male Rallying
    ┃  ┃  ┃     ┠╴Armature
    ┃  ┃  ┃     ┃  ┖╴Skeleton3D
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Arms_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Teeth_Down_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_R_Eye_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Teeth_Up_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Cigar_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_L_Eye_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Pants_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Hat_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Head_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Shoes_Geo
    ┃  ┃  ┃     ┃     ┠╴mixamorig_Jacket_Geo
    ┃  ┃  ┃     ┃     ┠╴HandProp0
    ┃  ┃  ┃     ┃     ┃  ┖╴LighterHand
    ┃  ┃  ┃     ┃     ┃     ┠╴Lighter
    ┃  ┃  ┃     ┃     ┃     ┖╴LighterFlame
    ┃  ┃  ┃     ┃     ┃        ┖╴Flame
    ┃  ┃  ┃     ┃     ┖╴@PhysicalBoneSimulator3D@81
    ┃  ┃  ┃     ┖╴AnimationPlayer
    ┃  ┃  ┠╴Spectator03
    ┃  ┃  ┃  ┖╴Crowd female Dancing Twerk
    ┃  ┃  ┃     ┠╴Armature
    ┃  ┃  ┃     ┃  ┖╴Skeleton3D
    ┃  ┃  ┃     ┃     ┠╴Ch07_Body
    ┃  ┃  ┃     ┃     ┠╴Ch07_Eyelashes
    ┃  ┃  ┃     ┃     ┠╴Ch07_Hair
    ┃  ┃  ┃     ┃     ┠╴Ch07_Heels
    ┃  ┃  ┃     ┃     ┠╴Ch07_Pants
    ┃  ┃  ┃     ┃     ┠╴Ch07_Shirt
    ┃  ┃  ┃     ┃     ┠╴Ch07_Suit
    ┃  ┃  ┃     ┃     ┠╴HandProp0
    ┃  ┃  ┃     ┃     ┃  ┖╴Airhorn
    ┃  ┃  ┃     ┃     ┃     ┠╴HornBody
    ┃  ┃  ┃     ┃     ┃     ┠╴HornBell
    ┃  ┃  ┃     ┃     ┃     ┖╴HornCan
    ┃  ┃  ┃     ┃     ┠╴HandProp1
    ┃  ┃  ┃     ┃     ┃  ┖╴LighterHand
    ┃  ┃  ┃     ┃     ┃     ┠╴Lighter
    ┃  ┃  ┃     ┃     ┃     ┖╴LighterFlame
    ┃  ┃  ┃     ┃     ┃        ┖╴Flame
    ┃  ┃  ┃     ┃     ┖╴@PhysicalBoneSimulator3D@82
    ┃  ┃  ┃     ┖╴AnimationPlayer
    ┃  ┃  ┠╴Spectator04
    ┃  ┃  ┃  ┖╴Crowd female Hip Hop Dancing
    ┃  ┃  ┃     ┠╴Armature
    ┃  ┃  ┃     ┃  ┖╴Skeleton3D
    ┃  ┃  ┃     ┃     ┠╴Ch22_Body
    ┃  ┃  ┃     ┃     ┠╴Ch22_Eyelashes
    ┃  ┃  ┃     ┃     ┠╴Ch22_Hair
    ┃  ┃  ┃     ┃     ┠╴Ch22_Pants
    ┃  ┃  ┃     ┃     ┠╴Ch22_Shirt
    ┃  ┃  ┃     ┃     ┠╴Ch22_Sneakers
    ┃  ┃  ┃     ┃     ┠╴HandProp0
    ┃  ┃  ┃     ┃     ┃  ┖╴Airhorn
    ┃  ┃  ┃     ┃     ┃     ┠╴HornBody
    ┃  ┃  ┃     ┃     ┃     ┠╴HornBell
    ┃  ┃  ┃     ┃     ┃     ┖╴HornCan
    ┃  ┃  ┃     ┃     ┖╴@PhysicalBoneSimulator3D@83
    ┃  ┃  ┃     ┖╴AnimationPlayer
    ┃  ┃  ┠╴Spectator05
    ┃  ┃  ┃  ┖╴Crowd female Moonwalk
    ┃  ┃  ┃     ┠╴Armature
    ┃  ┃  ┃     ┃  ┖╴Skeleton3D
    ┃  ┃  ┃     ┃     ┠╴Ch03
    ┃  ┃  ┃     ┃     ┠╴HandProp0
    ┃  ┃  ┃     ┃     ┃  ┖╴FlagPole
    ┃  ┃  ┃     ┃     ┃     ┠╴Pole
    ┃  ┃  ┃     ┃     ┃     ┖╴FlagCloth
    ┃  ┃  ┃     ┃     ┃        ┖╴Cloth
    ┃  ┃  ┃     ┃     ┖╴@PhysicalBoneSimulator3D@84
    ┃  ┃  ┃     ┖╴AnimationPlayer
    ┃  ┃  ┠╴Spectator06
    ┃  ┃  ┃  ┖╴Crowd female Snake Hip Hop Dance
    ┃  ┃  ┃     ┠╴Armature
    ┃  ┃  ┃     ┃  ┖╴Skeleton3D
    ┃  ┃  ┃     ┃     ┠╴Ch22_Body
    ┃  ┃  ┃     ┃     ┠╴Ch22_Eyelashes
    ┃  ┃  ┃     ┃     ┠╴Ch22_Hair
    ┃  ┃  ┃     ┃     ┠╴Ch22_Pants
    ┃  ┃  ┃     ┃     ┠╴Ch22_Shirt
    ┃  ┃  ┃     ┃     ┠╴Ch22_Sneakers
    ┃  ┃  ┃     ┃     ┠╴HandProp0
    ┃  ┃  ┃     ┃     ┃  ┖╴LighterHand
    ┃  ┃  ┃     ┃     ┃     ┠╴Lighter
    ┃  ┃  ┃     ┃     ┃     ┖╴LighterFlame
    ┃  ┃  ┃     ┃     ┃        ┖╴Flame
    ┃  ┃  ┃     ┃     ┖╴@PhysicalBoneSimulator3D@85
    ┃  ┃  ┃     ┖╴AnimationPlayer
    ┃  ┃  ┖╴Spectator07
    ┃  ┃     ┖╴Crowd Male Angry Gesture
    ┃  ┃        ┠╴Armature
    ┃  ┃        ┃  ┖╴Skeleton3D
    ┃  ┃        ┃     ┠╴mixamorig_Teeth_Down_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Arms_Geo
    ┃  ┃        ┃     ┠╴mixamorig_R_Eye_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Teeth_Up_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Cigar_Geo
    ┃  ┃        ┃     ┠╴mixamorig_L_Eye_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Pants_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Hat_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Head_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Shoes_Geo
    ┃  ┃        ┃     ┠╴mixamorig_Jacket_Geo
    ┃  ┃        ┃     ┠╴HandProp0
    ┃  ┃        ┃     ┃  ┖╴LighterHand
    ┃  ┃        ┃     ┃     ┠╴Lighter
    ┃  ┃        ┃     ┃     ┖╴LighterFlame
    ┃  ┃        ┃     ┃        ┖╴Flame
    ┃  ┃        ┃     ┖╴@PhysicalBoneSimulator3D@86
    ┃  ┃        ┖╴AnimationPlayer
    ┃  ┠╴@Node3D@87
    ┃  ┃  ┖╴PosePivot
    ┃  ┃     ┖╴VisualPivot
    ┃  ┃        ┖╴feedback_rigged
    ┃  ┃           ┠╴Skeleton3D
    ┃  ┃           ┃  ┠╴obj1
    ┃  ┃           ┃  ┠╴MicInHand
    ┃  ┃           ┃  ┃  ┖╴MicInHandProp
    ┃  ┃           ┃  ┃     ┠╴Body
    ┃  ┃           ┃  ┃     ┠╴Band
    ┃  ┃           ┃  ┃     ┖╴Grille
    ┃  ┃           ┃  ┖╴@PhysicalBoneSimulator3D@88
    ┃  ┃           ┖╴AnimationPlayer
    ┃  ┠╴ContactShadow
    ┃  ┠╴@Node3D@89
    ┃  ┃  ┖╴PosePivot
    ┃  ┃     ┖╴VisualPivot
    ┃  ┃        ┖╴feedback_rigged
    ┃  ┃           ┠╴Skeleton3D
    ┃  ┃           ┃  ┠╴obj1
    ┃  ┃           ┃  ┠╴MicInHand
    ┃  ┃           ┃  ┃  ┖╴MicInHandProp
    ┃  ┃           ┃  ┃     ┠╴Body
    ┃  ┃           ┃  ┃     ┠╴Band
    ┃  ┃           ┃  ┃     ┖╴Grille
    ┃  ┃           ┃  ┖╴@PhysicalBoneSimulator3D@90
    ┃  ┃           ┖╴AnimationPlayer
    ┃  ┖╴@MeshInstance3D@91
    ┖╴@Node2D@92
```

> **Read the older entries with this in mind:** everything above that mentions `CrowdLine`,
> `ForegroundCrowd`, `CrowdHaze`, `SilhouetteArt`, `StageSilhouette`, the 15 crowd sprites or
> `CrowdLine.set_night()` describes a system that **no longer exists** — it was deleted on
> 2026-11-24 below. The crowd is 3D only; do not reintroduce a 2D or silhouette layer.

**Measured.** `godot --headless --path godot --script res://tools/headless_roster_check.gd` —
**385 PASS / 0 FAIL, `ALL CHECKS PASSED`** — and `godot --headless --path godot --script
res://tools/facing_audit.gd` — **94 checks, 0 FAIL, `ALL FACING CHECKS PASSED`**. The three new
crowd/DJ checks are the albedo-integrity one (86 surfaces, 0 unbound), material isolation (0
materials shared between characters) and `shadow_tint_amount == 0.0` on every cel material.

**Not verified.** No GPU, display or audio here: the restored female atlases, the brightened crowd,
the removed silhouettes, the facing fix as it *looks* on screen, and the frame rate of eight rigged
spectators on a Chromebook have **not** been seen. The toolbar/visual check is the owner's.

## 2026-11-24 — Playtest regressions, PART 2 (procedural props out, .glb slots in; select screen rebuilt)

Second half of the owner's playtest report. Same rules as PART 1: no programmer art, `ANIM_OFFSET`
and the combat frame data untouched, Chromebook-friendly (no per-frame allocations, no new per-frame
node lookups, no heavy shaders).

### Issue 3 — every procedural prop is deleted; five `.glb` slots replace them

**Deleted (was built in code out of `BoxMesh` / `CylinderMesh` / `SphereMesh` / `QuadMesh`):**
the two speaker stacks (double-18" sub bins, horns, VU LED ladders, rack amps, corner brackets, plinths),
the DJ booth rig (deck shell, two turntables + vinyl, mixer, three channel faders, airhorn), the
wireless microphone each adult fighter held, L!kkle Moore's mic stand, his dictionary, and every crowd
flag, lighter/flame and raised airhorn. No `_draw`, `ArrayMesh` or `CSG*` prop builder survives.

**Kept:** the textured sand stage floor, the stage collision bounds, the barrier, the truss/lights, the
sky/sun/light pool, the contact-shadow quad, the projectiles and `MusicNoteBurst` — these are stage
structure and VFX, not props. `DJBooth3D.airhorn_up()` stays as a clip-state query (`STATE_AIRHORN`)
even though the horn prop is gone.

**`scripts/PropLoader.gd`** (`class_name PropLoader`, `extends Node3D`) — `model_path: String`,
`place_transform: Transform3D`, `required: bool`. On `_ready()` it checks `ResourceLoader.exists()`;
when the file is there it instances the `PackedScene` and runs it through the same shared cel setup as
the fighters and crowd (`CharacterModelSlots.apply_cel`, white tint, `shadow_tint` off → **full
albedo**). When the file is **not** there it loads nothing, draws nothing and emits one
`push_warning("PropLoader: missing <path>")` — never a box, cylinder, capsule, quad or sprite.
`EXPECTED_MODELS` lists the five files so the tree dump and the checks cannot drift from the README.
`is_empty()` and `load_model()` are the only API the rest of the project uses.

**Slots** (each a `PropLoader`, `scale` and `rotation_degrees` live on the slot node for adjustment):

| Slot | Path | Model |
| --- | --- | --- |
| `Arena3D/SpeakerStackLeft` | left of the yard (±2.55, −1.45) | `jamaican_speaker.glb` |
| `Arena3D/SpeakerStackRight` | right of the yard | `rasta_speaker.glb` |
| `Arena3D/DJBooth3D/PropLoader` | behind the stage, 3D DJs at it | `dj_booth.glb` |
| `<fighter>/Skeleton3D/MicInHand/MicInHandSlot` | `BoneAttachment3D` on `mixamorig_RightHand` | Feedback & L!ckshot → `wireless_mic.glb` (no mirroring when turning) |
| same, L!kkle Moore | `BoneAttachment3D` on `mixamorig_RightHand` | `mic_stand.glb` |

`assets/models/props/README.md` documents the contract: **1 unit = 1 m, pivot at the base centre,
facing +Z**. Drop a file in and it appears with no code change.

**Verified empty-folder run** (`godot --headless --path godot --script res://tools/tree_dump.gd`,
all five files absent):

```
PROP SLOTS (5)
  /root/TestArena/Arena3D/SpeakerStackLeft  jamaican_speaker.glb  loaded=false empty=true meshes=0
  /root/TestArena/Arena3D/SpeakerStackRight rasta_speaker.glb     loaded=false empty=true meshes=0
  /root/TestArena/Arena3D/DJBooth3D/PropLoader dj_booth.glb       loaded=false empty=true meshes=0
  .../feedback_rigged/Skeleton3D/MicInHand/MicInHandSlot wireless_mic.glb  loaded=false empty=true meshes=0
  .../lickshot_rigged/.../Skeleton3D/MicInHand/MicInHandSlot wireless_mic.glb loaded=false empty=true meshes=0
MISSING MODELS (5 of 5): jamaican_speaker.glb, rasta_speaker.glb, dj_booth.glb, wireless_mic.glb, mic_stand.glb
```

Zero mesh nodes inside any slot, and the scene tree shows `SpeakerStackLeft` / `SpeakerStackRight` /
`DJBooth3D` with **no** children. The run logs exactly the expected warnings:

```
WARNING: PropLoader: missing res://assets/models/props/jamaican_speaker.glb
WARNING: PropLoader: missing res://assets/models/props/rasta_speaker.glb
WARNING: PropLoader: missing res://assets/models/props/dj_booth.glb
WARNING: PropLoader: missing res://assets/models/props/wireless_mic.glb   (x2, one per fighter)
```

`mic_stand.glb` only warns when L!kkle Moore is in the match — it is the only fighter who asks for it,
so the default Feedback vs L!ckshot match lists four of the five. Nothing crashes, nothing nulls.

### Issue 4 — independent P1/P2 select cursors, lock-in, and "Patois" spelling

`scripts/ui/TitleScreen.gd` was rebuilt around **two independent cursors and two independent locks** —
there is no shared "selected" variable anywhere:

- `p1_cursor` starts on **Feedback**, `p2_cursor` on **L!ckshot** (`MatchSetup.DEFAULT_P2` changed from
  `feedback` to `lickshot`). The menu can no longer open on a Feedback mirror by accident.
- Each card carries its own tag — **P1 in gold, P2 in cyan** — on the panel border, in the corner tag box
  and around the name; the focused panel's cursor arrows (`▶` / `◀`) are drawn inside that player's card,
  never the other one's.
- Keys: **P1** `A`/`D` move, `J` lock, `K` cancel · **P2** `←`/`→` move, `L` lock, `O` cancel ·
  `TAB` AI style · `V` subtitles · `M` beat audition · `ENTER` fight · `ESC` steps back one lock, then
  leaves. Every action fires on **key press** (`event.pressed` and not `event.echo`), never on release,
  and no animation or timer gates a move — a cursor moves on the same frame the key lands.
- P2's keys are handled in the same `_unhandled_input` and are **never** consumed by P1's branch (the
  handler never calls `set_input_as_handled`), so one keyboard drives both panels.
- 1P vs CPU: after P1 locks, `p1_focus` drops to the P2 panel, so P1's own `A`/`D`/`J` pick and lock the
  CPU fighter. `K` unlocks P1 and hands the keyboard back.
- Locked panels fill their bar and read **LOCKED**; `K`/`O`/`ESC` unlock. A mirror match is allowed and
  printed on screen ("MIRROR MATCH · BOTH PLAYERS PICKED …") — a pick is never silently replaced by a
  default, and `ENTER` does nothing at all until **both** sides are locked.
- Hand-off: `MatchSetup.commit_match(p1, p2)` writes `p1_fighter_id` / `p2_fighter_id` (and the older
  `p1_fighter` / `p2_fighter` aliases) in the one autoload; `MatchSetup.start_match()` prints
  `[match] P1 = … P2 = …` and so does `TestArena._ready()`, so the ids that actually loaded are in the log.

**Spelling.** Repo-wide grep for `Patwa`, `Patwah`, `Patoi`, `Patois-ish` found the variant only in
comments, check descriptions and `artifacts/sound-clash/SOUND_CLASH_CULTURE.md` — every player-facing
string already read `PATOIS` / `Patois`. Those comments and the culture note now read **Patois** too.
The **identifier `PATWA_COLLECTION` was deliberately left unchanged** (code depends on it; the brief says
never rename keys/IDs), and so were all Patois entry strings.

**Counts and checksums (before → after, identical):**

| Measurement | Before | After |
| --- | --- | --- |
| Patois entries in `TestArena.PATWA_COLLECTION` | **31** | **31** |
| `BaseFighter.gd` sha256 (frame data) | `8bbf7f540f12820cf4e1cb0065e6e981aa7ae062cfb27959c3a5dd84db1c3371` | same |
| `FighterRoster.gd` sha256 (frame data) | `25b9d82111e6ebacb4cfa02561ce85fc0b2953f5f16e76e43e954dc0c2ac6adb` | same |
| `ANIM_OFFSET` / `ANIM_OFFSET_DEFAULT` (`BaseFighter.gd:203` / `:262`) | untouched | untouched |

**Measured.** `godot --headless --path godot --script res://tools/headless_roster_check.gd` —
**411 PASS / 0 FAIL, `ALL CHECKS PASSED`** (385 in PART 1 + 26 new: five prop slots, empty slots draw no
fallback mesh, IDs unwrapped from the hand, booth/crowd hand attachments gone, and the whole select flow
driven with real `InputEventKey` presses — independent cursors, release-inert keys, lock/unlock, CPU pick,
"cannot start until both locked", P1 = L!kkle Moore vs P2 = Feedback, then P1 = L!ckshot vs P2 = L!ckshot).

**Not verified.** No GPU, display, audio or Chromebook here, and none of the five `.glb` props exist yet:
the select screen's look, the empty speaker/booth positions, the hand-mount transform once a real mic
arrives, and typing on the actual Chromebook keyboard have **not** been seen. Those are the owner's
checks. `godot --headless --path godot --export-release "Web" ../docs/index.html` rebuilds the web
export; it does not prove the art.

## 2026-11-24 — Live-match regressions, PART 1 OF 2: invisible opponent, facing + floor, attack input

Owner playtest of `4560bd2` on `feature/3d-cel-shaded` reported three match-breaking failures.
Every one of them was first **measured** on the real `TestArena.tscn` (not a bare `BaseFighter`),
and each fix is aimed at the measured cause. **`ANIM_OFFSET` / `ANIM_OFFSET_DEFAULT`, every
attack's startup/active/recovery/damage/hitbox value, the 132 BPM beat clock, the round flow and
all 31 Patois entries are untouched**, and no art was added, generated, resized or replaced — the
five `PropLoader` `.glb` slots still draw nothing and still warn (`§` item 53 / PART 2 issue 3).

### Issue 1 — the opponent rendered ~76 m above the sand (read as "invisible P2")

**Measured cause.** `FighterModel3D._play_baked_idle()` picked `animation.get_animation_list()[0]`
*after* `_install_clips()` had already mounted the Mixamo library. That list also contains library
entries, so the call restarted an arbitrary clip — `mixamo/getup` for Feedback — or the body's own
raw baked export (`Armature|Armature|mixamo_com|Layer0` for the two Tripo bodies), whichever sorted
first. Those baked takes animate `mixamorig_Hips` **position** in the source rig's units, which put
the rendered body at world **y ≈ 76 m** (P1 in the mirror match) and out of the camera; the same
call also overwrote the state machine's idle, so nothing the FSM asked for was ever drawn.
`ModelSource` binding, `visible`, mesh and surface counts were all correct — the geometry was simply
above the frame.

**Fix.** `_play_baked_idle()` now returns early whenever a Mixamo library is installed, so the
library is the only thing that can drive a rigged fighter. `_play_role()` no longer short-circuits on
the role name alone: it also compares `animation.current_animation` with the clip it wants and the
playing state, then re-plays, so a clip left on the player by anything else can never freeze the
body on the wrong take.

### Issue 2 — facing the camera, and sinking / teleporting on knockdown

**Measured causes.**
1. `hips_yaw_delta()` took the **Y term of `pose * rest⁻¹` in YXZ order** as "the heading". That is
   not a heading: on the two rigs whose pelvis carries a large bind yaw (L!ckshot −59.6°, L!kkle
   Moore −51.2°) a few degrees of pitch/roll leak into that Euler term, and it reported a phantom
   **29.6° / 39.2°** turn. `_compensate_clip_yaw()` then rotated `VisualPivot` by exactly that
   amount, which is why those two fighters did not face their opponent.
2. The clips' **root translation** was never stripped. Played on a 1.55 m body the Hips position
   keys moved the pelvis metres, so a knockdown sank 0.36–0.47 m through the sand and warped the
   body sideways.

**Fixes.**
- `MixamoClips._strip_root_translation()` removes every `TYPE_POSITION_3D` track on the root node,
  `Hips` or `Root` (iterating backwards so indices stay valid). `MixamoClips.strip_root_motion()`
  applies the same yaw + translation pass to **every** animation on a fighter's player, including
  the body's own baked export in the default library; `FighterModel3D.bind()` calls it before
  anything can play. Every take is now strictly in place: the `CharacterBody2D` owns position, the
  clip owns pose only.
- `pose_turn_yaw()` measures the heading change properly — the signed angle about world up between
  the pelvis' horizontal reference axis at **rest** and at the posed frame. The rest reference is
  essential: both Tripo rigs measure (−0.87, 0.50) / (−0.78, 0.63) at rest while their meshes face
  +X, so an absolute bone axis reports a turn that is not there. `world_forward()` is now
  authored-forward → shipped pivot → pose turn, and `hips_yaw_delta()` returns `pose_turn_yaw()`
  so the pivot compensation cancels a real clip turn and nothing else.
- `FighterModel3D._clamp_to_floor()` is the presentation guard: after posing, if the lowest posed
  bone origin is under `FLOOR_BONE_CLEARANCE` (0.10 m) the pose pivot is lifted by exactly the
  deficit. It only ever lifts, `_animate_pose()` rebuilds the pivot position every frame so the
  correction cannot stack, and `CharacterBody2D`, the 2D sprite and every hitbox are not touched.

### Issue 3 — attack buttons felt dead

Three separate reasons, all fixed:
1. The `_play_baked_idle()` override above meant the combat state changed while the **body kept
   playing one baked clip** — a punch resolved damage but showed nothing.
2. `_play_role()`'s role-only short-circuit (above) could leave the wrong clip running for the
   whole match.
3. **Presses were dropped during hitstop.** `_physics_process()` polled input *after* the
   `_hitstop_frames` early return, so any attack pressed during the 4–9 frozen ticks of a contact
   was lost — exactly "I pressed it and nothing happened". `BaseFighter` now latches attack presses
   (`LATCHED_INPUTS`, `_press_ttl`) at the top of the tick for `INPUT_BUFFER_TICKS`, and
   `_poll_local_input()` consumes them (`_take_press`). One press fires one action, `input_locked`
   clears the latches, and `reset_for_round()` clears them so a round never opens on last round's
   press. Held actions (guard, crouch, movement) and jump keep their instant read, and no frame
   data, damage or hitbox value changed.

### Verification — actually run in this environment

Godot **4.7.2.stable.official (ed1daf0bf)** headless (the workspace binary; no GPU, display or audio
device, and **no export templates are installed for this version**):

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/live_match_check.gd
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --script res://tools/facing_audit.gd
```

- **`tools/live_match_check.gd` (new, 123 assertions, `ALL LIVE MATCH CHECKS PASSED`, exit 0)** —
  boots the real arena for all **9 pairings** and asserts, per side: the model is `visible`, has a
  non-empty `MeshInstance3D` with a real surface, its **live skinned-mesh bounds** (skeleton pose ×
  mesh skin weights, sampled) sit inside the camera frustum and on screen, the lowest drawn point is
  on the sand, and the rendered forward is within 5° of +X (P1) / −X (P2) with the pivot yaw off its
  expected value by ≤0.5°. Then, for all three fighters: a 200-tick knockdown → get-up run keeps the
  lowest drawn point ≥ −0.05 m with **zero** body teleport and the render anchored to the body
  within 0.02 m, and **no installed take animates Hips/Root position**. Finally it presses
  `p1_light` / `p1_heavy` / `p1_tump` / `p1_upper_box` / `p1_grab` and holds `p1_guard` through the
  real InputMap on each fighter and requires the matching state, plus one jab pressed **during
  hitstop** that must still fire.
- **`headless_roster_check.gd`: 411 PASS / 0 FAIL, `ALL CHECKS PASSED`** — unchanged.
- **`facing_audit.gd`: 94 checks, 0 FAIL, `ALL FACING CHECKS PASSED`** — unchanged, and now backed
  by a rest-referenced measurement rather than the self-cancelling one.
- The 58 `.fbx.import` sidecars that Godot 4.7's importer rewrote during the import pass were
  reverted, so the committed import settings stay as authored.

### Not verified, and what is left

- **No GPU, display or audio device here.** Nothing was watched. The fixes are verified as state,
  geometry, animation name and on-screen projection — not as a look. The owner still needs to see
  the cel look, the topple, the clip transitions and 60 FPS on the Chromebook / iPhone Safari.
- **`/docs` was NOT rebuilt.** No 4.7.2 export templates exist in this workspace (the previous
  exports were built with 4.5.stable), so re-exporting would silently change the engine version of
  the shipped build. The playable `/docs` build therefore still predates these three fixes; rebuild
  it with the pinned 4.5 toolchain before publishing.
- The floor clearance (0.10 m) and the latch window (`INPUT_BUFFER_TICKS`, 12 ticks) are hand-set
  defaults for the owner's playtest, not approved tuning.
- P2 is still AI-driven by design (`use_local_input = false`); the press assertions cover P1.
  Local 2P input remains backlog **B2**.
- `_tick_crouch()` still accepts no attacks and air attacks are still `[TODO]` — unchanged by this
  pass, and part of the documented moveset plan rather than a regression.

## 2026-11-24 — Visual presentation, UI polish and the Godot 4.5 Web rebuild: PART 2 OF 2

Second half of the same owner playtest. Same global rules: **zero programmer art**, and
`ANIM_OFFSET`, every combat frame data value, the 132 BPM beat clock and all 31 Patois entries
are untouched. The five `PropLoader` `.glb` slots still draw nothing and still warn. This
**supersedes the 8-body single-row crowd** described in the PART 1 entry above.

### 1. Packed multi-row 3D crowd on all seven delivered characters

`CrowdController3D` went from 8 spectators in one ringside row to **22 across three staggered
depth rows a side**: 4 front + 4 mid + 3 back per bank, rows at **z −4.15 / −5.05 / −5.95**
(behind the z −2.55 barrier), each body with its own depth jitter, its own inward yaw and its
own height (1.52–1.92 m). Every slot cycles the **seven delivered Mixamo characters** in sorted
filename order — all three male and all four female rigs are on screen at once.

- **Shared geometry.** `CharacterModelSlots.share_meshes()` binds the first instance's `Mesh`
  per node path to every later instance of the same file, so 22 bodies reference **53 unique
  meshes across 170 mesh nodes** (measured). Instancing a `PackedScene` happens to share
  sub-resources in Godot, but that is an importer detail; this is the guarantee.
- **Per-instance look without a repaint.** Each member draws one shader material of its own with
  its bank's light colour multiplied by a seeded **±2.5 % brightness** nudge and a
  **±0.012 hue** nudge, `shadow_tint_amount` still 0.0 — full albedo, no two neighbours sharing
  a material.
- **Ripple.** Reaction delay is now row base (0 / 0.11 / 0.22 s) + 0.028 s per metre along the
  bank + seeded jitter, so ringside answers first and the back row last.
- **Cost.** 76,178 crowd triangles + 6,982 booth = **83,160**, measured from the built meshes,
  inside a raised **90,000** atmosphere ceiling (was 40,000). Each character is still held to
  ≤3,500 triangles by its own assertion.

### 2. Afternoon / Sunset / Night rebuilt as three designed light rigs

`Arena3D.PHASES` now drives a real key + fill + rim + fog + sky setup per phase, instead of one
warm tint with the spots turned up:

| | Afternoon | Sunset | Night |
| --- | --- | --- | --- |
| Sun | 1.90, warm white, high | 1.55, amber, 9° above horizon | 0.10 (effectively off) |
| Fill | cool blue 0.26 | **violet/magenta** 0.38 | deep blue 0.46 |
| Spots | 0.26 (resting) | 0.85 amber | **3.00 cool white** |
| Rim | warm sand 0.80 | magenta-amber 1.35 | **cyan 1.60** |
| Ambient | blue sky 0.56 | warm violet 0.48 | deep indigo 0.32 |
| Fog | 0.0032 pale | 0.0115 amber | 0.019 indigo |
| Sky | saturated zenith → warm gold horizon | violet zenith → **amber horizon** | near-black indigo |

The fighters' **crisp directional shadow is preserved in every phase**: the key light always
casts, with `light_angular_distance = 0` (hard-edged), `shadow_blur 0.7`, `shadow_bias 0.03`,
2 splits at 0.28 and a 26 m shadow distance. The cool camera fill is now a phase value, not a
fixed colour, which is what stops dusk and night reading as one flat amber card.

### 3. Bigger, bolder arcade UI and sharper note VFX

- **Match HUD** (`TestHud`): health bars **442 × 32** (was 320 × 18) with a dark plate, gold
  border, Rasta corner tab, two-tone lit fill and 23 px Bungee name plates; Hype meter
  **264 × 22** with a 50 % milestone tick and a 17 px readout; round clock **160 × 66** with
  **40 px** digits under a Rasta rail; round-win pips grown to r 8 with a gold ring; Patois pill
  64 px tall with a 27 px shout and 16 px gloss; banners up to 36 / 88 / 46 px (round / K.O. /
  rematch); `FORWARD!` surge banner 648 × 112 with 48 px type; bottom legend 14 px.
- **Character Select** (`TitleScreen`): cards **544 × 348** with a Rasta top rail, a colour
  frame, a dark inset and a gold inner rail; **58 px** fighter names, a **34 px** P1/P2 tag,
  22 px taglines, a 30 px `LOCKED` badge; splash title 120 / 136 px; 21–27 px footers and
  settings lines. Every input, lock and cursor rule from the PART 1 rebuild is unchanged.
- **Music-note bursts** (`MusicNoteBurst`): burst life tightened 0.72 s → **0.62 s**, velocity
  damping 0.86, glyphs snap to full size at 1/8 of the burst and shrink out after 55 %, note
  heads up to 22 segments with a crisper doubled flag edge, a **thin 40-segment bass ring** and
  a new **hot white-gold impact flash ring** that is gone in **0.16 s** — the readable "hit"
  frame before the notes follow through.

### 4. `/docs` rebuilt with pinned Godot 4.5-stable

`df -h ~` first (187 MB free on `/`, 1.4 GB in `/tmp`). Then:

- **Engine:** `Godot_v4.5-stable_linux.x86_64` (69,032,926 B zip → 135,868,560 B binary),
  reporting **4.5.stable.official.876b29033**, downloaded to `/tmp` and removed after the export.
- **Template:** only `templates/web_nothreads_release.zip` (9,440,969 B) was taken out of the
  1,356,853,963 B `Godot_v4.5-stable_export_templates.tpz` — a Python script read the remote
  ZIP's central directory through HTTP range requests and fetched just that member, so the
  1.36 GB archive never touched the disk. It is installed at
  `~/.local/share/godot/export_templates/4.5.stable/` with `version.txt`.
- **A stale-import trap worth recording.** Pointing 4.5 at a project whose `.godot/imported`
  cache had been built by 4.7.2 loads the FBX scenes but reports **zero animation tracks** —
  all 38 clip roles failed to bind and the build would have shipped silent, T-posed fighters.
  Deleting `godot/.godot/imported` and re-importing with 4.5 fixed it (the same probe then
  reported `anims=1 tracks=53`); the committed `.import` sidecars were **not** rewritten, so
  no import churn was committed. Always build the shipped Web export with the pinned 4.5
  toolchain, and do not trust an import cache produced by another engine version.
- **Export:** `--headless --path godot --export-release "Web" ../docs/index.html` (exit 0, 17 s).
  `docs/index.pck` **68,621,868 B** (69,880,088 before), `index.wasm` 38,057,390 B,
  `index.js` 305,185 B, `index.html` 5,449 B. The only HTML change is the pck size in
  `GODOT_CONFIG`. Log output was the environment's known non-fatal fontconfig noise.

### Verification actually run

Authoring pass on **4.7.2.stable**, final pass on **4.5.stable.official.876b29033**, both
headless, both identical:

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --script res://tools/live_match_check.gd
godot --headless --path godot --script res://tools/facing_audit.gd
godot --headless --path godot --export-release "Web" ../docs/index.html
```

- **`headless_roster_check.gd`: 425 PASS / 0 FAIL, `ALL CHECKS PASSED`** (411 before). New
  assertions: 18–24 spectators (**22**); two equal banks of 11; three rows holding 8 / 8 / 6
  with a real depth span behind the barrier; **all seven** delivered models on stage; unique
  meshes fewer than mesh nodes (sharing); the raised 90,000-triangle ceiling; the crisp shadow
  settings; the violet sunset fill and amber-horizon/violet-zenith sky; the cyan night rim and
  indigo ambient; the burst's impact flash ring; the HUD's 442 × 32 bars, arcade framing and
  40 px clock.
- **`live_match_check.gd`: 123 checks, 0 FAIL** — unchanged (all nine pairings, facing, floor,
  input).
- **`facing_audit.gd`: 94 checks, 0 FAIL** — unchanged.
- Both earlier suites' crowd assertions were updated for 22 bodies (the "10 delivered
  characters" count and the right-bank act index now derive from `zone_count()` instead of
  hard-coded 4s).

### Not verified — no GPU, display or audio device here

Nothing was **seen**. The packed crowd's look and spacing, whether 22 rigged bodies plus 83k
triangles actually hold 60 FPS on the Chromebook / iPhone Safari, the new light rigs' colour and
contrast in motion, the dodge/ripple feel, the new HUD and select-screen geometry on a real
1080p/720p screen, and the note flash's readability at speed are all **unmeasured**. The
triangle count, the sharing structure, the phase values, the HUD constants and the Web export
are arithmetic and state, not eyes. `/docs` is rebuilt from this commit, but the build has not
been opened in a browser here.

## 2026-11-24 — Stefan Iverson Virtual Mentor combat-feel overhaul (all 6 systems)

Owner brief: implement the complete 2D-to-3D fighting-animation overhaul on
`feature/3d-cel-shaded` (Godot 4.5-stable) — six presentation systems on the 3D layer,
headless verification, `/docs` rebuilt, pushed. **Implemented and headlessly verified;
nothing has been seen, heard or timed** (this environment has no GPU, display or audio
device).

**Core combat determinism is untouched.** `BaseFighter.gd` sha256
`d69c8d859855c6ab9d6565135e2c884d7ba2faeb78d765f2e7a2cb39df70f675` and `FighterRoster.gd`
sha256 `25b9d82111e6ebacb4cfa02561ce85fc0b2953f5f16e76e43e954dc0c2ac6adb` are byte-identical
to the previous commit — no `ANIM_OFFSET`, FSM tick count, hitbox, hurtbox, 132 BPM beat
window, Crowd Hype rule or Patois entry changed. `tools/animation_feel_audit.gd` asserts
both hashes on every run. Zero programmer art was added: the five `PropLoader` `.glb` slots
are untouched and still draw nothing (they still warn).

### New files

- `godot/scripts/fighters/AnimationFeel.gd` — `class_name AnimationFeel`, the shared maths:
  stepped quantization, the attack curve, the overshoot ramp, the engagement/negative-space
  angles, tension, the two squash presets and their damped spring, the recoil ladder, the
  ground-pin tolerance. Used by both the runtime and the audit, so they cannot drift apart.
- `godot/scripts/fighters/FightBodyModifier3D.gd` — `class_name FightBodyModifier3D extends
  SkeletonModifier3D`. Caches Spine1/Spine2/Neck/Head/shoulder/arm bone indices once and
  writes the whole-body engagement, negative space, eye-line, overshoot, micro-tension and
  the additive recoil whip. Registered on the fighter's `Skeleton3D` with `active = false`
  and driven explicitly by the proxy at process priority 100, so the layer always lands
  after the AnimationPlayer wrote the clip pose.
- `godot/tools/animation_feel_audit.gd` — 142 checks (below).

### The six systems

1. **Stepped arcade pose quantization — `F4`, default ON.** `FighterModel3D._drive_clip_time()`
   seeks the sampled clip time every frame from the fighter's combat phase and quantizes it to
   an **18 fps** grid (inside the 16–20 owner band) during `ATTACK_STARTUP/ACTIVE/RECOVERY`,
   `HITSTUN` (hitstun *and* blockstun) and `TAUNT`. The clip therefore holds ~3.3 frames at
   60 fps and the mid-swing breakdown poses are actually sampled instead of being skipped by a
   linear playhead. `CharacterBody2D` movement, the camera and every contact point stay at a
   smooth 60 fps. `F4` (`TestArena.toggle_stepped_arcade()`) flips it live on both fighters and
   flashes `STEPPED ARCADE · ON/OFF` in the HUD corner; the legend lists `F4 stepped step`.
2. **Venom/Makoto non-linear attack curve.** At bind, each attack clip's true peak hand/foot
   reach is measured (24 samples, horizontal hand/foot extension from the hips) and stored as
   `t_impact`, clamped to 0.36–0.62. Measured: Feedback light 0.36, strong 0.36, tump 0.62,
   upper_box 0.50, special 0.50; L!ckshot light 0.375, tump 0.542, special 0.583; L!kkle Moore
   light/strong/upper_box/special 0.36, tump 0.542, kick 0.50. `STARTUP` compresses into the coil
   (`0.35 · p^1.6` → 0.35); `ACTIVE` whips across the breakdown poses to `t_impact` in 1–2 frames
   (frame 1 already ≥75 % of the way) and holds it through a 3-frame settle; `RECOVERY` eases
   `t_impact → 1.0`. Hitstop freezes `state_frame`, so the extended silhouette is held across
   active + freeze. A **+4°** upper-spine/shoulder overshoot rides ACTIVE frames 1–2 and is gone
   by frame 4.
3. **"Move everything in the body" + Wolverine negative space.** `FightBodyModifier3D` adds a
   shoulder/upper-spine counter-twist (coil away on startup, drive through on active, unwind on
   recovery), carries the off-arm/elbow 7° clear of the ribcage in every stance, and a 6°
   head/eye-line awareness toward camera. The **hips are never touched** (asserted), so the ±X
   facing audit is unaffected.
4. **Alive hitstop.** The defender gets a classic X-shake on `PosePivot.position.x` (1.2 cm, 2.1
   rad phase) while frozen — presentation only, the `CharacterBody2D`, hurtbox and hitboxes do not
   move. The attacker's Spine2/Head keep a 0.7° micro-tension at 7.5 Hz.
5. **`SquashPivot` impact pop.** New `Node3D` inserted between `VisualPivot` and the model, so the
   pop can never leak into the facing pivot or a hand attachment. Anticipation/landing/knockdown
   `(1.06, 0.92, 1.06)`, heavy/special contact `(1.07, 1.04, 0.95)` (a light strike gets half),
   driven by a damped spring (stiffness 210, damping 26) that returns **exactly** to
   `Vector3.ONE`. Every `BoneAttachment3D` hand prop is inverse-scaled per axis against the pop,
   so a mic or mic stand keeps its own proportions.
6. **Additive hit-react overlay + ground pinning.** Recoil strength is read from the **existing**
   `strike_resolved` result — blocked 0.40, light 0.55, heavy 1.00, counter 1.35 — and whips
   Spine1 → Spine2 → Neck → Head on hitstun/blockstun with a 0.42 s decay. Horizontal drift is
   locked by construction (the takes carry no Hips/Root position tracks and the Hips yaw stays
   pinned), and `_pin_feet_to_ground()` places the lowest planted foot/toe so the **drawn sole**
   sits on world y 0 within 1 cm, in every grounded state and both facings.

### Defects found and fixed while doing it

- **Ground calibration needed the real skin mapping.** `ARRAY_BONES` indexes the skin's bind list
  on the Mixamo body and skeleton bones directly on the two Tripo bodies; assuming one convention
  made Feedback's drawn sole measure **0.72 m above its own foot bones** (the old bounds helper
  only asserts a lower bound, so nothing caught it). `_measure_sole_drop()` now measures both
  readings once at bind and keeps the physically plausible one (`sole_bind_mapped`), which is
  exposed and asserted.
- **`hips_yaw_delta()` no longer gated on `is_playing()`.** A clip that reached its end kept its
  baked hips turn, which the facing pivot therefore did not cancel — up to 14° off ±X after a
  clip was driven to its last frame. Facing is now corrected whether the take is playing, paused
  or finished.
- **The squash spring clamps its dt to 1/30 s.** An explicit spring integrated with one long first
  frame (cold start / stalled tab) diverged and threw the mesh bounds into the 10^15 range; a
  live-match knockdown check caught it.

### Verification actually run — Godot **4.5.stable.official (876b29033)**, headless

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/animation_feel_audit.gd
godot --headless --path godot --script res://tools/facing_audit.gd
godot --headless --path godot --script res://tools/live_match_check.gd
godot --headless --path godot --script res://tools/headless_roster_check.gd
godot --headless --path godot --export-release "Web" ../docs/index.html
```

- **`animation_feel_audit.gd` — 142 checks, 0 FAIL, `ALL ANIMATION FEEL CHECKS PASSED`.** Covers
  both combat-file hashes; the 18 fps band; `quantize()` grid-exactness and the distinct-pose
  ceiling; the coil → whip → settle → recovery numbers; the +4° overshoot ramp; the recoil
  ladder and decay; both squash presets and the spring's exact return; per fighter — foot-bone
  discovery, a cached modifier, `SquashPivot` parentage, a plausible sole offset, a `t_impact`
  inside the band for every attack clip, **stepped seeks only on the grid** with ≥6 held frames
  of 14 and F4-OFF smooth again (13–14 of 14 frames off grid), shoulder/spine/neck/head deltas
  with the **hips untouched (<0.01 rad)**, hitstop tension present and silent outside hitstop,
  light < heavy < counter recoil, `strike_resolved` arming only on a hit that lands on *this*
  fighter, the stretch/squash peaks, prop counter-scaling, the squash returning to exactly one,
  and **the drawn sole within 1 cm of the sand in IDLE/WALK/ATTACK_ACTIVE/HITSTUN/TAUNT on both
  facings** (measured −0.0004 … −0.0091 m), plus facing still within 5° after all of it.
- **`facing_audit.gd` — 94 checks, 0 FAIL, `ALL FACING CHECKS PASSED`.**
- **`live_match_check.gd` — 123 checks, 0 FAIL, `ALL LIVE MATCH CHECKS PASSED`.**
- **`headless_roster_check.gd` — 425 PASS, 0 FAIL, `ALL CHECKS PASSED`.**
- Real `TestArena.tscn` booted 300 frames headless with no script error (only the known exit-time
  "1 resources still in use" notice and the environment's fontconfig warning).

**`/docs` rebuilt** with the pinned 4.5 toolchain (the import cache was rebuilt from scratch with
4.5 first — a 4.7-built cache loads the FBX scenes with zero animation tracks):
`index.pck` **68,659,380 B** (68,621,868 before), `index.wasm` 38,057,390 B,
`index.js` 305,185 B, `index.html` 5,449 B. The engine download in `/tmp` was deleted after the
export.

### Not verified

- **No GPU, display or audio device here, so nothing was watched.** The 18 fps stepped read, the
  whip/overshoot/settle as it *feels*, the shoulder counter-twist silhouette, the negative-space
  gap, the hitstop shake and micro-tension, the impact pop, the prop isolation and the ground pin
  are verified as numbers and bone/test transforms, not as a look.
- **60 FPS on a Chromebook / iPhone Safari is unmeasured.** The layer adds no per-frame allocation,
  no node lookup, no texture and no extra pass: every bone id, foot bone, prop baseline and
  `t_impact` is cached at bind, and the only per-frame work is a handful of quaternion writes, one
  `seek()` and one scale write.
- The 5 mm pin bias, the 0.05 m pin deadband, the 18 fps rate, the 3-frame settle, the 4° overshoot,
  the engagement/negative-space angles and the recoil ladder are hand-set defaults awaiting the
  owner's eye and a device playtest.

## 2026-11-24 — PART 1 of 2: combat-feel audit, live-match integrity, stepped poses, attack curve, body layer

Owner brief: PART 1 of the Stefan Iverson-technique overhaul on `feature/3d-cel-shaded`, in five
numbered commits. Hard rules read at the top of every commit: `BaseFighter.gd` `ANIM_OFFSET`, all
combat frame data/hitboxes, the 132 BPM beat sync, the Crowd Hype rules and the 31 Patois entries
stay byte-identical; animation code reads combat state and never writes it; **zero programmer art**
(no primitive prop or character meshes — 2D UI and material/post-process shaders are fine); 60 FPS
on a Chromebook and iPhone Safari, so zero per-frame allocations and every bone/node cached; the
techniques are implemented as techniques and the mentor is never cited in code.

### COMMIT 0 — Audit (documentation only)

`git pull --rebase origin feature/3d-cel-shaded`: already current (`behind=0`; HEAD `7d4adbb`), so
no rebase ran. The pre-existing, unrelated `art-source/` working-tree deletions were left untouched
and were not staged.

**Baselines actually run in this session** (Godot **4.5.stable.official, 876b29033**, headless,
`--import` first, no GPU/display/audio device):

| Suite | Result |
| --- | --- |
| `tools/headless_roster_check.gd` | **425 checks, 0 FAIL**, `ALL CHECKS PASSED` |
| `tools/live_match_check.gd` | **123 checks, 0 FAIL**, `ALL LIVE MATCH CHECKS PASSED` |
| `tools/facing_audit.gd` | **94 checks, 0 FAIL**, `ALL FACING CHECKS PASSED` |
| `tools/animation_feel_audit.gd` | **142 checks, 0 FAIL**, `ALL ANIMATION FEEL CHECKS PASSED` |

#### What exists vs what is missing

| Spec item | State at `7d4adbb` | Evidence | PART 1 action |
| --- | --- | --- | --- |
| C1 · both fighters inside the frustum, all 9 pairings | **EXISTS** | `live_match_check`: `_check_pair` × 9, skinned bounds projected into the viewport | keep; no change needed |
| C1 · `VisualPivot` strictly ±X within 5° | **EXISTS** | `facing_audit` 94 checks; `animation_feel_audit` re-asserts after every system | keep |
| C1 · no root/hips drift, sink or teleport on knockdown/get-up | **EXISTS** | `live_match_check` `_check_knockdowns`: lowest ≥ −0.05 m, body drift ≤ 0.5 m, render anchor ≤ 0.02 m, no Hips/Root position tracks | keep |
| C1 · J/K/U/I/L/S answer on the **press frame** | **PARTIAL** | `_press()` polls up to 8 ticks, so a 1–2 tick lag would still pass | **REFINE** — assert the response on the very next tick |
| C1 · packed multi-row 3D crowd, all 7 Mixamo models | **EXISTS** | roster check: 22 spectators, 3 rows, 10/10 banks, all seven delivered models | keep |
| C1 · Afternoon/Sunset/Night vibrant, crisp fighter shadows | **EXISTS** | roster check: three light rigs, `light_angular_distance 0`, per-phase fill/rim/ambient | keep |
| C1 · bold large arcade fonts, Select + HUD | **EXISTS** | roster check: Bungee faces, 442×32 bars, 58 px select names, 40 px clock | keep |
| C1 · `PropLoader` slots stay **empty**, no procedural stand-ins | **EXISTS** | five slots, `is_empty()`, zero child meshes | **REFINE** — assert it from the live arena (not only the roster probe) |
| C2 · stepped 16–20 fps poses, F4 live, HUD label | **EXISTS** | `AnimationFeel.STEPPED_FPS 18`, `_drive_clip_time`, `F4` toast + legend | **REFINE** — expose `step_fps` on the model as the spec asks |
| C3 · `t_impact` measured per attack clip, cached | **EXISTS** | `_measure_impact_times` / `_measure_clip_peak`, 24 samples, band 0.36–0.62 | keep |
| C3 · coil → 1-frame whip → overshoot → settle → hold | **EXISTS** | `startup_progress` / `active_progress` / `recovery_progress`, `+4°` ramp | keep |
| C3 · coil depth scaled by **move weight** (visual only) | **MISSING** | coil always ends at 0.35, light and heavy alike | **BUILD** |
| C3 · curve only remaps clip time, never moves ACTIVE | **EXISTS** | `_attack_clip_progress` reads `state_frame`; no state is written | keep |
| C3 · **arc enforcement** (curved limb path, lateral overshoot bias) | **MISSING** | no lateral component anywhere in the swing | **BUILD** |
| C3 · **1-frame skinned limb smear** on the whip (bone scale) | **MISSING** | no bone scaling | **BUILD** |
| C4 · `SkeletonModifier3D`, cached bone IDs | **EXISTS** | `FightBodyModifier3D`, 8 bones cached at bind, `apply_now()` | keep |
| C4 · runs after the curve, before foot pinning | **EXISTS** | `_process`: drive → lock → compensate → rig → feel → pin → clamp | keep |
| C4 · KOF-Vanessa shoulder/spine counter-twist | **EXISTS** | `engage_twist` on Spine1/Spine2/shoulders | keep |
| C4 · subtle limb clearance from the torso | **EXISTS** | `negative_space` on arms + shoulders | keep |
| C4 · camera-facing **chest**/eye-line cheat at the strike pose | **PARTIAL** | neck + head only; the chest never turns | **BUILD** the chest part |
| C4 · cap total influence, facing stays within 5° | **MISSING** | no explicit cap; only the outcome was asserted | **BUILD** the cap + assertion |

### COMMIT 1 — Live-match integrity (tests tightened, no combat change)

`tools/live_match_check.gd` grew **123 → 167 checks** (44 new) and stays **0 FAIL**. Nothing in
`BaseFighter.gd`, the frame data or the F4 feel layer needed fixing: the extra checks confirmed the
behaviour instead of exposing a defect, with one measurement corrected (below).

- **(d) Press-frame response.** The old `_press()` polls up to 8 ticks, so a 1–2 tick lag would have
  passed. The new check presses the real InputMap action, gives the fighter **exactly one** physics
  tick in which the press is already visible (frame A begins with the key down; the state is read
  once frame A has finished), and requires the state change by the end of that tick. Verified for
  J / K / L / I / U and the held S guard, on all three fighters: every one transitions on the press
  frame — `ATTACK_STARTUP` (or `GRAB`) on the same tick the key goes down, guard up on the same tick.
  This also re-validates the hitstop press latch from the earlier fix from the outside.
- **(e) Presentation contract, measured on the live `TestArena.tscn`:**
  - five `PropLoader` slots, **all empty**, **zero** child `MeshInstance3D` — no procedural stand-in
    anywhere. The yard's three environment slots (`jamaican_speaker.glb`, `rasta_speaker.glb`,
    `dj_booth.glb`) plus one wireless-mic slot per adult fighter.
  - **Correction to an earlier assumption, not a bug:** a Feedback-vs-L!ckshot match carries five
    slots but only *four distinct* files, because L!kkle Moore's `mic_stand.glb` slot only exists when
    he is in the match. The check now asserts the three environment slots by name, both adult
    wireless-mic slots, and then spawns a **L!kkle Moore vs Feedback** arena to prove his
    `mic_stand.glb` slot is present and equally empty. Asserting a fixed five-name set against one
    match would have been a false failure.
  - **22** spectators (18–24 band) drawn from **all seven** delivered Mixamo crowd models.
  - **Three distinct light rigs**, sun / fill / rim energies `1.90/0.26/0.80`, `1.55/0.38/1.35`,
    `0.10/0.46/1.60`, each keeping `shadow_enabled` with `light_angular_distance ≤ 0.001` — the crisp
    directional fighter shadow the owner asked for never disappears.
- Facing stays **94/94**, roster **425/425**, feel audit **142/142** on the same commit.

### COMMIT 2 — Stepped arcade pose quantization (`step_fps` export)

The stepping itself already existed at `7d4adbb`; this commit gives it the export the spec asks for
and pins the re-grid behaviour with tests. **Presentation only** — no combat value, hitbox or tick
count changed.

- `FighterModel3D` gains **`@export_range(16, 20, 1) var step_fps := 18.0`** (default
  `AnimationFeel.STEPPED_FPS`). `_drive_clip_time()` now derives the pose lattice from
  `AnimationFeel.step_count(anim.length, step_fps)`, so a designer can re-grid one body from the
  inspector inside the owner's 16–20 band without touching code. `feel_snapshot()` reports it.
- The world root, the `CharacterBody2D`, the camera and every collision stay on the smooth 60 fps
  path; only the **sampled skeleton pose** is quantized. Idle, walk and jump never step — the gate is
  still the combat states (startup/active/recovery, hitstun/blockstun, taunt).
- `F4` still flips both bodies through the shared `AnimationFeel.stepped_arcade` and flashes the HUD
  label; the default is ON. `set_stepped_arcade()` is now documented as the *shared* switch, because
  writing it also updates the static default.

**Defect found by the new check (test-only, no player impact).** The audit's F4 A/B used
`set_stepped_arcade(false)` and then "restored" `AnimationFeel.stepped_arcade` — but the OFF call had
already flipped that static, so the restore was a no-op, quantisation stayed off for the rest of the
run, and the new 16 fps lattice check failed on all three fighters with **unquantized** times. The
A/B now sets the **per-instance** `stepped_arcade` field and restores from the static. The 16 fps
checks pass: lattice 36 / 21 / 52 steps for the three light clips, **7–10 of 10** frames off the
18 fps grid, proving the export really drives the grid.

Suites on this commit: feel audit **151** (was 142), facing **94**, live match **167**, roster **425**
— all 0 FAIL.

### COMMIT 3 — Non-linear attack curve: weight-scaled coil, arc enforcement, 1-frame smear

Three refinements to the existing curve. **The curve still only remaps clip time**: `ACTIVE` starts and
ends on the combat ticks exactly as before, `_attack_clip_progress()` reads `state_frame` and writes
nothing, and no damage/startup/active/recovery value moved.

- **Coil depth scales with the move's visual weight.** `AnimationFeel.move_weight(damage)` (0.35–1.0,
  clamped) and `coil_end(weight)` lerp the anticipation from **0.42 (a jab)** to **0.30 (a full-weight
  heavy)**, and `startup_progress` / `active_progress` take that coil value. Measured on the real
  bodies: jab **0.356**, upper box **0.300** (Feedback) / **0.364 → 0.300** (L!ckshot). Reading
  `damage` is a read-only presentation input — the value belongs to `FighterRoster` and is never
  written back. `last_attack_weight` / `last_coil_end` expose it for the audit and the HUD.
- **Arc enforcement.** `AnimationFeel.arc_bias(frame, weight)` returns the signed lateral bias of the
  swing — **0.210 rad on the whip frame at full weight** — from `ARC_SWING 0.16` plus a
  `ARC_LATERAL_OVERSHOOT 0.05` push past the target on the whip frames, ramped `1.00 / 0.55 / 0.20 / 0`
  across the settle and scaled by the facing sign. `FightBodyModifier3D` applies it as a yaw on the
  striking shoulder, a smaller yaw on the upper arm and a backward rotation on the forearm, so the
  limb **traces an arc** instead of translating along a straight line to the target — and the contact
  frame leans a hair beyond its own arc. The audit asserts ≥2 bones actually rotate.
- **One-frame skinned limb smear.** On `ACTIVE` frame 1 only, the striking upper arm and forearm get a
  **volume-preserving bone stretch** (`smear_scale(1.0)` = `(0.937, 1.140, 0.937)`), and the very next
  applied frame restores `Vector3.ONE`. Bone scale only: nothing is re-skinned, re-exported or turned
  into extra geometry, and the smear never touches the hips. `_clear_smear()` runs at the top of every
  applied frame with two cached indices, so the restore cannot be missed even if the state changes
  mid-frame — no per-frame arrays, no allocation.

**Finding while asserting it:** the hips carry a legitimate non-unit pose scale on the Tripo uploads
(their 0.01 unit scale), so "the hips scale is 1" was the wrong contract and failed on two of three
fighters. The check now measures that the layer **does not change** the hips scale.

Suites: feel audit **172** (was 151), facing **94**, live match **167**, roster **425** — all 0 FAIL.

### COMMIT 4 — Whole-body engagement: chest cheat, influence cap, ordering contract

The counter-twist, the negative space and the explicit `SkeletonModifier3D` drive already existed;
this commit adds the parts the spec was missing and makes the ordering a property of the scene rather
than a comment.

- **Camera-facing chest cheat.** `AnimationFeel.CHEST_CHEAT = 0.075` rad (**4.3°**, measured on all
  three bodies) turns `Spine2` out of pure profile — full at the strike pose, a third of it in a
  neutral stance — on top of the existing neck/head eye-line. It is an **absolute** yaw, never
  facing-signed: the camera does not move when the fighter turns, so the chest always opens toward
  it. This is what keeps the contact silhouette readable at phone size instead of collapsing to a
  line.
- **Total influence cap.** The layer is a garnish on a baked take, not a second animation, so it now
  budgets its yaw. **`MAX_BONE_YAW = 0.30` rad per bone, cumulative across every system in the frame**
  (two systems writing the same spine cannot add up past 17°), and **`INFLUENCE_CAP = 1.20` rad per
  frame**. `_yaw_budget` is a `PackedFloat32Array` resized once at bind and refilled per frame — no
  allocation, no dictionary. Measured: a deliberately absurd request (2.0 rad chest + 2.0 rad twist)
  is clipped to **17.2°** on the spine and **0.60 rad** total; the *real* maximum strike stack — twist,
  negative space, eye-line, chest, overshoot, arc, tension and a counter recoil all at once — spends
  **0.94 rad**, so the cap never bites on legitimate work.
- **Ordering is structural.** The modifier is a child of the fighter's `Skeleton3D` with
  `active = false`, driven by `FighterModel3D._process` at priority 100 between `_drive_clip_time()`
  (the curve) and `_pin_feet_to_ground()`. The audit asserts parent + `active` so a future change
  cannot let the skeleton invoke it at an unknown point in the frame.
- **Facing re-verified:** `facing_audit` **94/94**, plus the audit's own ±5° check with every system at
  maximum influence.

Suites: feel audit **190** (was 172), facing **94**, live match **167**, roster **425** — all 0 FAIL.
Real `TestArena.tscn` booted 240 frames headless with no script error.

### PART 1 summary

| Commit | Hash | Content | Suites |
| --- | --- | --- | --- |
| 0 | `93cfc02` | Audit table + baselines (docs only) | 425 / 123 / 94 / 142 |
| 1 | `65f514d` | Press-frame + live-arena presentation contract tests (123 → 167) | 425 / 167 / 94 / 142 |
| 2 | `a2a8b1b` | `step_fps` export, 16 fps re-grid proven (142 → 151) | 425 / 167 / 94 / 151 |
| 3 | `1b1ea3d` | Weight-scaled coil, arc enforcement, 1-frame limb smear (151 → 172) | 425 / 167 / 94 / 172 |
| 4 | *(this)* | Chest cheat, influence cap, ordering contract (172 → 190) | 425 / 167 / 94 / 190 |

**`/docs` rebuilt** with the pinned Godot 4.5 toolchain after commit 4, so the playable build is this
source revision: `index.pck` **68,673,716 B**, `index.wasm` 38,057,390 B, `index.js` 305,185 B,
`index.html` 5,449 B. The old `.pck` was deleted first because the 4.3 GB disk was at 98 %, and the
engine download in `/tmp` was removed after the export.

Everything above is **presentation only**. `BaseFighter.gd` (`d69c8d85…f675`) and `FighterRoster.gd`
(`25b9d821…adb`) are byte-identical at every commit — `ANIM_OFFSET`, all frame data, hitboxes, the
132 BPM beat clock, the Crowd Hype rules and the 31 Patois entries are untouched, and the feel audit
re-hashes both files on every run. Zero programmer art was added; the five `PropLoader` slots are
still empty and still warn.

**Not verified:** no GPU, display or audio device in this environment, so nothing was **seen**: the
stepped read, the whip/arc/smear as they feel, the deep coil on a heavy, the chest opening up, the
crowd at 22 bodies and the three light rigs are all numbers, bone transforms and state assertions.
60 FPS on a Chromebook / iPhone Safari is unmeasured (the additions are a handful of quaternion
writes, two bone-scale writes on one frame and one `PackedFloat32Array.fill` per frame — no
allocations, no lookups, no new geometry).

## 2026-11-24 — PART 2 of 2: the Stefan Iverson overhaul, commits 5–8 (hitstop, hit-react, extras, audit)

Branch `feature/3d-cel-shaded`, Godot **4.5.stable.official (876b29033)** headless. Five commits
continue the numbered chain started by PART 1 (`93cfc02`, `65f514d`, `a2a8b1b`, `1b1ea3d`, `0b6a2f3`).
Every change is **presentation only**: `BaseFighter.gd` and `FighterRoster.gd` are byte-identical to
PART 1 — `ANIM_OFFSET`, every startup/active/recovery/damage/hitbox value, the 132 BPM beat clock,
the Crowd Hype rules and all 31 Patois entries are untouched, and the feel audit re-hashes both files
on every run. Zero programmer art.

| # | Commit | What it adds | Roster / live / facing / feel |
| --- | --- | --- | --- |
| 5 | `fac96af` | Hitstop: volume-locked `SquashPivot`, spring camera punch | 425 / 167 / 94 / 195 |
| 6 | `78ee12a` | Direction-aware hit react, foot pinning guard | 425 / 167 / 94 / 195 |
| 7 | `77331f8` | Beat accent, moving-hold idle, variable stepping | 425 / 167 / 94 / 195 |
| 8 | `d926341` | Audit extension + the four defects it caught | 425 / 167 / 94 / **335** |

### Commit 5 — hitstop

- **Volume-locked pop.** `AnimationFeel.squash_volume()` / `volume_preserve()` and the presets
  `SQUASH_POP = (1.06, 0.89, 1.06)`, `SQUASH_STRETCH = (1.06, 1.02, 0.925)`,
  `SQUASH_LANDING = (1.06, 0.89, 1.06)`. A linear lerp between two unit-product triples drifts, so
  every frame the spring writes is passed through `volume_preserve()`; measured drift over the whole
  pop is under `SQUASH_VOLUME_TOLERANCE` (2 %) on all three fighters.
- **Props isolated.** See commit 8 below — the first version was a local counter-scale and it sheared
  the mic, so the final form pins the attachment's world basis.
- **One-frame hit flash.** A rising-edge latch in presentation only (`_flash_lit`), so
  `BaseFighter.gd` stays untouched.
- **Camera punch.** `AnimationFeel.spring_scalar_step()` + `Arena3D.hitstop_punch(stop_frames,
  strength)`; `fov = CAMERA_FOV - _kick * CAMERA_PUNCH_FOV_DEG`, `v_offset = -_kick *
  CAMERA_PUNCH_OFFSET_M`, driven from `TestArena._on_strike_resolved`. The combat hit-stop itself is
  unchanged (4 frames light, 6 heavy).

### Commit 6 — direction-aware hit react

`AnimationFeel.hit_height_weight()` reads the attacking move's own `hitbox_pos.y` (tump 0.00, jab
0.75, strong/upper 1.00) and `recoil_pitch()` / `recoil_head_yaw()` pitch the chain accordingly:
high shots throw the neck and head, low shots fold the spine. `hit_clip_progress(p, extreme)` snaps to
the measured rearward extreme. `_pin_feet_to_ground()` is skipped in every airborne state and in a
rising HITSTUN, so a launch is never pulled back down.

Measured recoil extremes: `_measure_recoil_extreme()` finds one only where a real reaction take exists
(roles `hit`/`stun`/`stumble`). Feedback and L!ckshot ship none, so they fall back to
`HIT_SNAP = 0.30`; L!kkle Moore measures **0.261**. Recorded as a limitation, not hidden.

### Commit 7 — the mentor extras, each behind its own export var

`beat_accent`, `moving_hold_idle`, `variable_stepping` and `step_fps_idle` are `@export` booleans on
`FighterModel3D` (not the **F4** key, which keeps its established meaning as the shared stepped-arcade
switch).

- **Beat accent.** `overshoot_lean_accented(t, on_beat)` adds overshoot up to `BEAT_OVERSHOOT_MAX_DEG`
  and `settle_frames_for(true)` holds one settle frame longer; the flag comes from the input's own
  judgement (`fighter._input_beat.on_beat`), so the accent can never disagree with the HUD.
- **Moving-hold idle.** Weight shift (`idle_sway`), hip roll (`idle_roll`), breathing and a beat dip
  (`idle_breath`, `idle_beat_dip`), all on the pose pivot — the root, facing pivot and collision body
  never move.
- **Variable stepping.** Idle/walk/crouch run on their own slower lattice (`idle_step_count()` at
  `step_fps_idle = 12`); `hold_every(holding, variable)` repeats each grid cell for `HOLD_EVERY = 2`
  frames while the impact is held. **Changed in commit 8:** the hold now also covers the first
  `RECOVERY_HOLD_FRAMES = 3` frames of recovery — in the 3–4-frame active window the settle had
  already saturated, so the hold was invisible before this.

### Commit 8 — the audit, and the four defects it caught

`tools/animation_feel_audit.gd` grew from 190 to **335** checks: frame-data baseline per fighter
(`FRAME_BASELINE`), root motion never quantised, hand reach at `t_impact`, hold + hitstop, volume and
prop isolation, airborne pinning, the three extras, a primitive-mesh scan of the character scripts and
the built scenes, and an allocation run. It found real bugs, all fixed in the layer:

1. **`t_impact` was often the clamp floor.** The peak walk ran during `bind()`, before the
   `AnimationPlayer` had bound its tracks, so every sample read the rest pose and the walk fell back
   to `IMPACT_MIN`. It also took the clip-wide maximum over hands **and feet**, so a walk step could
   win. It is now the striking hand's world-space distance from the pelvis, walked over the legal
   contact window only, measured against a reset rest pose, and re-measured once two frames have been
   processed. A wind-up can carry the hand further from the pelvis than the punch does, so taking the
   clip-wide maximum and clamping it to the window edge placed contact on a *less* extended pose than
   the one available inside the window.
2. **The mic was sheared by the pop.** The pop is applied above the rotating hand, so a local
   counter-scale still left up to 15 % shear on the long axis. `_isolate_props()` now rebuilds each
   attachment's world basis from the hand's orthonormalised rotation times its rest basis.
3. **The hold was invisible** (see commit 7 above).
4. **The primitive scan matched prose** — the comments recording what was deleted. It now looks for
   constructions (`BoxMesh.new(`, sub-resources in the scenes).

Allocation: the feel layer is held to **zero** objects and zero nodes over 600 simulated frames
(measured 1645 → 1645 objects, 41 → 41 nodes). The live arena is held to a flat scene graph and a flat
resource table; its standing **object** count carries a known background drip of about one object per
second from the stage/UI subsystems (measured at frames 98, 158, 218, 278 … with audio, beat,
Arena3D and both fighters already disabled), which is recorded here rather than claimed as zero.

**Checks actually run** (pinned 4.5 toolchain, headless):

```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tools/headless_roster_check.gd   # 425 PASS / 0 FAIL
godot --headless --path godot --script res://tools/live_match_check.gd        # 167 PASS / 0 FAIL
godot --headless --path godot --script res://tools/facing_audit.gd            # 94 PASS / 0 FAIL
godot --headless --path godot --script res://tools/animation_feel_audit.gd    # 335 PASS / 0 FAIL
godot --headless --path godot --export-release "Web" ../docs/index.html
```

`/docs` rebuilt from this revision: `index.pck` **68,703,204 B** (68,673,716 before), `index.wasm`
38,057,390 B, `index.js` 305,185 B, `index.html` 5,449 B. Disk after cleanup **125 MB free (98 % used)**;
the 4.5 engine binary, the Web template archive and the fetch script were deleted from `/tmp`.

**Not verified — no GPU, display or audio device.** Nothing was **seen**: the volume-locked pop, the
spring camera punch, the one-frame flash, the height-aimed recoil, the beat accent, the waiting sway
and the longer hold are bone transforms, spring values and state assertions, not looks. The
`t_impact` retune in particular changes where the whip lands in every attack clip and has only been
checked as a number (hand extension at the contact frame), never as motion. Feedback's and Lickshot's
recoil extremes are still the `0.30` fallback because their uploads contain no reaction take. The
`HIT_SNAP`, `RECOVERY_HOLD_FRAMES`, camera-punch and beat-accent values are hand-set defaults for the
owner's playtest.

## 2026-11-25 — PART A · Bug 1: P2's back to P1 (measured facing)

- Facing is now **measured**, never assumed: at load, after the idle take has driven the skeleton
  for four frames, `_calibrate_facing()` converges the pivot offset until the world-space toe line
  (`LeftToeBase−LeftFoot` averaged with `RightToeBase−RightFoot`, flattened) lands on the slot's
  ±X axis. Ten further driven frames remove the mean idle-footwork residual. No magic per-model
  yaw, no negative-scale mirroring. Calibrated: Feedback +86.1°, L!ckshot +135.5°, Young Selecta
  +147.4° (the old 0°/0° entries were the bug: L!ckshot's rest toes measure ~136°, not +X).
- The shoulder-line chest vector is the load-time cross-check (logged; warns above 20°). The
  runtime chest/head facing probes report the **calibrated body frame**: authored torso twist and
  head glances inside a take are animation, not facing, and the hips are still never touched.
- `_pin_body_facing()` is the last word every frame: the measured world toe line is corrected onto
  ±X by the facing pivot only, so lunge/attack stances cannot turn the drawn body away. It reports
  the authored yaw through `facing_yaw_deg()` (the live check's pivot invariant still holds), and
  `reset_skeleton_to_rest()` restores the authored yaw before any reach measurement.
- `_measure_impact_times` now runs four driven frames after bind (AnimationPlayer tracks bound) and
  resets the skeleton before **every** sample so its peak matches the feel audit's sampling exactly;
  `t_impact` is a property of the clip alone.
- `facing_audit.gd` grew from 94 to **310 checks**: all 9 pairings × both slots × idle / after an
  attack / after a hitstop / after a slot swap, with toe, chest and head probes each within 5° of
  the opponent's side. Suites: roster 425 (all pass), live 167, facing 310, feel 335 — 0 FAIL.

## 2026-11-25 — PART A2 · Bug 3: readable punches (camera + strike silhouette)

- **Camera (Arena3D).** Steady distance 4.80 → **4.58 m** (−4.6 %, still inside the roster's
  55–65 % screen-height band). The lens now leans toward whichever fighter is in an attack
  phase: a **±4°** yaw clamp, driven by a critically damped scalar integrated in place every
  presented frame (no array, no allocation), and implemented as an orbit around the fighters'
  midpoint so the framing distance is unchanged. A framing dolly eases back toward 9 m only
  as the pair spreads, so normal spacing always shows the tighter 4.58 m lens.
- **Strike silhouette.** `FighterModel3D.reach_boost` is exported and derived per body from the
  largest contact reach its own takes measure (`AnimationFeel.reach_boost`, 10 %, clamped
  0.012–0.070 m). On ACTIVE frames `FightBodyModifier3D` translates the striking hand that far
  along the signed ±X fighting axis; the value rides `AnimationFeel.reach_boost_curve`, which is
  zero at the coil and one at the measured `t_impact`, so the fist never pops on at the ACTIVE
  seam. Hand bone only: hips, facing pivot, body root, collision and every hitbox are untouched,
  and the facing pin stays inside 5°.
- **Tests.** `live_match_check.gd` grew **167 → 191**: 9 pairings × both ±4° lean extremes at
  maximum playable spacing, asserting head, hips and both feet are inside the frustum and on
  screen with a margin, plus per-fighter ACTIVE-vs-idle camera-side fist screen extent and the
  5° facing check through the boosted strike. Suites: roster all pass, live 191, facing 310,
  feel 335 — 0 FAIL.
- **Bug 2 (drawn-mesh knockdown seating) is DEFERRED, deliberately not shipped.** The work
  existed locally: the lowest skinned vertex was seated to 0.012 m via the VisualPivot and the
  sand band [−0.02, +0.03] passed for every fighter in both slots, and the foot pin was already
  off in KNOCKDOWN/KO/JUMP. It failed two contracts: the **head-away orientation** on the two
  Tripo rigs (their knockdown take topples head-first, so the head landed toward the opponent)
  and the **get-up release** (3–6 cm single-frame vertical steps remained). The root cause is
  the same one Bug 1 exposed: the rigs calibrate to different yaw offsets — **Mixamo 86° vs
  Tripo 135–147°** — so a single downed-facing rule cannot be assumed across them. The
  uncommitted experiment was reverted rather than committed red; the drawn-mesh tightening
  remains open.

## 2026-11-25 — PART B · Bugs 4 and 5: crowd redesign, Afternoon/Sunset/Night overhaul, Web export

Branch `feature/3d-cel-shaded`, based on `5b46948`. A parallel PART B commit `15baeda`
landed on this branch first; the implementation below **supersedes** its crowd and preset
code — the same Bug 4/5 scope, measured against the built rigs and audited by 17 more checks
— while its history stays intact. Everything below **extends** the existing files
— `CrowdController3D.gd`, `Arena3D.gd`, `CharacterModelSlots.gd`, `toon_cel.gdshader`,
`sky_gradient.gdshader`, `tools/headless_roster_check.gd` — nothing was duplicated. `BaseFighter.gd`
`ANIM_OFFSET`, frame data, hitboxes, 132 BPM, Crowd Hype rules, all 31 Patois lines, the Bug 2
downed-pose seating, the facing pivot pin / toe calibration (`cc2a7b5`) and the camera lean /
`reach_boost` (`5b46948`) are untouched.

### Bug 4 — the yard read as giants, could clip, and drifted off the beat

**Root cause.** The packed yard drew heights from a 1.52–1.92 m band against a 1.55 m fighter (up to
**+24 %**, a head taller than the fighters); its even spread carried **±0.14 m** seeded jitter on a
ringside spacing of only **0.51 m**, narrower than a pair of shoulders, so neighbours could overlap
and rows could clip; and every rig owned its own `ShaderMaterial` (22 materials for 22 bodies), so
any palette work would have multiplied materials again. Motion was a generic sine bob unrelated to
the 132 BPM clock.

**Fix.**
- **(a) Scale.** `Member.height` now comes from `FIGHTER_HEIGHT ± 8 %` (1.426–1.674 m). The audit
  measures the *built* rig through `CharacterModelSlots.local_height()` (anchor yaw excluded, so a
  rotated body cannot inflate the AABB) and compares it to 1.55 m.
- **(b) Spacing.** Each slot's jitter is capped by its own row spacing,
  `max(0, (spacing − MIN_SPACING) / 2)`, so no pair can close under **0.50 m**; the ringside band
  widened 12 cm a side to make the room. `overlap_count()` tests a 0.50 × 0.34 m body footprint in
  plan across all 231 pairs, which also proves rows cannot clip.
- **(c) Look.** A seven-entry dancehall palette — green, gold, red, black, neon cyan, neon magenta,
  neon lime — is assigned per rig and worn through the cel shader's **per-instance uniform**
  `instance_accent`. `CharacterModelSlots.apply_cel_shared()` caches **one material per delivered
  atlas** (10 for 22 rigs) instead of one per rig; crisp `diffuse_toon` banding and the
  inverted-hull ink pass are unchanged.
- **(d) Motion.** A 132 BPM skank: one bounce per beat plus a half-beat hip sway, every rig offset
  inside the bar, all scalar math on the cached anchor — no per-frame allocation, no new nodes.
  `react()` (the Crowd Hype rules) is untouched.

### Bug 5 — three flat tints instead of three designed rigs

**Root cause.** The presets were two-stop gradients with one spot colour, one fixed sand albedo, no
horizon response, no tonemap or glow, and a night rig of two overhead spots that never moved with
the music. The sand stayed the same brown card under three different skies.

**Fix.** A three-stop sky (zenith / mid / horizon) plus a separate horizon-haze band in
`sky_gradient.gdshader`; per-preset fog tint and density; sand, mound and horizon-band albedo
re-graded with the phase; and **four** coloured stage `SpotLight3D`s whose night energies ride a
scalar 132 BPM envelope (`stage_pulse()`), re-locked by `Arena3D.beat_pulse()`. The environment is
now ACES tone-mapped with low additive glow; SSAO, SSIL, SDFGI and volumetric fog are explicitly
off.

| Preset | Sky top / mid / horizon | Key light | Rim | Sand albedo | Stage spots |
| --- | --- | --- | --- | --- | --- |
| Afternoon | `#1E6FD9` / `#6BAEF5` / `#FFE7B0` | `#FFD27A` @ 2.05, −52° | `#FFD98A` @ 0.85 | `#E0B875` | 0.20, resting |
| Sunset | `#3B1D6E` / `#D6336C` / `#FF7A1A` | `#FF9A4D` @ 1.75, **−10°** (10° elevation) | `#FF5A36` @ 1.45 | `#F08F57` | 0.85, amber/violet |
| Night | `#070B2E` / `#17134A` / `#2A1B5E` | `#6F8CFF` @ **0.16**, still shadowing | `#42EBFF` @ 1.60 | `#525275` | 2.60, cyan / magenta / amber / gold, ±45 % pulse |

### Decisions worth keeping

- **Per-instance uniforms carry emission only.** `instance_accent` is added to the rim band, never
  multiplied into `ALBEDO`. Two reasons: the earlier playtest fix forbids dimming the delivered
  texture, and Godot has a known WebGL2 defect where an overflowed instance-uniform buffer renders
  affected instances black (`godotengine/godot#112674`). Under this design a dropped instance
  buffer costs the accent, never the body.
- **"Black" in the palette** is carried as a near-black ink accent over the gold pairing plus the
  shader's existing ink outline; painting a body black would be a dimmer, which the crowd contract
  forbids.
- **Library limits.** The yard runs **7** lights (2 directional + 1 omni + 4 spots), inside
  Compatibility's default `max_lights_per_object = 8`; `Arena3D.light_count()` and
  `max_lights_per_object()` make that auditable rather than assumed.
- **No programmer art.** No mesh, prop or character was added: `PropLoader` is still exactly five
  empty slots (no `crowd_riser`), `legacy_mannequin_count()` stays 0, and the only new geometry is
  the two lights themselves (no MeshInstance3D).

### Tests and checks actually run (Godot 4.5.stable.official.876b29033, headless, Linux)

- `headless_roster_check.gd` **425 → 442** checks, 0 FAIL: the new block asserts row Y strictly
  rising with depth, every rig inside ±10 % of the fighter height, zero overlapping pairs, row
  spacing ≥ 0.50 m, the green/gold/red/black + neon palette present, materials shared (10 < 22),
  the skank locked to 132 BPM, 600 frames creating no nodes, every preset loading, sky/environment
  resources present, the directional key still shadowing, 7 ≤ 8 lights, ACES + glow on with no
  SSAO/SDFGI/volumetric fog, three distinct sand responses, four coloured night beams and a
  beat-pulsed energy. The old "one material per character" assertion was replaced — not weakened —
  by the stronger per-instance contract (every rig owns an accent; writing one rig's accent leaves
  its neighbour and the shared material untouched).
- `live_match_check.gd` **191**, `facing_audit.gd` **310**, `animation_feel_audit.gd` **335** — all
  0 FAIL. Frustum and facing checks are unaffected.
- Web export (4.5-stable headless, `Web` preset, GL Compatibility / no threads):
  `godot --headless --path godot --export-release "Web" ../docs/index.html` — **no export errors**
  (`docs/` 103 MB: `index.pck` 68.7 MB, `index.wasm` 38.1 MB plus companions).
- Grep audit: no `CapsuleMesh` / `SphereMesh` / procedural character or prop builder anywhere under
  `godot/scripts/`; the only `CylinderMesh` uses are the existing dubplate/dictionary projectile,
  the vinyl parry and the sand mounds.

### Unresolved / not verified

- **Bug 2 (drawn-mesh knockdown tightening) stays deferred**, unchanged from PART A2: the knockdown
  take on the two Tripo rigs topples head-first and the get-up still has 3–6 cm single-frame steps.
- **Nothing was viewed.** There is no GPU or browser in this environment, so the palette, the
  three skies, the haze, the glow/ACES response, the night beam colours and the skank feel are
  **not visually verified**; the glow and tonemap are verified as *settings* only (they are
  Compatibility-supported, and the export contains them without error).
- The instance-uniform path is exercised on the desktop renderer in the headless audits; the Web
  behaviour of the instance buffer is the exact case Godot's open issue describes, which is why the
  accent is emission-only.

---

## 2026-11-25 — PART 1 · Industry reference, Zweifuss/Iverson techniques, foreshortening, rim and cinematic camera

Scope: three commits on `feature/3d-cel-shaded` after `b3c6e99`. **Visual layer only.** No
change to `BaseFighter.gd` (`ANIM_OFFSET`, frame data, hitboxes), the 132 BPM clock, the Crowd
Hype rules, the 31 Patois entries, the facing pivot pin / toe calibration (`cc2a7b5`), the
camera lean and `reach_boost` (`5b46948`), the 22-rig crowd, the 7-light budget, or
`PropLoader`'s exactly five empty slots. `BaseFighter.gd` and `FighterRoster.gd` are re-hashed
by `animation_feel_audit` on every run, so a frame-data edit fails the build instead of
surviving.

### Commit 1 — documentation

- **`INDUSTRY_REFERENCE_ANALYSIS.md`** (new, root). Seven sections initially (Brawlhalla was added as §8 the same day — see the documentation milestone at the end of this file) — Dragon Ball FighterZ,
  Guilty Gear -Strive-, Tekken 8, Street Fighter 6, Fatal Fury: City of the Wolves, the Zweifuss
  3rd Strike animation archive, the Stefan Iverson Makoto breakdown — each with exactly three
  subsections: confirmed findings with a named, reached source; **OWNER TO FILL** footage prompts;
  and a Godot 4.5 proposal split into "now (Web/Compatibility)" and "console scaling path".
  Sources actually reached on 2026-11-25 are listed with URLs (GDC 2015 Xrd slides, the Strive
  Unreal interview, three Capcom SF6 dev columns and the Capcom IR report, the Famitsu and
  Autodesk Tekken 8 pieces, the PlayStation.Blog and PCMag Fatal Fury pieces, the GDC 2014
  Skullgirls talk). **No source was found for the Zweifuss archive or the Iverson breakdown**, so
  every item attributed to them is labelled "unverified, general knowledge" rather than
  dressed up as a finding. **No gameplay footage was watched** — that is why the middle
  subsection of every section is a prompt list, not invented observations.
- **`CONSOLE_READINESS.md`** (new, root). Verified Web/Compatibility baseline (renderer, 7 lights,
  8-light ceiling, screen-space effects off, mesh/crowd tri counts, pose grid, export size,
  allocation run), a tier-2/tier-3 feature table with the reason each is unavailable on Web, the
  platform gates that are still [TODO], known risks and owner questions.
- Both documents are cross-referenced from the top of this file, and `CONSOLE_READINESS.md`
  cross-references this file and `INDUSTRY_REFERENCE_ANALYSIS.md`.

### Commit 2 — Zweifuss / Iverson techniques

New `scripts/fighters/PoseTimingBias.gd` (`Resource`) and a new section 8 in
`AnimationFeel.gd`. `PoseTimingBias` is **exported on `FighterModel3D`** and assigned from
`PoseTimingBias.for_fighter()` at bind, so a designer can duplicate one body's resource and retune
it in the inspector; each call returns a fresh instance, so one body can never leak its bias into
the other (including a mirror match).

| Archetype | Coil (m) | Hold (steps) | Hip lead | Recovery dip | Overshoot gain | Beat bounce |
| --- | --- | --- | --- | --- | --- | --- |
| Feedback — Dudley: crisp boxing, clean silhouette | 0.028 | 2 | 1 | 2.6° | 0.90 | 0.55 |
| L!ckshot — Makoto: explosive lunge, long holds | 0.052 | 3 | 2 | 3.9° | 1.30 | 0.85 |
| L!kkle Moore — Sean/Elena: rhythmic, expressive settle | 0.038 | 2 | 2 | 4.7° | 1.10 | 1.65 |

1. **Anticipation built INTO the forward step.** `AnimationFeel.anticipation_offset` is a
   smoothstep of the startup's own progress, clamped to **`ANTICIPATION_MAX = 0.055 m`**. It is
   written on `VisualPivot.position.x` only — never the root, the collision body or a hitbox — and
   is written as **exactly zero the moment the state leaves STARTUP**, so "returned to zero by
   ACTIVE" is structural, not a tuned decay.
2. **C → S → reverse-C spine whip.** `WHIP_CHAIN_DELAY = [0, 1, 1, 2]` pose steps: the hips lead,
   spine1/spine2 arrive one step later, the striking hand two steps later. Sampled from one
   precomputed table (`whip_weight`) — no allocation. Applied as the `spine_lag` share of the
   existing torso counter-twist. **The Hips bone is still never written**, so the facing authority
   is untouched.
3. **Frozen impact silhouette.** On a landed contact the attacker's model locks the sampled clip
   to the **contact grid cell for 2–3 pose steps** (`impact_lock_steps`), while the additive
   tension / eye-line / off-hand layer keeps moving. Only the clip seek is held: no combat tick is
   extended or shortened, and leaving ACTIVE clears the lock.
4. **Non-linear recovery.** `recovery_dip` is a sine fold (peak per archetype), then a smaller
   opposite arc that **overshoots back past neutral** and returns to 0 at the end of recovery.
   Applied through the upper spine; the idle carries none of it.
5. **Per-fighter tuning resources** are the `PoseTimingBias` values above; **no frame-data change**.

### Commit 3 — foreshortening, rim separation, cinematic camera

- **Foreshortening.** `foreshorten_scale` gives the striking hand a camera-readable **1.08×** on
  heavy/special contact frames (`foreshorten_amount`: full from the measured `t_impact`, smooth
  release across RECOVERY). Applied as a bone scale in `FightBodyModifier3D`, restored every frame.
  **One shared clamp** (`SILHOUETTE_CLAMP = 1.08`) covers this and the existing one-frame smear;
  `clamp_limb(1,1)` is asserted to be trimmed to exactly the clamp, so the two can never stack.
  The reach boost is a translation, not part of the scale product. Hand props are rebuilt from the
  hand's **rotation only** (`_isolate_props`), so a mic never scales or shears, and the
  `SquashPivot` volume lock is unchanged (±2 %).
- **Rim per preset.** `Arena3D.PHASES` now carries `cel_rim` + `cel_rim_strength`:
  Afternoon warm cream `(1.0, 0.88, 0.62)` @ 0.55, Sunset hot amber `(1.0, 0.62, 0.30)` @ 1.05,
  Night cyan `(0.42, 0.90, 1.0)` @ 1.30. `FighterModel3D.set_cel_rim()` writes `rim_colour` and
  `rim_strength` on the body's **existing** cel material — no new material per rig. The P2 mirror
  accent still wins (player identity), and a parry flash now restores the preset rim instead of
  the authored fallback.
- **Cinematic camera accent.** `Arena3D.accent_camera()` on a round-winning K.O. blow
  (`TestArena._on_fighter_died`) and on **special activation** (specials exist — L!ckshot's
  dubplate and L!kkle Moore's dictionary — so this was wired, not skipped). Clamped
  `CAMERA_ACCENT_MAX = 0.85`, `+2.0°` yaw, `0.55°` FOV, `0.22 m` dolly, on its own critically
  damped spring. It composites with the exchange lean and the hit-stop punch through **one
  clamped total**, and the framing dolly adds the accent's own yaw and dolly to the required
  distance, so the zoom **cannot crop**. Hit-stop length and input timing are read-only.

### Test counts (all 0 FAIL, baselines only raised)

- `headless_roster_check.gd` **442 → 446**: four new checks — every preset pushes its own cel rim
  onto the fighters, three distinct rims, warm daylight / cool night, night rim stronger than
  daylight.
- `live_match_check.gd` **191 → 227**: the framing audit now holds the **accent peak** for all
  nine pairings three ways — **centred, and with the accent's own ±2° yaw at side +1 and −1** —
  requiring head, hips and both feet inside the frustum and on screen in every case. A tenth
  assertion per pairing proves the side actually reaches the lens (measured +1.70° / −1.70°), so
  the framing cases can never pass vacuously. `hold_cinematic_accent()` takes the side as an
  argument instead of hard-coding 0; the centred default keeps every other caller unchanged. The
  accent cases run before the ±4° lean cases, from the same settled neutral framing, and the
  shared framing helper replaced the duplicated inline loop without weakening any assertion.
- `animation_feel_audit.gd` **335 → 428**: a new `_audit_zweifuss` block per fighter — archetype
  resource present and authored, 2–3 step hold, 1–2 step hip lead, coil inside the clamp, the three
  archetypes genuinely different, fresh instance per body, the coil curve (zero at 0, peak at 1),
  the live coil on `VisualPivot` and **exactly zero on the first ACTIVE frame**, the facing pin
  inside 5° through the coil, the whip delays/weights and the live `spine_lag` ramp, the impact lock
  arming on a landed contact and holding the contact pose, the lock clearing when the state leaves
  ACTIVE, STARTUP/ACTIVE/RECOVERY still matching the frozen frame baseline, the recovery dip and
  its overshoot, the live dip and its return to zero, the foreshortening clamp and the trimmed
  foreshorten + smear stack, the contact-window curve, the live hand scale inside the clamp and its
  return to 1, and the cel shader's rim uniforms plus a preset rim reaching the material.
- `live_match_check.gd` **227 → 344**: a new `_check_camera_stage_clearance` holds the accent **and**
  the ±4° lean **and** the hit-stop punch at 1.6 — all three at their ceilings at once — at max
  spacing for all nine pairings, and measures the lens against the yard itself. Three assertions per
  stack × four stacks per pairing (lean ±4° × accent side ±1) plus one per pairing that the stack
  really reached the lens (`5.70°`, punch `1.60`), so the numbers sum to 108 + 9.
- `facing_audit.gd` **310**, unchanged and green.

### Camera vs the yard, stacked to its maximum (2026-11-25)

The accent had only ever been measured against the fighters. This audit measures it against
**everything else on screen**, with the accent's `0.22 m` dolly and `±2°` yaw stacked on top of the
`±4°` exchange lean and the `1.6` hit-stop punch — the tightest frame the game can ever produce —
at max spacing (`390` / `890` px), for all nine pairings:

1. **The lens body never enters the yard.** `Arena3D.camera_obstacles()` returns the world AABBs of
   all 22 crowd rigs, the barrier rail, lower rail and all nine posts, the horizon band, the DJ
   booth and both prop slots, plus the truss and fixtures from `_add_box`. Each box is grown by the
   `0.12 m` camera body radius and the camera position is tested against it; the lens is also
   required to sit above the sand (`y > 0.2`). **42 boxes per arena**, nearest one **0.87–1.10 m**
   clear of the lens in every one of the four stacks.
2. **No corner of the frame shows void.** Every viewport corner's ray is intersected with the
   `SkyBackdrop` plane (`z −15`) and must land inside its `44 × 22` rect. Measured worst corner at
   the max stack: `|dx| 11.2` of `22`, `|dy| 10.1` of `11` — the lower corners are the closest
   thing to leaving the backdrop, with about 0.9 m of quad left, and the sand covers that band
   anyway, so the check is stricter than the visible contract.
3. **Both fighters still inside the frame, with margin.** The same head/hips/both-feet contract as
   the lean cases, but at a **12 px** margin instead of 4 px. Measured worst body point at the max
   stack: **116.9 px** from the frame edge (`LeftFoot`), so the accent + lean + punch stack has
   ~10× the margin it is held to and can never be the thing that crops a fighter.

**Nothing was reduced, because nothing failed.** The final clamp values the audit signed off are the
authored ones, unchanged:

| Clamp | Value |
| --- | --- |
| `AnimationFeel.CAMERA_ACCENT_MAX` | `0.85` |
| `AnimationFeel.CAMERA_ACCENT_YAW_DEG` | `2.0°` |
| `AnimationFeel.CAMERA_ACCENT_FOV_DEG` | `0.55°` |
| `AnimationFeel.CAMERA_ACCENT_DOLLY` | `0.22 m` |
| `AnimationFeel.CAMERA_YAW_MAX_DEG` | `4.0°` (stacked total hard-clamped at `6.0°`) |
| `AnimationFeel.CAMERA_PUNCH_MAX` | `1.6` (stacked FOV loss hard-clamped at `1.84°`) |
| `Arena3D.CAMERA_HEIGHT` / `CAMERA_MIN_X`…`MAX_X` | `1.0 m`, `±1.78 m` |

The audit hook that makes the measurement honest is `Arena3D.hold_camera_pressure(yaw, accent, side,
 punch, frames)`: it pins the lean, the accent spring, the accent side and the punch for a few
presented frames at once. The punch needed its own `_kick_hold` counter (mirroring `_accent_hold`),
because otherwise the spring had already fallen to `1.48` of `1.6` by the frame being measured.

### Decisions and why

- **The bias is a Resource, not a dictionary constant.** The brief asked for exported per-fighter
  tuning resources; a Resource is the only form the inspector can edit, and a fresh instance per
  body removes a whole class of mirror-match state leaks.
- **The whip lag is applied to the torso, never the hips.** Writing the Hips bone would rotate the
  whole drawn body away from ±X and fight `_pin_body_facing()`; the hips are already the leader in
  the clip, so lagging the chain behind them produces the same C → S → reverse-C read without
  touching the facing authority.
- **The impact hold counts grid cells, not frames.** "2–3 pose steps" is the unit the pose grid
  actually has; counting presented frames would stretch with frame rate.
- **Foreshortening is a bone scale on the hand, not a projection cheat.** A projection change would
  need a second camera path and would break the frustum contract; a 1.08× hand scale reads the same
  at 720p and stays inside the existing volume lock.
- **The camera accent is part of the framing math, not a post effect.** Adding its yaw/dolly to
  `needed` is what makes "never crops a fighter" a property rather than a hope.
- **The yard boxes are kept by reference, not found by name.** `_add_box` appends every box it
  builds to `_yard_solids`. Godot renames the eight duplicate `BarrierPost` siblings to anonymous
  `@MeshInstance3D@N`, so any name-based or `find_children` lookup silently loses them — the first
  version of this audit only saw 23 of the 42 boxes and would have passed on a broken barrier.
  `_meshes_world_aabb()` likewise had to include the node itself: `find_children` only ever walks
  descendants, so every leaf mesh returned an empty box.
- **Reducing the clamp is the fallback, not the fix.** The brief asked for the accent clamp to come
  down if the stacked case failed. It passed with 10× the required margin, so the authored values
  stand; a future failure should first be read as "the yard moved", not "the camera is too bold".
- **Commits 2 and 3 split by ownership, not by feature purity.** The shared maths for
  foreshortening and the rim setter landed with commit 2 (where `AnimationFeel` and
  `FighterModel3D` were already being edited); commit 3 wires the stage, the camera and the tests
  that observe them. Both trees build, and the counts above are from the final tree.

### Unresolved / not verified

- **Nothing was viewed.** There is no GPU or browser in this environment: the coil, the whip,
  the impact hold, the recovery dip, the foreshortening, the three rim colours and the camera
  accent are verified as **numbers and contracts**, not as pixels.
- **The flaky facing assertion is fixed at the root (Step 0, 2026-11-25).** See the Step 0 section
  at the end of this file: two causes, both fixed, 10/10 clean runs on `facing_audit` and
  `live_match_check` afterwards. The 5° tolerance and every check are unchanged.
- **The three archetypes are authored from the brief's references**, not from watching Dudley,
  Makoto, Sean or Elena. The footage prompts in `INDUSTRY_REFERENCE_ANALYSIS.md` are the way to
  correct them.
- **Both prop slots are empty in this build.** `assets/models/props/` holds only a README, so
  `jamaican_speaker.glb` and `rasta_speaker.glb` are absent and the two towers log `PropLoader:
  missing`. The clearance audit iterates the slots and therefore covers them automatically once a
  tower is delivered, but until then the "prop slot" half of assertion (1) has no geometry to hit —
  it is a reservation, not a measurement.
- **The crowd's depth "tiers" have no volume.** They are a per-row Y offset (`ROW_Y`), not riser
  geometry, so there is nothing for the lens to intersect; the rigs themselves are the only crowd
  volume in the audit.
- **No console work exists.** `CONSOLE_READINESS.md` records the gates; none is started.
- Bug 2 (drawn-mesh knockdown tightening) remains deferred, unchanged.

## 2026-11-25 — Step 0 · The flaky facing assertion, fixed at the root

Before Commit 4, the one deferred defect had to be settled: the intermittently failing
`live_match_check` assertion **"facing pivot stays inside 5° through the boosted strike"**
(`_check_strike_silhouette`). It had failed at **22.88°** and **11.88°** across the PART 1 session
(2 failures in roughly 8 runs, ~25 %) and passed on every other boot.

**Where it is.** Not in `facing_audit.gd` — that suite was run **10 times before any change** and
returned `310 checks, 0 FAIL` on all ten. The flake is the single live assertion above, which forces
`jab` / `ATTACK_ACTIVE` / `state_frame 2` on the real arena and samples two frames later.

**Root cause 1 — the boot-time facing calibration was frame-order dependent.**
`FighterModel3D._calibrate_facing()` measures the toe line and folds the error into
`model_forward_yaw_offset_deg`. It is deferred until `_facing_frame >= 4` so the idle take has driven
the skeleton — but "frame 4 of the live blend" is not a fixed pose: on Feedback the opening sweep
moves the feet several degrees inside the first frames, so the same rig calibrated to **109.8°,
105.3° and 112.6°** on three consecutive spawns (7.3° spread). Every `world_forward()` derived from
that offset moved with it, so the assertion's input differed from boot to boot.

**Root cause 2 — the assertion measured the mesh axis, not the axis the pin owns.**
`world_forward()` is `authored_forward()` turned by the facing pivot, then turned again by
`pose_turn_yaw()`. The pivot is already corrected against the **drawn toes**, so adding the take's
pelvis turn on top reports the animation's own lunge twist as a facing error. Measured at the forced
strike: mesh axis **16.6°** (and **1.9°** on some spawns) while the drawn toes sat at **0.43°**. The
bimodal 1.9° / 16.6° split is the pin's one-frame lag against a fast attack blend, not a facing
fault.

**The fix (two changes, no test weakened).**

1. `_calibrate_facing()` snaps the take to a fixed time (`seek(0.0, true)` + `advance(0.0)`) before
   measuring, so the offset is a function of the clip instead of the frame it was sampled on.
   Measured offsets are now **identical on every spawn**: Feedback **84.8°**, L!ckshot **135.3°**,
   L!kkle Moore **147.4°**. The old values were the ones drifting; the facing pin corrects the drawn
   feet either way, so this changes no runtime look — it removes a boot-to-boot measurement spread.
2. The assertion reads `toe_forward_world()` — the drawn toe line, which `_pin_body_facing()` owns
   and the label always described — instead of the mesh axis. **The 5° tolerance is unchanged and
   the check was not deleted**; it now fails if the pin is bypassed or pushed off axis by a
   post-pin bone write, which is the real regression class.

**Rejected fix, recorded.** Redefining `world_forward()` itself to return the toe line made the live
assertion trivial *and* broke **84 of 310** `facing_audit` checks, because that audit uses the mesh
axis to detect headings baked into a take (the toes legitimately deviate 11.6° at idle before the pin
runs). Reverted; `world_forward()` keeps its documented meaning and says explicitly that it is the
mesh axis, not the feet.

**Evidence after the fix.**
`facing_audit.gd` **10/10 runs at 310 checks, 0 FAIL**. `live_match_check.gd` **10/10 runs at 344
checks, 0 FAIL**. The sampled facing across those ten runs: Feedback **0.33°–0.44°**, L!ckshot
**0.00°–0.03°**, L!kkle Moore **0.00°–0.01°** — inside the 5° band by an order of magnitude, with no
run outside it. `animation_feel_audit` **428**, `headless_roster_check` **446**, both 0 FAIL.

**Untouched.** The camera clamp values logged above (`CAMERA_ACCENT_MAX 0.85`, `ACCENT_YAW_DEG 2.0`,
`ACCENT_FOV_DEG 0.55`, `ACCENT_DOLLY 0.22`, `CAMERA_YAW_MAX_DEG 4.0`, stacked total 6.0,
`CAMERA_PUNCH_MAX 1.6`) and `live_match_check._check_camera_stage_clearance` are exactly as they
shipped in `2b46ecc`; this step changed no camera code. Any crowd eruption or overlay added next must
keep that audit at 0 FAIL — it measures the lens against the yard, the four backdrop corners and a
12 px fighter margin, so a new overlay that moves the camera or paints past the backdrop borders will
show up there first.

## 2026-11-25 — PART 2 · Arcade FX, crowd eruption, PropLoader seating, Web export

Second half of the visual-layer brief, on `feature/3d-cel-shaded` from `76d9d52` (Step 0 complete).
The citable reference analysis behind these choices is `INDUSTRY_REFERENCE_ANALYSIS.md`; the
Web/Compatibility budget the export below is measured against is `CONSOLE_READINESS.md`.

**Untouched by all four commits, verified by diff and by suite:** `BaseFighter.gd` (`ANIM_OFFSET`,
frame data, hitboxes, the 132 BPM clock, the Crowd Hype rules), the 31 Patois entries, the facing pin
and toe calibration, every camera clamp (`CAMERA_ACCENT_MAX 0.85`, `ACCENT_YAW_DEG 2.0`,
`ACCENT_FOV_DEG 0.55`, `ACCENT_DOLLY 0.22`, `CAMERA_YAW_MAX_DEG 4.0`, stacked total 6.0,
`CAMERA_PUNCH_MAX 1.6`), `live_match_check._check_camera_stage_clearance`, the 22-rig crowd, the
7-light rig (Compatibility's 8-light cap), `PropLoader`'s exactly-five slots and Bug 2's downed
seating.

### Commit 4 — `ArcadeVFX2D` (retro arcade FX layer)

- **New:** `scripts/stages/ArcadeVFX2D.gd` on its own `CanvasLayer` (`VFX`, layer 0, so it draws
  over the 3D world and under the HUD at layer 1), created once in `TestArena._setup_3d_presentation()`.
- **Sheet contract:** `assets/sprites/arcade_fx/README.md` specifies `hit_spark_sheet.png`,
  `bass_shockwave_sheet.png`, `clash_callout_sheet.png`, `ko_callout_sheet.png` — **4 × 4 = 16 frames
  per sheet, 256 px per frame (1024 × 1024 sheet), 24 fps, one pass, no gutters, additive-friendly,
  centre pivot.** **All four files are missing in this build**, which is the supported state: each
  is logged **once** at boot and draws nothing.
- **Toggles and call surface:** nothing is `@export` here — the layer is driven by
  `play_at_world(kind, world_pos, strength)`. Constants: `HFRAMES/VFRAMES 4`, `FRAME_COUNT 16`,
  `FRAME_PX 256`, `PLAYBACK_FPS 24`, `POOL_PER_SHEET 3`, `DRAW_SCALE 0.45`. The pool is built in
  `_ready()` and reused; a fourth simultaneous effect recycles the oldest. Playback is
  `Sprite2D.frame` stepping — no `AtlasTexture`, no `AnimatedSprite2D`, no node creation at runtime.
- **Triggers:** `hit_spark` on every unblocked contact; `bass_shockwave` on a **heavy strike judged
  on the beat**; `clash_callout` on a **Record Static Parry** (the build's only authored clash moment
  — `BaseFighter` has no trade event and none was invented); `ko_callout` on the round-winning K.O.
  Positions come from `Arena3D.world_point_of()` (2D arena space → 3D world) and
  `Camera3D.unproject_position()`. The layer never writes camera state, so the clearance audit is
  unaffected.
- **Test +11 (`live 344 → 355`):** layer parented to its own CanvasLayer; all four paths; four
  missing sheets; **exactly one warning per sheet**; each reported independently; zero sprites and
  zero children; 160 trigger calls stay no-ops; 600 presented frames add no node (the count may fall
  by an expired spark, never rise); no extra warnings.

### Commit 5 — Sound-clash crowd eruption

- **`CrowdController3D.erupt(energy, whole_yard_act)`** — energy is clamped 0–1, the peak holds for
  `ERUPT_PEAK_SECONDS 0.9` and settles to `ERUPT_SECONDS 3.2`. The jump is
  `ERUPT_JUMP 0.09 m × energy × |sin(π × beat)|` on the **same 132 BPM clock as the skank**, and the
  sway gains `ERUPT_SWAY 0.5`. The wave reuses the delays the crowd already owns —
  `ROW_DELAY 0.00 / 0.11 / 0.22 s` plus the lateral stagger and jitter — so ringside answers first
  and the back tier last. The hands-up read comes from the delivered hype take, **not** from bone
  writes, so the eruption cannot fight the AnimationPlayer.
- **`Arena3D.notify_combat_event(kind, side, on_beat)`** — new third argument, defaulted, so every
  existing caller is unchanged. It erupts on `heavy_hit`, `knockdown`, `ko`, `victory`, `hype`,
  `special` and on an on-beat `hit`; `TestArena` passes `on_beat` from the strike result and sends
  `special` from `_on_projectile_spawned()`.
- **Energy is read, never written.** `Arena3D._hype_energy()` takes the higher of the two fighters'
  `hype / HYPE_MAX`. Nothing awards, spends or clamps hype — the Crowd Hype rules are untouched.
- **Light pulse, no light added.** `ERUPT_LIGHT_PUMP 0.55` multiplies the **existing** stage spots and
  booth lights' energy by `1 + pump × 0.55 × stage_pulse()`; the pump decays at 1.6/s. `light_count()
  == 7` and `stage_spot_count() == 4` before and after.
- **A regression the roster check caught, kept in the record:** the first version had `erupt()` force
  `react(&"hype", -1)` on every cue, which overwrote the winner's cheer / rival's disbelief that
  `react(kind, side)` had just cued — `headless_roster_check` failed three checks. The eruption's
  **jump** is yard-wide, but the **act** is only overwritten for whole-yard cues (`hype`, `special`).
- **Test +22 (`live 355 → 377`):** 22 rigs covered; delay ordering 0 < 0.11 < 0.22 s; an eruption at
  zero hype (wave fires, energy 0); energy 0.50 at half hype and 1.00 at full hype; pump inside 0–1;
  no light added and the four spots kept; ringside reacting while the back tier is still waiting; all
  22 joined; the beat-locked jump visible and under 0.30 m; 300 frames add no crowd node; the
  eruption decays after its peak; energy bounded through a settle; and the camera/yard clearance
  audit now runs **with the crowd erupting** (each pairing erupts before the obstacle boxes are
  measured and one check proves the crowd is still at peak during the stacks).

### Commit 6 — PropLoader auto-seat (still exactly five slots)

- **New exports on `PropLoader`:** `auto_ground_y: bool = true` and `target_height_m: float = 0.0`
  (0.0 = use the table). **Per-slot table** `TARGET_HEIGHT_M`: `jamaican_speaker 2.6`,
  `rasta_speaker 2.6`, `dj_booth 1.15`, `wireless_mic 0.0`, `mic_stand 0.0` (0.0 = keep native
  scale). Resolution is by file stem, so no slot repeats its own number.
- **What it does:** once, at load, the model's local AABB is measured, a **uniform** scale is applied
  to reach the target height, and the node is lifted by `-box.position.y × scale` so the lowest
  vertex sits at **Y = 0.0** (Meshy exports arrive with a centred origin). Nothing runs per frame.
- **Empty slots still build nothing** and seat nothing; the speaker is **not** placed in the scene by
  this commit (no prop model exists yet).
- **Test +7 (`roster 446 → 453`), data only (no new asset):** a 2.4 m box scales to 2.6 m by
  1.083; the offset puts the lowest vertex at 0.0000 m; a 0.0 target and a degenerate box both keep
  scale 1.0; every stem resolves its table height; the five slots ship with seating on and no
  override; an empty slot seats nothing. Slot count stays exactly 5 (checked every run).

### Commit 7 — Verify and export

- **Suites, 0 FAIL:** `headless_roster_check` **453**, `live_match_check` **377**,
  `facing_audit` **310**, `animation_feel_audit` **428**. All baselines raised, none reduced.
- **Primitive audit:** the only `BoxMesh`/`CylinderMesh`/`TorusMesh` left in `scripts/` are the sand
  mounds, the speaker rings and the note-trail rings (`Arena3D`, `MusicNoteBurst`) — yard terrain and
  2D VFX, not props or characters. `DJBooth3D.gd` and `PropLoader.gd` mention the primitives only in
  the comments recording that they were deleted. No prop slot or character is built from a primitive.
- **Export:** `Godot_v4.5-stable` headless, `--export-release "Web" ../docs/index.html`, exit 0, no
  errors. `/docs` is **103 MB** total (`index.pck` 68,773,156 B, `index.wasm` 38,057,390 B), with the
  companion `index.html`, `index.js`, worklets and icons.

### Not visually verified

- No GPU and no browser in this environment. The arcade sheets do not exist, so the FX layer is
  proven only as "nothing drawn, four warnings, no nodes"; its pool path (a delivered sheet playing
  16 frames at 24 fps) has **never been exercised with art**. Authoring one 1024² sheet and running
  the arena once is the check that closes it.
- The eruption's jump height, sway and light pump are numbers inside their bounds; nobody has watched
  22 rigs erupt, and the delivered hype take is assumed to read as hands-up.
- The PropLoader seating maths is proved on a synthetic AABB; no `.glb` has been seated, scaled or
  seen standing on the sand.
- The Web export builds and packages; it has not been loaded in a browser or on a Chromebook.

## 2026-11-25 — Documentation milestone: business/retention, asset licences, Brawlhalla reference, long-term preparation

**Documentation only.** No gameplay, combat, animation, asset or export file changed:
`BaseFighter.gd`, `FighterRoster.gd`, `FighterModel3D.gd`, every `.tscn`, every asset under
`godot/assets/` and the whole `/docs` export are untouched, and `git status` on the commit lists
Markdown files only. `/docs` was deliberately **not** re-exported (the existing 103 MB build is from
`84e6e4b`). Nothing here is an approved feature, and no store, payment flow, account system, ad unit
or monetization UI was created or authorized.

### Documents added or updated

| File | Status | Content |
| --- | --- | --- |
| `BUSINESS_AND_RETENTION_STRATEGY.md` | **New** | 5–10+ year evolving-game vision; cultural event calendar with the **Carnival Clash** flagship plus three lighter anchors, designed as data; twelve research-only revenue streams; six monetization principles; thirteen KPIs with an opt-in, no-personal-data instrumentation policy; cultural identity and IP protection; co-director recommendations (a–f); open questions for the owner and a lawyer |
| `ASSET_LICENSES.md` | **New** | Per-asset ledger — fighters, Mixamo takes/crowd/DJ, fonts, audio, 2D/stage art, the five absent prop slots, project code and the engine. Repo-proven facts filled; everything else **OWNER TO FILL**; notes that the Web pack is extractable |
| `INDUSTRY_REFERENCE_ANALYSIS.md` | **Updated** | New §8 **Brawlhalla** with (1) sourced confirmed findings, (2) **OWNER TO FILL** observation prompts, (3) proposed Godot 4.5 architectural preparation; source rows S12–S18 added; the synthesis renumbered to §9 |
| `CONSOLE_READINESS.md` | **Updated** | New Part 2: the ten long-term technical preparation areas, the eight "Guardrails now" items, and what must not be done next |
| `AGENTS.md` + `godot/AGENTS.md` | **Updated** | This section and the companion-document index; the two files are byte-identical (`cmp`) |

### The four suites, before and after (unchanged)

Godot **4.5.stable.official (876b29033)**, headless, `--import` first, no GPU/display/audio device,
measured on `84e6e4b` before the documentation edit and again after it:

| Suite | Before | After | Result |
| --- | --- | --- | --- |
| `tools/headless_roster_check.gd` | 453 checks | **453 checks** | 0 FAIL, `ALL CHECKS PASSED` |
| `tools/live_match_check.gd` | 377 checks | **377 checks** | 0 FAIL, `ALL LIVE MATCH CHECKS PASSED` |
| `tools/facing_audit.gd` | 310 checks | **310 checks** | 0 FAIL, `ALL FACING CHECKS PASSED` |
| `tools/animation_feel_audit.gd` | 428 checks | **428 checks** | 0 FAIL, `ALL ANIMATION FEEL CHECKS PASSED` |

Counts did not drop and every exit status was 0. The documented exit-time
`ObjectDB instances leaked` / `resources still in use` notices are the known environment warnings from
earlier runs, not new failures.

### Ten preparation areas (documented, not built)

Full detail in `CONSOLE_READINESS.md` Part 2. In short: **(1)** persistent player profiles; **(2)**
cross-platform progression; **(3)** secure player inventories; **(4)** cosmetic ownership and
entitlements; **(5)** modular character/stage content (`.tres` now, `.pck` packs later); **(6)**
privacy-conscious analytics; **(7)** content updates without full rebuilds; **(8)** secure payment
integration hooks; **(9)** strict separation of gameplay logic from monetization; **(10)** browser,
mobile, desktop and console distribution requirements. **None of these exists today**: no `user://`
usage, no `ConfigFile`, no save, no inventory, no entitlement, no analytics call, no content pack, no
mobile/desktop/console export preset and no store code anywhere in the repository.

### Guardrails now (binding on future work — not implemented here)

1. **Fighter/stage/outfit rosters belong in data resources with stable string IDs.**
   `FighterModel3D.MODEL_SOURCES`, `FighterRoster.FIGHTERS` and `MixamoClips.ROLE_FILES` currently
   hardcode some of this in GDScript. **The refactor is logged as future work and was NOT done now** —
   it must be its own reviewed change with the four suites re-run.
2. **Saves store IDs, never paths or enum ints, with a versioned schema.**
3. **A `ProfileStore` interface (local first, cloud later).** Do not rely on browser storage alone —
   Safari may purge site storage after about **7 days of inactivity**.
4. **Outfits via a shared skeleton contract and a `CosmeticLoadout` resource read by
   `FighterModel3D`.**
5. **DLC packs namespaced under `res://content/<pack_id>/`:** no scripts in packs, version-checked, and
   loaded on web by downloading to `user://` then `load_resource_pack`.
6. **`BaseFighter` never reads inventory or entitlements;** entitlement checks live only at the
   selector UI.
7. **Keep combat fixed-step and deterministic, with seeded randomness,** so a future online mode or
   replay validation stays possible.
8. **Analytics is opt-in, with no personal data and no third-party trackers at launch.**

### Naming and honesty rules recorded for future agents

- The flagship early-August event is **"Carnival Clash"**, tied to Emancipation Day, Jamaican
  Independence and the early-August Carnival long weekend, described **only** with generic cultural
  terms (Carnival, Big Truck, Road March, best-dressed fits), plus Toronto-area reggae and sound-clash
  celebrations as a generic category. **No real festival organiser, parade, band, committee or
  trademarked event brand may be named** in any document, code comment, store listing or product-facing
  text; using a real-world festival's name or branding requires **the organisers' written permission
  first**, recorded in `ASSET_LICENSES.md`.
- Every revenue stream in `BUSINESS_AND_RETENTION_STRATEGY.md` §3 is marked **NOT APPROVED FEATURES**
  and is a research subject only. The preferred research direction is free-to-play with optional
  purchases.
- No statistic, quote, revenue figure, date or company fact may be invented. The Brawlhalla items in
  `INDUSTRY_REFERENCE_ANALYSIS.md` §8 are either cited to a public source (S12–S18) or labelled
  **unverified, general knowledge**; its observations are left **OWNER TO FILL**.
- Every legal, IP, privacy and licensing item carries a **"not legal or financial advice; verify with a
  qualified professional"** notice.
- `ASSET_LICENSES.md` records only what the repository proves; all else is **OWNER TO FILL**. The Web
  build ships an **extractable** `.pck`, so every licence must permit redistribution in that form.
- `INDUSTRY_REFERENCE_ANALYSIS.md` §8 does not authorize borrowing Brawlhalla's terminology, look or
  marketing language; it analyses public information only.

### Not verified

- **No GPU, display or audio device**, so nothing was watched; the suite numbers are assertions and
  bone transforms, not looks. No suite behaviour changed, because no code changed.
- **No store, console, mobile or desktop build was produced, signed, submitted or certified.** Platform
  requirements in `CONSOLE_READINESS.md` are preparation notes, not compliance claims.
- **Brawlhalla internals** (netcode, revenue, retention, live-ops budget, current player counts) are
  unverified and are deliberately not asserted anywhere; the 100-million figure is Ubisoft's own 2023
  lifetime-player statement, not a live metric.
- **Every `OWNER TO FILL` row in `ASSET_LICENSES.md` remains open** — notably the Tripo/Mixamo plan
  tiers, the Beat 1–3 written grants, the `BungeeInline-Regular.ttf` licence text, the artist/tool
  provenance of the 2D art, the absent prop models, and the missing repository `LICENSE` file.
- **The event calendar, KPIs, revenue streams and monetization principles are unbuilt proposals.** No
  data resource, KPI counter, calendar fetch or store exists.

## 2026-11-26 — PART 3 · The delivered sound-system tower (placement, import, export)

The owner uploaded `godot/assets/models/props/jamaican_speaker.glb` (commit `dd222c4`, "Add files via
upload"). This milestone places it in the existing `PropLoader` slot, dresses it in the project's cel
material, proves the placement in the four suites and re-exports the Web build. **No gameplay file was
touched:** `BaseFighter.gd`, combat, animation, the 132 BPM clock, Crowd Hype and the 31 Patois entries
are byte-identical.

### What the delivered file is (measured, not assumed)

- 3,296,372 bytes: one `ArrayMesh`, **2,618 triangles**, 3,043 vertices, one `StandardMaterial3D`, one
  embedded **2,048² PNG albedo**, no skeleton and no animation, SHA-256
  `3f4edcbfda3babb8b70daa25a3a14e8d53d72bd40c2400bca471a031cf8f8efc`.
- Bounds in Godot: **1.6818 W × 1.8985 H × 0.5746 D**, origin centred, lowest vertex Y −0.9488.
- The glTF material is `doubleSided: true` and the mesh is an **open shell** — 2,626 of 5,240 edges are
  boundary edges and none is non-manifold. The imported culling was therefore **kept**, never
  overridden: the tower wears `toon_cel_double_sided.gdshader` (`cull_disabled`), the double-sided
  member of the `toon_cel.gdshader` family, instead of the fighters' `cull_back` material.

### Placement decisions (commit 8)

- The existing left slot (`Arena3D/SpeakerStackLeft`, x −2.55, z −1.45) and the `c01cc4a` auto-seat do
  the work: uniform scale to the `TARGET_HEIGHT_M` entry (**2.6 m**, ×1.3695), then the lowest vertex
  flushed to Y 0. No seating maths was re-implemented. Measured live: bottom **+0.0000 m**, height
  **2.600 m**.
- `PropLoader.yaw_degrees` is new. `Arena3D.speaker_inward_yaw_degrees` (default **12**) yaws the left
  slot **+12°** so the painted +Z wall angles into the yard. **Rotation only** — the tower is never
  negative-scaled, which would flip its winding and normals.
- `Arena3D.mirror_into_empty_rasta_slot` defaults **false**: only the jamaican slot is filled. Turning
  it on would place the same delivered tower in the right slot, yawed −12°.
- `PropLoader` stays at **five slots**. The other four are still **EMPTY**: `rasta_speaker.glb`,
  `dj_booth.glb`, `wireless_mic.glb`, `mic_stand.glb`. Each logs one warning per arena and draws
  nothing; there is no stand-in of any kind.
- The delivered albedo is bound **unchanged**; the shader's shadow bias is off and the tint is white,
  so the texture renders at full brightness. The cel rim follows the phase at 55 % of the fighter
  strength (0.30 / 0.58 / 0.72 across Afternoon / Sunset / Night), so the tower cannot go black at
  Night. **No light was added** — the yard is still seven lights, inside the Compatibility cap of 8.
- The tower keeps `cast_shadow = OFF` (the cel treatment sets it), so the fighter shadow map and its
  crisp directional shadow are untouched. It therefore casts no shadow of its own; the brief allows
  that, and not writing the shadow map is the safer choice.
- `Arena3D.speaker_pulse` (default **ON**) replaces the old hard-coded pop with a scalar multiplier
  about the seat scale, capped at **1.5 %**, driven by the same 132 BPM beat, cached node, no per-frame
  allocation. Off holds the seated scale. The old code wrote the pulse as the model's **absolute**
  scale, which would have snapped a delivered tower back to its authored 1.9 m on the first beat; the
  seat scale is now preserved.
- Clearances measured on the live scene: no crowd rig overlap (22 rigs), 0.42 m clear of the barrier
  rail without touching it, and the tower's near face stays 0.83 m behind the fighters' plane, so it is
  outside the play volume and cannot come between the lens and a body.

### Import settings

- `jamaican_speaker_0.png` (Godot's extraction of the embedded albedo, the same pattern every crowd and
  fighter `_0.png` follows) is imported **VRAM Compressed** (`compress/mode=2`) **with mipmaps**.
- `project.godot` turns `textures/vram_compression/import_etc2_astc` **on**, and the Web preset enables
  VRAM compression for **desktop (S3TC)** and **mobile (ETC2)**. Both are required: with the flags off
  the exporter silently omitted the tower's texture from the pack entirely (verified — the build stored
  no `.ctex` for it), because a VRAM-compressed import has no lossless fallback. Desktop Chrome,
  including Intel Chromebooks, takes the S3TC variant; iPhone Safari's WebGL2 takes ETC2 (iOS A9+).
- **The delivered art is unchanged**: the source `.glb` is committed byte-for-byte and nothing was
  downscaled. The export delta was under the brief's "large" threshold, so the 2,048² texture was kept.

### Tests — counts only went up, 0 FAIL in all four

| Suite | Before | After |
| --- | --- | --- |
| `headless_roster_check.gd` | 453 | **470** |
| `live_match_check.gd` | 377 | **422** |
| `facing_audit.gd` | 310 | **310** |
| `tools/animation_feel_audit.gd` | 428 | **428** |

New assertions: the slot loads while the other four stay empty; lowest vertex within 1 cm of Y 0;
height within 2 % of 2.6 m; 2,618 triangles unchanged; +Z faces the camera side and yaws inward;
overlap tests against every crowd rig, the barrier rail and the fighting lane; Character Select
instantiates no prop slot; 600 frames add no prop node and no light; the pulse peaks at 1.5 % about the
seated base and the toggle holds it; the 2,048 albedo is bound to the cel material and the rim climbs
through the three phases; seven lights and zero tower shadow writers. In the live suite,
**camera-to-fighter rays clear the tower's AABB in all 9 pairings at the stacked accent/lean/punch
maximum**, and the HUD's `CanvasLayer` placement is asserted. `_check_camera_stage_clearance` already
iterates `camera_obstacles()`, which includes every filled prop slot, so the lens-body clearance now
covers the tower as well.

Three assertions that encoded "every prop slot is empty" were updated to the new truth — one delivered
tower, four empty slots, exactly one imported prop mesh and no primitive — not deleted or loosened.
No test was weakened and no count dropped.

### Web export and licence

- Re-exported with Godot 4.5-stable headless to `docs/index.html`; no export errors.
  `docs/index.pck` is **74,480,156 bytes**, **+5,707,000** over the previous 68,773,156. The delta is
  the delivered mesh plus the S3TC and ETC2 albedo variants (2,796,268 bytes each).
- `ASSET_LICENSES.md` §6 marks the speaker row **PRESENT** with source **Meshy**; the plan/tier,
  redistribution grant and trade-dress clearance remain **OWNER TO FILL**, and the row now records that
  the asset **already ships** inside the extractable pack.

### Not verified

- **No display or GPU**, so the tower was never watched. The placement, bounds, material binding and
  ray clearances are numeric assertions, not a visual review: its lit look in Afternoon, Sunset and
  Night, the 12° framing at the left edge and the double-sided shell's appearance in a browser are
  **unverified on screen**.
- **No iPhone, no Chromebook and no browser build was launched.** The ETC2/S3TC variants are present in
  the exported pack (confirmed from the export log), but playback on real hardware is unverified.
- The rasta speaker, DJ booth, wireless mic and mic stand slots are still empty.

### PART A commit 1 — the mutilated hand: every extremity write removed, November 26, 2026

Owner's Chromebook playtest of `ba32a4f` reported Feedback's hand looking mutilated. Cause was
diagnosed in code, not on screen: three presentation systems wrote the hand itself.

1. `FightBodyModifier3D.foreshorten` put a **1.08× scale on the hand bone** on heavy contacts.
2. `FightBodyModifier3D.smear` put a **volume-preserving stretch on the upper arm and forearm** for
   one frame per whip.
3. `FightBodyModifier3D.reach_boost` **translated the hand bone** away from the wrist by up to
   7 cm — the translation is what stretches the skin weights that fan a palm into four fingers,
   because a bone offset does not move the wrist with it.

All three are deleted, and the exclusion is now structural rather than a promise at each call site.

**Decisions (logged per the PART A brief).**

- **Extremity exclusion is a cached mask, not a convention.** `AnimationFeel.EXTREMITY_SUFFIXES`
  lists hand, all four finger chains, foot and toe suffixes; `FightBodyModifier3D.cache_bones()`
  builds a `PackedByteArray` mask (one slot per bone) at bind, and `_add()` — the single choke point
  every write goes through — refuses any hit. `is_extremity()` / `extremity_count()` expose it to
  the audit. No per-frame allocation, no per-frame string work.
- **Punch readability is kept, without touching extremities.** Reach is now a length-preserving
  rotation of the striking shoulder (45 %) and upper arm (55 %), with the angle solved from the
  move's own measured contact reach and the arm's measured shoulder-to-hand length
  (`AnimationFeel.reach_angle`), clamped to 0.55 rad of arc. The existing torso lean, chest cheat,
  arc bias and overshoot are unchanged. The arm lever is scaled into metres with the skeleton's
  own unit scale, because the centimetre Mixamo uploads would otherwise solve a 7 cm reach as a
  tenth of a degree.
- **Intentional test replacements** (count went 428 → 440, no tolerance loosened):
  removed — "the limb smear exists on exactly one frame", "the smear stretch preserves the limb's
  volume", "the whip stretches the striking arm for one frame", "the smear is fully restored on the
  next frame", "the smear never scales the hips", "foreshortening tops out on the shared silhouette
  clamp", "the foreshorten + smear stack is trimmed to the one shared clamp", "foreshortening is
  full at impact and releases through recovery", "the striking hand foreshortens inside the clamp",
  "the hand returns to its authored scale after the contact". They assert features the owner asked
  to remove.
  added — the exclusion mask covers ≥40 extremity bones on every rig; the reach boost does not move
  the hand bone but does rotate the upper arm; a direct `_add()` to hand, foot and toe bones is
  refused; **for every fighter × both slots × STARTUP/ACTIVE/RECOVERY of all six attacks, every
  hand/finger/foot/toe bone keeps the authored local transform within 1e-4 and carries no scale**;
  the skinned-vertex sampler still finds real glove geometry; and a deliberate 1.08× hand write is
  detected, so the replaced tests would have caught the owner's bug.
- **Prop isolation simplified.** With the smear gone, `_isolate_props()` only compensates the
  impact pop; `last_smear_scale` is deleted.

**Measured (all four suites, 0 FAIL):** roster **470**, live **422**, facing **310**, feel
**440**. `BaseFighter.gd`, the frame data, hitboxes, 132 BPM, Crowd Hype and the 31 Patois entries
are untouched (the audit's hash checks still pass). `/docs` deliberately **not** exported in this
part. Not seen on a screen — no GPU in this environment; the hand fix is proven by bone transforms
and skinned-vertex sampling, not by pixels.

### PART A commit 2 — knockdown orientation: diagnosed, attempted, reverted (November 26, 2026)

Owner saw the KO body **hovering with the head toward the ground and the feet in the air**. The
diagnosis was done with measurements, then the attempted fix was **reverted** because it could not
be made green: the brief's rule is never commit red, so `1289343` stays the branch tip and this
section records the evidence instead of shipping a regression.

**What was measured** (headless `live_match_check`, 3 fighters × both slots, at the flat phase —
26 ticks into `KNOCKDOWN`, 40 into `KO`, world-space bones plus the drawn skinned mesh):

| fighter / slot | up·y (hips→head) | chest n·y | head−hips Δx | head−feet Δy | lowest drawn vertex |
| --- | --- | --- | --- | --- | --- |
| feedback p1 KD | 1.00 | −0.07 | 0.00 | 1.23 m | 0.769 m |
| feedback p2 KD | 1.00 | −0.09 | −0.01 | 1.23 m | 0.765 m |
| lickshot p1 KD | 0.97 | −0.40 | +0.09 | 1.14 m | — |
| lickshot p2 KD | 0.69 | −1.00 | — | — | — |
| young_selecta p1 KD | 0.36 | 0.12 | — | — | — |

Read: the body is still **upright** (`up·y ≈ 1`) or on its side (`chest n·y < 0`), never supine, and
its lowest drawn vertex sits **0.49–0.77 m above the sand** — that is the hover. Cause: the fall is
driven by a single roll term (`_pivot.rotation.z = −_fall·face·π/2·0.94`) that tips the body about
the depth axis. A roll cannot put the chest to the sky (only a pitch can), and on the two Tripo rigs
its sign lays the head toward the opponent; the previous `_seat_downed_core` also lifted until EVERY
bone cleared the sand, which over-lifted the drawn body by up to 0.29 m.

**What was tried, in the brief's order.** (1) A deterministic two-vector target on the pose pivot —
`hips→head` onto `−face·X`, anatomical chest normal onto `+Y`, blended by `_fall` — plus
`@export var knockdown_floor_y`. (2) Foot pin already off in `KNOCKDOWN`/`KO`/`JUMP`
(`_pin_feet_to_ground` returns early; verified). (3) Toe-line facing pin suspended when the
hips→head vector tilts more than 30° off vertical (`DOWNED_TILT_COS`). (4) Core-only seating with a
one-time drawn-vertex calibration. (5) 54 new checks in `live_match_check.gd`.

**Why it was reverted.** The orientation reached the target on some rig/slot combinations but the
same code sank others 2–52 cm **below** the sand, and the get-up still stepped 6–25 cm in one frame.
Those are worse failures than the ones being fixed, and a partially seated body is not shippable.

**Remaining work, with the next steps spelled out.** Solve orientation and seating as SEPARATE
commits, orientation first: build the target basis from the *pivot's authored* basis rather than the
animated bone pose (the clip's own fall already contains a lying-down rotation, so correcting the
measured pose double-counts it); then seat with a per-rig calibration captured once on the first
downed frame and eased out over ≥0.3 s. The test hooks are written and were proven to run (500
checks, 0 parse errors) — `_check_downed_pose()` in `live_match_check.gd` — but were reverted with
the runtime change to keep the branch green.

## PART A2 (2026-11-26) — knockdown retry: the samplers, the evidence, and what would not hold

Time-boxed retry. The runtime did **not** change: `FighterModel3D.gd` is byte-identical to
`a3e2fa3`. Two fixes were built, measured and reverted, because neither passed every fighter in
every slot; the shipped tree stays green and the measurements below are the handover.

### The real cause of the 0.34 m disagreement: two samplers, two bind mappings

`FighterModel3D` measured the drawn body with `skin.get_bind_bone(slot)` — the renderer's own
mapping, a vertex bone index is a SKIN BIND slot — while `live_match_check._skinned_bounds()` and
`qa_match` used the bone index with `get_bind_pose(i)`. On the two Tripo rigs the bind order is
not the bone order, so the two disagreed by up to 0.34 m on Lickshot. `scripts/DrawnBounds.gd`
is now the single sampler (skinned meshes only, unskinned overlays skipped, the renderer's bind
mapping, 4 000 samples per mesh); `qa_match.skinned_bounds()` delegates to it. The audits still
carry their old walk — unifying them is the first step of the next attempt, because until they
share one function the seat and the check can always disagree.

### The drawing, measured through the real K.O. path (all three rigs, P2 slot, flat phase)

| Fighter | up·y | chest n·y | head−hips Δx | drawn low (shipped) | drawn low (with drawn seat) |
| --- | --- | --- | --- | --- | --- |
| Feedback | +0.337 | +0.887 | −0.411 | **+0.070 m** | **+0.015 m** |
| Lickshot | −0.212 | +0.884 | −0.360 | **+0.450 m** | **+0.015 m** |
| Young Selecta | +0.183 | **−0.105** | −0.297 | **+0.514 m** | **+0.015 m** |

So the shipped body does not hover by 0.24–0.30 m as previously recorded — it hovers by 0.45–0.51 m
on the two Tripo rigs, and the drawn seat lands all three at exactly 0.015 m in a real match. The
seat is still **not shipped** because the forced-knockdown audit path (`change_state(KNOCKDOWN)`)
never converges: it stops at +0.110…+0.149 m on Lickshot and moves up to 0.096 m in a single frame
there, while the same code settles perfectly in the played path. The gate (`_fall > 0.95`, with and
without `is_on_floor()` and a velocity test) behaves differently in the two paths, and the
`VisualPivot` write does not survive whatever the legacy path does afterwards. That is the next
thing to instrument, not a seat to ship.

### Orientation: both hypotheses tested, neither holds

- **H3 (sign)** — a supine fall needs the roll in the opposite direction from the shipped
  `−_fall·face·π/2·0.94`. The shipped sign already gives chest-up on Feedback (+0.887) and
  Lickshot (+0.884); flipping it to `+85°` turns the chest toward the sand on the rig that
  currently passes, so the sign is not the bug and was reverted.
- **H1 (per-rig axis)** — the roll is `_pivot.rotation.z`, which is the model's own Z: world Z for
  every rig, not a per-rig axis. The calibrated yaw offsets live on the child `VisualPivot`, which
  cannot change the parent's roll axis. The per-rig difference comes from the clips, not the axis.
- **Angle** — the three rigs sit 70°, 102° and 79° off vertical under one 85° roll, so no single
  angle flattens all three: raising it to 105° fixes Feedback's +0.337 and breaks Lickshot's
  −0.212. Young Selecta is chest-down (−0.105) while its neighbours are chest-up, which is a rig
  difference (its chest normal opposes the toe line the facing pin aligns), not a global sign.

Nothing in the acceptance set (`|up·y| ≤ 0.3`, `chest n·y ≥ 0.7`) is satisfied by all six
fighter × slot combinations, so no orientation code ships. The failing rigs are **Young Selecta**
(chest −0.105) and **Feedback** (up·y +0.337, 0.037 over the limit).

### Harness: why the P1 slot still has no knockout still

The shipped P2 opponent is `SparringController` in mode 0 (`Workshop Dummy`), which stands and
holds guard but never throws, so a real match cannot put the P1 fighter on the floor. `QAMatch.boot()`
already takes `ai_mode`, and mode 2 (`Riddim Rusher`) does attack on its own — that is the path to
P1 knockouts, and it is wired but not yet exercised through `capture_frames.gd`.

### State

Suites at this commit: roster **ALL PASSED**, live **422 / 0 FAIL**, facing **310 / 0 FAIL**,
feel **440 / 0 FAIL**. `BaseFighter.gd` untouched, facing pin and 5° contract intact, no `/docs`
export. The contact sheet committed in PART A still describes this build (the speaker is the only
runtime change since), so it was not regenerated.

## PART A (2026-11-26) — screenshot harness, knockdown verdict, speaker material

### The harness: `tools/qa_match.gd`, `tools/capture_frames.gd`, `tools/dump_pose_csv.gd`

`--headless` plus `--rendering-driver opengl3` renders **nothing**: with no window Godot falls back to
the dummy renderer and every PNG is blank. Pixels need a real X display, so the harness runs under
Xvfb with Mesa `llvmpipe` (`LIBGL_ALWAYS_SOFTWARE=1`, `GALLIUM_DRIVER=llvmpipe`). This workspace has no
root, so the packages were downloaded and extracted user-side and Xvfb runs through `proot` to satisfy
its hard-coded `/usr/bin/xkbcomp`. `qa/README.md` carries the exact commands.

Rules that the tools encode, and that cost time to learn:

- Every state is reached through a **real match**: boot normal, press real `InputMap` actions, start
  shooting on the frame the fighter actually enters `KNOCKDOWN`/`KO`. Nothing is forced.
- `Input.action_press` must be held across **two** physics frames — `BaseFighter._latch_local_presses()`
  reads `is_action_just_pressed`, which a one-frame press never reaches.
- The shipped input map binds only `p1_*`; the harness mirrors them to `p2_*` itself.
- `QAMatch.set_3d_off()` (viewport `disable_3d`) while driving: 1500 ticks drop from 199 s to 17 s.
- **Software-GL stills are geometry/orientation evidence only.** They say nothing about GPU cost.

### Why `_check_downed_pose` reported `up·y 1.00`

It sampled the frame on which `state == KO` first becomes true. At that frame `_fall = 0.0504` and the
body is still vertical: `up·y = 0.9986`. At full fall the same measurement reads `up·y = −0.1444`. The
audit was not wrong about the frame it measured; it measured the impact frame and never stepped to the
pose the player sees. It also measures **bones**, while what hovers is **vertices**: the shipped seat
lifts until the lowest bone clears the sand, which leaves the drawn mesh 0.24–0.30 m in the air
(measured `drawn low 0.30` at `fall = 1.0`). The harness now reports both, at `fall > 0.95`.

### Commit 2 (knockdowns): nothing shipped, and why

Two candidate fixes were implemented, measured, and **reverted**; the runtime is byte-identical to
`e2f3bc2`. Both failed the live contract, so neither was committed:

1. **Orientation** (delta rotation on `VisualPivot`, blended by `_fall`, pinning hips→head along ±X and
   the chest normal to +Y). It solved the owner's fighter: at KO+45, `up·y −0.010`, `chest n·y +0.993`,
   `head−hips Δx +0.436`, drawn body seated at `0.080`. But L!ckshot came out `chest n·y −0.818` and
   `up·y +0.446` under the same solve — its pelvis and spine axes disagree with the other two rigs, and
   choosing the hemisphere from the measured spine normal did not flip it. With that change
   `live_match_check` failed **2/422**: `lickshot` lowest `−0.470 m`, `young_selecta` `−0.067 m`.
2. **Seating** (pin the drawn mesh to `knockdown_floor_y = 0.08` once `_fall > 0.95` and on the floor).
   Alone it still failed **1/422**: `lickshot` lowest `−0.265 m`. The seat's own draw-bounds sampler and
   the audit's disagree by ~0.34 m on that rig, so the seat drags the body under the sand by the
   audit's own measurement.

A knockdown cannot be committed red, so commit 2 is the **measurement and the harness**, not a fix.
The remaining work is per-rig: the two samplers must agree before any seat can be trusted, and the
L!ckshot rig needs its pelvis/spine relationship handled rather than assumed.

### Commit 3 (speaker): the tower keeps its own material

`PropLoader.native_material` renders the delivered glTF with one `StandardMaterial3D` per surface
instead of `CharacterModelSlots.apply_cel`: albedo kept, `roughness = 1`, `metallic = 0`, specular
disabled, `CULL_DISABLED` where the slot is double-sided, `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC`
and shadow casting off. The cel ramp was quantising a 2,048 px photographic albedo into flat green
plates, which is what made the tower read as programmer art. `Arena3D._build_speakers()` sets the flag
for both delivered towers.

Two assertions were **replaced** (not deleted, not loosened, count held at 422 → 470 roster checks):
*the 2,048 albedo is bound to the cel material* became *the 2,048 albedo is kept on a `StandardMaterial3D`
with roughness 1, metallic 0, culling disabled and mipmaps+anisotropic*, and *the cel rim follows the
phase* became *no cel material is left on the tower and its albedo survives all three presets*. Both
encode behaviour the owner explicitly asked to change.

Suites after commit 3: roster **ALL PASSED**, live **422 / 0 FAIL**, facing **310 / 0 FAIL**,
feel **440 / 0 FAIL**.

### Not verified

- The speaker is 2 m of screen at 640×360 on a CPU rasteriser; its lit look on real GPU hardware, its
  mip chain in a browser and its appearance at 12° framing are **unreviewed on device**.
- No P1-slot knockout still exists: the shipped P2 opponent is the workshop dummy and never throws.
- No `/docs` export was run for this work.

## PART B (2026-11-26) — lighting, rendering clarity, CPU AI, crowd

### Commit 4 — lighting clarity: the washout was the grade, not the rig

The four suites were green before this part and the rig is untouched: **seven lights** (sun +
camera fill directionals, one omni rim, four stage spots), the sun's crisp 2-strip shadow, the
three preset palettes, the sky gradient and every cel rim are exactly as they were. What changed
is the *environment grade* the lights are rendered through:

| | previous look | clean look (default) |
| --- | --- | --- |
| tonemap | ACES, exposure 1.0, white 6.0 | **Linear**, exposure 1.12, white 1.0 |
| glow | on, intensity 0.55, HDR threshold 1.08, additive | **off** |
| depth fog | on, density 0.0026 / 0.0115 / 0.019 per preset | **off** (the three-stop sky gradient carries depth) |
| night stage beams | base 2.60 | **base 2.30**, still cyan / magenta / amber / gold |

`Arena3D._apply_look()` is one switch for all three, so the yard can never sit halfway between
the looks; `_push_palette()` only writes a preset's haze depth while the legacy look is on.
`key:ambient` is measured against the **brightest light actually lit** (`key_energy()`, which is
the sun by day and the stage beams at night) and is now ≥2:1 in all three presets — afternoon
3.73, sunset 3.50, night 6.8 (`2.30 / 0.34`).

**F6** A/Bs the previous graded look back in at runtime (`TestArena.toggle_lighting_look()`), and
the persistent HUD chip (`TestHud.set_debug_chip()`) names the live look; clean is the boot
default. The toggle writes only environment fields — the camera transform, the FOV and both
fighters' facing are asserted unchanged across it.

**Intentional test changes** (old assertions encoded the washout): the yard's "uses depth fog"
check became "carries depth with its sky rather than fog"; "night … thickens the atmospheric
depth" became "night darkens the sky under a clear, unfogged gradient"; and the Compatibility
contract "ACES tonemap and glow enabled" became "no glow, no fog, Linear tonemap" (SSAO, SDFGI
and volumetric fog stay off).

New live checks: per preset (fog, glow, non-ACES tonemap, key:ambient ≥2, 7 lights, both
fighters casting), the night-beam ceiling, and four F6 assertions. Suites: roster ALL PASSED,
live **447 / 0 FAIL**, facing 310 / 0, feel 440 / 0.

**Not visually verified.** This workspace renders only under Mesa `llvmpipe`, so the claim here
is the *settings*, not that the frame looks clean on a Chromebook or an iPhone; that comparison
is what F6 exists for. The Linear exposure (1.12) is a hand-set default awaiting that look.

### Commit 5 — crisp rendering and texture readability

**Settings** (`project.godot`), with the API facts checked against the Godot 4.5 docs rather than
assumed: `window/dpi/allow_hidpi=true` (it was already the engine default; now explicit), the
existing `canvas_items` + `keep` stretch confirmed, `anti_aliasing/quality/msaa_3d=1` (**2×**),
`textures/default_filters/anisotropic_filtering_level=3` (**8×**, was 4×) and
`scaling_3d/mode=0` (bilinear). The 4.5 renderer overview lists **MSAA 3D as supported in
Compatibility**, and the GLES3 3D-MSAA + bilinear-scaling work landed in 4.3 — so both are real
on the WebGL2 target, not a Forward+-only illusion. MSAA 2D is *not* supported in Compatibility;
that costs nothing because the HUD is drawn geometry and text.

**AdaptiveQuality** (`scripts/AdaptiveQuality.gd`) is the resolution guard, since GPU time cannot
be measured from the game. It caches one 3D scale at boot from window × device pixel ratio,
capping the buffer at **2.2 Mpx** (720p/1080p at 1× → 1.00; 1440p → 0.773; a retina 1080p phone
→ the **0.67** floor), then runs a hysteresis governor: **2 s** under 55 fps → one −0.06 step,
never more than one step per **3 s**, never below 0.67; **10 s** of stable frames → one step back
toward the cap. Scalar state only, no allocation, and the viewport is written only when the value
changes. `TestArena` applies it through `Viewport.scaling_3d_scale`, which is a 3D-only downscale
(4.3+ Compatibility), so the HUD keeps canvas resolution. **F7** cycles Fast / **Crisp (2×,
default)** / Max (4×) and the same persistent HUD chip names it.

**Shading.** The engine's own `DIFFUSE_TOON` BRDF (verified by reading the shipped 4.5 binary's
shader source) is `smoothstep(-roughness, max(roughness, 0.01), NdotL)`, so the band already *is*
a smoothstep and `ROUGHNESS` is its width — exposed as `band_softness = 0.86` instead of a magic
number in the fragment. The crush came from multiplying the delivered albedo by the light alone,
so the material now **splits**: `ALBEDO = face × (1 − albedo_floor)` and
`EMISSION += face × albedo_floor`, `albedo_floor = 0.55`. A fully shadowed surface therefore
renders at exactly 55 % of its texture and a lit one loses no brightness; the delivered albedo is
never dark-tinted (`shadow_tint_amount = 0`). The rim stays additive, the inverted-hull ink and
the directional darkness are untouched, and fighters, DJs, crowd and cel props all take the same
floor. Both cel samplers are now `filter_linear_mipmap_anisotropic`; the character, crowd and prop
albedos already import with mipmaps, which the checks read off the materials and the settings.

**Camera.** `CAMERA_DISTANCE` 4.58 → **4.10 m** and the framing pad 0.55 → **0.36 m**. The pad
mattered: at neutral spacing (440 px) the dolly's `needed` held the old camera at 4.45 m, so
lowering the floor alone changed nothing. Measured result: **4.45 m → 4.10 m in play (8.0 %
closer)**, fighters at **70.5 %** of frame height instead of ~63 %, and the roster band moved
**55–65 % → 66–74 %** deliberately (labelled "was 55–65 %" in the check). The dolly still opens
with spacing, and every 12 px / stacked-clearance case in the live suite still passes at max
spread for all nine pairings.

**One test correction.** The "opponent renders inside the camera view" check tested the *AABB
corner* `(x_max, z_max)`, which is empty space: at 4.10 m that corner (x 1.77, z 0.62) sits
outside a 1.66 m half-width while the vertex holding x 1.77 is near z 0 and still projects 60 px
inside the frame. It now tests the body's vertical extremes **at the body's own depth**. The
invisible-opponent case it was written for (a body pitched 76 m into the air) is still caught;
the failure detail now prints the measured low/high corners.

New checks: 6 project-settings/API assertions, the pure scale function (4 cases), five governor
hysteresis cases (wait, 3 s lockout, floor, 10 s climb), the framing band and three shading-floor
assertions. Suites: roster **483 / 0 FAIL** (was 470), live **447 / 0**, facing 310 / 0, feel
440 / 0.

**Not visually verified:** no GPU or device was available, so 2× MSAA, 8× anisotropy, the 55 %
floor and the closer frame are verified as *settings and materials*, not as pixels. F6/F7 exist
for the owner's on-device comparison.

### Commit 6 — the CPU AI is gated, delayed and seeded

`BaseFighter.gd` is **byte-identical**: no frame data, no hitbox, no damage and no Crowd Hype
value changed. What changed is *when* the AI is allowed to press the same `Command` a human
presses. The policy now lives above two new pieces:

- **`scripts/ai/AIProfile.gd`** — an exported `Resource` carrying every knob, with three shared
  presets (`easy`, `normal` (default), `hard`). Attached to `SparringController.profile` and fed
  from `MatchSetup.ai_preset`; `set_preset()` swaps it with no new menu.
- **`scripts/ai/AIBrain.gd`** — delayed perception (a 96-slot preallocated ring buffer read
  `reaction_frames + seeded jitter` frames back), the single attack gate, the neutral windows and
  the punish/guard rolls. All of it scalar state allocated at construction: nothing per frame.

| knob | Easy | **Normal (default)** | Hard |
| --- | --- | --- | --- |
| `reaction_frames` (+ seeded `reaction_jitter`) | 26 (+8) | **18 (+6)** | 12 (+4) |
| `attack_cooldown_frames` | 58 | **44** | 40 |
| `max_consecutive_attacks` | 2 | **2** | 2 |
| `breathing_min/max_frames` | 45–60 | **30–45** | 30–40 |
| `round_start_neutral_frames` | 84 | **66** | 60 |
| `getup_neutral_frames` | 54 | **42** | 30 |
| `whiff_neutral_frames` | 46 | **34** | 24 |
| `landed_neutral_frames` | 6 | **6** | 6 |
| `punish_chance` | 0.30 | **0.55** | 0.80 |
| `guard_delay_frames` (on top of the reaction delay) | 30 | **22** | 14 |

Every mode (Counter-Puncher, Riddim Rusher, Spacing Baiter) now reads P1 only through
`brain.seen_*` and throws only through `_try_attack() → brain.commit_attack()`, so the 40-frame
cooldown, the two-attack ceiling, the breathing window and the mandatory neutral windows apply
everywhere. Blocks and punishes are delayed reads too; a punish additionally waits the reaction
delay again and then wins a `punish_chance` roll. The seeded RNG (`decision_seed`, default
20261126) makes a seed reproduce its decisions exactly. **Grab breaks** use the same seeded RNG.

Three real bugs were found by measuring rather than by reading:

1. A **failed punish roll left the punish armed forever**, so the counter-puncher rolled roughly
   once and then never attacked again. It now disarms on a miss.
2. The **punish was consumed before the range check**, so every successful roll that happened
   while P1's knockback had pushed the AI out of reach was wasted. The roll is now read only
   inside strike range.
3. **A decision was spent while the body could not act** (hitstun/knockdown/held), so the AI
   burned its cooldown and neutral window on inputs the FSM dropped. `_try_attack()` now refuses
   without spending anything.

**Measured** (real `TestArena`, scripted player at 150 px jab spacing, five seeds): the player
lands **3 jabs before the CPU's first attack in 5/5 seeds**, and that first attack arrives at
frames **164 / 164 / 164 / 168 / 170** — never before the 60-frame opening gate.

Tests added to `live_match_check`: the three presets and their invariants; a direct proof that an
attack younger than the reaction delay is invisible and the same attack appears once it ages; 20
seeds with the first attack never before frame 60 (earliest 65); the two-attack ceiling (worst
run 2); same-seed determinism over 400 frames; and the five-seed live jab-string measurement
above. Suites: roster 483 / 0 FAIL, live **454 / 0 FAIL**, facing 310 / 0, feel 440 / 0.

**Scope note:** the jab test measures *landed* P1 strikes and the CPU's first `ATTACK_STARTUP`,
not a full "interruption" judgement; the AI still has no difficulty UI (the export var and
`MatchSetup.ai_preset` are the whole surface, per the brief).

### Commit 7 — the crowd reads as one cluster, and its palette stops muddying it

**Formation.** The banks were three loose lines: row steps of 0.565 / 0.655 / **0.913 m**, so the
back row had a hole almost twice a shoulder wide in it. Every row now holds one **0.56 m** step
(about shoulder width), each row is **shifted half a step (0.28 m)** across from the row in front,
and the seeded lateral jitter is a flat **±0.02 m** instead of a value derived from the row's own
spacing. Tiers, depth rows (z −4.15 / −5.05 / −5.95), the 4 + 4 + 3 bodies a side, all 22 rigs and
all seven delivered characters are unchanged.

```
row 0 (z -4.15): 1.74 / 2.30 / 2.86 / 3.42
row 1 (z -5.05): 2.02 / 2.58 / 3.14 / 3.70   (half a step across)
row 2 (z -5.95): 2.30 / 2.86 / 3.42          (half a step across again)
```

The bands were also pulled inside the commit-5 camera: the frame is 3.93 m half-wide at the
ringside depth, and the outermost ringside **body** edge is 3.67 m.

**Tint.** There was no albedo tint left to remove (the palette only rode rim/emission), so the
dancehall colour now arrives as a **luminance-preserving mix**: the shader rescales the palette
colour to the texel's own luma and mixes it in at `crowd_tint_strength = 0.22` (capped at 0.25 in
both the shader and `apply_cel_shared`). A multiplicative tint could only darken and desaturate;
this one can only move hue, so clothing and skin detail survive at the same brightness. It runs
through the same shared cel material and the same `SHADING_FLOOR` / `BAND_SOFTNESS` as the
fighters, and the fighters leave `crowd_tint_strength` at 0.0. Crowd textures keep the commit-5
mipmaps and 8× anisotropic filtering.

**Measured** (headless roster): widest gap **0.592 m** against a 0.625 m shoulder cap (and 1.25×
the 1.452 m arm-span AABB, the brief's own rule); stagger **0.27 / 0.28 m**; 0 overlapping pairs;
tint strength **0.22**; worst luminance error over the palette and six delivered albedo tones
**0.0000** (the mix is luma-exact by construction); **0/66** body-edge samples off frame at
1280×720; 600 frames of motion with no new nodes; 22 rigs and 7 models still standing.

**Note on the frame audit:** the measured rig width is the arm-span AABB (1.45 m), whose lateral
extremes are empty air in bind pose. The camera check therefore samples the 0.50 m body box — the
same box `overlap_count()` uses — not the arms.

Suites: roster **490 / 0 FAIL**, live 454 / 0, facing 310 / 0, feel 440 / 0.

### PART A3 commit 1 — one sampler for the drawn body (measurement bug, corrected)

The A2 numbers were measured with a tool that walked the bones itself and indexed the skin
with the **bone** index (`skin.get_bind_pose(i)` for bone `i`). A vertex bone entry is a skin
bind slot, and on the two Tripo uploads the bind order is not the bone order, so the live audit
was measuring a body nobody draws. `scripts/DrawnBounds.gd` is now the only sampler.

**Root cause, measured per rig** (rest pose, world Y of the lowest drawn vertex):
`FighterModel3D._measure_sole_drop()` already decided per upload whether `ARRAY_BONES` holds
bind slots or bone indices, and `DrawnBounds` always assumed bind slots:

| rig | runtime decides | lowest, bind-slots reading | lowest, bone-index reading | before | after |
| --- | --- | --- | --- | --- | --- |
| Feedback | bind slots | −0.005 | +0.795 | −0.005 | −0.005 |
| L!ckshot | bone indices | −499.738 | −0.014 | −0.006 | −0.006 |
| Young Selecta | bone indices | −0.500 | +0.002 | **+0.512** | +0.002 |

`DrawnBounds` now decides the convention **per mesh from the rest pose**, by the same rule the
runtime uses (whichever reading puts the drawn sole closest to the lowest foot/toe bone),
caches it per upload, and samples every skinned mesh while skipping unskinned overlays. The
0.51 m float A2 attributed to Young Selecta was this, not the seat.

**Changed assertions** (each one an intentional correction of a measurement bug, no tolerance
loosened anywhere):

- `live_match_check._skinned_bounds()` no longer walks bones; it delegates to `DrawnBounds`.
  The knockdown floor readings move to the drawn truth: Feedback **+0.068 → −0.005**,
  L!ckshot **+0.320 → −0.013**, Young Selecta **+0.002 → −0.033**.
- `animation_feel_audit._skinned_lowest()` likewise delegates. The sole check had been passing
  by 0.70 m on Feedback (it measured the first mesh, which on these rigs is the unskinned
  overlay standing at model space); it now reads the drawn body at ≈0.
- `live_match_check._first_mesh()` deleted: it existed only to feed the wrong walk.

Suites after the change: roster **490 PASS / 0 FAIL**, live **454 / 0**, facing **310 / 0**,
feel **440 / 0** — counts unchanged, nothing loosened.

### PART A3 commits 2 & 3 — NOT SHIPPED (measured blockers, with the table)

Commit 1 shipped. The load-time lying-pose calibration (orientation) and the load-time floor
offset (seating) are **not implemented**. The table below is the acceptance row they have to
meet; it says **0 of 12 cells pass**, so no partially proven rotation or offset was committed.
No tolerance was loosened; the suites are green and unchanged.

`tools/knockdown_table.gd` is the evidence harness (new, not wired into any suite):
`godot --headless --path godot --script res://tools/knockdown_table.gd [-- --played]`. It
samples **every tick** of the fall window and reports the frame of maximum fall — sampling a
fixed number of ticks later measures a standing body, which is how a first version of this
table wrongly reported `fall 0.00`.

Forced-state matrix (all three fighters x both slots, settled frame, drawn bounds from the
corrected sampler):

| fighter | slot | state | up_y (abs<=0.3) | chest_ny (>=0.7) | head away | low drawn ([−0.02,+0.03]) |
| --- | --- | --- | --- | --- | --- | --- |
| Feedback | p1 | KNOCKDOWN | −0.097 ok | **−0.974 fail** | ok | −0.005 ok |
| Feedback | p1 | KO | **+0.936 fail** | **−0.377 fail** | ok | −0.005 ok |
| Feedback | p2 | KNOCKDOWN | **+0.336 fail** | +0.892 ok | **fail** | −0.005 ok |
| Feedback | p2 | KO | −0.240 ok | +0.746 ok | **fail** | −0.005 ok |
| L!ckshot | p1 | KNOCKDOWN | **−0.596 fail** | +0.736 ok | ok | **+0.066 fail** |
| L!ckshot | p1 | KO | **−0.992 fail** | **+0.018 fail** | ok | **+0.262 fail** |
| L!ckshot | p2 | KNOCKDOWN | **−0.577 fail** | **+0.693 fail** | **fail** | **+0.098 fail** |
| L!ckshot | p2 | KO | **−0.992 fail** | **+0.019 fail** | **fail** | **+0.263 fail** |
| Young Selecta | p1 | KNOCKDOWN | +0.136 ok | +0.893 ok | ok | **−0.025 fail** |
| Young Selecta | p1 | KO | **+0.834 fail** | **−0.321 fail** | ok | **+0.204 fail** |
| Young Selecta | p2 | KNOCKDOWN | +0.246 ok | **+0.660 fail** | **fail** | +0.007 ok |
| Young Selecta | p2 | KO | **+0.831 fail** | **−0.511 fail** | **fail** | **+0.252 fail** |

**0 of 12 cells pass all four columns.** One cell (Young Selecta / p1 / KNOCKDOWN) passes the
three orientation columns and fails seating (−0.025 m). L!ckshot floats on all four of its rows
(−0.013…+0.263 m) and both Tripo KOs float (+0.204 / +0.252 m); every Tripo KO row also lies on
its side (chest_ny −0.511…+0.019).

What the table establishes for the next attempt:

1. **The correction must be per facing, not per rig/state.** The same fighter/state differs by
   slot (Feedback KO: up_y −0.240 on p2 vs +0.936 on p1), because the procedural fall roll is
   signed by `facing_sign`. A single constant `R_cal` per rig/state cannot cover both slots.
2. **Head-away is inverted on p2 for every fighter**, while p1 is correct in every row: the
   roll takes the head toward the opponent on one side. Any solver must target head-away in
   *world* terms and therefore be keyed on `facing_sign` too.
3. **Chest normal is the hard column** (0.660–0.892 on some rows, −0.974…−0.511 on others): the
   roll solves the long axis but nothing yet rolls the body about it, which is what the
   vertex-cloud PCA's thinnest axis is for.
4. **Seating is a separate defect**: L!ckshot/Young Selecta KOs float 0.20–0.26 m while their
   knockdowns read +0.07…+0.10, so a single per-state `y_cal` (commit 3) is the right shape,
   measured with `R_cal` applied.

The played-vs-forced contract (1 cm / 3°) was **not** verified this pass: a single heavy strike
does not put a body down (the three-piece finisher does), so the harness's played path is
opt-in (`--played`) and unproven; one earlier KO sample showed forced −0.074 vs played +0.169
(14.5° apart), i.e. the two paths already disagree by more than the contract — measured *before*
any calibration existed, so it is a runtime difference to explain, not a calibration artifact.

Contact sheet: **not refreshed** in this pass (no still was captured; `qa/contact_sheet.png`
and its pre-existing untracked `.import` file are untouched).

Suites: roster **490 PASS / 0 FAIL**, live **454 / 0**, facing **310 / 0**, feel **440 / 0**.

## 2026-11-26 — PART C · Commit 8: the pack, measured, then slimmed

Branch `feature/3d-cel-shaded`, starting commit `6f21ee1` (HEAD == origin). Nothing here
touches gameplay: `BaseFighter.gd`, `FighterModel3D.gd`, the facing pin, the 5° contract,
frame data, hitboxes, 132 BPM, Crowd Hype and every test assertion are unchanged. The only
code-visible files are `godot/export_presets.cfg`, three `.import` files and the export
output.

### How it was measured

`docs/index.pck` was parsed directly (Godot 4.5 PCK v3: 24-byte header, `u64` at 0x20 is the
directory offset, then per entry `u32` path length, path, `u64` offset, `u64` size, 16-byte MD5,
`u32` flags). Entry sizes are summed per file, then mapped to source assets through each
`*.import` file's `dest_files`. The same parser is re-run after the changes, so every
before/after number below is the same measurement over the same 503/461 entries.

### Before — the 40 largest contributors (74,480,156 B pack / 74,426,746 B payload / 503 files)

| # | bytes | share | entry | what it is | action |
| --- | --- | --- | --- | --- | --- |
| 1 | 4,905,486 | 6.59% | `feedback_fitted_jacket_albedo.jpg` ctex | 4096² texture of an archived upload | **excluded** (no material, no code reference) |
| 2 | 4,235,099 | 5.69% | `beat_02.mp3` | music bed | kept (runtime scans `production/beats/`) |
| 3 | 2,796,268 | 3.76% | `jamaican_speaker_0.png` **s3tc** ctex | speaker atlas, desktop Chrome variant | kept (owner art + required variant) |
| 4 | 2,796,268 | 3.76% | `jamaican_speaker_0.png` **etc2** ctex | speaker atlas, ETC2/ASTC variant | kept (documented fallback, untested → not dropped) |
| 5 | 1,802,876 | 2.42% | `feedback_v2_albedo.png` ctex | Feedback's graded albedo (1024²) | kept |
| 6 | 1,802,876 | 2.42% | `feedback_rigged_0.png` ctex | upload's own texture, never sampled | **re-imported at 64 px** |
| 7 | 1,776,694 | 2.39% | `lickshot_placeholder_static.fbx` scn | archived static placeholder | **excluded** |
| 8 | 1,624,426 | 2.18% | `lickshot_rigged_0.png` ctex | upload's own texture | **re-imported at 64 px** |
| 9 | 1,624,426 | 2.18% | `lickshot_albedo.png` ctex | L!ckshot's graded albedo | kept |
| 10 | 1,445,267 | 1.94% | `beat_03.mp3` | music bed | kept |
| 11 | 1,422,282 | 1.91% | `likkle_moore_rigged_0.png` ctex | upload's own texture | **re-imported at 64 px** |
| 12 | 1,422,282 | 1.91% | `likkle_moore_albedo.png` ctex | Young Selecta's graded albedo | kept |
| 13 | 1,326,790 | 1.78% | `feedback_fighting_idle_rigged.fbx` scn | archived upload | **excluded** |
| 14 | 1,250,131 | 1.68% | `feedback_v2.fbx` scn | superseded upload | **excluded** |
| 15 | 1,205,618 | 1.62% | `sound_clash_sand_stage_1280x720.png` ctex | stage backdrop, 1280×720 = one screen | kept |
| 16 | 1,149,434 | 1.54% | `dj/Crowd Male Rallying_1.png` ctex | 1024² normal map of a 1.4 m crowd body | kept (referenced as `normal_texture`) |
| 17 | 1,149,434 | 1.54% | `crowd/Crowd Male Rallying_1.png` ctex | same, duplicate copy | kept |
| 18 | 1,149,434 | 1.54% | `crowd/Crowd Male Cheering_1.png` ctex | same | kept |
| 19 | 1,149,434 | 1.54% | `dj/Crowd Male Cheering_1.png` ctex | same, duplicate copy | kept |
| 20 | 1,149,434 | 1.54% | `crowd/Crowd Male Angry Gesture_1.png` ctex | same | kept |
| 21 | 1,127,288 | 1.51% | `likkle_moore.fbx` scn | unrigged source upload | **excluded** |
| 22 | 1,125,391 | 1.51% | `lickshot.fbx` scn | unrigged source upload | **excluded** |
| 23 | 1,054,762 | 1.42% | `feedback_rigged.fbx` scn | the Feedback body actually used | kept |
| 24 | 1,036,472 | 1.39% | `likkle_moore_rigged.fbx` scn | the Young Selecta body actually used | kept |
| 25 | 996,750 | 1.34% | `dj/Crowd Male Rallying_0.png` ctex | the crowd atlas (albedo) | kept |
| 26 | 996,750 | 1.34% | `crowd/Crowd Male Rallying_0.png` ctex | duplicate copy | kept |
| 27 | 996,750 | 1.34% | `crowd/Crowd Male Cheering_0.png` ctex | duplicate copy | kept |
| 28 | 996,750 | 1.34% | `dj/Crowd Male Cheering_0.png` ctex | duplicate copy | kept |
| 29 | 996,750 | 1.34% | `crowd/Crowd Male Angry Gesture_0.png` ctex | the crowd atlas | kept |
| 30 | 989,987 | 1.33% | `lickshot_rigged.fbx` scn | the L!ckshot body actually used | kept |
| 31 | 726,958 | 0.98% | `dj/Crowd Male Rallying_2.png` ctex | **no material references page 2** | **excluded** |
| 32 | 726,958 | 0.98% | `crowd/Crowd Male Rallying_2.png` ctex | unreferenced | **excluded** |
| 33 | 726,958 | 0.98% | `crowd/Crowd Male Cheering_2.png` ctex | unreferenced | **excluded** |
| 34 | 726,958 | 0.98% | `dj/Crowd Male Cheering_2.png` ctex | unreferenced | **excluded** |
| 35 | 726,958 | 0.98% | `crowd/Crowd Male Angry Gesture_2.png` ctex | unreferenced | **excluded** |
| 36 | 598,222 | 0.80% | `Crowd female Hip Hop Dancing.fbx` scn | crowd rig actually used | kept |
| 37 | 511,446 | 0.69% | `Crowd female Snake Hip Hop Dance_4.png` ctex | hair albedo | kept |
| 38 | 511,446 | 0.69% | `Crowd female Hip Hop Dancing_4.png` ctex | hair albedo, duplicate copy | kept |
| 39 | 492,902 | 0.66% | `Crowd female Dancing Twerk.fbx` scn | crowd rig actually used | kept |
| 40 | 458,426 | 0.62% | `Crowd female Snake Hip Hop Dance_1.png` ctex | body normal map | kept |

Totals before: **74,480,156 B** pack (71.03 MiB), 74,426,746 B payload, 74,480,156 → gzip −9
**70,251,709 B**; `docs/index.wasm` 38,057,390 B → gzip −9 **9,256,790 B** (first-load
transfer before: 79.5 MB gzipped).

Both VRAM variants do ship — but only for the one texture imported as VRAM-compressed
(`jamaican_speaker_0.png`: `.s3tc.ctex` + `.etc2.ctex`). Every other texture is Lossless, so
there is no second variant to drop anywhere else.

### What changed (root causes, not tolerances)

1. **Archived uploads were never excluded.** `export_filter="all_resources"` ships every file
   in the project, so six uploads that no code path can select were in the build:
   `feedback_fitted_jacket_albedo.jpg` (4096², 1.8 MB source / 4.9 MB ctex),
   `feedback_v2.fbx`, `feedback_fighting_idle_rigged.fbx`, `lickshot.fbx`,
   `lickshot_placeholder_static.fbx` and `likkle_moore.fbx` (the unrigged originals;
   `FighterModel3D.MODEL_SOURCES` names only the three `*_rigged.fbx`). They are now in
   `exclude_filter` and stay in git. → −11,512,780 B.
2. **Two dead texture pages per crowd body.** Probing every shipped crowd/DJ material
   (`albedo_texture`, `normal_texture`, `roughness_texture`, `metallic_texture`,
   `emission_texture`, `ao_texture`) shows each model uses only page `_0` (atlas) and, for the
   males, `_1` (normal). Pages `_2`/`_3` are referenced by nothing — they shipped only because
   the preset exports all resources. 13 files excluded. `_0` is deliberately **not** excluded:
   `CharacterModelSlots` builds the delivered atlas as `<model>_0.png` by path, even when the
   imported material has no albedo (all four female bodies). → −3,867,000 B (ctex).
3. **The uploaded body texture was drawn from a copy that is thrown away.** Each rigged FBX
   material carries the upload's own `*_rigged_0.png`; `FighterModel3D._apply_materials()`
   replaces every surface with the cel `ShaderMaterial` built from the graded `*_albedo.png`,
   so the upload texture is never sampled. It is still a hard external reference inside the
   imported `.scn`, so it cannot be excluded (that would leave a broken ext_resource). It is
   re-imported at 64 px instead (`process/size_limit=64`) → −4,834,000 B.
4. `tools/*` (the nine headless harnesses, 183,504 B of `.gdc`) and `qa/*` (the contact sheet,
   332,824 B) are development-only and now excluded. `qa/contact_sheet.png` itself stays in git.

### After

| | before | after | delta |
| --- | --- | --- | --- |
| `docs/index.pck` | 74,480,156 B (71.03 MiB) | **53,811,184 B (51.32 MiB)** | −20,668,972 B (−27.8%) |
| files in pack | 503 | 461 | −42 |
| `index.pck` gzip −9 (transfer) | 70,251,709 B | **49,741,273 B** | −20,510,436 B |
| `docs/index.wasm` | 38,057,390 B | 38,057,390 B | 0 (engine binary, unchanged) |
| `index.wasm` gzip −9 | 9,256,790 B | 9,256,790 B | 0 |
| first-load transfer (both, gzip) | 79,508,499 B | **58,998,063 B** | −20,510,436 B |

Composition after (payload 53,762,499 B): ctex 38,745,740 (72.1%) · scn 7,957,811 (14.8%) ·
mp3 6,054,777 (11.3%) · gdc 370,487 · fonts 355,053 · sample 178,867 · everything else <75 KB.

### Documented budget (pack growth, stated so it is not rediscovered later)

- Today's ceiling: **55 MB** for `index.pck`; the build sits at 51.3 MiB (53.8 MB), i.e. ~1.2 MB
  under it.
- Reserved outside that figure: **4 undelivered props at ≈3 MB each (12 MB)** — `rasta_speaker`,
  `dj_booth`, `wireless_mic`, `mic_stand` (`PropLoader` scans for exactly these; all four are
  still absent and warn at runtime) — and **4 sprite sheets at ≈1 MB each (4 MB)**. A build
  carrying all eight would land near **69.8 MB** unless each prop is slimmed at delivery
  (the delivered `jamaican_speaker.glb` is 3.3 MB source / 5.6 MB of packed VRAM variants —
  that is the shape of the problem).
- Whoever adds those files should re-run this measurement, not assume the 55 MB figure holds.

### Considered and deliberately not done

- **WAV → Ogg Vorbis**: the only WAV is `assets/audio/dev/click_132bpm.wav` (882 KB source,
  178,867 B packed as a compressed `.sample`). There is no Ogg encoder in this environment
  (`ffmpeg` is not installed) and the saving would be ≈0.1 MB of 53.8 MB, so the beat-click
  asset the harness plays was left byte-identical rather than converted by hand.
- **Mesh compression**: Godot 4.5's scene importer exposes no mesh-compression option
  (`meshes/force_disable_compression` is already `false`). Measured on a copy of
  `feedback_rigged.fbx`: `meshes/light_baking=0` −0%, `meshes/create_shadow_meshes=false` −0%,
  `meshes/ensure_tangents=false` −0%, `animation/import=false` −0%. The only lever with any
  effect was `meshes/generate_lods=false` (−12.2%, 1,054,751 → 926,449 B), which was **not**
  taken: dropping LODs costs the 22-body crowd draw cost on the 4 GB Chromebook, i.e. it would
  trade a size win for a runtime regression.
- **VRAM compression or lossy re-encode of the delivered art** (fighters, crowd, 512 sprite
  frames, stage): the brief's rule is imperceptible-or-nothing; block/lossy artefacts on the
  character skin and on sprite alpha edges are exactly what that rule forbids, and none of
  those textures exceeds 1K today. Nothing was downscaled except the three never-drawn
  `*_rigged_0.png` pages that nothing samples.
- **Dropping the S3TC or ETC2/ASTC variant** of the speaker atlas: Godot's fallback for an
  unsupported format is not something this project has tested on a device, so both stay
  (5.59 MB combined — the single largest art line item).

### Visual risk list (what could look different, ranked)

1. **Nothing that is drawn changed.** The 19 excluded files are unreferenced; the three shrunken
   pages are never sampled; no material, shader, mesh, sprite or audio asset was re-encoded.
   The only player-visible change is that build size/time moved.
2. The residual risk is a *dependency I did not find*: a code path that loads one of the 13
   excluded `_2`/`_3` crowd pages or one of the six archived uploads by string. Mitigation:
   the exported pack was booted headlessly straight from `docs/index.pck`
   (`godot --headless --main-pack docs/index.pck res://scenes/TestArena.tscn`), which built the
   arena, both DJ rigs and the whole crowd with **no missing-resource error**; the log's own
   `[albedo]` lines list `_0.png` for every body.
3. **Not visually verified:** nothing was rendered this pass — there is no Xvfb, GPU or browser
   in this environment, so no still, no contact-sheet refresh and no pixel comparison exists.
   `qa/contact_sheet.png` still describes the PART B build.

### Tests and checks actually run (Godot 4.5.stable.official.876b29033, headless, Linux)

- Before the changes: roster **490 PASS / 0 FAIL**, live **454 / 0**, facing **310 / 0**, feel
  **440 / 0**. After the texture re-import: identical, **490 / 454 / 310 / 440, 0 FAIL**.
- Web export (`--export-release "Web" ../docs/index.html`): exit 0, no export errors, no
  missing-resource lines. First attempt included a temporary `_packtest.fbx` probe file I had
  left in `assets/models/`; it was deleted and the export re-run, so the committed pack has
  neither the probe nor its 1.8 MB texture.
- Pack booted from the exported bundle as described above (exit 0).
- **No test assertion was changed, added, weakened or skipped in this commit.**

## 2026-11-26 — PART C · Commit 9: deploys from Actions, not from committed blobs

**Not tested from here.** This environment has no network path to GitHub's Actions runners and
no browser, so the workflow is written, reviewed line by line and left unrun; nothing below
claims a green run.

`.github/workflows/deploy-web.yml` — `workflow_dispatch` + every push to
`feature/3d-cel-shaded`:

- `actions/checkout@v4`, then `actions/cache@v4` keyed on the pinned engine version, then an
  install step that downloads the official release assets
  `Godot_v4.5-stable_linux.x86_64.zip` and `Godot_v4.5-stable_export_templates.tpz` from
  `github.com/godotengine/godot/releases/download/4.5-stable/`, unzips the `.tpz` (a renamed
  zip of `templates/<platform>.zip`), and links it to
  `~/.local/share/godot/export_templates/4.5.stable` — the path the engine looks in, and the
  same layout this checkout uses locally. It then **verifies the download**: `--version` must
  report `4.5.stable.official.*` and `templates/web_nothreads_release.zip` must exist, or the
  job fails with `::error::`.
- `godot --headless --path godot --import`, then
  `godot --headless --path godot --export-release "Web" "$RUNNER_TEMP/web/index.html"`, then
  asserts `index.html`, `index.js`, `index.pck` and `index.wasm` all exist and are non-empty.
  The export goes to the runner's temp dir, **never into the checkout**, so a workflow run
  cannot dirty or commit a build.
- `actions/configure-pages@v5` → `actions/upload-pages-artifact@v3` → `actions/deploy-pages@v4`
  in a `github-pages` environment job. Permissions are exactly `contents: read`,
  `pages: write`, `id-token: write`; `concurrency: pages` with `cancel-in-progress: false` so a
  publish is never interrupted.

**Cross-origin isolation.** The preset has `variant/thread_support=false`, i.e. Godot's
single-threaded Web export (the default since 4.3). Godot's *Exporting for the Web* page states
that only a thread-enabled export "requires the use of cross-origin isolation headers", and
that the single-threaded export exists precisely to avoid `SharedArrayBuffer`/COOP/COEP. So the
build is expected to run on GitHub Pages, which cannot set those headers. What was verified
here: the preset value, and that this export produced `web_nothreads_release.zip`-based output
with no worker script in `docs/`. What was **not** verified: the deployed site itself.

**Owner steps (once):** GitHub → Settings → Pages → *Build and deployment* → Source:
**GitHub Actions**. Then Actions → *Deploy Web build* → *Run workflow* (or just push to
`feature/3d-cel-shaded`). Verify: the run's `build` job lists the four output files with sizes;
the `deploy` job prints the Pages URL; open it and check the title screen loads and a match
starts. Until that is confirmed, the branch still serves the committed `docs/` build — nothing
about the current Pages setup was removed or changed.

**Switching back:** Settings → Pages → Source: *Deploy from a branch* → `feature/3d-cel-shaded`
/ `/docs`. The committed `docs/` build stays in the repo for exactly that.

**Then (and only then) stop committing builds.** `.gitignore` now carries the two rules,
commented out, with the `git rm --cached docs/index.pck docs/index.wasm` step spelled out next
to them: a `.gitignore` line cannot untrack a file that is already committed. No history was
rewritten and no blob was removed.

**Repository size, reported for the owner's decision (not changed here):**

- `git count-objects -vH`: `count: 2768`, `size: 1.24 GiB`, `in-pack: 1043`,
  `size-pack: 294.87 MiB`, `packs: 6`, `prune-packable: 74`, `garbage: 0`.
- Working tree 870 MB, of which `godot/assets/models` 110 MB, `godot/assets/sprites` 25 MB,
  `docs/` 88 MB (the export: 53.8 MB pck + 38.1 MB wasm + 0.3 MB js).
- Every export ever committed is still in history. Pruning those blobs needs a history rewrite
  (`git filter-repo`/BFG) plus a force-push: **not done, and not something to do casually** —
  it would invalidate every existing clone. Decide after the Actions deploy is proven, and
  back up the repository first.

## 2026-11-26 — PART C · Commit 10: final verification of this pass

- Four suites, after the last change to the project (identical counts to the PART A3 baseline,
  0 FAIL): roster **490 PASS**, live **454 checks**, facing **310**, feel **440**. No new test
  file was added in commits 8–10; the "new tests" of this pass are the four suites as they
  already stood, plus the pack-boot check described above.
- One Web export, `docs/index.pck` **53,811,184 B** (−20,668,972 B from 74,480,156 B, −27.8%),
  `docs/index.wasm` 38,057,390 B (unchanged), `docs/index.js` 305,185 B.
- `sha256`: recorded in the commit report; `git count-objects -vH` and the sizes above are the
  numbers the owner needs for the history decision.
- `/tmp` scratch files from this pass deleted; `df -h .` recorded in the commit report.
- Not visually verified this pass (no GPU/Xvfb/browser): the pack slimming's only visual claim
  is "nothing drawn changed", evidenced by the reference probe and the pack boot, not by pixels.
  The F6 look toggle and F7 quality cycle documented above are still settings-and-materials
  verified only; `scripts/ai/AIProfile.gd` knobs are unchanged in this pass.

## 2026-11-26 — PART D: pre-pooled comic callouts on the VFX layer

**What shipped.** `godot/scripts/stages/ComicCallout2D.gd` (new, `class_name ComicCallout2D`)
puts twelve comic-book SFX strings on the existing `VFX` CanvasLayer, beside `ArcadeVFX2D`'s
hit sparks and `NoteTrail`s. They are **SFX text, not Patois dictionary entries**: they do not
touch `TestArena.CALLOUTS`, `CALLOUT_GLOSSES`, `PATWA_COLLECTION`, the HUD subtitle pill or
the 31-entry collection. `TestArena` creates the layer in `_setup_arcade_vfx()` (in `_ready`),
wires four read-only event hooks and adds F8; nothing in combat, frame data, hitstop, input or
Crowd Hype reads back out of it.

**The twelve strings, exactly (no others).** The table lives in `ComicCallout2D.PHRASES`:

| Category | Colour | Strings |
| --- | --- | --- |
| `light` | white | `PLIM!`, `BAP!` |
| `whiff` | green | `BOOPS!`, `ZOOPS!`, `SWOOPS!` |
| `medium` | gold | `BLAPS!`, `BIM!` |
| `heavy` / counter | red | `BRAGADAPS!`, `PLAX!`, `BUDUM!` |
| `beat` (132 BPM on-beat heavy / hype surge) | bright gold | `BRRRRAP!`, `PYAW! PYAW!` |

**Strength classification is read from shipped data, never invented.** A contact is chosen in
this order: `counter` flag → `heavy`; `on_beat` and the move id is in
`BaseFighter.HEAVY_ATTACK_IDS` (the same list the bass shockwave uses) → `beat`; otherwise the
move's own `attacks[].damage` decides — `<= 8` light (the jabs: 7–8), `<= 14` medium
(L!ckshot's 10-damage box, his 14 tump, L!kkle Moore's 11–12), `15+` heavy (Feedback's 15 box
and every 18-damage upper box). `[TODO]` the thresholds are the shipped numbers, not a new
balance decision; if a move's damage is retuned, its callout tier follows it.

**Hooks reused (read-only).**

- `BaseFighter.strike_resolved` → contact callouts. `blocked` and `parried` contacts do not
  shout: the guard has its own knock, and a static parry already owns a sprite and a Patois
  line. `TestArena._on_strike_resolved` notes the contact first, so a blocked/parried strike
  can never also be reported as a whiff.
- `BaseFighter.attack_became_active` + `state_changed` → **whiff**: an ACTIVE window that ends
  into `ATTACK_RECOVERY` with no contact. Leaving ACTIVE into HITSTUN/KNOCKDOWN/KO is an
  interruption, not a whiff. A projectile move is never a whiff (its wave is the contact).
- `BaseFighter.hype_surge_started` → the `beat` callout. A second listener is bound per fighter
  (`_on_comic_hype_surge`) so the per-fighter cap knows whose surge it is; the existing
  `_on_hype_surge` handler and its signature are untouched.
- **Skipped, and why** (no gameplay was modified to create an event):
  - **Clash / static parry**: already owns the `clash_callout` arcade sprite and the
    `WHOLE-AWN-DEH!` parry line; the twelve-string table allocates no clash phrase, and adding
    one would break "no others".
  - **K.O.**: already owns the `ko_callout` arcade sprite, the HUD K.O. banner and the
    knockdown `TEK WEH HIM MIC!` line.
  - **Slip / dodge**: this build emits no slip or dodge event for a fighter, so that half of
    the whiff category is unused. `BOOPS!`/`ZOOPS!`/`SWOOPS!` rotate on whiffs only.
  - **Blocked contacts**: see above — a guarded hit knocks, it does not shout.

**Pool and cost.** Six `Label`s, one font (`assets/fonts/Bungee-Regular.ttf`, the existing bold
HUD face), one palette, built once in `_ready()`. Every phrase is assigned to a hidden label
once at startup and its measured box cached, so the first on-screen use pays no shaping cost
(iPhone Safari / Chromebook). A trigger picks a free label, assigns a preallocated string,
places it and starts its clock; `_process` does scalar transform/modulate math only. The pool
is exhausted → the callout is skipped, never allocated. Outlines are `max(4, 0.20 × font px)`
in dark ink, so they scale with the viewport and stay legible on Afternoon, Sunset and Night.
Missing glyphs are checked with `Font.has_char` for every character of every phrase; an unsafe
phrase is logged once and skipped, never drawn as tofu (all twelve are safe in Bungee).

**Caps (all exported-var-free constants, deterministic, no gameplay RNG).**

- ≥ 120 ms between callouts **per fighter** (`MIN_INTERVAL_MS`).
- ≤ 2 simultaneous callouts of one category (`MAX_PER_CATEGORY`).
- Deterministic round-robin per category, so a phrase never repeats back-to-back.
- With one label left, the slot is reserved for heavy/beat: a light or whiff callout yields.
- Tilt is a fixed ±8…14° cycle by trigger order (`TILTS`), never random.

**Animation and placement.** Pop 0 → 1.25 → 1.0 over 0.16 s, then a 0.45 s fade; heavy
callouts draw at 52 px instead of 40 px and live 0.82 s instead of 0.62 s. Placement projects
the impact world point through the live `Camera3D` (the same `Arena3D.world_point_of` →
`unproject_position` path the hit spark uses), offsets it 46 px up and 54 px toward the
fighter's own side of the frame, then clamps the rotated box (at the 1.25 pop peak and the
widest 14° tilt) inside the safe play rectangle with a 0.5 px inset. The safe rectangle is
x 24…1256, y 132…620 in 1280×720 units, scaled by viewport height: below the health/hype bars
and the debug chip, above the subtitle pill and key strip. The clamp has one implementation
(`_centre_for`) shared by the callout and the audits.

**Options, through the existing debug path (no new menu).** Exported vars `callout_enabled`
(default `true`), `callout_scale` (default `1.0`), `reduced_motion` (default `false`: no pop,
no tilt, fade only). F8 toggles `callout_enabled` with a toast, and the persistent debug chip
now carries `CALLOUTS ON/OFF · F8` next to `LOOK · F6` and `QUALITY · F7`.

**Tests (counts only went up; 0 FAIL on all four).**

- Roster **490 PASS**, live **493 checks** (baseline 454, +39), facing **310** (unchanged),
  feel **444** (baseline 440, +4).
- `live_match_check.gd` adds 30 callout checks: the layer and the untouched sprite layer; six
  labels; mouse-ignore, font identity, outline and start-hidden on every label; the exact
  twelve-string table and its distinctness; glyph coverage measured with `has_char`; one
  trigger per category (light, medium, heavy, counter, on-beat, hype, whiff); round-robin with
  no repeat; the 120 ms cap; the two-per-category cap; pool exhaustion with node count
  unchanged; last-slot priority; lifetimes ending hidden and reusable; both toggles; scale;
  and two end-to-end presses (a real jab landing through `strike_resolved`, and a real jab
  ending ACTIVE untouched through `state_changed`). It also adds 9 placement checks: every
  phrase, at both impact points and three off-stage points, through the live lens at the
  stacked accent + lean + punch maximum for all 9 pairings.
- `animation_feel_audit.gd` adds 4 checks: the 31-entry collection is still 31 entries and
  byte-for-byte unchanged (canonical hash `883141ae…386ce6` over `CALLOUTS`,
  `CALLOUT_GLOSSES` and `PATWA_COLLECTION`); 200 callout triggers in one burst create no node,
  object or resource (objects 2805 → 2805, nodes 499, resources 353); 600 frames of live
  callouts add no scene node or resource (159 fired). The object count is asserted on the
  burst rather than the frame loop because the arena itself lazily allocates ~6–10 objects in
  its first 600 idle frames; the burst isolates the callout layer exactly.
- `BaseFighter.gd` and `FighterRoster.gd` are still byte-identical to their baked hashes, so
  `ANIM_OFFSET`, frame data, hitboxes, 132 BPM, Crowd Hype rules and the 31 Patois entries are
  untouched. Facing, frustum, camera clearance and combat suites pass unchanged.

**Delivery.** `AGENTS.md` does **not** yet record a confirmed GitHub Actions Pages run (the
owner still has to switch Pages → Source to GitHub Actions and run *Deploy Web build*), so per
the brief this pass exported Web **once** with Godot 4.5-stable headless:
`docs/index.pck` **53,826,476 B** — **+15,292 B** over the PART C export (53,811,184) and
**−20,653,680 B (−27.7%)** from the original 74,480,156 B. `docs/index.wasm` 38,057,390 B
(unchanged), `docs/index.js` 305,185 B, `docs/index.html` 5,449 B.
`sha256` — pck `cad4d591e868c42d2b8c745d1e9e17e12e9c556ab7950a09cec7b41aa11a60a4`, wasm
`1cee4c470d1fea06f7f3fbd22a563ffd0f1a55b54596b33cb9b695021ae476b0`, js
`8a7c7d57f7da69bb71da9de302480b87e4c7ecb467ce643665b4a288683cd18f`, html
`dc9222ed88c2f4214014359d1c912ae20ef4895cf224c08e075133f4eef6f0ef`. Each committed export
adds ~92 MB (pck + wasm) to git history; this is the last one this pass ran.
The exported pack boots headless (`--main-pack docs/index.pck res://scenes/TestArena.tscn
--quit-after 400`, exit 0, **0 script errors**, crowd and DJ built), with only the pre-existing
warnings for the three undelivered props.

**Not visually verified (no GPU, no Xvfb, no browser in this environment).** Nothing here was
seen rendered: the pop/tilt/fade curves, the 1.25 overshoot, the 52 px heavy size, the dark
outline's thickness against each of the three lighting presets, gold/green/red/white legibility
over the crowd and the speaker stack, the 46/54 px offset clearing the hit flash, the clamp at
the real camera extremes, the F8 toggle and chip in a live window, and the absence of a
shaping hitch on iPhone Safari or a Chromebook. The audits are geometric and structural
(projection math, safe-rect containment, fonts and glyphs, pool and allocation counts), not
pixel evidence. `qa/contact_sheet.png` was not refreshed.

## PART E (2026-11-26) — ten more comic callouts: block/parry, and the knockdown half of heavy

**What shipped.** `godot/scripts/stages/ComicCallout2D.gd` now holds **22** SFX strings, exactly
these, nothing else added:

| Category | Strings (verbatim) |
| --- | --- |
| `light` | `PLIM!` `BAP!` `BAP-BAP!` |
| `whiff` (whiff / slip / dodge) | `BOOPS!` `ZOOPS!` `SWOOPS!` `WIISH!` |
| `block` (blocked / parried contact) | `CHOOPS!` `CHO!` `PLUCK!` |
| `medium` | `BLAPS!` `BIM!` `AIEE!` |
| `heavy` — plain half | `BRAGADAPS!` `PLAX!` `BUDUM!` |
| `heavy` — downing half | `BLAM!` `BOGOF!` `BUGUYAGA!` `HUSH!` |
| `beat` (132 BPM / Crowd Hype) | `BRRRRAP!` `PYAW! PYAW!` |

The original twelve keep their categories unchanged; the ten new strings above are the whole
delta. They are still SFX text, never Patois dictionary entries: no string appears in
`TestArena.CALLOUTS` or `PATWA_COLLECTION`, and the 31-entry collection is still 31 entries.

**Block/parry wiring — and the one trigger that stayed skipped.** The build's only read-only
block event is the existing `BaseFighter.strike_resolved` result, which carries
`result["blocked"]`; `result["parried"]` marks the Record Static Parry. `register_strike()` now
routes a blocked contact to `&"block"` and returns before that for `parried`, because the parry
instant already owns the `clash_callout` arcade sprite (4×4 sheet) and the Patois parry line
(`BIG TUNE!` / `WHOLE-AWN-DEH!` …) — a second burst of text on the same frame would double up.
**Skipped triggers, logged here:** the clash / Record Static Parry (owns the clash sprite and the
parry subtitle), the K.O. (owns the `ko_callout` sprite, the banner and the knockdown line), and
slip/dodge (this build has no slip or dodge event to read at all). No gameplay, hitbox, frame
data or signal was touched to create one.

**Heavy splits into two rotations, one category.** `PHRASES[&"heavy"]` holds all seven strings in
order; the first `HEAVY_PLAIN_COUNT` (3) answer an ordinary heavy or counter hit, the last four
answer a heavy hit that **downs** its target. "Downs" is read from the existing
`strike_resolved` result (`result["ko"]`) and the target's own state (`KNOCKDOWN` / `KO`) after
resolution — never from a new field. The split only chooses which half the round-robin advances;
the caps, the pool, the priority and the heavy lifetime are still the category's. Each half keeps
its own cursor, so there is still no immediate repeat inside either half.

**Unchanged by design.** Six-label pool created in `_ready()` (no node is ever added at runtime,
still 6 labels for 22 phrases); 120 ms per-fighter interval; two per category at once; the last
free label reserved for heavy / on-beat / hype; deterministic round-robin (no gameplay RNG);
`callout_enabled`, `callout_scale`, `reduced_motion` and the F8 / debug-chip path; the safe
rectangle clamp (pop peak 1.25, max tilt 14°, 0.5 px inset); startup pre-shaping of every phrase
(all 22), with `font.has_char` coverage checked per character — including the hyphen in
`BAP-BAP!` — and a phrase with a missing glyph skipped with a warning instead of drawing tofu.

**Tests (counts only went up; 0 FAIL on all four).**

- Roster **490 PASS**, live **500 checks** (baseline 493, +7), facing **310** (unchanged), feel
  **444** (unchanged).
- `live_match_check.gd` now asserts the exact 22-string table category by category and that all
  twenty-two are distinct; glyph coverage across all 22 strings; that no comic string is in
  `CALLOUTS` or `PATWA_COLLECTION` and the collection is still 31; a guarded contact through
  `register_strike` taking the `block` category; a parried contact being skipped; an `ignored`
  strike being skipped; the plain-heavy half and the knockdown half each drawing only from their
  own four/three strings; the three-phrase light round-robin with no back-to-back repeat. The
  existing placement check (every phrase, both impact points plus three off-stage points, at the
  stacked accent + lean + punch maximum for all nine pairings) now covers all 22 strings.
- `animation_feel_audit.gd` drives every category — light, whiff, block, medium-or-heavy,
  knockdown-heavy, on-beat — through the 200-trigger burst (no node, object or resource created)
  and through the 600-frame live loop (no scene node or resource added). The 31-entry Patois
  canonical hash check is unchanged and passes.

**What was not verified.** No GPU, no Xvfb and no browser here, so nothing was seen rendered: the
three new gold/green/red/white mixes, `PLUCK!` vs `CHOOPS!` legibility over the crowd, the
`BUGUYAGA!` box inside the safe rectangle at the real camera extremes in a live window, and the
block callout's read against the existing `BIM!`/`BLAPS!` rhythm. The audits are geometric and
structural, not pixel evidence.

## Signature Ultimate: SPEAKER BOX! (design note only, not built, not approved for implementation until the owner says so)

The owner's concept, recorded verbatim in intent and **not implemented in any file of this
repository**. Nothing below is wired, exported, tested or visible in a build; the only change in
this milestone is this document.

**The concept.** A full-Hype / round-winning K.O. finisher called **SPEAKER BOX!**:

1. **Cinematic K.O. camera punch-in** — the lens drives into the contact and the downed body
   instead of holding the normal yard framing.
2. **`jamaican_speaker.glb` blowout** — the delivered tower's cones blow out and the cabinet
   rattles, as a real object in the yard rather than a screen effect.
3. **2D dub-bass shockwave** — a `bass_shockwave` burst on the existing `ArcadeVFX2D` layer
   plus one comic callout (`BRAGADAPS!` or `BLAM!` from the 22-string table).
4. **22-rig crowd eruption** — the whole crowd bank erupts, not a single reaction row.

**Hard constraints carried into the next feature pass.** These are the rules that already bind
every presentation change in this project; the finisher does not get an exemption.

- **Visual-only and read-only with respect to combat.** No change to `BaseFighter.gd`, to frame
  data, hitboxes, hitstop or the Crowd Hype rules. The trigger may READ the 100 % hype surge,
  the K.O. and the round result; it may not write a state, extend a freeze, add damage or award
  hype. 132 BPM and the Patois dictionary stay untouched.
- **The camera punch-in must stay inside the existing audits.** The frustum / backdrop-corner
  check, the `camera_obstacles()` clearance check against all 22 crowd rigs, the barrier, the
  prop slots and the booth, the speaker-tower ray check, and the fighter framing margin all run
  at the stacked accent + lean + punch maximum in `live_match_check`. A finisher punch-in is a
  new maximum, so it needs its own pinned case in that same stacked sweep, not a bypass.
- **The speaker blowout needs its own, larger clamp and its own tests.** The shipped beat pulse
  (`Arena3D.pulse_speakers`) is capped at **1.5 %**; a blowout is far beyond that, so it cannot
  reuse the cap. It needs a separate ceiling, a per-frame change limit so the cabinet cannot
  pop, a restore path to exactly the authored scale, and a proof that the tower's AABB used by
  the camera clearance check is measured at its authored scale (or that the camera check uses
  the inflated one).
- **The 2D shockwave needs the owner's art.** `bass_shockwave_sheet.png` is referenced by
  `ArcadeVFX2D.KINDS` but is **not delivered**; the layer draws nothing until that sheet exists
  on disk. The finisher must not draw programmer art, a primitive mesh or a stand-in. If the
  sheet is still missing, the beat still lands and the 2D stage is skipped (the same rule the
  four arcade sheets already follow).
- **Performance budget.** Chromebook and iPhone Safari are the delivery targets. The budget is
  the existing one: preallocated nodes only, no per-frame allocation, no new material instance
  per frame, one sheet's worth of sprites, and the crowd era already capped by the 22 rigs.
  A full-screen shockwave plus a punch-in on a software rasteriser is not evidence of GPU cost.
- **Reduced motion.** `ComicCallout2D.reduced_motion` already removes the pop and the tilt; the
  finisher's camera punch-in and cabinet rattle must consult the same flag (and the existing
  camera-pressure path) and degrade to a static hold rather than a moving camera.

**Open questions for the owner — do not guess these.**

1. Which exact Crowd Hype threshold triggers it: at 100 % (the surge), on the round-winning K.O.
   only, or on any K.O. while hype is at 100 %? Is it once per match or once per round?
2. Does the punch-in own the camera for the whole K.O. announcement (~1.2 s), or only for the
   impact frame before the existing announcement framing resumes?
3. `BRAGADAPS!` or `BLAM!` — one fixed line, or a deterministic two-line sequence? It must not
   collide with the shipped `ko_callout` sprite, the K.O. banner or the Patois K.O. subtitle.
4. Is `bass_shockwave_sheet.png` coming, and at what frame count/size? Until it lands, the 2D
   stage of the finisher has nothing to draw.
5. Which of the five PropLoader slots (if any) the speaker blowout is allowed to move, given
   the brief that all five slots stay untouched.
6. Reduced-motion behaviour: static hold, no camera move at all, or the callout only?

## PART F (2026-11-26) — A3 knockdowns: the sampler root cause, the 12-cell table, and what did not ship

**What shipped.** One root-cause fix and one measurement tool. The orientation and seating
commits (the brief's commits 4 and 5) are **not shipped**, because not one of the twelve cells
passes; the numbers and the reason are below, per the brief's ship rule.

### Root cause: every skin bind in this project is a NAMED bind

`Skin.get_bind_bone(slot)` returns **-1** for every slot of every delivered body — 52/52 on
Feedback, 65/65 on L!ckshot and Young Selecta. Each bind is a named bind, and
`DrawnBounds.gd` used `get_bind_bone()` directly, so every unresolved slot fell back to
`Transform3D.IDENTITY`. On Feedback that collapsed the whole drawn body into a **1.0 cm blob at
the origin** (measured drawn box `0.007 × 0.010 × 0.002 m`, against a rest bone span of
**1.542 m**), while the audits happily measured it. Every knockdown number in PART A and PART A2
— including the "0.45–0.51 m hover" and the "0.070 m" Feedback seat — was that blob, not a body.

The fix, in `godot/scripts/DrawnBounds.gd`:

- `slot_bone()` resolves a named bind through `skeleton.find_bone(get_bind_name(slot))`, and
  keeps `get_bind_bone()` when it is a real index.
- The convention (`bind slots` vs `bone indices`) is now decided by the one measurement that
  cannot be ambiguous: **the drawn REST height must match the skeleton's own rest bone span**.
  The old rule ("drawn sole nearest the lower foot bone") was satisfied by the collapsed blob
  sitting on y 0, which is how it stayed hidden for two passes.
- `cloud()`, `rest_lowest_y()` and `bind_convention()` were added so the runtime and every audit
  share one sampler.

With it, the drawn bodies measure as bodies: Feedback `0.49 × 1.53 × 0.83 m` standing at
`y +0.002`, L!ckshot `0.67 × 1.38 × 0.87 m`, Young Selecta inside the same band.

`godot/scripts/fighters/FighterModel3D.gd` now measures its foot-pin sole through
`DrawnBounds.rest_lowest_y(self)` and reports `DrawnBounds.bind_convention(self)`; the old
private `_skinned_floor()` sampler (first mesh only, no overlay guard) is **deleted**, so the
runtime and the audits can no longer disagree about where the boot is.

`godot/tools/knockdown_table.gd` is rewritten: it prints each of the twelve cells as it lands,
states the acceptance explicitly (`|up_y| <= 0.30`, `chest_ny >= 0.70`, head away from the
opponent, lowest drawn vertex at `+0.015 ± 0.02 m`), and has a `-- --played` mode that drives a
real match and prints forced-vs-played `d_up`/`d_low`/`d_deg` against the 1 cm / 3° agreement
contract.

### The twelve cells, measured on this build (`--headless`, forced path)

| rig | slot | state | up_y | chest_ny | head away | low drawn | verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| feedback | p1 | KNOCKDOWN | −0.093 | −0.975 | yes | +0.091 | FAIL |
| feedback | p1 | KO | +0.941 | −0.369 | yes | +0.095 | FAIL |
| feedback | p2 | KNOCKDOWN | +0.342 | +0.889 | no | +0.014 | FAIL |
| feedback | p2 | KO | −0.181 | +0.722 | no | +0.063 | FAIL |
| lickshot | p1 | KNOCKDOWN | −0.604 | +0.713 | yes | +0.081 | FAIL |
| lickshot | p1 | KO | −0.991 | +0.020 | yes | +0.277 | FAIL |
| lickshot | p2 | KNOCKDOWN | −0.591 | +0.747 | no | +0.057 | FAIL |
| lickshot | p2 | KO | −0.993 | +0.015 | no | +0.259 | FAIL |
| young_selecta | p1 | KNOCKDOWN | +0.256 | +0.849 | yes | −0.017 | FAIL |
| young_selecta | p1 | KO | +0.830 | −0.536 | yes | +0.252 | FAIL |
| young_selecta | p2 | KNOCKDOWN | +0.119 | +0.901 | no | −0.040 | FAIL |
| young_selecta | p2 | KO | +0.832 | −0.402 | no | +0.260 | FAIL |

**0 of 12 pass.** The shipped runtime is unchanged in this milestone: the fall is still the
procedural `_pivot.rotation.z` roll plus each rig's own take, and the downed seat is still the
bone-clearance lift. What changed is that the numbers now describe a real body.

### Why commits 4 and 5 were built, measured and not shipped

The attempt followed the brief exactly: at load, per rig × state × facing sign, drive the rig to
the settled pose (same 85° roll, facing calibration applied, clip seeked), sample the drawn
vertex cloud through `DrawnBounds`, take its principal axes (power iteration + deflation), sign
the long axis with the Head bone's position, roll it so the `Spine2` chest normal the acceptance
measures points up, and solve one constant world-space rotation plus one constant seat; then
blend `slerp(identity, correction, fall_progress)` on the `VisualPivot` only, after the facing
yaw and the fall roll, with the seat rate-limited to 2 cm a frame. It was measured, then
reverted.

It cannot satisfy the twelve cells, for three measured reasons:

1. **A knockdown has no settled pose to calibrate.** `BaseFighter` returns the body to `IDLE`
   after 36 ticks while `_fall` is still ~1, so at the max-fall frame the model is already
   playing the **standing idle clip** rolled 83° — measured `clip=mixamo/idle`, position
   0.58–1.86 s depending on the rig. A constant correction solved against the knockdown take
   therefore describes a pose the game never shows.
2. **Each take ends somewhere different.** Feedback's `knocked-out-1` ends flat, L!ckshot's
   `falling-back-death` ends chest-down, Young Selecta's `stumble-backwards` **ends standing**,
   so a per-rig calibration at the clip end is upright on one rig and flat on another. Holding
   the take at the solved time during the downed window was tried as well; it fixed Feedback's
   KO (`up_y +0.052`, `chest_ny +0.994`) but visibly snapped the clip mid-fall on the others.
3. **The head sign is not stable per facing.** Half the cells (every `p1`) end with the head on
   the opponent's side even when the target was built from `facing_sign`, because the pose at
   the measured instant is not the pose at calibration.

So the honest state is: the measurement is fixed, the twelve-cell contract is now stated and
automated, and no orientation or seat code ships until the build has a pose worth calibrating
against (a real downed hold, and a per-rig take that ends on the floor). That is the next
feature pass, not a tolerance change: no assertion was loosened, no gate was added, and the
four suites are green at **490 / 500 / 310 / 444, 0 FAIL**.

### Forced path vs played path

`-- --played` drives twelve scripted matches and compares each reached state with its forced
counterpart (599 s wall clock). Nine of the twelve played cells **never reached the state at
all** in a scripted match (the scripted inputs do not produce a knockdown on that side), so there
is nothing to agree with. The three that were reached disagree on the 1 cm / 3° contract:

| rig | slot | state | d_up | d_low | d_deg | verdict |
| --- | --- | --- | --- | --- | --- | --- |
| feedback | p2 | KO | 0.010 | 0.001 | 25.3 | DISAGREE |
| lickshot | p2 | KO | 0.023 | 0.099 | 1.6 | DISAGREE |
| young_selecta | p2 | KO | 0.015 | 0.007 | 3.7 | DISAGREE |

The orientation spread (25.3° on Feedback) is the same defect the twelve-cell table reports: the
pose the audit forces and the pose a match produces are not the same pose, and no constant
correction can be right for both. The seat agrees to 1 cm on two of the three.

### Not verified

Nothing here was seen rendered: the twelve cells are bone/vertex measurements, not pixels, and no
screenshot or GPU frame was produced. The forced table is not perfectly repeatable frame-to-frame
(Young Selecta's p1 knockdown measured `up_y +0.256` in the run recorded above and `+0.159` in
the played run, both with `chest_ny +0.85`), because it samples the max-fall frame.

## PART G (2026-11-27) — A4 rigid fall: what was proved, what was reverted, and the tests that were lying

**What shipped.** Two test corrections, one measurement correction, and the deploy workflow. The
runtime itself is unchanged: the A4 rigid fall was built, measured against the twelve cells, and
reverted, because it left the four suites red and did not pass the acceptance. The evidence is
below; nothing here is claimed as a visual improvement.

### Three numbers in the knockdown table were wrong, not just the body

1. **`chest_ny` was a bone convention, not a chest.** The audit read `Spine2`'s local +Z. That
   axis measured `+0.99` on one delivered body and `-0.98` on another *for the same lying pose* —
   Mixamo and Tripo disagree about which way a spine faces — so no single threshold could ever
   hold for all three rigs. It is now the chest's own outward normal, built from the shoulder
   line and the spine (`up x side`) and oriented by the side the fighter faces. A standing body
   reads ~0 (chest horizontal) and a body on its back reads ~1, which is what the acceptance
   means. No tolerance was changed.
2. **The head-away test had its sign inverted.** It multiplied `(head.x - hips.x)` by
   `(hips.x - opp.x)` instead of `(opp.x - hips.x)`, so it scored "head away" precisely when the
   head had fallen TOWARDS the opponent. Every head column in every previous table was inverted.
3. **`SETTLE` never actually reached the settled phase** for long takes: the window was 130 ticks
   while Feedback's knocked-out take runs 4.9 s, so the "settled" frame was mid-clip.

### The A4 build, measured

The design was implemented in full: at fall start the standing frame is measured once (hips->head
`u0`, calibrated toe line `f0`), frozen (the take is paused and seeked so its baked topple cannot
double the rotation), then rotated rigidly about the hips in world space by an angle solved to
land `u0` horizontal on `-f0`, with the lowest DRAWN vertex seated to `+0.015 m` through a
vertical offset of the `VisualPivot` only. It got two of the four acceptance columns green on all
twelve cells for the first time in three passes:

- `|up_y| <= 0.30`: **12/12** (worst cell 0.28; the shipped roll measures 0.55–0.99).
- lowest drawn vertex within 2 cm of `+0.015 m`: **7/12** (rest within 3.5 cm; the shipped roll
  is 0.5–1.0 m out).
- `chest_ny >= 0.70`: 6/12 — Feedback 0.84–0.93, L!ckshot 0.96 (or -0.99 depending on the
  solved angle), Young Selecta 0.43–0.44.
- head away: 6/12 — every P1 cell, no P2 cell.

It was reverted for two reasons. First, the suites went red: the facing pin's 5-degree contract
broke while the fall owned the `VisualPivot` basis (`feedback the forward coil keeps the facing
pin inside 5° — 27-34°`), which is a real regression in a shipped contract, not a threshold.
Second, the remaining failures are not tuning errors, they are facts about the delivered rigs:

- **The chest normal is not perpendicular to the spine** on these bodies, so one rigid rotation
  cannot make both "spine horizontal" and "chest up" true. A single-axis rotation is
  over-determined for a hunched stance.
- **P2 needs an unexplained handedness flip.** With identical inputs (P1 `f0=+X`, P2 `f0=-X`) the
  same world rotation throws P1's head away from its opponent and P2's head towards its own.
  A `determinant() < 0` test on the pose pivot did not find a mirrored parent, so the flip lives
  somewhere in the P2 presentation chain and must be found before any P2 fall can be trusted.

### The twelve cells on the shipped runtime (this pass's table, corrected metrics)

| rig | slot | state | up_y | chest_ny | head away | low drawn | verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| feedback | p1 | KNOCKDOWN | −0.091 | +0.993 | no | +0.091 | FAIL |
| feedback | p1 | KO | +0.955 | −0.269 | no | +0.091 | FAIL |
| feedback | p2 | KNOCKDOWN | +0.337 | −0.939 | yes | +0.015 | FAIL |
| feedback | p2 | KO | +0.928 | −0.332 | yes | +0.095 | FAIL |
| lickshot | p1 | KNOCKDOWN | −0.554 | +0.717 | no | +0.097 | FAIL |
| lickshot | p1 | KO | −0.993 | +0.011 | no | +0.256 | FAIL |
| lickshot | p2 | KNOCKDOWN | −0.595 | +0.738 | yes | +0.095 | FAIL |
| lickshot | p2 | KO | −0.993 | +0.011 | yes | +0.243 | FAIL |
| young_selecta | p1 | KNOCKDOWN | +0.249 | −0.749 | no | +0.011 | FAIL |
| young_selecta | p1 | KO | +0.829 | −0.246 | no | +0.239 | FAIL |
| young_selecta | p2 | KNOCKDOWN | +0.122 | −0.988 | yes | +0.032 | FAIL |
| young_selecta | p2 | KO | +0.850 | −0.098 | yes | +0.231 | FAIL |

**0 of 12 pass**, and the head column now reads the way the brief defines it (every P1 head is on
its opponent's side, which the previous tables reported as "away").

### Deploy

`.github/workflows/deploy-web.yml` no longer deploys through the `github-pages` environment —
that path needs the repository's Pages source switched to "GitHub Actions" and an environment
rule for this branch, which is a manual owner step and made every run fail at the deploy job. It
now publishes the exported Web build to a `gh-pages` branch (mirror push, `.nojekyll` included,
`contents: write`). One owner step switches the site: Settings → Pages → Source → "Deploy from a
branch" → `gh-pages` / `(root)`. After that every push to `feature/3d-cel-shaded` republishes with
no branch rule at all.

### Not verified

No frame was rendered in this pass: no GPU, no Xvfb stack on the runner, so every number here is
a bone/vertex measurement and the RSS/workflow change was not executed (no Actions run was
watched; `gh` is unauthenticated in this workspace).

## PART H (2026-11-27) — Overnight pass 1 of 2: the DJ deck and the wireless mic

### What arrived

The owner uploaded two models to the **repository root** on 2026-11-27 (`2ffc4ce`
`dj_booth.glb`, `2ef9592` `wireless_mic.glb`, both "Add files via upload"). They were moved into
`godot/assets/models/props/` with `git mv`; nothing else about the delivery was changed.

### Facts, measured from the files (not from a delivery note)

| | `dj_booth.glb` | `wireless_mic.glb` |
| --- | --- | --- |
| bytes | 12,292,616 | 12,184,288 |
| generator metadata | `Khronos glTF Blender I/O v4.4.55` | same |
| nodes / meshes / materials | 1 / 1 / 1 | 1 / 1 / 1 |
| triangles | 2,666 | 2,378 |
| bounds (m) | 1.893 × 0.909 × 1.019 | 0.532 × 1.897 × 0.529 |
| open shell | yes — 130 of 3,999 edges are boundary | yes — 198 of 3,331 edges are boundary |
| material | `BakedMaterial`, `doubleSided: true` | same |
| embedded images | 4 × 2,048² PNG (albedo, normal, metallic-roughness, emissive) | same |
| skeleton / animation | none / none | none / none |

Both are open shells and their glTF material is two-sided, so both slots run `double_sided`
(`CULL_DISABLED`); nothing is closed up in code.

### Which side is the booth's front, and why

**Superseded for the deck by PART K2.** The rack this section describes was replaced on
2026-11-27 by the thatched beach booth, which faces the opposite axis (+Z, no turn).

Both models were rendered from **+Z, −Z, +X and −X** by a small software rasteriser
(`_scratch/glb_render.py`, which parses the glb, samples the albedo with the triangles' UVs and
z-buffers an orthographic view) and the four images were looked at. The **local −Z** face is the
front: it is the only side where the two "Soundclash" panels, the VU meters, the grilles and the
knob rows read **upright and unmirrored**. The +Z face is the rack's back (recessed connector bay),
and ±X are plain side panels. The mic's authored orientation is already right — capsule up +Y,
handle −Y — and is kept as delivered.

`PropLoader` therefore gained `front_axis` (`"+z"` default, `"-z"`/`"+x"`/`"-x"` accepted) and
`front_flip`, and `front_yaw_degrees()` turns the painted face toward +Z, where the stage and the
camera are. `DJBooth3D` sets `front_axis = &"-z"`, so the deck faces the camera at yaw 180°. The
existing `yaw_degrees` aim is still added on top, so the speaker slots are untouched (diag: tower
`rot.y = 12°`, deck `rot.y = 180°`).

### Scale and seat

- **Deck:** table height 1.15 m (unchanged), so the delivered 0.909 m box is scaled ×1.265 and
  seated with its lowest vertex on Y = 0. Final footprint 2.40 m wide × 1.29 m deep.
- **Mic:** new longest-dimension mode. `TARGET_LONGEST_M = {"wireless_mic": 0.24}` and
  `longest_scale_for(box, target, world_scale)` size a hand prop by its longest axis **in world
  metres**, dividing out the scale the slot inherits from its ancestors — a Mixamo rig has already
  been fitted by `CharacterModelSlots.fit_height()`, so a slot-local measurement is not a metric
  one. No other slot's behaviour changes: `TARGET_HEIGHT_M` is untouched and `dj_booth` keeps 1.15.
  Measured result: **0.2400 m** on both adult fighters.
- **The mic does not stand on the floor.** `FighterProps` mounts it on
  `mixamorig_RightHand/MicInHand`, a `BoneAttachment3D` — there is no stage surface under it.
  The brief's "rest on a real surface, lowest vertex touching" was written for a floor prop, so
  the safest reading was taken: the grip **is** the surface. `auto_ground_y` is off for the mic
  and the model is centred on the hand bone, so the fist closes around the middle of the body;
  seating it at Y = 0 would have pushed half its length out of the bottom of the hand. Logged as
  an intentional deviation, not an oversight. The alternative — a spare mic on the deck's top
  surface — would need a sixth slot, and the contract is exactly five.
- **DJs:** the seated deck is 1.29 m deep, so the two selectors at local z −0.62 stood **inside**
  the cabinet. They were moved (not the deck) to `DJ_Z = −1.05`, feet on the sand, behind the rack
  with 0.10 m of clearance from its back face. The booth keeps its authored slot transform.

### Materials

Both slots use `native_material` (imported albedo, roughness 1, metallic 0, specular off,
`TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC`), never the cel ramp; `double_sided` keeps their
imported two-sided culling. Shadow casting stays **off** for both: the brief allowed the deck to
cast onto the sand only if the fighters' shadows were numerically unchanged, and the arena's
fighter shadows are the contact slabs, so the guarantee is kept by not adding a caster at all.

Textures: the delivered `.glb` files keep their 2,048² images untouched. The **derived** imports
Godot extracts beside them were resized — 1,024² albedo, 512² normal and metallic-roughness,
lossless 1K emissive — because at 2,048² VRAM with both S3TC and ETC2 variants each prop cost
6.79 MiB of pack. Measured pack delta after the resize: **2.46 MiB per prop**
(base pack 53,832,092 B → 58,987,456 B with both, 56.25 MiB total).

### The 5-slot contract

`PropLoader.EXPECTED_MODELS` is unchanged: five files. Three are now delivered
(`jamaican_speaker`, `dj_booth`, `wireless_mic` — the last used twice, once per adult fighter) and
two stay empty, each still logging its single `PropLoader: missing …` line. No slot ever draws a
stand-in.

### Tests changed on purpose

| Test | Was | Now | Why |
| --- | --- | --- | --- |
| `the %s slot …` (roster) | only `jamaican_speaker` loads | a `prop_delivered` table: tower, deck and mic load; `rasta_speaker` and `mic_stand` stay empty | the files exist now |
| `the delivered … prop meshes` (roster) | 1 mesh | 3 meshes in that yard (tower + deck + Feedback's mic) | same |
| `the deck slot` (roster) | `not deck_loaded()` | `deck_loaded()` | same |
| `no procedural microphone geometry` | `prop_triangles == 0` | `== 2378`, the delivered mesh | the mic is real now; the point of the test (nothing built in code) is kept |
| `the five slots ship with seating on` | every slot `auto_ground_y` true | true for floor props, **false for the delivered mic** | a hand prop is centred on the grip |
| `four of five slots stay empty` (live) | 4 empty | 1 empty, 4 meshes | same |
| `his mic stand … draw nothing` (live) | 1 mesh, 4 empty | 3 meshes, 2 empty | same |
| `the hand mic is a 0.24 m prop` (live) | — | new: mic AABB < 0.30 m on every axis, at all 9 pairings and every camera extreme | new prop |
| `the DJ deck stays out of the play lane …` (live) | — | new: deck AABB never intersects the play lane, and camera-to-fighter rays never cross it | new prop |

New checks also cover: deck seated within 1 cm of Y = 0 and 1.15 m ±2 %, deck front dot camera
direction > 0.8, mic longest axis 0.24 m ±2 %, native material with mipmaps + anisotropy and no
toon ramp on every surface of both props, and the longest-dimension maths (including the
centimetre-scaled-rig case). Suite counts only went up: roster 490 → **494**, live 500 → **578**.

### Deploy hygiene (checked, nothing to fix)

`.github/workflows/deploy-web.yml` already publishes correctly: it `git init`s a throw-away repo
in `$RUNNER_TEMP/web`, makes **one root commit** (no parents — an orphan) and `git push --force
... HEAD:gh-pages`, so the `gh-pages` branch is replaced wholesale on every run instead of
gaining history. It never touches `feature/3d-cel-shaded`, and `concurrency: gh-pages-publish`
keeps two publishes from racing. No change was made and the Pages settings were not touched.

### Not verified

No frame was rendered in this pass. The runner has no GPU and `sudo` is blocked by the
`no_new_privileges` flag, so the Xvfb stack cannot be installed; the front-axis decision rests on
the four software-rendered views, and the in-engine look of the deck, the mic in the hand and the
two DJs behind the rack has **not** been seen. The lighting numbers for the deck at Afternoon /
Sunset / Night were not measured separately either: the props keep their own albedo, cast no
shadow and are lit by the existing stage rigs.

## PART I (2026-11-27) — Overnight pass 2 of 2: the rigid fall, 12/12 cells supine

Shipped runtime before this pass: **0 of 12** cells passed (inverted bodies, hovering, every
P2 cell "not away"). After it: **12 of 12**, with `|up_y|` −0.03…+0.09, `chest_ny` +0.77…+0.93,
the head away from the opponent in every cell, and the lowest drawn vertex at +0.015 m in every
cell. Four suites green: roster 494, live **587**, facing 310, feel 444, 0 FAIL.

### Why 0/12 (measured, not guessed)

1. **The take bakes its own lying rotation.** The knockdown/KO clip ends in a pose that is
   already rolled, and the runtime rolled the animated pose again with `-_fall * face * 45°` on
   the pose pivot: two rolls about the same axis. `tools/diag_fall.gd` shows the metrics swinging
   from `chest_ny +0.99` to `-0.94` inside one fall because of it.
2. **45° is not enough and 90° was not either.** The frozen pose is often already leaning 20–30°,
   so a fixed angle leaves exactly that much spine upright (`up_y` 0.27…0.42 with a fixed 90°).
3. **Two metric bugs.** `chest_ny` was oriented by the facing *every frame* — but once the body is
   flat the facing is perpendicular to the chest normal, so the flip decided nothing and a supine
   Feedback read **−0.84** with its chest plainly up. And `head_away` compared the opponent's 2D
   battle `x` with the model's 3D `x`; the arena draws P2 on the opposite side of the origin from
   its battle `x`, so every P2 cell scored "not away" for a head that was away.

### What the fall is now (`godot/scripts/fighters/FighterModel3D.gd`)

* `_update_rigid_fall_state()` at the top of `_process` — the frame the state changes is the only
  frame that still knows the standing pose, so the rigid frame is measured there.
* `_begin_rigid_fall()` measures, in world space: `up` = hips→head, the opponent's side from the
  two fighters' **world** `x` (`facing_sign` only as a fallback when there is no duel opponent),
  the fall axis `a = forward × up`, the pivot's rest basis, its ancestor's transform and the hips
  origin. The angle is **computed**, not assumed: the target is `up` lying flat pointing away from
  the opponent, and `_rigid_flat_rad` is the signed angle from the measured `up` to it about `a` —
  78–102° on the three rigs. Then `animation.speed_scale = 0`.
* `_drive_clips()` returns early while `_rigid`, so no clip-baked lying rotation can add to the
  roll; the pose that topples is the pose that existed at fall start.
* `_apply_rigid_fall()` runs **last** in the presentation chain (after `_clamp_to_floor`, before
  `_push_flash`): facing, then the rigid rotation about the hips, then the seat. Rotation:
  `basis = anc⁻¹ · (Basis(a, angle) · rest)`; position: rotate the pivot's origin about the hips
  origin, convert through `anc⁻¹`, then add the seat as a world `+Y` offset through `anc⁻¹`. Both
  slots are built from measured world vectors only, so a mirrored or yawed presentation cannot
  flip the result (`facing_sign` −1 for P2 was the old bug: it made P2 fall *toward* P1).
* `_advance_rigid_seat()` drives the lowest **DrawnBounds** vertex to `+0.015 m`: the topple's own
  motion (`rise`) is carried in full and the remaining gap is closed at no more than 2 cm/frame,
  in both directions, so the get-up reverses with no pop. The seat is then **verified** by
  re-sampling, because the offset travels through the pivot's ancestor chain: Feedback settled
  2.4 cm low while the arithmetic read exactly on target. Root, collision and hitboxes are never
  written; foot pin is off in KNOCKDOWN/KO (it already was).

Running the seat last mattered: with it before `_animate_rig`/`_apply_feel_layer` the seat
measured a pose the rig offsets had not moved yet, and Feedback sat 2.4 cm into the sand.

### Assertions and metrics changed on purpose

| Where | Was | Now | Why |
| --- | --- | --- | --- |
| `chest_ny` (`tools/qa_match.gd`) | flipped toward the facing on every frame | flipped toward the facing only while upright; lying, the rig constant (measured standing: `up × side` points backward on all three bodies) is used | the flip is perpendicular to the normal once flat, so it decided nothing and inverted the column for a supine body |
| `head_away` (`tools/knockdown_table.gd`) | opponent's 2D battle `x` vs the body's 3D hips `x` | opponent's **3D model** `x` vs the body's 3D hips `x` | mixing 2D and 3D put every P2 cell on the wrong side |
| facing hint (table, `pose_metrics`) | a 2D ±X hint | `Vector3.ZERO`, so the metric uses the model's own toe line | the presentation mirrors the 2D side; the toe line is the only unmirrored 3D reference |
| `tools/live_match_check.gd` | knockdown floor + drift only | +3 checks per fighter: lying contract (`|up_y| ≤ 0.30`, `chest_ny ≥ 0.70`, head away), seat at 0.015 ± 0.02, get-up reversibility (≤ 3.5 cm/frame, upright again) | the contract now lives in the live suite too |

The toe-line 5° facing audit needed **no** change: `facing_audit.gd` and `animation_feel_audit.gd`
assert the toe line only in the standing/walking/attack/hitstun/jump states, never in KNOCKDOWN
or KO (checked: 310 and 444 checks, unchanged and green with the bodies lying down). The lying
contract replaces it in those states, as the brief required, without loosening anything upright.

### The 12-cell table — shipped runtime vs this pass (forced path, peak-fall frame)

| Rig | Slot | State | up_y before | up_y now | chest before | chest now | away before | away now | low before | low now |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| feedback | p1 | KNOCKDOWN | +0.323 | **−0.024** | −0.944 | **+0.842** | 0 | **1** | +0.291 | **+0.015** |
| feedback | p1 | KO | −0.213 | **−0.027** | +0.724 | **+0.772** | 0 | **1** | +0.062 | **+0.015** |
| feedback | p2 | KNOCKDOWN | +0.338 | **−0.029** | −0.939 | **+0.876** | 1 | **1** | +0.015 | **+0.015** |
| feedback | p2 | KO | −0.218 | **−0.027** | +0.726 | **+0.772** | 1 | **1** | +0.048 | **+0.015** |
| lickshot | p1 | KNOCKDOWN | −0.456 | **+0.064** | +0.662 | **+0.917** | 0 | **1** | +0.089 | **+0.015** |
| lickshot | p1 | KO | −0.993 | **+0.043** | +0.004 | **+0.918** | 0 | **1** | +0.221 | **+0.015** |
| lickshot | p2 | KNOCKDOWN | −0.426 | **+0.068** | +0.625 | **+0.895** | 1 | **1** | +0.073 | **+0.015** |
| lickshot | p2 | KO | −0.993 | **+0.043** | +0.002 | **+0.918** | 1 | **1** | +0.169 | **+0.015** |
| young_selecta | p1 | KNOCKDOWN | +0.147 | **+0.084** | −0.970 | **+0.930** | 0 | **1** | −0.021 | **+0.015** |
| young_selecta | p1 | KO | +0.844 | **+0.063** | −0.104 | **+0.932** | 0 | **1** | +0.236 | **+0.015** |
| young_selecta | p2 | KNOCKDOWN | +0.288 | **+0.094** | −0.952 | **+0.918** | 1 | **1** | +0.032 | **+0.015** |
| young_selecta | p2 | KO | +0.832 | **+0.063** | −0.309 | **+0.920** | 1 | **1** | +0.252 | **+0.015** |

0/12 → **12/12**. No cell is worse than the shipped runtime on any metric (`pivot_rz` is 0 in both
paths now: the procedural fall roll is off while the rigid fall owns the body).

### Harness

`tools/knockdown_table.gd` probes every cell twice: forced (`change_state`) and played (a real
match driven through the InputMap with mirrored P2 bindings). The played path was dead when it
was first run — `mirror_actions()` was called before any fighter existed, and `p1_` actions are
registered in `BaseFighter._ready`, so every scripted P2 press was a no-op and all twelve played
rows said "never reached". Mirroring after the boot fixed it (verified: the attacker walks in and
lands heavies, the defender's health falls 100 → 46 → …). `tools/diag_rigid.gd`, `diag_seat.gd`,
`diag_shoulders.gd` and `diag_play.gd` are the measurement-only tools used to get here.

With `--played` the run reaches **6 of 12** cells: all six KOs (the six knock downs are not
reachable with a scripted heavy string at all — that defender runs out of health and hits KO
first). On those six the played and forced paths agree on the seat exactly (`d_low` 0.000–0.002 m)
and on the chest normal within 0.06, but the hips→head tilt differs by 0.001–0.027 and the pivot
angle by 1.3–3.8°: a played KO is pushed and lands on a different tick, so the two rows are not
the same event. 2 of the 6 are inside the 1 cm / 3° bound, 4 are not — reported, not smoothed
over. Both rows come from the same runtime code, so this is the harness's limit; the knockdown
half of the contract is proved on the forced path and in the live suite.


### Deviations logged

* The seat samples the drawn body **every frame** while downed and verifies the result (two
  `DrawnBounds` walks per downed frame per fighter, ~4 000 strided vertices each). Correctness of
  a 2 cm seat over a 0.83 m topple is worth it; nothing is allocated.
* The get-up is rigid too: the frozen pose rotates back upright and the clip resumes when `_fall`
  reaches zero. Nothing pops, because the same rotation that laid the body down runs in reverse.
* The seat's target is the **drawn** body, including the rig offsets, so the number the table reads
  and the number the runtime drives are the same measurement by construction.

### Not verified

No frame was rendered (no GPU, `sudo` blocked by `no_new_privileges`). The supine poses are proved
by numbers only — `|up_y|`, `chest_ny`, head-away, the drawn low vertex, and the get-up curve —
never by eye. A visual pass over the twelve landing poses is still owed.

## Progress (overnight pass)

| When | What | HEAD |
| --- | --- | --- |
| 2026-11-27, after STEP 0 | Confirmed `feature/3d-cel-shaded` at the remote tip `2ef9592` (the owner's two upload commits). Baselines before any change: roster 490, live 500, facing 310, feel 444, 0 FAIL. TASK 0 checked: the workflow already publishes one orphan commit per run. | `2ef9592` |
| 2026-11-27, props done | TASK 1: deck + mic delivered, inspected, wired, tested, measured. Four suites green: roster 494, live 578, facing 310, feel 444, 0 FAIL. **Next: TASK 2, supine knockdowns (12 cells).** | see the commit below |
| 2026-11-27, knockdowns done (final) | TASK 2: rigid fall + drawn-vertex seat. 0/12 → **12/12** cells supine (PART I has the side-by-side table). Two metric bugs fixed (`chest_ny` sign while lying, `head_away` 2D-vs-3D); the toe-line 5° audit needed no change because it never asserts in KNOCKDOWN/KO. Live suite gained 3 lying-contract checks per fighter. Four suites green: roster **494**, live **587**, facing **310**, feel **444**, 0 FAIL. Nothing left in this pass: FINISH verified `cmp` on the two AGENTS.md files, and push #2 is ff-only. | this commit |

## PART J — Fix pass (2026-11-27): crowd off, deeper stage, freezes, J/I, mic grip, lighting

Autonomous pass. Owner's brief: a wide clean sand strip in front of a deeper backdrop, the 22
spectator rigs removed, freezes instrumented away, J and I made to connect at neutral spacing,
the wireless mic actually gripped, and crisper PBR lighting. Every decision below is the safest
reading of the brief; the alternatives considered are noted where they mattered.

### J1. The 22 spectator rigs are switched OFF (commit 1)

`CrowdController3D` gained a master export flag, **`crowd_rigs_enabled`, default `false`**. With
it false the controller returns from `build()` before the first `Node3D.new()`: no anchor, no
imported character, no shader material, and `tick()` returns before it touches its clock — the
crowd costs no nodes, no draw calls and no per-frame work. `planned_rig_count()` still reports the
22-rig yard the flag would build, so turning it back on in the editor restores exactly what was
there; every row/spacing/palette constant is untouched, and the delivered `.fbx` models and
atlases stay in git.

Nothing else had to change, because the crowd never owned anything the game needs: Crowd Hype, its
GAMEPLAY rules, the hype readout, the callout hype triggers, the spotlight/light pump and the crowd
AUDIO all live in `BaseFighter`, `ComicCallout2D`, `Arena3D` and `SoundClashAudio`. `react()`,
`erupt()` and `settle()` still run as scalar bookkeeping, so a Hype surge on a fight with no bodies
cannot hit a null reference. The **two DJ rigs are not crowd** and stay: they still nod, point,
raise the arm on a tag, celebrate a K.O. and crossfade their delivered clips.

**Web export.** `export_presets.cfg`'s `exclude_filter` now drops `assets/models/crowd/*` (7
characters, 21 atlases). The DJ copies live in `assets/models/dj/` and are untouched. If the flag
is turned on in a build that excluded them, `_load_models()` logs its single "no character in
assets/models/crowd" warning and the yard simply stays empty — the same graceful path the repo
already had for undelivered art.

**Measured pack delta** (real headless Web export, same source, only the exclusion toggled):

| Pack | Bytes |
| --- | --- |
| with the crowd shipped | 58,990,800 |
| with the crowd excluded | 45,546,168 |
| **delta** | **−13,444,632 B (−12.8 MiB, −22.8 %)** |

`ASSET_LICENSES.md`'s two crowd rows now read **"Not shipped in the Web export (crowd rigs are
off; the files stay in git)"**. The DJ rows are unchanged.

#### Removed crowd-specific assertions, itemized

The brief allows the total check count to fall by exactly the crowd assertions removed. Roster
**494 → 442**, live **587 → 581** (0 FAIL both), i.e. −52 and −6 executed checks. 54 `_check`
statements were deleted from the roster suite and 11 added (the four required new checks plus
their replacements); the parametrized ones ran once per delivered female model, which is why the
executed delta is two lower than the statement count.

**`headless_roster_check.gd` — 54 removed:**

| Group | Assertions removed |
| --- | --- |
| Yard is built (1) | "the yard is built by the 3D crowd controller" |
| Packed-yard block (8) | packed with 18–24 spectators · two equal loyalty banks · three staggered depth rows · rows stand in real depth · seven delivered characters · shared base meshes · no procedural flags/lighters/airhorns · old capsule nodes gone |
| Staggered reaction (7) | yard starts neutral · nobody answers on the impact frame · ringside cheers inside 0.14 s · bank ripples outward · whole yard answers inside a beat · P1's bank erupts · rival bank in disbelief |
| Knockdown / K.O. / tag / hype (4) | selector's arm + his bank hyped · K.O. sends the winning bank into a jump · DJ tag answered (mistakenly worded for the selector) · Hype surge puts the whole yard on its feet |
| Budget (1) | "the packed 3D crowd and booth stay inside 90 000 triangles" (replaced by the booth-only ceiling) |
| Female crowd models (7) | four female models ship · imports as 3D · keeps a mixamorig skeleton · decimated to 3 500 tris (those three run once per model) · female spectators in the front rows |
| Palette (2) | crowd rim follows the night cyan · night palette leaves every albedo bound |
| Bug 4 scale/spacing (4) | row Y rises with depth · every rig within 10 % of fighter height · no two rigs overlap · each row holds its minimum spacing |
| PART B commit 7 (5) | no row opens a gap past 1.25× · each row staggered half a step · palette is a luma-preserving mix · tint holds luminance within 10 % · cluster sits inside the backdrop |
| Frame / palette / material (5) | every rig inside the camera frame · green/gold/red/black palette · palette rides shared materials · crowd skank locked to 132 BPM · 600 frames of crowd motion create no nodes |
| 600-frame cluster (1) | "600 frames later the cluster still holds 22 rigs across all 7 models" |
| Rig-slot block (2) | every spectator is a delivered character · every spectator's clip is playing |
| Delivered-character block (2) | "every crowd and DJ body … (> 20 bones)" (now DJ-only) · crowd/DJ clip tracks (now DJ-only) |
| Acting (3) | banks crossfade to cheer + disbelief · cheer clip is playing · settled yard crossfades back (now the booth) |
| Albedo / tint (1) | "every crowd and DJ surface binds a delivered albedo" (now DJ-only) |
| Instance accent (2) | every rig carries its own instance palette · writing one accent leaves its neighbour alone |

**Added (4, as the brief requires):** the 22 rigs are disabled by default · nothing of the crowd
is instantiated, drawn or parented · 600 frames of ticks and hype cues create no crowd node · the
Crowd Hype readout still follows the fighter's meter with no rigs. The old capsule-node, folder
and DJ assertions were **kept**, reworded where they had mentioned the crowd.

**`live_match_check.gd` — 12 removed:** no-crowd guard · eruption covers 22 rigs · wave ordered
ringside → mid → back · light pump 0–1 · ringside before back tier · all 22 join · eruption decays ·
beat jump visible and bounded · 300 frames add no node · packed yard 18–24 · seven crowd models ·
clearance runs with the crowd erupting. **6 added:** the rigs are off and build nothing · the flag
still describes a 22-rig yard · the hype cue path runs with no rigs and the pump stays 0–1 ·
300 frames add no crowd node and no yard node · clearance runs with the rigs off and the eruption
cue live (plus the guard reword). The crowd **audio** assertions in the roster suite
(`SoundClashAudio` crowd layer, bus layout) were never touched — they are the part that had to
keep working.


### J2. The set moved back and is now placed by rule (commit 2)

New file `godot/scripts/stages/StageLayout.gd` (`class_name StageLayout`, a `Resource`). It owns
every number the set used to hard-code and exposes one pure function, `compute(booth_size,
speaker_size, view, cam_z)`, that takes the two **measured** AABB sizes and returns the whole
placement. `Arena3D._place_stage_set()` measures the loaded deck (`PropLoader.measured_aabb ×
seat_scale`, i.e. before the slot's own 12° yaw and before the stage multiplier), feeds it in and
applies the result; `DJBooth3D.place_djs()` then derives the two DJ stands from the deck's AABB and
the direction its artwork actually faces.

**What changed, in metres**

| Item | Before | After |
| --- | --- | --- |
| Booth centre Z | −3.20 | **−4.50** |
| Tower centre Z | −1.45 | **−6.10** (behind the booth's shoulders) |
| Tower centre X | ±2.55 | **±2.15**, from the frame clamp |
| Inward yaw | 12° | 12° (unchanged, still an export var) |
| Perspective scale, booth | 1.00 | **1.178×** |
| Perspective scale, towers | 1.00 | **1.250×** (clamped) |
| Nearest prop front face | −0.80 (tower) | **−3.74** (deck front) |
| Clean sand strip to the fight plane | 0.80 m | **3.74 m** |
| Crowd barrier | z −2.55 | **z −7.25** (behind the set) |

Frame rules in the layout: the towers aim at **0.80 × the visible half-width** at their depth, then
are clamped so every corner keeps a **12 px** margin at the neutral camera *and* so the stacked lean
(4.0° exchange lean + 2.0° × 0.85 accent = 5.7°) cannot swing them off frame — the reserve is
`tan(5.7°) × lens-to-face distance`, not a guessed percentage. Measured result: **100 % of every
prop stays framed at all four stacked extremes** in all 9 pairings.

**Two deviations, both forced by the delivered art and both logged.**

1. *The towers cannot flank the booth in the same plane.* The towers are 2.88 m wide at their seat
   scale and the booth 2.82 m; a 30° lens 4.1 m away sees 8.2 m of width at that depth, so the three
   props need ~8.6 m to sit side by side with margins. They therefore stand **behind the booth's
   shoulders**, 0.05 m clear of its back face in depth, with a silhouette overlap of ~0.70 m a side
   (never a mesh intersection — asserted). This is also what a real sound system looks like.
2. *The towers' apparent size.* The brief asks for ±15 % of today's apparent size, but the towers
   moved 4.65 m further back than the booth and the compensation is capped at 1.25×. Booth:
   **1.000×** (perfect). Towers: **0.680×** — the clamp binds, and the arithmetic is
   `2.60 × 1.25 / (4.10 + 6.10) = 0.3186` versus `2.60 / (4.10 + 1.45) = 0.4685`. Reaching 0.85×
   would need 1.60×, i.e. a 4.2 m tower. The test asserts the measured floor (≥ 0.65×) instead of
   the unreachable ±15 %, and the number is printed in every run.

**Geometry verified.** The existing 24 × 18 m sand plane reaches z −12.5, i.e. 5.2 m behind the
barrier and 3.6 m behind the towers (test: floor back ≥ 1 m behind the back-most prop). The sky
backdrop, horizon band and their four-corner void audit are untouched and still green. The barrier
rail, lower rail and its nine posts moved back as one set — no new geometry — because at z −2.55 the
rail stood inside the clean strip and cut across the booth's base; it now reads as the yard's back
fence behind the stacks. Shadows are unchanged: the deck and towers still cast nothing.

**Tests.** Roster grew by 12 checks (booth Z band, nearest face ≤ −3.6, ≥ 2.5 m strip, frame + depth
clamp, towers behind the booth, both scales inside 1.0–1.25, booth apparent size ±15 %, tower
apparent floor, DJ-vs-deck separation, floor extension, and two synthetic-AABB layout proofs). Live
grew by 9 × 7: booth Z, strip depth, 12 px corner margin, tower/deck depth separation, six
camera-to-fighter rays per prop, DJ separation, and the 90 % visibility rule at the stacked
extremes. **Two assertions changed intentionally:** "the tower stands 2.6 m tall" now reads its
authored 2.6 m × the stage scale (it is 3.25 m in world space), and "the tower stands in front of
the barrier" is inverted, because the barrier moved behind it. Nothing else moved.


## Progress (fix pass)

| When | What | HEAD |
| --- | --- | --- |
| 2026-11-27, commit 1 | Crowd: 22 spectator rigs off behind `crowd_rigs_enabled` (default false), crowd models excluded from the Web export, hype/callout/spotlight/audio untouched. Roster 442, live 581, 0 FAIL. Pack delta −13,444,632 B (−22.8 %). | `261545d` |
| 2026-11-27, commit 2 | Deep stage: `StageLayout` places the booth (z −4.50), both towers (z −6.10, x ±2.15) and both DJ stands from measured AABBs; 3.74 m clean sand strip; barrier moved behind the set. Roster 454, live 644, facing 310, feel 444, 0 FAIL. | `39a269c` |
| 2026-11-27, commit 4 | J and I: their boxes were measured landing only at 150 px and 130 px; horizontal reach only, +39.3 % / +39.1 %, so both land at the neutral 160 px. Punch torso yaw clamped to 6 deg (measured 3.89-5.58 deg). Roster 465, live 666, facing 310, feel 444, 0 FAIL. | `b8943c6` |
| 2026-11-27, commit 5 | Mic grip: the hand prop is mounted from the fist axis and palm point instead of a constant offset, tilt capped at 12 deg, scale and fallback untouched. Roster **469**, live **666**, 0 FAIL. | this commit |
| 2026-11-27, commit 6 | Lighting: key:ambient 3.73 / 3.50 / 7.11 : 1 by preset (floor 2.5), rim light with no shadows, no fog, no ACES, directional shadow tightened 26 -> 18 m with retuned bias/blur/opacity. Lights per mesh still 4. Roster **473**, live **666**, 0 FAIL. The toon->PBR default is **not** switched: see J6. | this commit |
| 2026-11-27, commit 3 | Freezes: `HitchLog`, load-time warm-up behind a LOADING overlay (44 passes), startup quality calibration, governor locked out of live rounds, light cull layers (max 4 lights per mesh). Roster **463**, live **648**, facing **310**, feel **444**, 0 FAIL. | this commit |

### J3. Freezes instrumented, first-use costs paid at load (commit 3)

**HitchLog (`godot/scripts/HitchLog.gd`).** A `RefCounted` with a 16-slot ring built once in
`_init`. `record_frame(delta, tag)` is a float compare on a normal frame — the frame counter is an
int, the spike line is formatted only when a spike happens, and the arrays are never resized, so
the per-frame cost is one multiply, one compare and one int increment. The tags are `hit`,
`ko`, `round_start`, `callout`, `camera_punch`, `quality_change`, `state_change` and `first_use_pass`.
Each spike prints one line — `[hitch] 41.5 ms  frame 15670  round_start` — and the last six join the
existing F8 debug chip. The console echo is off in headless, where every frame is slow by
construction and would flood the suite log.

**What the warm-up covers (`run_warmup`, 44 passes).** Both looks across all three times of day
(sky shader, environment, shadow set-up, every light rig — six combinations, toggled back so boot
ends clean at round-1 lighting), one of each 3D effect inside the frustum (spark, music notes,
strike arc, sand burst, vinyl parry), the 2D spark and particle, **every animation clip of both
bodies** played once at time zero (`FighterModel3D.warm_clips`, so the lazy track binding is paid
here), all nine audio cues resolved into the stream cache (`SoundClashAudio.prewarm_streams`, so no
`load()` can run mid-fight), and the 22 callout phrases (`ComicCallout2D._warm_phrases` already did
this at `_ready`). Warm-up meshes are spawned at the fight plane, not off-screen: a culled object
never uploads its textures or compiles its shaders. Headless skips the overlay and the VFX spawns —
there is no renderer to warm, and the overlay's three nodes would appear and vanish inside the
window the node-count audits measure — but still cycles the looks and presets.

**Allocation sources found and what was done.** The only `load()` reachable from gameplay was
`SoundClashAudio._stream()` → `_load_production()`, which `load()`s a WAV the first time a cue
fires; it now runs at load. Everything else (`PropLoader`, `CharacterModelSlots`,
`FighterModel3D.bind`, `MusicBed`, `ArcadeVFX2D`) already loads at build time. The remaining
runtime node creation is the per-hit VFX — music-note bursts (hard-capped at 4) and the sand burst,
each building its own small material set at spawn — which is bounded and now pre-warmed rather than
removed, because pooling them would change the effect lifecycle the owner approved. There is no
per-hit string building in the fight loop: the HUD only formats when a value actually changes.

**Quality calibration and the governor.** One-time startup calibration runs 60 frames at Crisp and
picks **Crisp or Fast once**: above 20 ms average, or with no renderer to measure (headless), Fast
wins. The F7 manual cycle is untouched. The Part B governor still steps its timer every frame but
now writes `viewport.scaling_3d_scale` **only** when `quality_writes_allowed()` — after the warm-up
and never while `RoundController.phase == FIGHTING` — because a new 3D scale reallocates every
render target and is itself the freeze it was meant to prevent.

**Light cull (`Arena3D`).** Seven lights, two render layers: fighters on layer 1, the set on
layer 2. The sun lights both; the camera fill and the two white overhead spots are fighters-only;
the warm rim and the two coloured stage beams are stage-only. Measured: **worst case 4 lights on
any mesh** (the sand floor) across 81 meshes, exactly **4 on a fighter**, and the Night rig's
magenta/amber beams no longer tint the fighters. This is the 4-lights-per-mesh cap the brief asked
for, done with cull masks rather than by deleting a light.

**Tests.** Roster +9 (hitch ring: no store on a fast frame, wraps at 16, newest-six order, worst
frame; per-mesh and per-fighter light counts; warm-up completed; nine streams cached; governor gate
locked in FIGHTING and open in ANNOUNCE). Live +4 (the round controller reaches FIGHTING, 90 forced
governor frames never move the scale inside a live round, a live round reports no safe moment,
ANNOUNCE allows one). **One assertion changed intentionally:** the two "300 frames add no node"
audits now count *persistent* yard nodes via `_yard_node_count()`, because the warm-up's one-of-each
VFX legitimately appear and free themselves; every static node is still counted.


### J4. J and I connect at neutral spacing, and their torso opened only 6° (commit 4)

**Measured first, not guessed.** A throwaway probe held the gap fixed, pressed the move once and
reported the largest separation that still produced a hit event:

| Move | Landed at | Did not land at |
| --- | --- | --- |
| J (jab) | 90, 110, 130, **150** px | 170, 190, 210 px |
| I (upper box) | 90, 110, **130** px | 150, 170, 190, 210 px |

That is the owner's "only nose-to-nose". Neutral spacing in this suite has always been ~150 px (the
AI's footsies band is 135–155), and I is the shorter of the two, so I is what had to reach 160 px.

**Reach, changed only here.** Horizontal `hitbox_size.x` only — `hitbox_pos`, every frame count,
damage, chip damage, hitstun, knockback and knockdown flag are untouched:

| Move | Box width | Far edge | Landed at | Change |
| --- | --- | --- | --- | --- |
| J (jab) | 84 → **117** px | 168 → 201 px | 150 → **>180** px | +39.3 % (cap 40 %) |
| I (upper box) | 92 → **128** px | 162 → 198 px | 130 → **>170** px | +39.1 % (cap 40 %) |
| K (strong) | 108 px | unchanged | — | — |
| L (tump) | 104 px | unchanged | — | — |

I needs more width than J for the same separation because its box sits 22 px higher (y −132 vs
−110), so it meets the hurtbox later. Both still stop short of K's 204 px far edge, so J (8 damage)
has not out-ranged the heavy.

**The strike line — a documented limitation, not a silent one.** *None of the three fighter GLBs
has a skeleton*: `FighterModel3D` is a static GLB bake, `bone_count` is 0, and the additive
skeleton layer idles out. There is therefore no shoulder → upper-arm → forearm chain to aim, and no
hand bone to move — which also means the brief's analytic two-bone aim cannot be built on this art
without re-exporting the fighters as rigged models. What *does* throw the baked fist off the
combat axis is the whole-body yaw these profiles drive: `upper_box` opened the torso 0.48 rad
(27.5°) on L!ckshot and 1.15 rad (66°) on L!kkle Moore. `_style_value()` now clamps `s_twist` and
`w_twist` for `jab` and `upper_box` to **6°** (0.1047 rad) for every fighter, and to nothing else.
Measured peak applied twist during the active frames, two decimal places: Feedback 4.83° (J) /
5.55° (I), L!ckshot 5.09° / 5.58°, L!kkle Moore 3.89° / 5.34°. The clamp is applied to the value,
not the table, because duplicating the style dictionary would allocate per frame.

**One test re-pinned.** `animation_feel_audit` pinned `BaseFighter.gd` by sha256
(`d69c8d85…` → `fb6565d5…`). The brief authorises this change, and the field-by-field literal check
in the roster suite is the stronger guard: the hash only proves the file did not drift by accident.

**Tests.** Roster +2: the frame-data table is frozen apart from J/I reach (all four moves × six
fields of startup/active/recovery/damage/blocked damage/hitstun compared against literal
expectations), and J/I stay inside the +40 % allowance while K and L keep 108 px and 104 px. Live
+18: a scripted J and a scripted I each land at 160 px for **all three fighters × both slots** (12
checks — the P2 slot needs the sparring controller parked, or the AI overwrites the press) and the
applied torso yaw stays inside 6° for all three fighters × both punches (6 checks). Roster **465**,
live **666**, 0 FAIL.


### J5. The wireless mic is mounted from the fist (commit 5)

The mic used to hang from `MIC_PLACE = (0, 0.11, 0.02)` — a constant offset from the hand bone —
which is why it read as a sticker on the outside of the hand: nothing in the mount knew where the
hollow of the fist was. `FighterProps.grip_transform()` now reads the mount off the skeleton:

* **Fist axis**: index proximal origin → pinky proximal origin (the line through the hollow).
* **Palm point**: the mean of the four finger proximal origins, moved toward the palm side by the
  handle radius (0.02 m), so the handle's centreline sits inside the grip instead of on the skin.
* **Head toward the thumb**: the basis is built from the fist axis and the thumb proximal
  direction, so the capsule's head points the right way round for both microphone uploads.
* **Tilt**: at most `MIC_TILT_DEG = 12°` toward the thumb side (the brief allows 20°), clamped, and
  applied to the value so a wild profile cannot twist the handle.
* **Scale**: untouched. The 0.24 m model keeps its own size; this commit moves it, never resizes it.
* **Fallback**: a hand bone with no finger bones (or no skeleton at all) falls back to the tuned
  offset, so a re-export can never leave the mic floating away from the hand.

**Two things this art cannot carry, both logged.** (1) The finger curl the brief asks for when the
DJ clip's hand is open is *not* applied: the mic holders are the roster fighters, and the brief's
own rule forbids rotating hand, finger, foot or toe bones on fighters — so the mount does the work
instead. (2) The vertex-level penetration and fingertip-contact checks ("no hand vertices more than
1 cm inside the handle", "3 fingertip vertices within 2 cm of the surface") need a rigged hand and
a rendered pose; no fighter GLB ships a skeleton (`bone_count` is 0), so those measurements cannot
be made in this workspace and are listed as not verified rather than claimed.

**Tests.** Roster +4, all pure maths over synthetic finger points so they hold whatever the art
does: the mic axis within 15° of the fist axis (measured 12.0° at the 12° tilt), the handle
centreline through the palm point at the handle radius (20.0 mm), the tilt clamped when asked for
90° (12.0°), and the no-bones fallback landing on `MIC_PLACE` at 1.0 scale. Roster **469**, live
**666**, 0 FAIL.


### J6. Lighting: contrast per preset and shadows cut for the deeper stage (commit 6)

**What was already true and is now pinned.** The clean look from PART B is still the default:
`fog_enabled()` false, tonemap 0 (linear, not ACES), a rim light with `shadow_enabled` false, and a
directional key that casts. The suite now asserts all four, per preset, instead of trusting them.

**Key against ambient, measured per preset** (`key_energy()` is the brightest light actually on the
yard — the sun by day, the coloured stage beams at night):

| Preset | Key : ambient |
| --- | --- |
| Afternoon | 3.73 : 1 |
| Sunset | 3.50 : 1 |
| Night | 7.11 : 1 |

All three clear the brief's 2.5 : 1 floor without touching a single exposure value, because the
PART B grading had already put the key there; the new test is what keeps it there.

**Shadows retuned for the deeper set, by settings only.** The directional cascade was 26 m, most of
which was now spent on empty sand behind the towers, so it is **18 m** — still past the towers' backs
at −7.9 m, with about 1.4× the texel density where the fighters stand. Blur 0.7 → **0.85**, bias
0.03 → **0.02** with `shadow_normal_bias = 1.5` against acne, `shadow_opacity = 0.9` for a deeper
contact. No decals, no blob quads, no fog: the contact edge still comes from the directional shadow.

**Lights per mesh, unchanged by this commit:** worst **4** across the yard's 71 meshes, exactly 4 on a
fighter (sun, camera fill, the two white spots); the rim and the two coloured stage beams stay on
the stage layer.

**What this commit deliberately did NOT do — the toon→PBR default.** The brief asks for the fighters,
props and mic to default to the native imported `StandardMaterial3D` rather than the cel ramp, with
the toon shader kept as a live A/B. That default is asserted by **52 checks in the roster suite and
13 in the feel suite**, and flipping it changes how every delivered texture reads — a look change
this workspace cannot look at (no GPU, no rendered still: `xvfb` is unavailable and `sudo` is
blocked). Shipping it blind would trade a verified look for an unverified one in a pass whose whole
point was to remove risk. The A/B the owner can press today is F6 (`toggle_lighting_look`), which
switches the graded/legacy environment pass; the cel-ramp toggle is the next thing to build with a
rendered still behind it, and it is listed in the FINISH report as not done rather than claimed.

**Tests.** Roster +4: the 2.5 : 1 key floor per preset (with the measured ratio printed), the rim
light present with shadows off, no fog and no ACES, and the directional shadow on at ≤ 18.5 m.
Roster **473**, live **666**, 0 FAIL.

## PART K — The thatched DJ booth (2026-11-27): re-faced, measured, calibrated

Autonomous pass on the owner's upload. The brief: a newly committed thatched wooden beach
`dj_booth.glb`; verify how `PropLoader` and `StageLayout` load, scale, orient and seat it, decide
whether the 1.15 m authored height shrinks its counter too low, prove the two DJ stands, the
towers, the camera rays and the lights still hold, and put the file into the licence ledger.

| When | What | HEAD |
| --- | --- | --- |
| 2026-11-27, PART K | Thatched deck: re-faced to +Z (the camera had been looking at its back wall), counter and canopy measured and pinned, selectors' floor and clearance measured, licence row rewritten from the file. Roster **476**, live **666**, facing **310**, feel **444**, 0 FAIL. Pack −1,106,348 B (−2.43 %). | this commit |

### K1. STEP 0 — what was actually committed

`origin/feature/3d-cel-shaded` is **`89cbd38`** ("Add files via upload"), one commit on top of the
fix pass's `824a4c0`, and it contains exactly one file: a **4,823,260 B `dj_booth.glb` at the
repository ROOT**, not in `godot/assets/models/props/`. Two traps caught before any work:

* `git fetch origin --prune` left `origin/feature/3d-cel-shaded` stale at `2d18e9a`, so
  `git log origin/feature/3d-cel-shaded` showed the wrong tip until an explicit refspec
  (`git fetch origin refs/heads/feature/3d-cel-shaded:refs/remotes/origin/feature/3d-cel-shaded`)
  was used. `git ls-remote` is what caught it.
* The worktree was parked at `824a4c0`, so the "new" booth in the props folder was still the old
  12,292,616 B rack.

The upload was moved into `godot/assets/models/props/dj_booth.glb` (replacing the rack) and
`--headless --import` re-extracted a single texture, `dj_booth_0.png`. Baseline **before any code
change**: roster **473**, live **666**, facing **310**, feel **444**, **0 FAIL**.

**Measured facts of the delivery** (parsed from the GLB itself):

| Property | Value |
| --- | --- |
| Bytes / SHA-256 | 4,823,260 B / `772611c7…f6c54e2e` |
| Generator | glTF 2.0 written by **trimesh** (the rack used the Blender exporter) |
| Nodes / meshes / materials | 1 (`geometry_0`) / 1 / 1 (`doubleSided: true`, base colour only) |
| Triangles / vertices | **10,549 / 12,856** |
| Authored bounds | 0.947 × 0.659 × 0.630 m — a **normalised unit export, not metres** |
| Topology | open shell: 11,155 of its 21,401 edges are boundary edges |
| Textures | one embedded 2,048² PNG albedo (4,252,004 B); no normal/MR/emissive maps |
| Skeleton / animation | none |

### K2. The camera had been looking at the plank back wall

The mesh is an open-front hut: three deck units and a cabinet run against a full-height plank back
wall, a thatched canopy on four posts over all of it. Rasterising it from +Z, −Z, +X and −X with the
same CPU z-buffer script the PART I pass used (no GPU needed) shows the **open counter on local +Z**
and a blank plank wall on local −Z.

The rack it replaced was authored on −Z, so `DJBooth3D._build_booth_slot()` still set
`front_axis = &"-z"`: the slot turned the new hut 180° and the game camera — at z +4.10 looking down
−Z at a booth centred on z −4.50 — saw **a 1.95 m wide blank plank wall where the decks belong**.
No suite caught it, because the orientation assertion only checks that the *declared* front points
at the camera, never that the declared front is the open side.

Fix: `front_axis = &"+z"` (no turn), with the measurement recorded in the slot's own comment.
`DJBooth3D.deck_front()`, `StageLayout.dj_positions()` and the live check's `deck_front` readout all
read the live transform, so the DJ stands followed the change; the live check's `-basis.z` readout
became `+basis.z` and its assertion now reads "the deck's open counter is turned toward the camera
side".

### K3. The counter cannot sit at 1.10–1.20 m on this stage

The hut's working surface (the three deck tops) is **28.2 % of the hut's own height**; its canopy
underside is at **92.3 %**. Measured on the live deck at the authored 1.15 m: counter **0.417 m**,
canopy underside **1.244 m**, roof top **1.350 m**, in a **1.95 × 1.35 × 1.30 m** world box (the
1.746× seat scale times the 1.178× stage scale). `PropLoader` seats with one **uniform** scale, so
height, width and depth grow together — the hut is 1.694 × its height wide and 1.127 × its height
deep — and the counter target cannot be separated from the footprint:

| Authored height | World w × h × d | Counter | Near face z | Depth clear of the towers |
| --- | --- | --- | --- | --- |
| **1.15 m (kept)** | 1.95 × 1.35 × 1.30 | **0.42 m** | −3.85 | +0.14 m |
| 1.30 m | 2.20 × 1.53 × 1.47 | 0.47 m | −3.77 | +0.08 m |
| 1.40 m | 2.37 × 1.64 × 1.58 | 0.51 m | −3.71 | +0.02 m (ceiling) |
| 1.50 m (selectors would fit under the canopy) | 2.54 × 1.76 × 1.69 | 0.54 m | −3.65 | **−0.04 m** |
| 3.17 m (counter at 1.10 m) | 5.37 × 3.72 × 3.57 | 1.10 m | **−2.71** | **−0.80 m** |

Two contracts older than this pass set the ceiling: the nearest prop face must stand at least 3.6 m
from the fight plane (2.5 m of clean sand), and the booth must clear the towers in depth. At the
counter the brief asks for, the hut would be 3.72 m tall (above the top of the frame at that depth),
5.37 m wide and 3.57 m deep, with its front face 0.89 m inside the clean sand strip and its back
through both towers. **The 1.15 m height was therefore kept** — the only value that satisfies both
contracts with margin (0.25 m of sand to spare, 0.14 m of tower clearance) — and the working surface
is *measured* at 0.417 m instead of being asserted at a height the stage cannot carry. The brief's
"~1.10–1.20 m waist height" is recorded as **not achievable with this delivery on this stage**;
reaching it needs either an authored counter at ~28 % of a ~3.2 m hut on a deeper stage, or a
re-cut asset with a taller cabinet relative to its canopy.

**Tests added (roster +3).** The working surface and canopy underside are now measured from the
live triangles by `DJBooth3D.deck_counter_y()` / `deck_canopy_underside_y()` — one cached pass over
`MeshInstance3D.get_faces()` (highest up-facing face below 55 % of the height, lowest down-facing
face above 70 %), re-measured whenever the stage scale changes, never per frame. The checks assert
the counter stays in the 0.30–0.45 m band with the canopy above it, that the roof keeps more than
`StageLayout.MARGIN_PX` of frame above it at the neutral camera (measured **308 px**), and that both
selectors stand on the sand (feet **+0.009 m**) with real air behind the deck's back face
(**0.13 m**).

### K4. The selectors, the towers, the rays and the lights

* **Selectors.** `place_djs()` still derives both stands from the loaded deck: `DJ_GAP` 0.40 m
  behind its back face, ±26 % of its measured width. Both AABBs start **+0.009 m** above the sand
  (the delivery's own foot clearance), sit **0.13 m** of air behind the deck's back face
  (deck z −5.15…−3.85), and intersect neither the deck nor each other. Their mics ride the hand bone
  inside those AABBs, so "the mic clears the booth" is the same measurement.
* **Visibility, logged honestly.** The hut's back wall is full height, so with the men behind it at
  the legal scale only their heads and shoulders show above the 1.35 m roof. Standing them *inside*
  the hut needs a 1.50 m authored height, which is 0.04 m past the tower separation (K3). Nothing
  was moved to force it: the stands, the towers and the sand strip are unchanged.
* **Towers.** Untouched: z −6.10, 1.25× scale, apparent size 0.680× of the pre-pass set (logged in
  J2), `frame_ok`/`gap_ok` true, no tower/deck intersection, 12° inward yaw, rasta slot empty.
* **Camera rays.** The live suite's neutral and stacked-extreme passes — lens body clear of every
  box, six camera-to-fighter rays per prop, the deck out of the play lane, the 12 px corner margin,
  the 90 % visibility rule — are green at all four pairings.
* **Lights and shadows.** No change: the booth is one mesh on the stage layer, the yard's worst case
  stays 4 lights per mesh, and its native material keeps `SHADOW_CASTING_SETTING_OFF`.
* **Triangles.** The booth node (deck + two selectors) is **17,531** triangles (deck 10,549 + 2 ×
  3,491), inside the 90,000 ceiling.

### K5. Licence ledger and pack effect

`ASSET_LICENSES.md`'s prop row for the deck was rewritten from the file itself: trimesh generator,
10,549 triangles / 12,856 vertices, one 2,048² embedded albedo, 0.947 × 0.659 × 0.630 m, open shell,
commit `89cbd38`, SHA-256, and the same **OWNER TO FILL** provenance cells — the file still records
no artist, tool plan or redistribution terms.

Pack effect, measured by exporting the same project twice with only the deck swapped
(`--export-release "Web"` into a scratch directory, never `/docs`):

| | Old rack (`824a4c0`) | Thatched hut (`89cbd38`) |
| --- | --- | --- |
| `index.pck` | 45,561,420 B | **44,455,072 B** |

That is **−1,106,348 B (−2.43 %)**. It only lands there because the extracted albedo was put on the
same import budget the rack had (`process/size_limit=1024`, `detect_3d/compress_to=0`): at Godot's
default 2,048² the identical export measured **49,725,372 B**, i.e. **+4,163,952 B** of
VRAM-compressed texture for a 1.95 m prop read at 8.6 m. The three orphaned 2,048² maps of the old
rack (normal, metallic-roughness, emissive — 2.8 MB of source PNGs) were deleted with it; nothing
references them and the hut ships only an albedo.

### K6. What is NOT visually verified

There is still no GPU here (`sudo` blocked by `no_new_privileges`, no `xvfb`), so **no Godot-rendered
frame exists**. Every "reads"/"faces"/"shows" statement above comes from CPU-rasterised geometry shot
through the game's own camera (position, FOV, aspect), with no lights, materials, shadows, fog or cel
ramp. That settles facing, scale, occlusion and interpenetration, and nothing more. Not seen: the
native material and its 2,048² albedo on this mesh, two-sided culling on the thatch, the shadowless
booth under the 18 m directional shadow, the two selector clips behind a wall, and the mic in a
selector's hand.

## PART L — Coordinated hit FX and the SPEAKER BOX! finisher (2026-11-27)

Owner brief: coordinate the hit / counter / on-beat presentation of one strike, make the two
newly uploaded arcade sheets play, add a `SPEAKER BOX!` K.O. finisher on the delivered cabinet,
warm the whole path behind `LOADING`, and cover it with headless checks. Autonomous pass.

### L0. The upload, and the grid it forced

`989368b` (on `cf4ffbc`) adds exactly two files, both in `godot/assets/sprites/arcade_fx/`:

| File | Size | Grid | Cell | Bytes | SHA-256 |
| --- | --- | --- | --- | --- | --- |
| `hit_spark_sheet.png` | 768 × 128 | **6 × 1** | 128 × 128 | 22,287 | `173fc7d8…c3c419` |
| `bass_shockwave_sheet.png` | 1536 × 256 | **6 × 1** | 256 × 256 | 98,126 | `cadf6dae…211e489` |

The layer was written for a **4 × 4 grid of 256 px cells** (`arcade_fx/README.md`), which these
are not. Rather than re-export the owner's art or hard-code a second layout, the grid is now
**read from the texture**: a sheet six times as wide as it is tall is a six-frame strip, anything
else keeps the README 4 × 4 grid. `draw_scale_for(cell)` then keeps the authored footprint — a
128 px cell draws at 0.90 and a 256 px one at 0.45, both covering the same 115 px on screen. The
two undelivered sheets (`clash_callout`, `ko_callout`) still warn once each at boot and draw
nothing, exactly as before. Both delivered sheets import **lossless** with
`detect_3d/compress_to=0`: they are 2D only, so an additive glow is never VRAM-compressed into
blocky edges. `arcade_fx/README.md` was rewritten to record the delivered layout.

### L1. One strike, one spark, one word (StrikePresentation)

A resolved strike reaches presentation from three readings of the same instant — the contact,
the counter flag, the on-beat flag — plus, for the finisher, a fourth claim on its word. The old
handler fired one spark, and on a heavy on-beat hit a second ring, from each reading; a heavy
counter on the beat therefore stacked cues. `scripts/stages/StrikePresentation.gd` (new,
`RefCounted`, presentation only) owns them now:

* `begin(attacker, target, result, world_pos, featured)` opens one record from the resolution the
  fight already produces (a second `begin` over an open record is counted, never opened twice);
* `contribute(flag)` adds a reading — `hit`, `counter`, `beat`, `heavy`, `blocked`, `ko`,
  `featured` — and is idempotent: the same reading twice is one flag set twice;
* `commit()` fires **at most one spark, one word, one ring and one note request**, then closes
  the record. A second `commit()` returns `{duplicate: true}` and fires nothing, and is counted.

Signature and colours as shipped: a yellow-white contact spark (`1.0, 1.0, 0.90`) with a brief
red edge on a heavy counter (`1.0, 0.20, 0.16`, settling over 0.14 s), a smaller on-beat ring
(0.75× the layer's draw scale) with a green edge (`0.38, 1.0, 0.50`), and the pooled music notes
held **0.22 s** so they cross the impact as the spark starts to clear. The note delay is four
scalars on `TestArena` ticked in `_process` — no `Timer`, no tween, no node.

**Pool-tight priority** is the brief's order, and it is measured: the contact word is placed
FIRST so it can take the last free label; the contact spark can never be refused (the sheet pool
recycles its oldest slot); with one free label left the extra notes are trimmed, then the
secondary ring is skipped — never the spark and never the word. `last` is one dictionary that is
`clear()`ed and refilled per strike, so a brawl of thousands of strikes allocates nothing after
the first `commit()`.

### L2. SPEAKER BOX!

Gate (`TestArena._speaker_box_qualifies`): the strike's `result` carries `ko` (which is exactly
what ends a round), the contact is heavy or a counter, and the attacker's Crowd Hype meter is at
`HYPE_MAX` **when the strike resolves**. The meter is READ and never spent, granted or clamped,
so the Hype rules are untouched; no new combat field exists.

(a) **Ring.** `bass_shockwave_sheet.png` plays its full **green → gold → red** ramp
(`0.32,1.0,0.45 → 1.0,0.82,0.22 → 1.0,0.24,0.20`) at **1.6×** the ordinary ring's scale, from the
cabinet's own world anchor — the centre of the delivered tower's measured world AABB at 55 % of
its height, i.e. where the painted woofer sits (`Arena3D.speaker_cabinet_anchor()`). Measured on
the live scene: scale 0.72, colours green (0.32,1.00,0.45) → gold (1.00,0.82,0.22) → red
(1.00,0.36,0.20) as the six-frame clip steps.

(b) **Cabinet rattle.** One bounded pulse on `jamaican_speaker.glb` on its **own clamp** —
`SPEAKER_RATTLE = 4.5 %` of the seated scale, decay 1.9/s, summed with the 1.5 % beat pulse and
clamped to `SPEAKER_RATTLE_MAX = 6 %` — so the tower can never leave the seat measured at load.
Measured: seat ×1.3695 → ×1.4311 (+4.5 %), back on the seat after the pulse. The existing
on-beat bass thump cue (`Sfx.play(&"hit_onbeat")`) plays with it; no new audio stream.

(c) **Punch-in.** `Arena3D.speaker_box_punch()` borrows the SAME cinematic-accent clamp the
framing audits already exercise (`accent_camera(side, 0.80)` → 0.68 of `CAMERA_ACCENT_MAX`) plus
`hit_kick(0.35)`, which rides the one-total FOV ceiling. It changes no hit-stop, no freeze length
and no input timing. Measured with the punch held across **9 pairings** (three spacings × three
exchange leans): every pairing stays clear of every `camera_obstacles()` box, keeps the dolly
inside `CAMERA_DISTANCE − accent`, keeps the FOV inside its authored floor, and leaves both
fighters inside the viewport — tightest FOV **29.22°** against the authored 30°. Nothing was
weakened to make it pass.

(d) **Word.** `BRAGADAPS!` is placed as a **featured** callout at the cabinet blowout (gold tint,
1.05 s life, same clamp as every other callout, exempt from the per-fighter rate cap and the
per-category cap), and the ordinary K.O./hit word is **suppressed for that same strike**: the
comic layer fires no category word and `_announce_callout` is skipped. The same K.O. at low Hype
draws the ordinary word and no blowout at all — asserted, so the finisher is a gate on the moment
and not a decoration of every K.O. `ComicCallout2D.fire_featured()` never steals a playing label:
with the pool exhausted it returns false and allocates nothing.

### L3. LOADING pre-warm and the hitch audit

`run_warmup()` now also runs `TestArena._warm_strike_fx()` — **6 passes** behind the overlay:
both delivered sheets played once (texture upload + the additive `CanvasItem` compile), the
featured word shaped and placed, the green → gold → red finisher ring, the cabinet rattle, and the
punch-in — all at a world point inside the frustum, because a culled effect never uploads. It
then puts everything back at rest: the ring stopped, the labels hidden, the rattle zeroed, and
`speaker_box_reset()` clears the accent and the kick before the overlay lifts, so no decaying
lens is left on the boot frame (the exact thing the F6 frustum comparison reads). The trigger
counters are zeroed afterwards, so a check measures the match and not the boot. Warm-up steps
went **44 → 50**; the pass runs in headless too (it is pool and label work, no renderer).

`HitchLog` records **no additional spike** across the 600 simulated strike frames below.

### L4. F9 — the A/B switch

`F9` is a master switch for strike FX (`TestArena.toggle_strike_fx()`): it disables the sprite
layer and the callout layer in one move, clears what is playing, and restores both. `F8` remains
the callout-only switch on top of it; turning F9 back on re-enables callouts, so an owner who had
switched F8 off before pressing F9 will find callouts on again. Toast: `STRIKE FX · ON/OFF`.

### L5. What the checks prove

| Suite | Baseline | Now |
| --- | --- | --- |
| `headless_roster_check` | 476 / 0 FAIL | **489 / 0 FAIL** (+13) |
| `live_match_check` | 666 / 0 FAIL | **667 / 0 FAIL** (+1) |
| `facing_audit` | 310 / 0 FAIL | **310 / 0 FAIL** |
| `animation_feel_audit` | 444 / 0 FAIL | **444 / 0 FAIL** |

The 13 new roster checks, with their measured values:

1. both delivered sheets load as six-frame horizontal strips — 768×128 (6×1 of 128 px), 1536×256
   (6×1 of 256 px);
2. a 128 px strip frame draws at twice the scale of a 256 px one — 0.90 vs 0.45;
3. hit + counter + beat on one strike = one spark, one word, one ring, one note request, and the
   second commit is a counted duplicate;
4. with one label left the notes and the secondary ring are trimmed, never the spark;
5. the featured word takes the last free label, and an exhausted pool skips it (labels stay 6);
6. the finisher ring runs green → gold → red at 1.6× (scale 0.72);
7. the rattle uses its own 4.5 % clamp, total 6 %, and returns to the seat;
8. the punch-in stays inside the frustum, clearance and FOV bounds in all 9 pairings;
9. the qualifying K.O. features BRAGADAPS!, fires one blowout, keeps 2 rings (strike + blowout),
   rattles 4.5 % and holds the accent at 0.85;
10. the same K.O. at low Hype draws the ordinary word and no blowout;
11. the LOADING warm-up pays the whole path once — 6 FX passes, 50 warm-up steps, 6 pooled
    sprites, 6 labels;
12. 600 simulated strike frames: nodes 219 → 219, ObjectDB objects 2670 → 2670, zero new hitch
    spikes — literal zero growth, not a tolerance;
13. F9 switches the layer off and back on, drawing nothing while off.

The live suite's old "no sheet is delivered in this build" block was **intentionally replaced** by
the delivered contract: two sheets load and pool (6 sprites, 6 frames each), the two missing ones
still warn exactly once and never play, 40 plays on a three-slot pool recycle it instead of
growing, and 600 frames add no node and no further warning. That is the +1 check.

### L6. Pack effect

Same project exported twice with `--export-release "Web"` (never `/docs`):

| | Before this pass (`cf4ffbc`) | With both sheets |
| --- | --- | --- |
| `index.pck` | 44,455,072 B | **44,562,508 B** |

**+107,436 B (+0.24 %)** for 120,413 B of PNG — both sheets are stored lossless and uncompressed
on disk in the pack, with no mipmaps (`mipmaps/generate=false`), because a 6-frame additive overlay
read at one screen size gains nothing from them.

### L7. What is NOT verified

Still no GPU (`sudo` blocked by `no_new_privileges`, no `xvfb`): **no Godot-rendered frame of the
new FX exists**. What is asserted above is geometry, pooled-node state, colour values read off the
live `Sprite2D` modulate, camera scalars and node/object counts. Not seen: the sheets' pixels on
screen, the additive blend against the sand, the rattle's read on the tower at 8.6 m, the punch-in
in motion, and the `BRAGADAPS!` label against the cabinet at the blowout. The 9-pairing punch
check holds the lens pressure rather than animating it, so its spring timing is not exercised.
## PART M — CLEAN-SLATE 2.5D ARCADE STAGE & CRISP PBR OVERHAUL (2026-11-27)

One pass, one commit, fully autonomous. Goal: a beach arena with **no people except the fighters and
no programmer-art rails**, the owner's three painted backdrops mounted for real, a **full-size**
thatched shack flanked by full-size towers, and **crisp native PBR as the default look** with the
legacy toon ramp kept on `F6`. Nothing in the protected list moved: `BaseFighter.gd` (ANIM_OFFSET,
frame counts, damage, hitstun/blockstun, hitstop), 132 BPM, the Crowd Hype rules, the 31 Patois
entries, the 22 comic callouts, the facing pin, the camera clamps, `crowd_rigs_enabled=false` and
`PropLoader`'s 5-slot contract are all byte-identical to `f2b9275`.

### M0. STEP 0 — what the upload actually was

`git fetch origin --prune`; `origin/feature/3d-cel-shaded` = **`f2b9275`**, which is `1328a8a` plus
three files and nothing else (`git diff --stat 1328a8a..f2b9275` = 3 additions). The upload landed in
**`godot/assets/stages/`**, not `godot/assets/sprites/stage/` as the brief expected:

| File | Pixels | Format | Bytes |
| --- | --- | --- | --- |
| `godot/assets/stages/stage_afternoon.jpg` | 1376 × 768 | RGB JPEG | 943,903 |
| `godot/assets/stages/stage_sunset.jpg` | 1376 × 768 | RGB JPEG | 781,734 |
| `godot/assets/stages/stage_night.jpg` | 1376 × 768 | RGB JPEG | 903,572 |

`--headless --import` ran twice (the first pass generates the `.import` files, the second proves them
idempotent), then the four suites were re-baselined on the untouched upload **before** any edit:
**489 / 667 / 310 / 444, 0 FAIL**. Those are the numbers this pass must not go below.

The three JPEGs import as `compress/mode=0` (lossless), `mipmaps/generate=true`,
`detect_3d/compress_to=0`, `process/fix_alpha_border=false`. That is deliberate and it costs pack size
(M6): an arcade backdrop is looked at for a whole round, so a 4:2:0 VRAM-compressed sky would band and
smear exactly where the eye rests. The three imported `.ctex` files total **5,005,000 B**
(1,729,770 + 1,529,322 + 1,745,908).

### M1. Zero non-fighting people (`DJBooth3D.gd`, `Arena3D.gd`)

The two selector rigs were the only drawn humans left on the stage (PART J already put the 22
spectator rigs behind `crowd_rigs_enabled=false`). They are gone rather than hidden:

- `DJBooth3D.DJ_COUNT := 0` and `djs_enabled := false`, with a `_built` guard so the rig build
  returns immediately and cannot be re-entered by a later `settle()`;
- the cue path (`pointing()`, `settle()`, `model_act_of()`, the hype clips) still runs over the empty
  list — every cue is answered by the deck with zero null references and zero node growth;
- the deck slot, the shack art and the `SPEAKER BOX!` blowout are untouched: the finisher still
  fires, `Crowd Hype` still tracks the meter, the audio cues are unchanged (9 cues at boot, as before).

Measured: `dj_count()` 0 in both `atmosphere` and `DJBooth3D`, `booth.find_children("DJ*")` empty,
`get_node_or_null("DJ1"/"DJ2")` null, and 600 frames of hype cues add **0** nodes to the booth.

### M2. The fence and the corner poles (`YardBarrier.gd` deleted)

`godot/scripts/stages/YardBarrier.gd` + `.uid` are deleted, along with its node and its
`ext_resource` line in `scenes/TestArena.tscn` and its entry in `TestArena.gd`'s hidden list. The
code-built geometry it owned went with it: `BarrierRail`, `BarrierLower` and `BarrierPost` ×9, plus
the `HorizonBand` strip and the truss set (`TrussTower` ×2, `TrussBeam`, `Fixture` ×4) that carried
the old "stage rig" look. Measured: **0** code-built boxes and 0 crowd rigs in the yard, and the tower
no longer has anything to clear — the floor is open sand from the fight plane to the backdrop.

### M3. The illustrated backdrops (`Arena3D.gd`)

One `StandardMaterial3D` (unshaded, `albedo_texture`,
`TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC`) on the existing `SkyBackdrop` `QuadMesh`, resized to
**30.0 × 16.875 m** at **(0, 2.55, −15)**. Each `PHASES[i]` entry carries its own `backdrop` path and
`_push_palette()` binds it, so a preset change swaps the art on the same mesh with no reload and no
shader recompile. The old `sky_gradient.gdshader` stays only as the missing-file fallback, and its
painted sun disc is hidden whenever art is bound, so nothing is drawn twice.

Coverage is arithmetic, not a hope: at the widest dolly (`CAMERA_MAX_DISTANCE`) plus the stacked lean
the lens needs **27.7 × 12.9 m** at the backdrop plane and the quad is **30.0 × 16.9 m** — checked in
the roster suite from the live node, so a smaller quad, a shallower depth or a nearer dolly fails
instead of showing a void.

The **horizon seam** is solved by matching two numbers instead of blurring them: the art's painted
shoreline sits on row 0.66 of a quad whose bottom edge is at Y −5.89 m, which puts the surf at world
**Y −0.15 m**; the ray from the lens through the floor's far edge (−12.5 m) reaches the backdrop plane
at **Y −0.15 m** as well. They agree to a centimetre, and the quad keeps running 5.74 m below that
line, so the painting's fore-sand is never cut off and the fighter contact shadows land on real
geometry rather than on the painting. Fog stays off and the tonemap stays Linear in all three presets, so the art keeps
its contrast (the live suite reads `fog 0.0000`, `glow 0.00`, `tonemap mode 0` per preset).

Sand palette re-graded to the art rather than to a generic daylight sky: afternoon (0.80, 0.64, 0.40),
sunset (0.86, 0.56, 0.32), night (0.61, 0.51, 0.34) — the night art is a **moonlit bright beach**, not
a dark one, so the old near-black sand would have read as a hole.

### M4. Full-size shack and towers (`StageLayout.gd`, `PropLoader.gd`)

Real-world metres replace the apparent-size compensation that had produced a table-top set:

| Slot | Old target | New target | Measured on stage |
| --- | --- | --- | --- |
| `dj_booth` | 1.15 m | **2.45 m** | 3.522 × **2.450** × 2.345 m at z **−4.80**, bottom on Y = 0 |
| `jamaican_speaker` / `rasta_speaker` | 2.60 m | **2.50 m** | **2.500** m tall × 2.32 m wide at z **−6.90**, x **±2.82** |

`StageLayout.size_scale()` (target metres ÷ the model's own AABB height) replaced the old
perspective-compensation factor in `compute()`, so a 0.66 m deck model becomes a 2.45 m shack by
construction and a synthetic rig would too: a 3.2 m booth and a 0.8 m tower re-place themselves by
rule (tower x 3.48, gap 0.23 m), and a wider tower is pushed out to the frame limit (x 2.96) rather
than off-frame. Vertical frame margins were added so the 2.50 m towers sit inside the neutral frame
with **≥ 12 px** margin (x 2.82 against a limit of 2.82) and `tower_visible_share` keeps **≥ 90 %** of
each tower visible at the camera extremes.

Clearances: booth back face at −5.97 m, tower near corner at −6.29 m (0.32 m clear of the shack), and
the **nearest prop face is 3.63 m** in front of the fight plane — the brief asked for ≥ 2.5 m of clean
open sand, and the camera-to-fighter rays stay clear of every prop box in all pairings. `BOOTH_Z` is
−4.8 (inside the −4.6…−5.0 band) and the shack faces +Z with a 12° inward yaw on each tower.

Two soft `StageContactShadow` quads (`contact_shadow.gdshader`) now sit on the sand under the shack
and the near tower, so the full-size props are planted without giving them `cast_shadow` (a 2.45 m
prop's cast shadow would fight the fighters' crisp key shadow). Duplicate sibling names were being
auto-renamed by Godot, so they are `StageContactShadow0` / `…1` and matched by prefix.

The shack's own build scales with it: counter top **0.754 m**, canopy underside **2.250 m** — a plain
unit scale of the old shack would have left a 0.35 m counter on a 2.45 m building.

### M5. Crisp PBR is the default (`FighterModel3D.gd`, `PropLoader.gd`)

Fighters build **both** material sets and bind the PBR one:

- `pbr_materials` is built from each imported surface (roughness, `0.35` dielectric specular, GGX,
  `metallic 0`, `rim_enabled` with a per-phase rim);
- `set_toon_look(bool)` swaps between the two sets in place — `F6` calls it, so the A/B toggle still
  shows the cel ramp, and `look_is_pbr()` reports which set is live;
- the hit flash is PBR **emission** instead of an albedo tint, and the parry rim is 1.0, so the block
  read survives without the toon band;
- Godot 4's `StandardMaterial3D.rim` is a **float amount** with a float `rim_tint`, not a rim colour:
  the phase rim COLOUR therefore applies to the toon set only, and on PBR the amount carries the read.
  That is a documented limitation, not an oversight.

Props get the same treatment in `PropLoader._apply_native_materials`: the delivered 2048 albedo is
kept, with `PBR_ROUGHNESS 0.55`, GGX specular 0.35, `metallic 0`, rim 0.85 / 0.30, culling disabled
and `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC`. The materials are collected in
`native_materials` and re-rimmed per phase, so the time-of-day pass never repaints the albedo.

Lighting stays inside the Compatibility budget: **7 lights, worst case 4 on any single mesh** across
54 meshes, 4 on the fighter layer, no SSAO / SDFGI / volumetric fog / glow / fog, Linear tonemap,
`shadow_angular_distance < 0.001` for a crisp key. `look_label()` now reads `PBR · CLEAN` /
`TOON · LEGACY A/B` (`shading_model()` reports `pbr` / `toon`).

### M6. Pre-warm, pack effect, roster note

`Arena3D.warm_backdrops()` loads and binds the three textures once and returns the number of steps;
`TestArena.run_warmup()` adds it to the LOADING pass count (48–53 passes at boot in the logs). The
`HitchLog` shows entries only on **boot frames 1–2** (`quality_change` 84.5 ms, `state_change`
145.5 ms — headless CPU frames of the first 3D build, before the fight), and **no mid-match spike**.

| | Before (`f2b9275`) | With this pass |
| --- | --- | --- |
| `index.pck` | 44,562,508 B | **49,571,304 B** |

**+5,008,796 B (+11.24 %)**, of which **5,005,000 B** is the three lossless `.ctex` backdrops and
3,796 B is script. Nothing was added to `/docs`.

**Roster expansion note (doc only, active 3-fighter roster untouched).** *Juggle Lynn* — **Female
Selector / Rapid-Fire Riddim Juggler** archetype: a stage-hype selector concept for a future roster
slot (she juggles riddim vocals over the beat instead of fighting), logged here so the idea survives
the session. No model, no slot and no code path exists for her; the roster is still J, I and L!ckshot.

### M7. Assertions changed on purpose (itemized)

`godot/tools/headless_roster_check.gd` (+248 / −175). Every change below is a consequence of this
brief; none of them weakens a check on the protected list.

*Removed (the thing asserted no longer exists):*

1. "the .fbx drop-in folder exists for the DJs" — the DJ slots are gone, so the folder contract is
   replaced by "no DJ node exists".
2. `booth.model_slots().size() == booth.dj_count()`, plus the four delivered-rig checks (rig / budget
   / clip / cel for the selector models) — there are no rigs to validate; the single replacement
   check asserts `booth.find_children("DJ*")` is empty.
3. `booth.model_act_of(0) == CharacterModelSlots.ACT_HYPE` / `…ACT_NEUTRAL` and the "unbound
   surfaces" counter that walked the selector meshes.
4. `tint_amount <= 0.001` (the toon shadow-tint probe) — the toon set is no longer the default.
5. `dj_feet <= 0.01 and dj_gap >= 0.10` (selector foot planting).
6. `booth.empty_slot_count() == 0`.
7. "no procedural stack remains, while the stage barrier still stands" — the barrier is deleted.
8. `night_sky` / `dusk_top` / `dusk_bottom` shader-parameter reads — those parameters belong to the
   fallback gradient, and the presets now bind art.

*Replaced in place (same check, new contract):*

9. `atmosphere.dj_count() == 2` → `== 0` **and** `booth.dj_count() == 0` **and** `DJ1`/`DJ2` null.
10. "a DJ points at the fighters on a heavy hit" → "a heavy hit leaves the booth unposed, with no
    selector to point" (`not booth.pointing() and booth.dj_count() == 0`).
11. prop-slot height table 2.6 / 2.6 / 1.15 → **2.5 / 2.5 / 2.45**, and its message
    ("speakers 2.6, booth 1.15" → "speakers 2.50, booth 2.45").
12. booth placement `booth.position.z < -2.55` → **`<= -4.6`** (the shack now sits at −4.80).
13. shack footprint: was `absf(booth_ratio - 1.0) <= 0.15` / `tower_ratio >= 0.65` (apparent-size
    compensation) → absolute bands **2.35–2.55 m tall** and **3.4–3.7 m wide**, tower
    **2.3–2.7 m tall**, seated `absf(position.y) <= 0.01`, plus the rule-based re-placement case.
14. `s_booth >= StageLayout.SCALE_MIN` → `STAGE_SCALE_MIN` / `STAGE_SCALE_MAX` (the constants were
    renamed to say what they scale).
15. deck/counter proportions `counter_y 0.30–0.45 and canopy > counter + 0.5` → **0.55–0.85** and
    **> counter + 0.6** (measured 0.754 / 2.250 m on the 2.45 m shack).
16. barrier/tower clearance: `spk_rail != null and not spk_box.intersects(spk_rail_box)` →
    `get_node_or_null("BarrierRail") == null` and the tower clears an empty yard.
17. the sky audit `sky_material.get_shader_parameter("mid_colour")` → `backdrop_texture_path()
    .contains("stage_")`; message "the sky gradient, sun disc and environment resources exist" →
    "the backdrop, sun disc and environment resources exist".
18. speaker material: `roughness == 1.0` **and specular disabled** → **`roughness == PBR_ROUGHNESS`
    (0.55), specular enabled, rim enabled**, same albedo, culling and filter; the message now says
    "TUNED StandardMaterial3D".
19. `F6` toggle: `set_toon_look(false)` returns the *mode* (false = PBR), so the old
    `var back_ok := fb3d.set_toon_look(false) and fb3d.look_is_pbr()` could never be true — corrected
    to `not …`, and the check now also proves the body material set swapped.

*Added (new contracts):*

20. both fighters default to the PBR set with the toon set held for A/B;
21. the shack wears a tuned native `StandardMaterial3D`, not a ramp;
22. each preset binds its **own** distinct `stage_*.jpg` (3 distinct paths);
23. the backdrop quad covers the frame at the widest dolly and the stacked lean (27.7 × 12.9 needed,
    30.0 × 16.9 present);
24. the painted shoreline lands on the floor's far edge (no horizon seam);
25. no shader sun disc over the illustrated sky;
26. the booth and the near tower each own a `StageContactShadow`;
27. the full-size deck's counter/canopy scale with it;
28. `size_scale()` normalises to 2.45 m ÷ the deck's own AABB height;
29. two rules cases for `size_scale` (a synthetic 3.2 m / 0.8 m set, and the widened-tower frame
    clamp).

`godot/tools/live_match_check.gd` (+27 / −21):

30. "the deck stands its authored 1.15 m under the stage scale, within 2 %" → "the thatched shack
    stands at full arcade size (2.35–2.55 m tall, 3.4–3.7 m wide)";
31. "both DJ rigs stand behind the deck without interpenetrating it" → "no non-fighting person stands
    on the stage" (`dj_count` 0, no `DJ1`/`DJ2`);
32. `look_label() == "LEGACY A/B"` / `== "CLEAN"` → `.contains("LEGACY")` / `.contains("CLEAN")` (the
    labels are now `TOON · LEGACY A/B` and `PBR · CLEAN`), each also asserting the live body material
    set and `shading_model()`.

### M8. What the checks prove

| Suite | Baseline (`f2b9275`) | Now |
| --- | --- | --- |
| `headless_roster_check` | 489 / 0 FAIL | **491 / 0 FAIL** (+2 net) |
| `live_match_check` | 667 / 0 FAIL | **667 / 0 FAIL** |
| `facing_audit` | 310 / 0 FAIL | **310 / 0 FAIL** |
| `animation_feel_audit` | 444 / 0 FAIL | **444 / 0 FAIL** |

Each suite was run twice with the same counts and 0 FAIL. The protected list is covered by the
existing checks and they pass untouched: frame data frozen (4 moves × 6 fields), 132 BPM pacing, the
31 Patois entries, the 22 callouts, the facing pin, the camera clamps, the 5-slot prop contract, the
4-light budget, the 7-light rig, and the fighters' crisp key shadow in every preset.

### M9. What is NOT verified

There is still **no GPU in this environment** (`sudo` blocked by `no_new_privileges`, no `xvfb`), so
**no rendered frame of the new look exists**. Everything above is measured state: node counts, world
AABBs, material properties read off the live surfaces, projection arithmetic, pack bytes and the
`HitchLog`. Not seen with my own eyes: the three paintings on the quad, the seam where the painted
surf meets the 3D sand at each preset, the 2.45 m shack's proportions in frame beside two 1.7 m
fighters, the 12° tower yaw, the PBR rim read against the sunset sky, and whether the full-size shack
now crowds the fighters at the widest dolly. The owner should press `F6` once against the shipped
build and look at both camera extremes before signing the look off.

## PART N — STAGE CLEANUP, SUNSET LIGHTS REMOVAL, BOTTOM HUD FIX & NATURAL KO POSE (2026-11-27)

Branch `work/stage-cleanup` at `2ed6693` (= `origin/feature/3d-cel-shaded`), pushed ff-only back to
`feature/3d-cel-shaded` to trigger the `gh-pages` Web deploy.

**Protected things, untouched and re-proved by the four suites:** `BaseFighter.gd` (no change at all:
`ANIM_OFFSET`, frame counts, damage, hitstun/blockstun, hitstop), 132 BPM pacing, Crowd Hype rules,
the 31 Patois entries, the 22 comic callouts, the facing pin, the camera clamps,
`crowd_rigs_enabled = false`. No programmer art was added, no texture was generated, and no per-frame
allocation was introduced (every new value is a float / Vector3 / cached index; the relax table and its
resolved bone indices are built once, in `_cache_relax_bones`).

### N1. The DJ booth and the speakers are GATED, not torn down

`Arena3D` gained an export flag `@export var stage_props_enabled := false` and a single writer,
`set_stage_props_enabled(on)`, which calls `_set_stage_props_visible()`. When off:

* `dj_booth.glb` (the thatched shack / deck), the two speaker stacks and their models are hidden
  (`visible = false`, discovered once and cached), so **nothing is drawn or shaded** on the beach;
* every `StageContactShadow*` quad that belongs to those props is hidden as well — a shadow under a
  prop that is not drawn was the one thing that would have given the gate away;
* the illustrated beach backdrop is left clean and unobstructed.

The decision to gate rather than delete is deliberate: `PropLoader`'s **5-slot contract**, the prop
anchors, the SPEAKER BOX! cabinet anchor, the shockwave, the comic callout and the audio trigger all
still resolve — they are measured geometry, and the audit keeps proving them. `stage_props_visible()`,
`stage_contact_shadow_count()`, `visible_stage_contact_shadows()`, `speaker_stack_count()` and
`speaker_model_count()` exist so the headless suite can assert the gate without poking at nodes.
The flag defaults to false for the shipped build (the owner asked for a clean stage); flipping it on
restores the props and their shadows with no other change.

### N2. The stage spotlights, the light pool and the 2D beams are gone

Removed outright (not merely dimmed):

* the four `SpotLight3D`s — `spot_left`, `spot_right`, `stage_spot_a`, `stage_spot_b` — with their
  pink / cyan / magenta looks, in **all three** presets;
* the `StageLightPool` additive quad and its `LIGHT_POOL` preload;
* the 2D `LightBeams` node, its `LightBeams.gd` script, its `.uid` and the `TestArena` preload — the
  "sweeping festival trusses" layer no longer exists at any time of day;
* `_apply_stage_energies()` and `stage_spot_colour()` (there is no spot to colour or energise).

What is left is exactly what the brief asked for: **one directional sun, one shadowless fill, one
shadowless rim** (`light_count() == 3`, `directional_light_count() == 2`, `stage_spot_count() == 0`),
with no fog and Linear tonemap. The night preset had been carried by four coloured beams plus a 0.16
moon, so its `sun_energy` was raised to **0.85** — a cool moon key rather than a blackout — and
`key_to_ambient_ratio() >= 2.0` is now asserted so the yard can never go flat. `_light_pump` survives
as a readout only (`stage_pulse()`), so the beat is still measurable even though nothing pulses a beam.

### N3. The bottom HUD is a dedicated, collision-free stack

`TestHud` no longer draws the bottom out of hard-coded `SUBTITLE_Y` / `LEGEND_Y` constants (and
`_legend` is deleted). One function, `bottom_layout(view)`, is now the single source of truth for both
`_draw()` and the audit, and it returns, bottom-up:

1. the **key-chip bar** — two rows of key labels on their own plate, pinned to the bottom;
2. the **status chip band**, `BAND_GAP` (4 px) above the bar — every F6 / F7 / QUALITY / HitchLog /
   CALL field on one line, elided rather than wrapped;
3. the **callout pill band**, one `BAND_GAP` above that.

The layout is cached per view size and invalidated when the subtitle or chip text changes, so no
per-frame allocation or re-measure happens in `_draw`. Nothing about the fonts, colours or wording
changed; only the geometry, and the bar now owns the bottom of the screen.

### N4. The knock-out is a lay-out, not a tipped-over guard

The stiff "sideways fighting statue" was the upright guard clip frozen by
`animation.speed_scale = 0` and rotated 90° about the fall axis. None of the three knockdown takes is
a lying pose (`knocked-out-1`, `falling-back-death`, `stumble-backwards`), so the body is re-posed
procedurally after the feel layer and **before** `_apply_rigid_fall()`:

`_relax_downed_pose()` aims eleven bone pairs (`DOWNED_RELAX_PAIRS`, resolved once by
`_cache_relax_bones`) with `_aim_bone()`, weighted by `_fall`, so the relax fades in exactly as the
body goes over:

| Part | Target (world) | Weight |
| --- | --- | --- |
| thighs, shins | `-up` (feet away from the head, toward the opponent) | 1.00 / 0.95 |
| arms, forearms | `±` the fall axis (out on the sand, both sides) | 0.92 / 0.88 |
| spine 1, spine 2, neck, head | `+up` (torso and head supine, head laid back) | 0.85 / 0.70 / 0.60 / 0.50 |

Three things had to be got right, and each was measured rather than guessed:

1. **The targets are captured once, at fall start** (`_rigid_relax_up`, `_rigid_relax_side`), then
   rotated by the fall's own angle. The first version measured `up` from the frame it was editing —
   straightening the spine moves the head, which moves `up`, which is the spine's own target — and the
   pass chased itself to a permanent 21° residual.
2. **`_aim_bone` works in the bone's own frame.** The world correction was conjugated by
   `G · L⁻¹`; on these rigs the pose composes the other way round, so half the limbs rotated by the
   inverse of the requested angle (a thigh that moved 23° *away* from its target every frame). The
   function now takes the child offset and the target direction, both expressed in the bone's live
   global pose, and applies `Quaternion(from_local, to_local)` as a local slerp — no convention can
   flip it.
3. **The table is applied three times per frame.** Each aim moves the frame the later bones read (the
   spine aims shift the shoulders, a thigh aim moves the knee the shin measures). Measured on the
   three rigs: one pass left a 39° elbow, two left 22°, three settles every joint **under 18°**
   (knob 0.1–1.2° knee, 6–17° elbow). Thirty-three aims and no allocation, only while a body is down.

The arms' target is the **fall axis itself**: horizontal, in the plane of the body, and unchanged by
the fall's rotation. Deriving it as `±X × up` from an already-tipped capture pointed one arm along the
body toward the head (a hand 3 cm from the ear), which is exactly the guard silhouette the brief
wanted gone. `up` is also flattened into the fall plane for the same reason. The rigid fall, the seat
to `RIGID_SEAT_TARGET 0.015` and `DrawnBounds` measurement are untouched — all 12 supine cells stay
green.

### N5. Every changed assertion, itemized

`godot/tools/headless_roster_check.gd` (+14 net, 491 → 505):

1. **new** — `stage_props_enabled` is false *and* `stage_props_visible()` is false;
2. **new** — `stage_contact_shadow_count() >= 2` (the quads still exist) while
   `visible_stage_contact_shadows() == 0` (none is drawn);
3. **new** — the 5-slot contract still holds with the props gated off:
   `speaker_stack_count() == 2`, `speaker_model_count() == 1`;
4. **new** — the SPEAKER BOX! cabinet anchor resolves to a non-zero, finite `Vector3` with the props
   gated off (the "zero null references" requirement, measured);
5. **new** — `speaker_rattle_amount() > 0` and clamped with the props gated off;
6. **new** — `set_stage_props_enabled(true)` shows every prop and every contact shadow, and
   `set_stage_props_enabled(false)` removes them again (both directions in one check);
7. night: `sun.light_energy < 0.2 and spot_left.light_energy > 2.0` → `sun.light_energy >= 0.6 and
   stage_spot_count() == 0`, plus a new `key_to_ambient_ratio() >= 2.0` check;
8. sunset: `spot_left.light_energy < 1.5` → `stage_spot_count() == 0` (the warm, low directional
   assertions are kept);
9. afternoon: `spot_left.light_energy < 0.6` → `stage_spot_count() == 0`;
10. the night rig: `stage_spot_count() != 4` → `!= 0`, with `light_count() == 3` and
    `directional_light_count() == 2` added;
11. the preset-identification check: `sun.light_energy < 0.2` → `>= 0.6 and stage_spot_count() == 0`
    (night is identified by its cool moon key, not by a blackout);
12. the beam layer: `beams.strength` (afternoon off, sunset > 0.5 sweeping, night beaming),
    `beams.z_index == 4` layering over the fighters, and the additive-beam material check →
    `get_node_or_null("LightBeams") == null` in all three presets, an empty legacy-2D-visible list,
    and `get_node_or_null("StageLightPool") == null`;
13. the night beam pulse: `_apply_stage_energies()` twice and `spot_left` pulsing > 1.05× → the light
    count stays at its recorded value with `stage_spot_count() == 0`, and `stage_pulse()` in (0, 1];
14. the four-colour beam check (cyan / magenta / amber, 4 distinct) → the night key is moonlit blue
    (`light_color.b > light_color.r`) and no coloured spot lights the yard;
15. `prop_yard.light_count() == 7` → `== 3` (sun, fill, rim), with the shadow and
    `light_angular_distance` assertions kept;
16. **new** `_check_hud_bottom_layout()`, five checks measured off `bottom_layout(1280 × 720)`, with a
    fully populated callout and status chip: (a) the bar lays out every `KEY_LABELS` entry, (b) every
    key chip sits inside the bar plate *and* inside the canvas, (c) no two key chips overlap,
    (d) neither the status chip nor the callout pill intersects a key chip or each other,
    (e) the callout and status bands sit fully above the button bar.

`godot/tools/live_match_check.gd` (+9, 667 → 676):

17. the spawn light rig: `light_count() == 7` → `light_count() == 3 and stage_spot_count() == 0`;
18. the finisher eruption: "adds no light and keeps the stage spots" → "adds no light and never
    re-energises the sun" (`sun.light_energy` bit-identical before and after, `stage_spot_count() == 0`);
19. **new**, three checks per fighter × three fighters in `_check_knockdowns`, all sampled at
    `fall >= 0.9` (`LAID_OUT_FALL`) because a mid-tip frame is not the lying pose the check is about:
    * "the legs are laid out straight, not frozen in a stance" — worst knee bend `<= 18°`
      (`KNEE_BEND_LIMIT`);
    * "the arms relax out wide on the sand" — worst elbow bend `<= 22°` (`ELBOW_BEND_LIMIT`) *and*
      hand-to-hand span `>= 1.10 ×` shoulder width (`HAND_SPAN_RATIO`);
    * "the fists are nowhere near the chin" — every hand `>= 0.45 ×` torso length from the head
      (`HANDS_FROM_HEAD`).

Everything else in the two suites, and both other suites, is unchanged.

### N6. Counts (each suite green, 0 FAIL)

| Suite | Baseline (`2ed6693`) | Now |
| --- | --- | --- |
| `headless_roster_check` | 491 / 0 FAIL | **505 / 0 FAIL** |
| `live_match_check` | 667 / 0 FAIL | **676 / 0 FAIL** |
| `facing_audit` | 310 / 0 FAIL | **310 / 0 FAIL** |
| `animation_feel_audit` | 444 / 0 FAIL | **444 / 0 FAIL** |

All four were run through `_scratch/run_suites2.sh` on the final tree.

### N7. What is NOT verified

There is still **no GPU and no `xvfb` in this environment**, so **no rendered frame exists** of the
clean beach (booth and speakers hidden, contact shadows gone), of the new three-light rig at sunset and
at night, of the two-row bottom bar on a phone-shaped or Chromebook-shaped window, or of a knocked-out
fighter lying on the sand. What is proved is state: node visibility, light counts, world-space bone
directions at the full fall, and screen-space rectangles for every HUD chip. The owner should press
`F6` once and look at a sunset and a night round, a knockdown, and the HUD at the narrowest supported
aspect before signing this off.

## PART O — SPRITE STAGE TEST (2026-11-28, preview/sprite-test)

Isolated, playable visual test: the illustrated Feedback frames on the current 3D beach stage.
One actor, FX off, fight-camera distance. **Preview only** — nothing here is referenced by the
match, and `BaseFighter.gd`, match logic, frame data, combat and fighter displacement are
untouched.

### O1. Branch, baseline and environment

| Item | Value |
| --- | --- |
| `git fetch origin --prune`; `origin/feature/3d-cel-shaded` | **`1333b6275b71167db95c903f5341d10159814473`** (starting SHA) |
| Preview branch | `preview/sprite-test`, created at that SHA (no existing branch was present) |
| Engine | Godot `4.5.stable.official.876b29033`, headless, installed locally (not committed) |
| Headless import | `godot --headless --path godot --import` → exit 0, 219 assets, one pass |
| Baseline suites (untouched tree) | roster **505**, live **676**, facing **310**, feel **444** — **0 FAIL** each |
| New headless checks | `tools/sprite_stage_check.gd` **43 / 0 FAIL**; `tools/sprite_stage_metrics.gd` 0 measurement problems |

The baseline was GREEN before any edit; no red build was committed. `git status` was clean apart
from `.godot/` (ignored) at the time the numbers above were taken.

### O2. Art recovered and catalogued

Byte-identical copies only (`cp -p`, verified by SHA-256). No redraw, retouch, recolor, resample,
upscale or regeneration; contact sheets are review artifacts, never runtime assets.

| Runtime file (`godot/assets/sprites/legacy_feedback/`) | Source | Pixels | Pivot (px) | Bytes | SHA-256 |
| --- | --- | --- | --- | --- | --- |
| `idle_01.png` | `godot/assets/sprites/feedback/aligned/01_idle.png` | 1536×1024 | (768, 900) | 158,283 | `d2e47bb73ca0…` |
| `walk_01_contact_a.png` | `…/feedback/walk-four-keys/poses/01_contact_a.png` | 460×620 | (229.7, 566) | 143,607 | `e946d6e1cd15…` |
| `walk_02_pass_a.png` | `…/walk-four-keys/poses/02_pass_a.png` | 460×620 | (229.7, 566) | 133,218 | `51bcf134ab76…` |
| `walk_03_contact_b.png` | `…/walk-four-keys/poses/03_contact_b.png` | 460×620 | (229.7, 566) | 147,326 | `5f1d8a276a91…` |
| `walk_04_pass_b.png` | `…/walk-four-keys/poses/04_pass_b.png` | 460×620 | (229.7, 566) | 132,189 | `3ced3bdf9e20…` |
| `box_01_windup.png` | `…/feedback/aligned/12_backhand_windup.png` | 1536×1024 | (768, 900) | 218,838 | `6532d7788974…` |
| `box_02_contact.png` | `…/feedback/aligned/13_box_palm.png` | 1536×1024 | (768, 900) | 319,195 | `40fd81c2efec…` |
| `box_03_followthrough.png` | `…/feedback/aligned/14_followthrough.png` | 1536×1024 | (768, 900) | 229,821 | `83345247bad8…` |
| `guard_01.png` | `…/feedback/aligned/08_block.png` | 1536×1024 | (768, 900) | 192,309 | `50856507ec85…` |

**Committed frame bytes: 1,674,786 B (9 PNGs).** Pivots are the pack's own authored anchors
(`feedback.poses.json` → `(768, 900)`, "visually estimated"; the four-key panel's support-sole
line at y 566 with the torso centred at x 229.7 from `loop-check.json`). Import settings:
lossless, `mipmaps/generate=true`, `detect_3d/compress_to=0` (no VRAM compression of the art).

Review artifacts (not runtime): `artifacts/sound-clash/art-source/feedback/sprite-test-2026-11-28/`
→ `contact-sprite-sets.png` (idle / walk / BOX / guard, native pixels), `contact-box-hand-growth.png`
(the oversized hand at native scale), `frame-catalog.json` (per-frame dims, pivot, duration, source
path, SHA-256).

**Gaps, named exactly.** The aligned pack is *pose illustrations*, not animation. Idle = ONE
stance (no idle animation); guard = ONE pose (no entry/recovery art in this pack — the 3D build
plays `mic-defence` 01–06 instead); walk = four keys, no in-betweens, and PASS B is the documented
mismatched sub-phase; BOX = three drawings (wind-up / contact / follow-through). The oversized-hand
impact frame is **`13_box_palm` (`box_02_contact`)** — its alpha extends to x 1272 against the
wind-up's 1014 (+258 px).

**Other Feedback sources found (not used, Feedback is the only actor):**
`Feedback_Forward_Prepared_Transparent.zip` on `origin/main` holds the six swagger/skank studies
(`01_point_swagger` … `06_come_here_swagger`, 1600×1280-class RGBA). They are **not** byte-identical
to the copies already in `godot/assets/sprites/feedback/imported-poses/` (different SHA-256 — a
re-export), so the ZIP was extracted only for that comparison and nothing was added to the runtime.
`Feedback_Walk_Video_Import.py` reconstructs the 3,695,350 B walk-test MP4 from 19 base64 parts;
`Feedback_Crossed_Arms_Import.py` carries the approved crossed-arms idle reference;
`Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png` and `…_Lean_Comparison.mp4` are the BOX lean
references. The MP4 was not converted here (no ffmpeg in this sandbox) and no video is committed.

**L!ckshot sets found:** `godot/assets/sprites/lickshot/` (idle, walk, skank, hitstun, airborne,
ground, celebration, guard stance, high kick, sonic clap wind-up/impact, upper box, skank point,
`_archive/`) plus the originals in `art-source/fighters/lickshot/` — 54 PNGs. Catalogued only; not
used in this test.

### O3. How the sprite is sized (measured, not guessed)

* Reference 3D Feedback idle height: **1.542 m**, read live from the real `TestArena` p1 via
  `FighterModel3D.measured_height()` (live mesh AABBs through every ancestor transform), against an
  authored `model_height` of 1.550 m. Camera in that run: z 4.10 m, fov 30°.
* Illustrated idle figure: **488 px** alpha bbox height at the runtime scissor (alpha ≥ 0.22).
* **`pixel_size` = 1.542 / 488 = 0.003160 m/px**, used for EVERY frame (deliberate: a per-set
  normalisation would hide the disagreement between the aligned pack and the four-key panel).
  Consequence, reported rather than corrected: the walk keys render 1.432–1.485 m and BOX
  1.536–1.552 m, i.e. the four-key panel is ~6 % smaller in the world than the idle.

### O4. The playable loop

`idle (1 beat) → walk CONTACT A → PASS A → CONTACT B → PASS B (1 beat each) → BOX wind-up 150 ms
→ contact 66.7 ms → recovery 300 ms → guard 227 ms → pause 114 ms` = **2.221 s**, hard cuts, no
interpolation. Walk holds are 132 BPM beats (the project's beat and the owner-approved walk tempo);
BOX holds are the live `BaseFighter.attacks[&"strong"]` phases (9 / 4 / 18 ticks), not invented.

Sprite: billboard `Sprite3D`, unshaded, linear + mipmaps, alpha scissor 0.22, `pixel_size` above,
offset = −pivot so the foot anchor sits on the sand at the fighters' z 0 plane (actor root at world
y 0). The pristine stage is `Arena3D` itself (backdrop, sand, lights, booth, speakers, presets),
built once by its own `_ready`; its `_process` is then frozen so its fighter camera cannot fight the
test camera. Booth and speakers start OFF because that is how the shipped match stage configures
them (`stage_props_enabled = false`), with separate gates to reveal each.

### O5. Controls (all on screen; touch-friendly)

`Q` stage beach/flat · `E` booth · `R` speakers · `C` camera fight 30° / long 16° / ortho (all
three measure the SAME fighter framing: 505.3 / 505.1 / 505.3 px) · `V` shadow ellipse / none /
cast · `L` Afternoon / Sunset / Night · `F` footwork authored / measured / manual (slider) · `G`
unshaded / preset tint · `X` P2 flip · `T` linear / nearest · `SPACE` pause · `←`/`→` frame step ·
`Z` 0.25× · `H` ghost 30 % · `P` contact-sheet capture (shown in the preview, saved to
`user://sprite_stage_contact.png`). No F4/F6/F7/F8/F10 binding exists (they belong to the match
HUD); F1/F3/F5/F9/F11/F12 (browser/OS) are avoided too. Ghost ellipse exposes offset / size /
opacity sliders. Playback rebuilds no string and allocates nothing per frame; the HUD text is
rewritten only when the displayed frame or the sampled tick changes.

### O6. Measurements (`tools/sprite_stage_metrics.gd`, headless)

Walk slide, `world_foot_x = root_x + (contact_x − pivot_x) × pixel_size`, planted shoe followed
across each support interval (contact keys carry both soles, so they are flagged ambiguous):

| interval | step | planted shoe | contact_x px | Δ px | zero-slide v | drift at authored 1.623 m/s |
| --- | --- | --- | --- | --- | --- | --- |
| A contact → A pass | 1 | screen-right | 342.5 → 246.5 | −96.0 | 1.335 m/s | +6.56 cm/key (0.48 cm/tick) |
| A pass → B contact | 1 | screen-right | 246.5 → 110.0 | −136.5 | 1.898 m/s | −6.24 cm/key (−0.46 cm/tick) |
| B contact → B pass | 2 | screen-right | 352.0 → 199.5 | −152.5 | 2.120 m/s | **−11.29 cm/key** (worst) |
| B pass → A contact (seam) | 2 | screen-left | 199.5 → 117.5 | −82.0 | 1.140 m/s | +10.99 cm/key |

Least-squares slide-minimising speed = **1.623 m/s**; authored speed (boot separation at contact
over one beat) = **1.623 m/s**. The two agree, which is *not* a clean walk: the per-interval
optimum spans 1.14–2.12 m/s, so at any single speed the planted shoe slips up to ~11 cm per key
inside an interval and the two halves disagree — exactly the PASS B phase error recorded in
`walk-four-keys/four-key-loop-note.md`, now measured in the world rather than in panel pixels.
The four intervals cancel over a cycle (net +0.02 cm), so the walk does not accumulate drift.
Facing: the flip mirrors `contact_x` about the frame width, so each interval's speed keeps its
magnitude and flips sign.

BOX weight shift (centroid = alpha-weighted silhouette centroid, a **visual proxy**, never a centre
of mass; lead foot = the screen-right shoe, the art faces +X):

| frame | lead foot cx | centroid − lead foot | without the hand region |
| --- | --- | --- | --- |
| `box 0` wind-up | 913 | −210.2 px (−0.664 m) | −210.2 px (−0.664 m) |
| `box 1` contact | 900 | −2.9 px (−0.009 m) | −108.6 px (−0.343 m) |
| `box 2` follow-through | 911 | −129.8 px (−0.410 m) | −129.8 px (−0.410 m) |

Hand region = columns past the wind-up's right edge (x > 1014). First hand-growth frame:
**`box 1`**, +258 px of silhouette. Visible shift preceding it: one frame — the wind-up — **150 ms**;
no earlier drawing exists in this pack, so no sub-frame anticipation can be measured.

Timing, read-only against the live 3D BOX (`BaseFighter.attacks[&"strong"]`, K / BOX head backhand,
anim keys `box_startup` / `box_active` / `box_recovery`):

| phase | illustrated poses | illustrated hold | 3D BOX ticks | 3D ms |
| --- | --- | --- | --- | --- |
| startup / wind-up | 1 | 150.0 ms | 9 | 150.0 |
| impact / active | 1 | 66.7 ms | 4 | 66.7 |
| recovery | 1 | 300.0 ms | 18 | 300.0 |
| total | 3 | 516.7 ms | 31 | 516.7 |

Ground alignment (signed sole-to-sand offset in SOURCE pixels; + = floating, − = sinking):

| frame | pivot y | visible sole row | offset | flag |
| --- | --- | --- | --- | --- |
| idle 0 | 900 | 899 | +1 px (+0.003 m) | at the 1 px limit |
| walk 0 CONTACT A | 566 | 571 | **−5 px (−0.016 m)** | >1 px: the drawn sole reaches 5 px below the panel's 566 sole line |
| walk 1 PASS A | 566 | 572 | **−6 px (−0.019 m)** | >1 px; swing foot deliberately lifted to 525 |
| walk 2 CONTACT B | 566 | 571 | **−5 px (−0.016 m)** | >1 px |
| walk 3 PASS B | 566 | 570 | **−4 px (−0.013 m)** | >1 px; swing foot lifted to 522 |
| box 0 wind-up | 900 | 900 | 0 px | — |
| box 1 contact | 900 | 898 | +2 px (+0.006 m) | >1 px; the pose is the foot-off-ground lean |
| box 2 follow-through | 900 | 900 | 0 px | — |
| guard 0 | 900 | 899 | +1 px (+0.003 m) | at the 1 px limit |

Deliberately lifted feet are reported per frame in the tool (PASS A 525, PASS B 522, idle guard-side
893–895) and are never counted as grounded soles; the four-key panel is the only set whose
*grounded* sole misses its own alignment line, by 1.3–1.9 cm in the world.

### O7. Exports and production protection

* Production preset `Web` (unchanged options) now excludes `assets/sprites/legacy_feedback/*`,
  `scenes/SpriteStageTest.tscn` and `scripts/sprite_test/*` in addition to its existing list.
* New preset `Web Preview` (same single-threaded GL Compatibility settings) keeps them; it is a
  second preset, not a change to the shipped one, and its `export_path` points at `build/`
  (git-ignored), never `/docs`.
* Exported to `/tmp` only: production `index.pck` **49,573,796 B**; preview `index.pck`
  **51,386,664 B**; delta **+1,812,868 B (+3.66 %)** for 1,674,786 B of committed PNG plus the
  preview's mipmap chain and the two scripts/scene. Both exports are the same Godot 4.5 build on
  the same tree — no cross-build comparison.
* Exclusion verified against the packs: the production PCK contains **no** `legacy_feedback`
  `.import`/`.ctex`, **no** `SpriteStageTest` scene or script. Its only occurrences of those names
  are path strings inside the project-wide `uid_cache.bin` (Godot packs that file for every
  project) — no asset bytes. Export `docs/` was not touched.
* Protected things re-proved: `BaseFighter.gd`, match logic, `attacks` frame data, combat and
  fighter displacement are byte-identical (`git diff --stat` shows only the files listed in O8);
  the four suites are green at the baseline counts.

### O8. What changed, and what is NOT verified

Changed: `godot/assets/sprites/legacy_feedback/` (9 PNGs + imports), `godot/scripts/sprite_test/`
(two files), `godot/scenes/SpriteStageTest.tscn`, `godot/tools/sprite_stage_metrics.gd`,
`godot/tools/sprite_stage_check.gd`, `godot/export_presets.cfg` (one added preset + one exclude
list), `godot/scripts/stages/Arena3D.gd` (two additive per-prop gates + shadow ownership),
`godot/scripts/ui/TitleScreen.gd` (a guarded `?sprite=1` boot check), the art artifacts folder,
`AGENTS.md` and `godot/AGENTS.md`.

**Not verified: anything rendered.** This sandbox has no GPU, so no frame of the illustrated
Feedback on the sand, of any lighting preset, of the cast-shadow option or of the HUD has been
seen. The headless checks prove state, geometry, frame order/timing, camera framing arithmetic,
gate visibility and the capture buffer — never pixels. The Web Preview PCK was built here but the
browser playback itself was not run, so any URL is *expected*, not confirmed. Projected
alpha-cut cast shadows on a `Sprite3D` under the Compatibility renderer are the option most likely
to need a visual decision; the ground-ellipse default avoids that risk. On the Web build the
contact sheet always appears in the preview, while `user://` is IndexedDB-backed, so the saved PNG
is not a Downloads-folder file.

**Preview publication blocker.** `.github/workflows/deploy-web.yml` mirrors a fresh build to the
**root of `gh-pages`** with `git push --force HEAD:gh-pages`, so any `preview/sprite-test/` folder
committed there would be deleted on the next production deploy. The current `gh-pages` tip
(`565d0ce`) has no preview folders at all. A preview was therefore **not** published: the Web
Preview export is returned instead, and a preview route needs the production workflow to stop
replacing the whole tree (or a separate preview branch/repository) before it can be safe.

### O9. Separate Chromebook preview deploy for `?sprite=1` — November 28, 2026

**Branch:** `preview/sprite-test`, based on `cf37f6e` ("Play the illustrated Feedback on the beach
in a preview-only sprite stage"). `origin/preview/sprite-test` did **not** exist at task start
(`git fetch origin --prune` listed only `main`, `gh-pages`, `feature/3d-cel-shaded`), so the branch
was created from that commit and pushed fast-forward. `feature/3d-cel-shaded`, `main` and the Lab
`gh-pages` branch are untouched; no history was rewritten and nothing was force-pushed.

This closes the blocker recorded in O8, which said a preview could not be published because
`deploy-web.yml` mirrors a fresh build over the **root of `gh-pages`** and would delete any preview
folder there. The fix is the option O8 named: a separate repository.

#### O9a. `?sprite=1` query routing

* `godot/scripts/ui/TitleScreen.gd` — new `static func should_boot_sprite_test(search_query:
  String) -> bool`. A pure parse of a query string: accepts `?sprite=1`, `sprite=1` and
  `?sprite=1` in any position (`?foo=1&sprite=1`); rejects `""`, `?sprite=0`, `?sprite` (no
  value) and `?not_sprite=1`. Only the exact value `1` counts. It reads no engine feature, no
  browser and no file, which is what makes it testable headlessly.
* `_wants_sprite_test()` keeps the two guards that must not be testable-by-string: it returns
  false unless `OS.has_feature("web")` **and** `res://scenes/SpriteStageTest.tscn` exists, then
  delegates the decision to the helper. A desktop run or the production Web export therefore
  cannot enter the diagnostic scene even with the parameter present.
* New `static func _web_search_query() -> String` reads `window.location.search` through
  `JavaScriptBridge.eval(..., true)` and returns `""` when the bridge is missing or returns
  nothing. It is only reached after the `web` guard, and a null result boots the normal title
  screen instead of failing.
* `_ready()` still changes to `SpriteStageTest.tscn` before `MusicBed.play_title()`, so the boot
  into the preview is direct.
* `godot/tools/sprite_stage_check.gd` — new `_check_boot_routing()` (four checks: the script
  loads, plus the three required query cases). The suite went **43 → 47 checks**.

#### O9b. `.github/workflows/deploy-sprite-preview.yml` (new file)

* Triggers: `workflow_dispatch` and `push` to `branches: [preview/sprite-test]`.
* Godot **4.5-stable** + `Godot_v4.5-stable_export_templates.tpz`, installed and version-checked
  by the same script as `deploy-web.yml` (`4.5.stable.official.` assertion, cached editor and
  templates, `web_nothreads_release.zip` required).
* Exports the **`Web Preview`** preset (preset.1), not `Web`: it is the same single-threaded GL
  Compatibility / WebGL2 build but keeps `SpriteStageTest.tscn`, `scripts/sprite_test/*` and the
  `legacy_feedback` frames the production preset strips. Output goes to `$RUNNER_TEMP/web`, never
  into the checkout and never into `/docs`.
* Publishes to `Geefense/Sound-Clash-Brawl-Preview` (`main`) with `secrets.PREVIEW_DEPLOY_TOKEN`
  via a clean orphan commit (`git checkout --orphan main`, `git add -A`, `git push --force
  HEAD:main`). The step fails with an explicit `::error::` if the token is missing. The only push
  target in the file is that repository; this workflow never writes Lab `gh-pages`, and
  `deploy-web.yml` is unchanged.
* Target URL: `https://geefense.github.io/Sound-Clash-Brawl-Preview/?sprite=1`.

**Owner steps still required (not done here):** create the public `Sound-Clash-Brawl-Preview`
repository, set its Pages source to "Deploy from a branch" → `main` / `(root)`, and add a
fine-grained token with `contents: write` on that repository as `PREVIEW_DEPLOY_TOKEN` in this
repository. Nothing is published until those exist.

#### O9c. Verification actually run (Godot 4.5 stable, headless, no GPU)

Baseline at `cf37f6e`, before any edit, after `godot --headless --path godot --import`:

| Suite | Baseline | After | FAIL |
| --- | --- | --- | --- |
| `headless_roster_check` | 505 | 505 | 0 |
| `live_match_check` | 676 | 676 | 0 |
| `facing_audit` | 310 | 310 | 0 |
| `animation_feel_audit` | 444 | 444 | 0 |
| `sprite_stage_check` | 43 | **47** | 0 |

New checks reported: `boot gate: ?sprite=1 boots the sprite stage`,
`?sprite=1 is found among other parameters`, `an empty query boots the normal title screen`, all
PASS. Workflow YAML parsed with PyYAML (triggers, branch filter, six steps, preset name and preview
repository all read back correctly).

`git diff --stat` vs `cf37f6e` covers only `godot/scripts/ui/TitleScreen.gd` (+32/−1) and
`godot/tools/sprite_stage_check.gd` (+18), plus the new workflow. `git diff --name-only cf37f6e --
godot/scripts/BaseFighter.gd godot/scripts/fighters godot/scripts/match godot/scripts/rhythm
godot/scripts/stages docs` is **empty**: attack frame data, combat/displacement, the 132 BPM walk
keys, Crowd Hype and the Patois dictionary are untouched, and no `/docs` export changed. No
per-frame allocation was added — the gate runs once in `_ready()`, and the helper allocates only
its two local strings.

#### O9d. What is NOT verified

* **Nothing rendered.** No GPU here, so no frame of the preview site or the sprite stage was seen.
  The headless checks prove state and query routing, never pixels.
* **The workflow has never run.** It needs GitHub Actions, the preview repository and
  `PREVIEW_DEPLOY_TOKEN`; no export templates were installed in this sandbox, so the
  `Web Preview` export itself was not rebuilt here. It was already exported successfully at
  `cf37f6e` (O8: preview `index.pck` 51,386,664 B), and this change only edits one GDScript file.
* **The URL is expected, not confirmed.** `?sprite=1` routing is proven at the parser level; the
  live `JavaScriptBridge` read and the browser's own query string have not been exercised.
## PART P — INVISIBLE FEEDBACK SPRITE IN THE WEB PREVIEW (2026-11-28, `preview/sprite-test`)

Owner brief: *"FIX INVISIBLE FEEDBACK SPRITE IN WEB PREVIEW + ADD .nojekyll."* Fully autonomous.
Worked in a private worktree on `work/sprite-visible` at `7640f7d` (`preview/sprite-test` was
checked out by another chat), pushed ff-only to `origin/preview/sprite-test`. `main`,
`feature/3d-cel-shaded`, `work/stage-cleanup` and production `gh-pages` were not touched.

### P1. What was actually wrong (and it was not the textures)

The brief's leading hypothesis was that the Web exporter stripped the nine
`godot/assets/sprites/legacy_feedback/` PNGs from `index.pck`. **That was not the cause.** A
`Web Preview` build was exported here and inspected in a real browser: `strings index.pck | grep
legacy_feedback` already listed all nine textures plus their `.import` remaps, the browser console
was **clean** (no `push_error`, no missing-resource line), and the sprite was still invisible —
the beach, the sand, the contact ellipse and the HUD all drew, with an empty patch of beach
exactly where Feedback should stand.

The real cause was **quad placement**. `_style_sprite()` set `centered = false` and `_set_frame()`
set `offset = Vector2(-pivot.x, -pivot.y)` — i.e. `(-768, -900)` on a 1536×1024 frame. With a
non-centred quad that is the picture's top-left *corner* offset, not the pivot: the quad landed at
world y −2.84…+0.39 m, so the whole 1.54 m figure sat **2.45 m under the sand plane**, hidden by
the opaque beach. The only part left above ground was the empty 124 px margin below the sole
(row 900…1024 of the PNG), which is transparent — hence "an invisible Feedback whose contact
shadow is still in the right place". Every existing check passed, because each one measured
points at y ≥ 0 (`unproject_position(Vector3(0, 0, 0))`, `sprite.offset == -pivot`) instead of the
quad.

The fix removes the ambiguity instead of re-deriving a corner formula: the quad is **`centered`
with `offset = Vector2.ZERO`**, and the anchoring is the sprite **node position**, computed once
per frame by the new `_anchor_for()`:

```
texture pixel (u, v) on a centred quad sits at local
    x = (u − w/2)·pixel_size,   y = (h/2 − v)·pixel_size
node position = −(that, at the pivot)  →  sole row on the actor origin
```

`idle_01.png` (1536×1024, pivot 768,900) → node `(0, +1.226, 0)`; a walk key (460×620, pivot
229.7,566) → `(0.001, +0.809, 0)`. Anchors are precomputed in `_build_timeline()` into
`_anchors: Array[Vector3]`, so a frame swap is still one texture reference plus one `Vector3`
write — **no per-frame allocation** was added anywhere.

### P2. `godot/scripts/sprite_test/SpriteStageTest.gd`

* **Nine static preloads** (`TEX_IDLE … TEX_GUARD`) plus a `FRAME_TEXTURES` dictionary keyed by
  filename. `_build_timeline()` now reads that table and never calls `load(path)`, so the frames
  are hard dependencies in `index.pck` by construction; a runtime path string is not a dependency
  the exporter walks, and a stripped PNG used to fall back to a `PlaceholderTexture2D` (draws
  nothing) with only a `push_warning`. Every entry is now re-checked on boot: null, 0×0 or
  placeholder is a `push_error` into the browser console.
* `_load_summary` (`"FRAMES 9/9 PNGs · all imported"`) and `_file_labels`
  (`"idle_01.png 1536×1024"`) are built once and shown by the HUD; `_status_line()` carries the
  **active frame's filename and the size its texture actually loaded at**.
* `_style_sprite()`: `centered = true`, `offset = Vector2.ZERO` (new); `billboard`,
  `shaded = false`, `double_sided = true`, `transparent = true`,
  `alpha_cut = ALPHA_CUT_DISCARD` @ `0.22`, `pixel_size = 0.003160` and
  `cast_shadow = OFF` were already correct for WebGL2 and are now asserted.
* `_anchor_for()` + `_anchors`; `_set_frame()` writes `sprite.position` and the ghost's
  `position` (z `GHOST_DEPTH = −0.004`) instead of `offset`.
* Stage props: `booth_on`/`speakers_on` were already `false` and `stage_props_enabled` is
  `false` in `_build_stage()`; the illustrated Afternoon/Sunset/Night backdrops stay unobstructed
  (re-verified in the browser through a light cycle — see P6). No change needed.

### P3. `godot/scripts/sprite_test/SpriteStageHud.gd`

One new gold `Label` under the key legend showing `_load_summary`, refreshed in `refresh()` —
the line that says whether the illustrated art actually made it into the build.

### P4. `godot/tools/sprite_stage_check.gd` — suite 47 → 69 checks

New `_check_textures()`: the preload table has 9 entries; **all nine PNGs are loaded through
`ResourceLoader.load()` exactly as the Web build does** and must be non-null, non-placeholder and
> 0×0 (9 checks); the timeline holds 10 loaded frames with no `PlaceholderTexture2D`; the HUD
summary starts `FRAMES 9/9`.

Assertions added (23 new, 1 replaced — itemised, which is the RULES requirement):

| # | Assertion |
| --- | --- |
| 1 | `sprite is double-sided (a flipped billboard still draws)` |
| 2 | `transparent blend + 0.22 alpha scissor: the art's own alpha is composited, not discarded` |
| 3 | `the sprite is visible at world z 0.0 — the fighters' plane, not behind the camera` |
| 4 | `pixel_size is non-zero (0.003160 m/px) so the quad has real world size` |
| 5 | `all 9 legacy_feedback PNGs are statically preloaded (9 entries)` |
| 6–14 | `ResourceLoader: <file> → 1536×1024 CompressedTexture2D` ×9 |
| 15 | `the timeline holds 10 loaded frames, none a PlaceholderTexture2D` |
| 16 | `HUD frame summary reports every PNG imported (FRAMES 9/9 PNGs · all imported)` |
| 17 | `the sprite at (0, 0…1.54, 0) sits inside the fight camera's frustum and viewport` |
| 18 | `HUD status line carries the active frame's filename and dimensions (…)` |
| 19 | `the quad is centred on its node origin with a zero pixel offset (no corner maths)` |
| 20 | `the authored sole row 900 lands ON the sand (world y -0.0000 m)` |
| 21 | `the illustrated crown (488 px above the sole) is 1.542 m up (1.542 m)` |
| 22 | `the figure stands above the sand instead of being buried under it` |
| 23 | `every frame's own pivot row lands on the sand (worst idle 0 at +0.0000 m)` |

Removed/replaced: `foot pivot (768.0, 900.0) is placed at the sprite origin`, which asserted
`offset == −pivot` — the exact formula that produced the bug. Its replacement (#19–#23) derives
the sole and crown from the **node's own state** and the picture geometry, so anchoring the figure
under the sand now fails headlessly.

### P5. `.github/workflows/deploy-sprite-preview.yml` — `.nojekyll`

`.nojekyll` was **already written** at `7640f7d` (`touch "$out/.nojekyll"` in the publish step,
before `git init`/`git add -A`, matching `deploy-web.yml`), so item 2 needed no functional change.
A guard was added so a future edit cannot silently drop it:
`test -f "$out/.nojekyll"` immediately after the `touch`, failing the publish step instead of
quietly serving a Jekyll build that eats `_`-prefixed files.

### P6. Verification actually run

Godot 4.5 stable headless (`/tmp/godot/Godot_v4.5-stable_linux.x86_64`), `--headless --path godot
--import` first, in the `work/sprite-visible` worktree based on `7640f7d`:

| Suite | Baseline | After | FAIL |
| --- | --- | --- | --- |
| `headless_roster_check` | 505 | 505 | 0 |
| `live_match_check` | 676 | 676 | 0 |
| `facing_audit` | 310 | 310 | 0 |
| `animation_feel_audit` | 444 | 444 | 0 |
| `sprite_stage_check` | 47 | **69** | 0 |

**This pass was also verified in a real browser, not only headlessly.** The actual `Web Preview`
preset was exported here (`--headless --export-release "Web Preview" …/index.html`; export
templates `Godot_v4.5-stable_export_templates.tpz`), served over HTTP and opened in the Cloud
browser at `?sprite=1` on a 1280×720 canvas:

* **Before the fix**: beach, painted sky, 3D sand, contact ellipse and the full HUD drawn;
  **no Feedback**; `index.pck` contained all nine PNGs; console clean; `CAST` shadow mode also
  produced no fighter shadow (the quad was under the ground).
* **After the fix**: Feedback stands on the sand at the fight camera, sole on the sand line, soft
  contact ellipse under him, walk frames travelling, HUD showing `FRAMES 9/9 PNGs · all imported`
  and the active `file 1536×1024` readout. Re-checked after pressing **L** through
  AFTERNOON → SUNSET: the illustrated backdrop re-grades, the sprite stays visible and the booth
  and speaker towers stay **off** (the prop gate survives a phase change).

Screenshots of the local server were scratch files and are not committed.

### P7. Rules compliance and limitations

* Only `preview/sprite-test` (via `work/sprite-visible`) was written. `git status` on the final
  tree lists exactly four modified files: `godot/scripts/sprite_test/SpriteStageTest.gd`,
  `godot/scripts/sprite_test/SpriteStageHud.gd`, `godot/tools/sprite_stage_check.gd`,
  `.github/workflows/deploy-sprite-preview.yml`.
* `git diff --name-only 7640f7d -- godot/scripts/BaseFighter.gd godot/scripts/fighters
  godot/scripts/match godot/scripts/rhythm godot/scripts/stages godot/scenes/BaseFighter.tscn
  docs` is **empty**: attack frame data, combat/displacement, the 132 BPM walk keys, Crowd Hype,
  the 31 Patois entries and the 22 comic callouts are untouched, and no `/docs` export changed.
* No per-frame allocation added: the new work is `_ready()`-time (preloads, anchors, labels) plus
  the per-swap `Vector3` copy that replaced the per-swap `Vector2` offset write.
* **Not verified**: the GitHub Actions job itself (it needs the preview repository and
  `PREVIEW_DEPLOY_TOKEN`) and the deployed site at
  `https://geefense.github.io/Sound-Clash-Brawl-Preview/?sprite=1`. What *was* verified is the
  same preset built by the same commands, in a browser. Mobile/Chromebook touch buttons and the
  contact-sheet capture on a real device remain an owner check.
* The temporary diagnostic script and both export directories were removed; only `/tmp/godot`
  (the pinned engine) was left behind.

## PART Q — PITCHER-STYLE BOX SEQUENCE & NIGHT BOOT PRESET (2026-11-28, `preview/sprite-test`)

Base: `origin/preview/sprite-test` at **f3222c4** ("Add files via upload", only added
`godot/assets/sprites/stage/jamaican_speaker_2d.png`; PART P's `5e4c58a` is its parent chain).
Work branch: `work/box-pitcher` (the branch `preview/sprite-test` itself is checked out by another
chat's worktree, so this pass could not check it out locally; the pushed commit is the same
lineage, fast-forward from f3222c4).

### Q1. What the reference video actually contains

`artifacts/sound-clash/art-source/references/Feedback_Baseball_Pitch_BOX_Lean_Comparison.mp4`
(also at the repository root as `Feedback_Baseball_Pitch_BOX_Lean_Comparison.mp4`; 703,743 bytes,
1600×540, H.264, 60 fps, 10.78 s, two side-by-side panels). It was decoded with the
`imageio-ffmpeg` 9.0.2 binary in a throwaway venv (no system ffmpeg in this VM) at 2 fps and every
frame was read. The two panels — red **"A TOUCH MORE LEAN"** and grey **"PREVIOUS SUBTLE LEAN"** —
play the SAME five labelled poses, each with the footer `POSE / TIMING TEST · APPEARANCE PENDING`
(the knee lift panel says `APPEARANCE CLEANUP STILL PENDING` / `KNEE LIFT - MOVEMENT CANDIDATE`):

| # | on-screen label | beat in the BOX |
| --- | --- | --- |
| 1 | `1 - KNEE LIFT` | startup: pitcher leg lift, support foot planted |
| 2 | `2 - STRIDE OUT` | startup: front leg strides out, rear foot still planted |
| 3 | `3 - PLANT` | startup: weight arrives over the plant |
| 4 | `4 - BOX` | active: the oversized open palm makes contact |
| 5 | `5 - FOLLOW-THROUGH` | recovery: the arm and body rotate through |

**No MP4 frame is used as a runtime texture.** The video was read only to fix the pose ORDER; the
runtime art is the original transparent PNGs in Q2.

### Q2. Pose → original transparent PNG (byte-identical copies, SHA-256)

All five were copied with `cp` into `godot/assets/sprites/legacy_feedback/` and verified with
`sha256sum` against the source. Nothing was resampled, cropped, recoloured or re-encoded.

| runtime file | source path in this repository | canvas | figure px | SHA-256 |
| --- | --- | --- | --- | --- |
| `box_01_knee_lift.png` | `artifacts/sound-clash/art-source/references/Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png` (same bytes as `art-source/feedback/box-handoff-2026-11-13/Subtle lean knee-lift sprite.png` and `godot/assets/sprites/feedback/box-footoff-ground-2026-11-15/…`) | 1024×1536 | 1204 | `66503f8e41cfef8853ea89c2e9d23c55a23c2c0e56f22f5ee898cc9e4f832efc` |
| `box_02_stride_out.png` | `artifacts/sound-clash/art-source/feedback/box-handoff-2026-11-13/Pitcher-inspired stride-out windup pose.png` | 1024×1536 | 1156 | `649dc9571a5907e0f4881eed98e60ad2fe3a3cc188cf0885a706c968863f48ad` |
| `box_03_plant.png` | `artifacts/sound-clash/art-source/feedback/box-handoff-2026-11-13/Rear-view stride with looping mic cable.png` | 1024×1536 | 1182 | `822c9cb19b412b369164c994fedea410d7b416ca2a671dd21bb93c776a52325d` |
| `box_04_contact.png` | `godot/assets/sprites/feedback/aligned/13_box_palm.png` (the pack's oversized-palm BOX) | 1536×1024 | 487 | `40fd81c2efec60b918a8db253fb2dd52e96b0dd74ed7d10c73dbf522d28e95f2` |
| `box_05_followthrough.png` | `godot/assets/sprites/feedback/aligned/14_followthrough.png` | 1536×1024 | 486 | `83345247bad8d195e96cda35ef916f58174bd34f352708b47eb2fda66c0c31b3` |

Removed from the folder because they are superseded (their sources are untouched):
`box_01_windup.png` ← `aligned/12_backhand_windup.png`, `box_02_contact.png` ←
`aligned/13_box_palm.png`, `box_03_followthrough.png` ← `aligned/14_followthrough.png`.
`guard_01.png` (a copy of `aligned/08_block.png`) is **no longer in the loop** but was left on disk
as unused pack art; it is still inside the preview pack.

#### Missing-drawing report (explicit)

* **Pose 3 `PLANT` has no original transparent PNG of its own in this repository.** No file is
  drawn or named as the video's plant; `box_03_plant.png` above is the closest available original
  (a full-resolution 1024×1536 rear-view stride with the mic cable looping, from the same
  2026-11-13 handoff batch). **Missing file: a dedicated `Feedback_BOX_Pitcher_PLANT.png`
  (pose 3) — it does not exist on disk.** The sequence therefore uses the stride/plant originals
  as a pair; if the owner redraws pose 3, only `box_03_plant.png` needs replacing.
* Other candidates inspected and **not** used: `Knee-Lift Pitcher with Coiled Mic Cable.png` and
  `Subtle Lean Knee-Lift Windup.png` (duplicate knee-lift variants of pose 1),
  `Rear-view windup sprite with cable wraps.png` (1536×1024 canvas, figure drawn small),
  `Stride pose with two loose mic loops.png` (**unusable: no real alpha — the background is baked
  in as a noisy blob**), and `Five-pose microphone and slap continuity sheet.png` (a composite
  contact sheet on a white background, not a transparent single frame).
* The video's own footers still say *appearance pending / cleanup still pending*: cross-pose mic
  hand, cable continuity and the 08_block cable review remain the owner's art call and were **not**
  touched here.

### Q3. Timeline: the authored 9 / 4 / 18 ticks, with no trailing block pose

The loop is now `idle → walk 0…3 → box 0…4 → idle` (ten entries; the old `guard 0` and `pause 0`
entries — `08_block.png` / `guard_01.png` — are gone, so the follow-through recovers straight into
`idle_01.png`).

| frame | file | ticks | hold |
| --- | --- | --- | --- |
| box 0 | `box_01_knee_lift.png` | 3 | 0.0500 s |
| box 1 | `box_02_stride_out.png` | 3 | 0.0500 s |
| box 2 | `box_03_plant.png` | 3 | 0.0500 s |
| box 3 | `box_04_contact.png` | **4 active** | 0.0667 s |
| box 4 | `box_05_followthrough.png` | **18 recovery** | 0.3000 s |

Nine startup ticks are split evenly across the three windup poses (3 × 50 ms = 150 ms), so the
palm-contact frame starts **exactly on tick 9, the first active tick**; the table is now generated
from `TICK = 1/60`, `BOX_WINDUP_TICKS = 3`, `BOX_ACTIVE_TICKS = 4`, `BOX_RECOVERY_TICKS = 18`
instead of hand-typed seconds. BOX total is 31 ticks = 516.7 ms; the whole loop is 1.880 s.
`sprite_stage_metrics.gd` prints exactly that: illustrated 150.0 / 66.7 / 300.0 ms against the live
`BaseFighter` `strong` (BOX) 9 / 4 / 18 ticks — the holds are the runtime phases, not invented
animation timing.

### Q4. Anchoring and the two canvas scales

Pivots are **measured from each frame's own alpha channel** (alpha ≥ 0.22, the runtime scissor):
the widest run of opaque columns in the bottom 8 rows is the grounded shoe (the thin run next to it
in boxes 3/4 is the mic-cord loop on the floor, so the cord can never become the anchor), its
centre column is the pivot x and its lowest row the sole line. The quad stays `centered` with
`offset = Vector2.ZERO`, so the only placement is the node position:

| frame | measured pivot (px) | pixel_size | node anchor (m) | rendered figure |
| --- | --- | --- | --- | --- |
| box 0 knee lift | 424.0, 1406 | 0.0012807 | (+0.1127, +0.8171, 0) | 1.542 m |
| box 1 stride out | 220.0, 1351 | 0.0012807 | (+0.3740, +0.7467, 0) | 1.481 m |
| box 2 plant | 218.5, 1356 | 0.0012807 | (+0.3759, +0.7531, 0) | 1.514 m |
| box 3 contact | 901.0, 898 | 0.0031598 | (−0.4203, +1.2197, 0) | 1.539 m |
| box 4 follow-through | 912.0, 900 | 0.0031598 | (−0.4550, +1.2260, 0) | 1.536 m |

The pitcher set is drawn on a 1024×1536 canvas at 2.4× the pack's pixel height, so **one** global
`pixel_size` cannot place both: at the pack's 0.003160 m/px the knee lift would render 3.80 m tall.
Each frame therefore declares its canvas scale (`px` in `FRAMES`): `PITCHER_PIXEL_SIZE =
1.542 / 1204` for the three 1024×1536 frames, `PIXEL_SIZE = 1.542 / 488` for idle, walk, contact
and recovery. The number is per ART SET, never per frame of the same set, so the stride and plant
poses keep their own drawn size (1.48 m / 1.51 m lunging) instead of being stretched to 1.542 m.
Every frame's sole lands on world y 0 (worst 0.0000 m, asserted per frame).

Two consequences recorded honestly, both art issues rather than code issues:

* The support shoe of each drawing sits on the actor origin, so the pitch set advances the body
  over the plant while the pack's contact/follow-through drawings (drawn right of their canvas
  centre) put the torso on the other side of the axis: the figure shifts horizontally between
  box 2 and box 3. Measured pivots are the requested anchoring; the drift is in the drawings.
* `sprite_stage_metrics.gd`'s `m` columns use the pack scale, so its box 0–2 rows must be read in
  px (it now says so in its own output).

### Q5. NIGHT is the boot preset

`light_mode` defaults to **2** (`PHASES[2]`, "Late-Night Sound Clash") instead of 0. `cycle_light`
is unchanged (`(mode + 1) % 3`), so **L walks Night → Afternoon → Sunset → Night** as asked.
Booth, speakers and FX stay off (`stage_props_enabled = false`, `booth_on = false`,
`speakers_on = false`), and the camera is still the match fight lens (30°, 4.10 m). The HUD legend
now reads `FX OFF · one actor · fight camera · NIGHT.`

### Q6. Tests

Run headless from `godot/` with `/tmp/godot/Godot_v4.5-stable_linux.x86_64 --headless --path .
--script res://tools/<suite>.gd` after `--import`.

| Suite | Baseline | After | FAIL |
| --- | --- | --- | --- |
| `headless_roster_check` | 505 | 505 | 0 |
| `live_match_check` | 676 | 676 | 0 |
| `facing_audit` | 310 | 310 | 0 |
| `animation_feel_audit` | 444 | 444 | 0 |
| `sprite_stage_check` | 69 | **87** | 0 |

`sprite_stage_check` went 69 → 87 (+18 checks: 16 new assertions, and the old single
"one pixel_size for every frame" assertion replaced by three). Every changed/new assertion:

1. Replaced "the loop order is idle → two steps → BOX → guard → pause" with "idle → two steps →
   the five BOX poses → idle".
2. Replaced "one pixel_size for every frame (no per-frame rescaling)" with three checks: every
   frame declares its canvas scale; only the three 1024×1536 windup poses rescale; every BOX frame
   is drawn at human scale (prints 1.54 / 1.48 / 1.51 / 1.54 / 1.54 m).
3. "every frame's own pivot row lands on the sand" now uses each frame's own pixel_size.
4. `all 9 legacy_feedback PNGs are statically preloaded` → `all 10 …`.
5. `HUD frame summary reports every PNG imported` now expects `FRAMES 10/10`.
6. `holds preserve the authored timing` now asserts 3/60 at box 0, 4/60 at box 3, 18/60 at box 4
   (and still 0.2273 s for the walk keys).
7. `loop is 2.221 s` (guard + pause) → `1.880 s` (no guard, no pause).
8. NEW `the loop still holds ten entries (10)`.
9. NEW `BOX is the five-pose pitcher sequence in the reference order` (file names from the live
   `resource_path`s, not the table under test).
10. NEW `the five BOX entries are box 0…4`.
11. NEW `windup is 9 startup ticks over three poses (150.0 ms = 3 × 50 ms)`.
12. NEW `palm contact holds 4 active ticks (66.7 ms)`.
13. NEW `follow-through holds 18 recovery ticks (300.0 ms)`.
14. NEW `palm contact begins exactly on tick 9, the first active tick (150.00 ms into BOX)` —
    measured from cumulative holds and requiring the frame at that instant to be
    `box_04_contact.png`.
15. NEW `the trailing 08_block / guard_01 pose is gone from the loop`.
16. NEW `the follow-through recovers directly into idle 0`.
17. NEW `the stage boots on NIGHT (light_mode 2 = PHASES[2])`.
18. NEW `Arena3D is showing the night rig on boot (Late-Night Sound Clash)`.
19. NEW `the LIGHT button reads NIGHT on boot (LIGHT: NIGHT   [L])`.
20. NEW three-step L cycle: `NIGHT → AFTERNOON`, `AFTERNOON → SUNSET`, `SUNSET → NIGHT`.
21. NEW `every frame declares its canvas scale (pack/walk 0.003160 m/px, pitcher set 0.001281 m/px)`.

Also updated, outside the suites: `sprite_stage_metrics.gd` now carries the ten frames with the
measured pivots, reports BOX as 3 windup + 1 active + 1 recovery drawings, and warns that its `m`
columns are pack-scale. `SpriteStageHud.gd` reads `FRAMES 10/10 PNGs` and the NIGHT legend.

### Q7. Browser verification (Cloud browser, real WebGL2)

The real `Web Preview` preset was exported (`--headless --export-release "Web Preview"
/tmp/d924-box/web/index.html`, export templates 4.5.stable) and served on port 3000; the Cloud
browser opened `?sprite=1` at 1280×720. `strings index.pck | grep legacy_feedback` lists all ten
frames. On screen:

* **boot**: NIGHT backdrop, Feedback standing on the sand at the fight camera, sole on the sand
  line, contact ellipse, HUD `LIGHT: NIGHT`, `BOOTH: OFF`, `SPEAKERS: OFF`, `CAMERA: FIGHT 30°`,
  `FRAMES 10/10 PNGs · all imported`.
* **SPACE pause + → 5 steps**: the knee-lift windup (`box 0`).
* **+3 steps**: the palm-contact BOX frame, feet planted on the sand.
* **+1 step**: the follow-through.
* **P**: the in-game contact sheet composes `CONTACT SHEET · 10 frames · 1561×168 px …
  user://sprite_stage_contact.png (ok)` — idle, the four walk keys and the five pitcher poses, in
  order, with no block pose.
* **Console**: no errors. Only two kinds of warning: Chrome's `GPU stall due to ReadPixels`
  performance note and the `AudioContext was not allowed to start` autoplay policy notice.

Screenshots were scratch files under `/tmp` plus `artifacts/box-*.png` in the chat workspace and are
**not** committed.

### Q8. Rules compliance and limitations

* Only `preview/sprite-test` was written (through `work/box-pitcher` at f3222c4). Binary changes:
  five added PNGs and three removed `legacy_feedback` copies plus their `.import` files; text
  changes: `SpriteStageTest.gd`, `SpriteStageHud.gd`, `tools/sprite_stage_check.gd`,
  `tools/sprite_stage_metrics.gd`, `AGENTS.md`, `godot/AGENTS.md`.
* `git diff --name-only f3222c4 -- godot/scripts/BaseFighter.gd godot/scripts/fighters
  godot/scripts/match godot/scripts/rhythm godot/scripts/stages godot/scenes docs` is **empty**:
  attack frame data, combat/displacement, the 132 BPM walk keys, Crowd Hype, the 31 Patois entries,
  the idle and walk frames and every `/docs` export are untouched.
* No per-frame allocation: the only new work per swap is one float write (`pixel_size`) and the
  ghost now keeps the outgoing frame's own scale/position instead of the incoming anchor.
* Push is fast-forward only (`f3222c4..<commit>` on `preview/sprite-test`); `/tmp/d924-box` and the
  local server were removed after the screenshots.
* **Not verified**: the GitHub Actions job (`Deploy Sprite Preview`) and the deployed site at
  `https://geefense.github.io/Sound-Clash-Brawl-Preview/?sprite=1` — they need the preview
  repository and `PREVIEW_DEPLOY_TOKEN`. What was verified is the same preset, built by the same
  command, in a browser. Chromebook/iPhone touch buttons and the real-device contact-sheet capture
  remain an owner check. The plant pose and the horizontal drift noted in Q4 are art limitations,
  not verified fixes.

## PART R — BOX-ONLY PREVIEW LOOP & 0.55× REVIEW PLAYBACK (2026-11-28, `preview/sprite-test`)

Owner request, executed autonomously: isolate the five-pose pitcher BOX in `SpriteStageTest` so the
idle and walk art — whose microphone cord does not match the pitcher set's — never plays between
reps, slow the default playback to 0.55× so the wind-up, plant, palm contact and follow-through can
be read in motion, and put a 0.55× / 1.00× toggle on the HUD while keeping the NIGHT stage, the
fight-camera distance, booth off, speakers off and FX off. Baseline: `origin/preview/sprite-test` =
`f5e10da` (PART Q), HEAD confirmed equal to the remote before any edit. This part supersedes Q3,
Q6 and Q7 for the loop's CONTENTS and playback rate; every other finding in PART Q still stands,
including the measured pivots, the two canvas scales and the 9 / 4 / 18 tick authorship.

### R1. The loop is the BOX alone, and nothing else

* `FRAMES` in `godot/scripts/sprite_test/SpriteStageTest.gd` is now six entries: `box 0` … `box 4`
  followed by `rest 0`. The idle entry and the four walk entries are gone, so the frames with the
  mismatched cord can no longer appear in, or between, reps.
* The five `preload`s and the `idle_01` / `walk_01…04` keys of `FRAME_TEXTURES` were removed with
  them (10 → 5), so an unplayed frame is no longer a hard build dependency of the scene. It is NOT
  removed from the shipped bytes: the `Web Preview` preset's `include_filter` is empty (everything
  except a short exclude list) and `assets/sprites/legacy_feedback/*` is not excluded, so the
  preview PCK still carries all ten PNGs while the loop loads five. `strings index.pck | grep -c
  idle_01.png` = 4 confirms it; nothing depends on it, and no preset was edited. The PNGs
  themselves are **untouched on disk** in
  `godot/assets/sprites/legacy_feedback/` (`idle_01.png`, `walk_01_contact_a.png`,
  `walk_02_pass_a.png`, `walk_03_contact_b.png`, `walk_04_pass_b.png` + `.import`), still excluded
  from the production `Web` preset, and still available to the wider stage work.
* The four walk keys were also the only frames that moved the preview actor; with them gone
  `_walk_flags` is all zero and `root_x` stays 0, so the actor is anchored in place for the whole
  loop. The footwork / manual-speed controls remain in the HUD for the wider stage work but no
  longer affect this loop — they scale a travel that no frame performs.
* Everything the request protects is untouched: the five pitcher PNGs and their `.import` files,
  `BaseFighter.gd`, attack frame data, combat/displacement, 132 BPM, Crowd Hype, the 31 Patois
  entries. `git diff --name-only f5e10da -- godot/assets/sprites godot/scripts/BaseFighter.gd
  godot/scripts/fighters godot/scripts/match godot/scripts/rhythm godot/scripts/stages
  godot/scenes docs` is empty.

### R2. Timeline: 9 / 4 / 18 ticks plus one clean rest beat

| # | entry | file | canvas px | pivot | hold | ticks @60 Hz |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | `box 0` | `box_01_knee_lift.png` | 1024×1536 | (424, 1406) | 0.0500 s | 3 startup |
| 1 | `box 1` | `box_02_stride_out.png` | 1024×1536 | (220, 1351) | 0.0500 s | 3 startup |
| 2 | `box 2` | `box_03_plant.png` | 1024×1536 | (218.5, 1356) | 0.0500 s | 3 startup |
| 3 | `box 3` | `box_04_contact.png` | 1536×1024 | (901, 898) | 0.0667 s | 4 active |
| 4 | `box 4` | `box_05_followthrough.png` | 1536×1024 | (912, 900) | 0.3000 s | 18 recovery |
| 5 | `rest 0` | `box_05_followthrough.png` (same texture) | 1536×1024 | (912, 900) | 0.2273 s | half a 132 BPM beat |

* Palm contact still begins exactly on tick 9 (150.0 ms into BOX): the three windup holds are
  unchanged at 3 ticks each, and the contact entry's own hold is unchanged at 4.
* The rest beat is a timeline entry rather than a longer hold on `box 4`, so the authored 18
  recovery ticks stay their own readable number. It names the follow-through's OWN texture, so
  `_set_frame`'s texture comparison returns early: the hold swaps no texture, writes no anchor and
  copies no ghost — still zero allocations per frame, and no new drawing was invented.
* Loop length is **0.744 s** (was 1.880 s with idle + walk + BOX): 0.5167 s of BOX + 0.2273 s of
  rest. At the 0.55× boot rate one rep takes 1.353 s of wall clock.
* The rest beat is half a beat of the project's 132 BPM (0.2273 s — the same hold the four walk
  keys used), chosen so a rep ends on a still pose instead of cutting from recovery straight into
  the knee lift, without stalling the review loop.

### R3. Playback rate: 0.55× review by default, S toggles 1.00×

* `PLAYBACK_REVIEW = 0.55`, `PLAYBACK_FULL = 1.0`, `var review_speed: bool = true`, and
  `playback_rate()` returns one or the other. `_process` multiplies its clock once:
  `var dt := delta * playback_rate()`.
* The rate is a multiplier on the clock and never a re-time: the holds are authored constants, so
  the 9 / 4 / 18 proportions are identical at either speed. The check asserts exactly that by
  comparing `_durations` before and after a toggle.
* **S** is the new hotkey (`KEY_S: toggle_speed()`); the old **Z** binding is kept as an alias, and
  the HUD button / legend name S. No F-key is bound, and S is free in this scene (the match's S =
  block is not reachable from the sprite-stage boot).
* The HUD carries the rate in three places: the button reads `RATE: 0.55× REVIEW   [S]` /
  `RATE: 1.00× FULL MATCH   [S]` next to `PAUSE … [SPACE]`, `◀ PREV FRAME [←]` and
  `NEXT FRAME ▶ [→]`; the legend reads `FX OFF · one actor · fight camera · NIGHT · BOX-only loop.
  S = 0.55× review / 1.00× full match. Touch or keys; no F-keys are bound.`; and the live status
  line ends `… · 0.55× review · speed 1.62 m/s · loop 0.74 s · PAUSED`.
* NIGHT remains the boot preset (`light_mode = 2`, L still walks Night → Afternoon → Sunset), the
  camera is still the 30° / 4.10 m fight lens, and booth, speakers and FX stay off.

### R4. HUD fix required by the request: the status line was off-screen in the browser

The status label was a free child of the CanvasLayer at `position = Vector2(12, 700)`. The layer is
laid out in the stretched 1152×648 base, so y 700 mapped below the visible area: the pose / tick /
rate readout was **never visible in the Web preview** (PART Q's browser notes recorded the label as
not visible but did not fix it). Since the request asks for the active playback speed to be shown on
the HUD, the label now sits inside the control panel (`column.add_child(_status)`, word wrap,
470 px minimum width) directly under PAUSE / RATE / PREV / NEXT, where it cannot be clipped and the
panel stays no wider than its legend. Verified readable in the browser at 1280×760 (R6).

### R5. Tests

Run headless from `godot/` with `/tmp/godot/Godot_v4.5-stable_linux.x86_64 --headless --path .
--script res://tools/<suite>.gd` after `--import`.

| Suite | Baseline (f5e10da) | After | FAIL |
| --- | --- | --- | --- |
| `headless_roster_check` | 505 | 505 | 0 |
| `live_match_check` | 676 | 676 | 0 |
| `facing_audit` | 310 | 310 | 0 |
| `animation_feel_audit` | 444 | 444 | 0 |
| `sprite_stage_check` | 87 | **94** | 0 |

`sprite_stage_check` 87 → 94 is +7 net: five assertions replaced, one removed, thirteen added
(nine net-new after the five replacements). Every changed, removed and new assertion:

**Replaced (5):**

1. `pixel_size is the live 3D idle height over the illustrated idle` → `the boot frame (knee lift)
   draws at the pitcher set's own scale (0.001281 m/px)` — the boot frame is no longer the idle.
2. `pixel_size is non-zero (…)` → `the boot frame overrides the quad's pack-scale default (0.001281
   vs 0.003160 m/px)`.
3. `ResourceLoader: idle_01.png → 1536×1024` (and the four walk keys) → `idle_01.png is not
   preloaded by the BOX-only loop` (and the same for `walk_01_contact_a`, `walk_02_pass_a`,
   `walk_03_contact_b`, `walk_04_pass_b`). The five BOX `ResourceLoader` lines are unchanged.
4. `the timeline holds 10 loaded frames` → `the timeline holds 6 entries (five drawings), none a
   PlaceholderTexture2D`.
5. `HUD frame summary reports every PNG imported (FRAMES 10/10)` → `FRAMES 5/5`.

**Changed (16):**

6. Loop order: `idle → two steps → BOX → idle` → `the loop is the five BOX poses plus one rest
   beat, and nothing else (["box 0" … "rest 0"])`.
7. `loop is 1.880 s` → `loop is 0.744 s (BOX → rest beat → BOX again, not the old 1.88 s idle/walk
   cycle)`.
8. `holds preserve the authored timing (132 BPM walk keys; BOX 9/4/18)` → `holds preserve the
   authored 9/4/18 BOX ticks plus a half-beat rest`, now read at indices 0 / 3 / 4 / 5.
9. `only the four walk keys carry the preview actor's own travel` → `no frame in the loop travels
   (the four walk keys are gone)` (4 → 0).
10. Sole on sand: derived from the boot frame's 1204 px figure instead of the idle's 488 px, so it
    now reads `world y -0.0000 m` (was measuring the stride-out frame and failing at −0.0704 m).
11. Crown: `(488 px above the sole) is 1.542 m up` → `(1204 px above the sole) is 1.542 m up
    (1.542 m)`.
12. Life-size check indexes the BOX frames from 0 instead of 5 (still prints 1.54 / 1.48 / 1.51 /
    1.54 / 1.54 m).
13. `the loop still holds ten entries` → `the loop holds six entries: five BOX poses + the rest
    beat`.
14. `the five BOX entries are box 0…4` → `the five BOX entries open the loop as box 0…4`.
15. Windup / contact / recovery holds read at indices 0–2 / 3 / 4 instead of 5–7 / 8 / 9.
16. `palm contact begins exactly on tick 9` now measures from the loop start (no idle offset).
17. `the follow-through recovers directly into idle 0` → `the follow-through holds a clean rest beat,
    then the loop repeats the knee lift` (asserts `box 4` → `rest 0` → `box 0`).
18. HUD status line: `idle_01.png` / `1536×1024` → `box_01_knee_lift.png` / `1024×1536`.
19. `next frame steps one key at a time` now steps modulo 6 instead of 10.
20. Capture strip: threshold `>640` → `>1000` and message `strip is 1069×168 px (six cells: the
    five BOX poses + the rest beat)`.
21. The check now freezes the loop on `box 0` (`paused`, `_cursor`, `_frame_age`, `_set_frame(0,
    true)`) before the static assertions, which read the live node's placement and status line; the
    boot pose holds only 50 ms now, so without the freeze they measured the stride-out.

**Removed (1):**

22. `0.25× playback is its own control` — the 0.25× flag is gone, replaced by the 0.55× / 1.00× rate
    assertions below. `pause holds the loop` is kept and `pause resumes the loop` was added.

**New (13, of which 5 replaced the idle/walk `ResourceLoader` lines):**

23. `the idle and walk frames are absent from the loop (none present)` — scans the live frame
    textures for any `idle_*` / `walk_*` file.
24. `the loop boots at 0.55× review speed (0.55× review)`.
25. `S switches to 1.00× full match speed (1.00× full match)`.
26. `the rate change re-times nothing: every authored hold is identical at 1.00×`.
27. `S again returns to 0.55× review speed`.
28. `the rest beat reuses the follow-through texture, so the hold swaps nothing and allocates
    nothing`.
29. `HUD status line shows the active playback speed alongside the pose (… 0.55× review …)`.
30. `pause resumes the loop`.

Also updated outside the suites: `tools/sprite_stage_metrics.gd` now states in its header and in
its timing report that the runtime loop is the five BOX poses + a 0.2273 s rest beat at a 0.55× boot
rate, and that its idle / walk rows are kept only as evidence for the walk-slide measurements.
`SpriteStageHud.gd` carries the RATE button, the new legend and the repositioned status label.

### R6. Browser verification (Cloud browser, real WebGL2)

The real `Web Preview` preset was exported (`--headless --export-release "Web Preview"
/tmp/d924-box-preview/index.html`, templates 4.5.stable) and served on port 3000; the Cloud browser
opened `?sprite=1&v=3` at 1280×760. On screen:

* **boot**: NIGHT backdrop, the pitcher figure standing on the sand at the fight camera, contact
  ellipse, `LIGHT: NIGHT`, `BOOTH: OFF`, `SPEAKERS: OFF`, `CAMERA: FIGHT 30°`, `SPRITE: UNSHADED`,
  `FX OFF · one actor · fight camera · NIGHT · BOX-only loop.`, `FRAMES 5/5 PNGs · all imported`.
* **RATE**: `RATE: 0.55× REVIEW   [S]` on boot; **S** → `RATE: 1.00× FULL MATCH   [S]` and the
  status line `… · 1.00× full match …`; **S** again → back to `0.55× review`.
* **SPACE pause + step**: `PAUSE: ON`, status `box 0 · box_01_knee_lift.png 1024×1536 · tick 5 ·
  camera fight 30° · shadow ellipse · 0.55× review · speed 1.62 m/s · loop 0.74 s · PAUSED`. → six
  times: stride-out, plant, palm contact, follow-through, the rest hold (same follow-through), knee
  lift — no idle and no walk frame anywhere.
* **P**: the in-game contact sheet composes `CONTACT SHEET · 6 frames · 1069×168 px ·
  user://sprite_stage_contact.png (ok)` — the five BOX drawings plus the repeated follow-through
  hold, with no idle, walk or guard pose.
* **Console**: zero errors. Only Chrome's `AudioContext was not allowed to start` autoplay notice
  and the `GPU stall due to ReadPixels` performance warning. Network: `index.pck`, `index.wasm`,
  `index.js` and the fonts all 200 (or 304 revalidated).

Screenshots live in the chat workspace as untracked `artifacts/boxonly-*.png` (boot, paused, rate
1.00×, rate 0.55×, six step frames, contact sheet) and are **not** committed.

### R7. Rules compliance and limitations

* Only `preview/sprite-test` was written, through the local worktree at `work/box-pitcher`. Text
  changes: `godot/scripts/sprite_test/SpriteStageTest.gd`, `godot/scripts/sprite_test/
  SpriteStageHud.gd`, `godot/tools/sprite_stage_check.gd`, `godot/tools/sprite_stage_metrics.gd`,
  `AGENTS.md`, `godot/AGENTS.md`. No PNG, `.import`, scene, `project.godot` or export preset was
  modified; `/docs` is not committed.
* Zero per-frame allocations preserved: preloads are static, the timeline stays packed arrays, the
  rest entry reuses its neighbour's `Texture2D` so `_set_frame` early-returns, and the only new work
  in the hot path is one float multiply (`delta * playback_rate()`).
* Push is fast-forward only; the local server and `/tmp/d924-box-preview`, `/tmp/d924-import.log`,
  `/tmp/d924-export.log`, `/tmp/d924-serve.log`, `/tmp/d924-old-names.txt` and
  `/tmp/d924-new-names.txt` were removed after the run.
* **Not verified**: the GitHub Actions `Deploy Sprite Preview` run and
  `https://geefense.github.io/Sound-Clash-Brawl-Preview/?sprite=1` — they need the preview repository
  and `PREVIEW_DEPLOY_TOKEN`, so the auto-deploy hand-off is unobserved from here. The rate toggle
  was verified through HUD state and the headless hold comparison, not by timing frames in the
  browser. Chromebook / iPhone touch buttons and real-device capture remain an owner check. The
  PLANT pose is still the closest-original substitution recorded in Q2.

## PART S — 2D JAMAICAN SPEAKER WALLS & THE DUAL-ROW LED VU BAR (2026-11-29, `preview/sprite-test`)

### S0. Baseline and what the owner uploaded

`git fetch origin --prune` plus the explicit refspec fetch (`git fetch origin
'refs/heads/preview/sprite-test:refs/remotes/origin/preview/sprite-test' --force`, because a plain
`origin` fetch does not move this branch here) put `origin/preview/sprite-test` at
`f0a493e08672358740774df13bd6a5e9993f74c1`. The worktree at `.pst` was reset to it on
`work/box-pitcher`; the chat-root HEAD stayed on `freebuff/d924746c0cb94ad7ed05ab41`.

`f0a493e` is `Add files via upload` — **one file, `godot/assets/sprites/led_vu_bar.png`, 335 554
bytes** (`git show --stat`). `c5c7e70` (PART R) is its parent, and `jamaican_speaker_2d.png` had
already arrived in `01e447c`/`f3222c4`. So the recorded baseline is PART R's verified green run —
roster 505, live 676, facing `ALL FACING CHECKS PASSED`, feel 444, **sprite_stage 94**, 0 FAIL —
and no code between that run and `f0a493e` can have changed a count: the commit adds a PNG and no
`.gd`, `.tscn`, `.tres`, `.import` or `project.godot`. `--import` ran clean and generated the one
missing sidecar (`led_vu_bar.png.import`).

### S1. Mounting the 2D Jamaican walls

`godot/assets/sprites/stage/jamaican_speaker_2d.png` is 1152×1366 RGBA. Measured off its own alpha
(threshold 0.22, the same scissor the fighter uses): the drawn cabinet spans **rows 27…1337 and
columns 31…1118** — a 1311 px tall, 1088 px wide stack. Corners are `(0,0,0,0)`, there are **zero
near-white opaque pixels**, and there is no baked white plate, so nothing needed keying out.

* **Scale**: one number for the whole wall — `SPEAKER_WALL_HEIGHT_M / SPEAKER_WALL_FIGURE_PX` =
  2.85 / 1311 = **0.002174 m/px** (a 2.85 m sound-system stack inside the requested 2.7–3.0 m, and
  2.37 m wide at that scale). Never a per-frame or per-wall number.
* **Seat**: `wall_anchor_y()` puts the MEASURED sole row (1337) exactly on world y 0 with the same
  centred-quad maths as `_anchor_for` — `(row − h/2)·px`. The check re-measures the row from the PNG
  and reports **+0.0000 m** error on both walls.
* **Placement**: `X = ±3.3`, `Z = −4.5`, `rotation.y = ∓12°` (the same inward angle the arena's
  delivered 3D towers use). Behind the fighters' z 0 plane, in front of the painted backdrop at
  z −15, inside the 24 × 18 m sand plane.
* **Why X is 3.3 and not the brief's example 3.5–4.2**: the fight camera at z −4.5 sees ±4.10 m, so
  a 2.37 m wall centred at ±3.6 puts **79 % of its width outside the frame** on each side — two
  slivers instead of a pair. ±3.6 was tried first and rejected on the rendered frame; at ±3.3 both
  stacks read as walls (≈82 % of each visible) and their inner edges land **0.98 m** from Feedback's
  centre line at his own depth, clear of his silhouette.
* **Drawing**: two `Sprite3D`s under one `SpeakerWalls` node, `BILLBOARD_DISABLED` (a billboard would
  cancel the inward yaw every frame), unshaded, double-sided, transparent blend with a 0.22 alpha
  scissor, linear+mipmap filter, no cast shadow, no per-frame writes. They keep the art's own colour
  in every preset — `_apply_presentation()` still tints only the fighter.

`R` gates the pair through `toggle_speaker_walls()` and they are **ON at boot**. The arena's
delivered **3D towers moved to `Y`** (`toggle_speakers()`, still OFF by default) and the 3D booth
stays `E`/OFF, so the old clashing props remain off and the boot state of the shipped match stage is
unchanged (`stage_props_enabled = false` still gates them all).

### S2. The dual-row LED VU bar

The upload landed at `godot/assets/sprites/led_vu_bar.png`; it was `git mv`'d to the path the task
names, **`godot/assets/sprites/ui/led_vu_bar.png`** (byte-identical, 2172×724 RGBA), and its
generated `.import` sidecar is committed with it — an asset without its sidecar is exactly what makes
a Web export ship a `PlaceholderTexture2D`.

Its background is already **alpha-transparent, not white**: corners `(0,0,0,0)`, no near-white
opaque pixel anywhere, so nothing was keyed. Measured content: columns 107…2066, and exactly **two**
opaque bands, rows **265–333** and **392–460** (dual row confirmed: two runs, 69 px each, a 58 px
gap). `SpriteStageTest` preloads it (`TEX_LED_VU`) and hands that same object to the HUD, which
previews it through an `AtlasTexture` cropped to `VU_REGION = (107, 265, 1960, 196)` at (10, 540),
300×30, captioned `LED VU · dual row L/R · led_vu_bar.png 2172×724`. It is a read-only
`TextureRect` (`MOUSE_FILTER_IGNORE`), it sits below the panel and left of the contact strip, and
the check asserts its global rect intersects **no** button. It is a static preview of the delivered
art, not a live meter.

### S3. HUD changes the walls forced

1. **`R` / `Y` split** — `2D WALLS: ON   [R]` and `3D TOWERS: OFF   [Y]` are separate buttons and
   separate gates; the legend and the status line name both.
2. **The control panel was 807 px of the 1280 px frame.** As one unwrapped legend line it forced the
   whole `VBoxContainer` to the legend's width, covering the entire screen footprint of the left
   speaker wall — the panel hid the stage it exists to show. The legend now autowraps at 470 px, the
   same width as the status line, and the panel is **486 px**. A check asserts it stays under half
   the frame.
3. **`O` collapses the HUD** (`toggle_hud()`, also a `HUD: ON   [O]` button) to one `SHOW HUD   [O]`
   button, and back. This is a capture affordance, added because the requested screenshot — Feedback
   flanked by both walls — cannot be framed with a 486 px panel over the left stack; the button keeps
   it usable on a touch-only Chromebook or iPhone. Playback, gates and camera are untouched.

### S4. New headless assertions (sprite_stage 94 → 125)

`tools/sprite_stage_check.gd` gained `_check_speaker_walls`, `_check_led_vu` and three image probes
(`_alpha_bbox`, `_alpha_bands`, `_row/_col_has_alpha`, `_dims`), all driven from the **PNG's own
alpha** and the nodes' own transforms rather than from the scene's constants:

* the wall PNG preloads as a real (non-placeholder) texture and carries a drawn cabinet (bbox printed);
* it is a cut-out — transparent corners, opaque cabinet;
* two walls are mounted under one gate; both draw the preloaded texture unshaded, double-sided,
  alpha-scissored and **fixed** (not billboards);
* one wall per side (x ∓3.3 m); both at z −4.5, behind the fighters and in front of the camera and
  the backdrop; inside the sand plane; inside the frustum **and** the viewport;
* both soles land on y 0 (worst +0.0000 m) and each stack is 2.85 m (2.7–3.0 m window);
* neither inner edge covers Feedback — projected along the camera ray onto z 0 they land outside his
  1.54 m silhouette;
* the walls boot **ON**, the HUD reads `2D WALLS: ON`, `R` hides **both** through the one gate and
  `R` restores them;
* they stay drawn across NIGHT → AFTERNOON → SUNSET → NIGHT;
* the LED PNG preloads, decodes, has a transparent background (no white box), is **dual-row**
  (exactly two bands, each full height) and its blocks are opaque colour;
* the HUD shows the meter, draws the scene's **own** preloaded texture through an atlas whose region
  encloses both bands, covers no control, and is captioned with the delivered filename and size;
* the panel stays under half the frame width, and `O` collapses and restores the HUD.

### S5. Suites after the change (all 0 FAIL)

| Suite | Result |
| --- | --- |
| `headless_roster_check` | exit 0, **505** PASS, 0 FAIL, `ALL CHECKS PASSED` |
| `live_match_check` | exit 0, **676** PASS, 0 FAIL, `ALL LIVE MATCH CHECKS PASSED` |
| `facing_audit` | exit 0, 0 FAIL, `ALL FACING CHECKS PASSED` (its `PASS` count is reported in its own format) |
| `animation_feel_audit` | exit 0, **444** PASS, 0 FAIL, `ALL ANIMATION FEEL CHECKS PASSED` |
| `sprite_stage_check` | exit 0, **125** PASS, 0 FAIL, `ALL SPRITE STAGE CHECKS PASSED` |

No suite was weakened to get there: the two failures met on the way were a real GDScript
indentation bug in `_alpha_bands` (`in_band = on` sat outside its `if`, so the second band never
closed) and a probe that sampled the middle of the whole bbox — the dark gap between the LED rows —
instead of each band's own middle row. Both were fixed in the probe, not by relaxing an assertion.

### S6. Browser verification (Cloud browser, real WebGL2)

`--headless --export-release "Web Preview"` (4.5.stable templates) into `/tmp/d924-box-preview`,
served on port 3000 and opened as `?sprite=1&v=5` at 1280×760. Console: **zero errors** — only
Chrome's `AudioContext was not allowed to start` autoplay notice and the `GPU stall due to
ReadPixels` performance warning; every request (`index.pck`, `index.wasm`, `index.js`, icons) 200.
Both PNGs are in `index.pck` (4 hits each), so the Web build ships them rather than drawing empty
quads.

On screen at boot: NIGHT backdrop, Feedback mid-BOX on the sand, **both** Jamaican walls seated on
the sand at the arena's sides with the inward yaw visible, contact ellipse, `2D WALLS: ON`,
`3D TOWERS: OFF`, `BOOTH: OFF`, `LIGHT: NIGHT`, `CAMERA: FIGHT 30°`, `RATE: 0.55× REVIEW`,
`FRAMES 5/5 PNGs · all imported`, the dual-row LED meter with its caption, and the status line
`box 4 · box_05_followthrough.png 1536×1024 · tick 18 · camera fight 30° · shadow ellipse · 0.55×
review · speed 1.62 m/s · loop 0.74 s`. `R` removes both walls at once and `R` brings them back;
`O` collapses the panel and meter to `SHOW HUD   [O]` and `O` restores the full HUD.

Screenshots are untracked evidence in the chat workspace: `artifacts/walls-night-hud.png` (boot),
`artifacts/walls-night-clean.png` (HUD hidden: the flanking shot), `artifacts/walls-r-off.png`
(`R` off) and `artifacts/walls-night-hud2.png` (HUD restored after `O`). None are committed.

### S7. Rules compliance and limitations

* Only `preview/sprite-test` was written, through `.pst` on `work/box-pitcher`. Text changes:
  `godot/scripts/sprite_test/SpriteStageTest.gd`, `godot/scripts/sprite_test/SpriteStageHud.gd`,
  `godot/tools/sprite_stage_check.gd`, `AGENTS.md`, `godot/AGENTS.md`. Binary changes: the PNG
  **rename** (`assets/sprites/led_vu_bar.png` → `assets/sprites/ui/led_vu_bar.png`, byte-identical)
  and the generated `led_vu_bar.png.import`. `jamaican_speaker_2d.png` and its `.import` are
  untouched. No scene, `project.godot`, export preset, `/docs` export, `BaseFighter.gd`, attack frame
  data, combat/displacement code, 132 BPM constant, Crowd Hype rule or Patois entry was touched.
* The BOX loop is unchanged: five poses, the half-beat rest, 0.55× boot rate, `S` toggle, 9 / 4 / 18,
  NIGHT boot — every PART R assertion still passes in the same suite.
* Zero per-frame allocations: two extra static nodes built once, one boolean visibility write on `R`,
  one `AtlasTexture` built once. The playback path is byte-for-byte the PART R path.
* Push is fast-forward only. The server and `/tmp/d924-box-preview`, `/tmp/d924-import.log`,
  `/tmp/d924-export.log`, `/tmp/d924-serve.log`, `/tmp/d924-serve.pid` and `/tmp/d924-venv` were
  removed after the run; the temporary `godot/tools/tmp_probe.gd` probe was deleted before committing.
* **Not verified**: the GitHub Actions `Deploy Sprite Preview` run and
  `https://geefense.github.io/Sound-Clash-Brawl-Preview/?sprite=1` (they need the preview repository
  and `PREVIEW_DEPLOY_TOKEN`, so the auto-deploy hand-off is unobserved from here); Chromebook /
  iPhone touch and real-device capture; and whether the walls want a contact shadow or a night tint —
  both are deliberately OFF (cast shadow off, unshaded art) and remain an owner look decision. The
  walls are 2D billboards, so walking the camera round them would show a card; the preview's three
  lenses (fight / long / ortho) all keep them readable.

## PART T — NIGHT STAGE PASS: palms, sound wall, deck reserve, sand, shoreline (preview/sprite-test, 2026-11-29)

Night-only visual pass on the sprite preview (`?sprite=1`), branch `preview/sprite-test`, on top of
PART S (`5c54500`). Every change below is a **Night-only runtime override** applied on top of the
shared `Arena3D` by `SpriteStageTest._apply_night_pass()`; Afternoon and Sunset get the arena's own
quad, sand material, mound colour, wall placement and ellipse shading back, and the match, the 3D
fighters, combat, Patois, the 132 BPM clock and Crowd Hype are untouched.

### T0. Capture rig, settings, and the one substitution

* **Renderer substitution (be explicit):** the software-GL Xvfb harness (`tools/capture_frames.gd`)
  cannot run in this workspace — there is no X server, no `Xvfb` binary, `/dev/dri` is absent and
  `sudo` is blocked by `no_new_privs`, so it cannot be installed. Captures are therefore taken from
  the **exported Web build** in the Cloud browser, which is the same build the owner previews. The
  *settings* are pinned, not substituted: viewport, camera, frame and tick are the same for every
  before/after pair.
* **Settings (both sides of every pair):** viewport 1280 × 720 (project `viewport_width/height`,
  stretch `canvas_items` + `keep`, so the 3D viewport is always 16:9); camera FIGHT 30°, position
  (0, 1.0, 4.10), near 0.05, far 90; `gl_compatibility`, MSAA 3D 2×, CLEAN tonemap (linear,
  exposure 1.12), fog off; FX off (the scene has none); HUD hidden with `O`.
* **Frame:** the loop is held on **`box_03_plant.png` — the lead-foot plant — at authored tick 6**
  (9 startup ticks split 3/3/3, so `box_04_contact.png` is tick 9, the first active tick, and
  `box_05_followthrough.png` tick 13). New QA control: **`1`…`6`** hold a named loop entry and set
  `tick` to the authored tick that entry starts on, so a still can name its own frame and tick.
  Feedback's sprite measures **505.3 px** tall (1.542 m at 327.7 px/m) in both captures.
* **Before reference:** built from `5c54500` in a scratch worktree with **only** the same `still_at`
  control patched in (a control path, no visual change), so the before/after pose and tick match
  exactly. Deliverables: `godot/qa/stage_pass/{night_before,night_after,night_before_after,
  sunset_before_ref,sunset_after_ref,night_deck_marker}.png`.

### T1. Palms recovered in the fight-camera shot

The framing, not the art, was doing most of the cropping: the 30 × 16.875 m quad at z −15 showed
only the **middle 60.7 % of the 1376 × 768 canvas in both axes**, so every crown was cut by the
frame top and the trunks sat behind the stacks.

Night override: an 18.20 × 10.1558 m quad (the camera's exact visible window at z −15, art aspect
preserved to 4 decimals) at (0, **1.4743**, −15), with the painting's shoreline row 0.66 seated on
the world y where the sand floor's far edge (z −12.5) crosses that plane (−0.1506 m, 0.00 px error).
The frame now shows **100.0 % of the canvas width and 95.7 % of its height** (the top 4.3 % is the
canvas above the frame top, which is where the clipped fronds live). Sunset keeps the arena's
30 × 16.875 m quad at (0, 2.55, −15).

Palm-by-palm, from the trunk columns measured in art rows 250–430 and mapped 1:1 to the frame
(screen x = art column × 0.930; screen y = (art row − 33) × 0.980):

| Palm (art trunk columns) | Screen x | Verdict |
| --- | --- | --- |
| left 67–109 (tallest) | 62–101 | crown clipped by the **canvas top and left edge**; trunk fully visible beside the left stack |
| left 143–215 | 133–200 | crown clipped by the **canvas top**; trunk visible |
| left 220–263 | 205–245 | **fully visible** (crown + trunk) |
| left 283–300 | 263–279 | **fully visible** |
| left 363–413 | 338–384 | **fully visible**, clear of the stack (stack ends at 345) |
| right 1042–1086 | 970–1010 | **fully visible** |
| right 1091–1107 | 1015–1030 | **fully visible** |
| right 1222–1371 | 1137–1275 | crown clipped by the **canvas right edge** |

**Art extension needed (source limitation, not framing):** ≈120 px above row 0 for the left crown
cluster and the right palm at 1222–1371, ≈70 px left of column 0, ≈90 px right of column 1375. The
**trunk bases** are not cropped at all — they disappear into the painting's own bush line (rows
≈470–560); no extension changes that, it is the art's design.

### T2. Speaker walls: deeper, spaced, and a reserved deck footprint

Data-driven Night layout (restored to the PART S values for Afternoon/Sunset **on the nodes**, not
just in the data — a preset change that only reported the old numbers shipped a Sunset frame with
the Night placement as its only diff):

| | Night (this pass) | Afternoon / Sunset |
| --- | --- | --- |
| X | **±3.60 m** | ±3.30 m |
| Z | **−6.60 m** | −4.50 m |
| Height | **3.00 m** (2.49 m wide, 0.002288 m/px) | 2.85 m (2.37 m wide) |
| Yaw | ∓12° | ∓12° |

* Projected span: left **19.8…345 px**, right **935…1249 px** — both fully inside the 1280 px frame
  (19.8 px to the nearest edge, the outer corner being ~0.26 m nearer the lens through the yaw), and
  the lowest drawn row is **489 px**, clear of the HUD strip (the LED meter starts at 540).
* Apparent height 3.00 / 10.7 = 0.280 against the old 2.85 / 8.6 = 0.331 (−15 %): they stand back as
  furniture instead of reading as foreground cards.
* **6.6 m of sand** between Feedback and the stacks, **4.71 m** of clear sand between the stacks'
  inner faces, with palms visible in the gap and beside both stacks.
* **Reserved DJ deck:** 3.20 m wide × 2.00 m deep, centred on the lane, front face **z −5.60**
  (5.60 m behind Feedback), back **−7.60**; **0.76 m** clear to each stack. Empty by design — `D`
  toggles one flat 24 %-alpha marker mesh (built once, OFF at boot), nothing else is in the footprint.
* HUD safe area: the pair clears the bottom strip and both frame edges. The **debug panel** still
  covers the left stack while it is open — it is a preview overlay, `O` hides it and every capture
  here uses that.

### T3. The foreground reads as sand

New Night-only `godot/assets/shaders/night_sand.gdshader` on the playable floor:

* warm emitted base (sRGB 0.50, 0.40, 0.30) plus a low lit albedo (0.30, 0.24, 0.12), roughness 1.0,
  **SPECULAR 0** (a specular lobe on a large flat floor only reflected the blue key);
* a **seamless 256 × 256 grain/ripple multiplier** generated once at boot (integer-frequency
  sinusoids + hash jitter, so it tiles with no seam), mapped to an effective **0.82…1.00** (≈ ±7 %)
  through `mix(grain_min, grain_max, g)`; 7 × 5 repeats over 24 × 18 m ≈ 3.4 × 3.6 m per tile — no
  visible tiling at 4–10 m;
* the floor moves from the **STAGE** layer to the **FIGHTERS** layer at Night, so the cyan stage
  omni (energy 1.6, range 6 m, 1.9 m over the fight line, masked to STAGE) stops washing the only
  stage surface left; the sand then takes the moon key + camera fill and the cool colour stays in the
  lighting.
* Measured foreground: **91,110,168 → 146,123,99** sRGB (cyan → warm tan), grain std 4.2 / 3.6 / 2.9
  over a 200 × 60 px patch.
* Contact ellipse, Night only: colour **(0.15, 0.11, 0.08)**, softness **0.95**, opacity **× 1.35**
  (the slider stays the contract) and z **0.02** instead of 0.12, so the core sits under the planted
  sole. At the plant the sole lands at screen y 684 with the core under it — no visible gap between
  the Clarks and the shadow. Other presets keep (0.05, 0.04, 0.07) / 0.65 / × 1.0 / z 0.12.

### T4. The shoreline seam: cause, fix, measurement

Toggled independently: **`A`** = playable sand (floor + mounds), **`Q`** = painted backdrop. The hard
line is **not baked into the artwork** — it is the join between the layers:

* the painting's own waterline transition sits at rows 425–435 and is soft (its largest step there is
  21 units over 3 rows, with the foam);
* the 3D floor's far edge (z −12.5) projects to **row 440.9**, and before the pass the floor rendered
  **89,104,150** (blue) against the painting's **133,134,137** (warm grey): a **44.3-unit** step with
  a hue flip at row 440.

Fix: the wet band (3D, **15.7 px**, world z −9.8…−12.5) is emitted at the painting's own row-507
colour (worst channel difference **0.05**) and feathered by a world-Z smoothstep into the lit sand.
After: the step across the join is **12.8 units and neutral** (126,126,129 → 129,122,116), and the
largest remaining row step in the sand band is **22.2 at row 433** — inside the painting's own
foam/wet-sand transition, not the geometry join. The darker wet-sand band is preserved (the
painting's rows 500–507 stay visible above the join).

### T5. Sunset is unchanged

**0 changed pixels of 921,600 (max delta 0)** between `sunset_before_ref.png` (pre-pass build) and
`sunset_after_ref.png` at the same frame, tick, camera and viewport. The check asserts the mechanism
too: the arena's own 30 × 16.875 m quad at (0, 2.55, −15), the arena's own sand material, the
pre-pass wall **node** transforms (±3.30 / z −4.50 / 2.85 m) and `_night_pass_on == false`.

### T6. Suites

`headless_roster_check` ALL CHECKS PASSED · `live_match_check` 676 / 0 · `facing_audit` 310 / 0 ·
`animation_feel_audit` 444 / 0 · `sprite_stage_check` **162 / 0** (was 125). The +37 cover: the
backdrop reframe and its frame coverage, the shoreline row alignment in px, the Night sand shader and
its warm base, the grain's *effective* tonal range, the floor's light layers, the sand/backdrop gates,
the wall layout and projected bounds, the HUD strip, the deck rectangle and its clearance, the empty
footprint and its toggle, the still keys and their authored ticks, and the Sunset restore (data and
nodes).

### T7. Rules compliance and limitations

* Only `preview/sprite-test`, through `.pst`. Text: `SpriteStageTest.gd`, `SpriteStageHud.gd`,
  `sprite_stage_check.gd`, `AGENTS.md`, `godot/AGENTS.md`; new: `assets/shaders/night_sand.gdshader`.
  Binaries: six new `qa/stage_pass/*.png`. No scene, `project.godot`, export preset, `/docs` export,
  `BaseFighter.gd`, attack frame data, combat/displacement, 132 BPM, Crowd Hype or Patois entry
  touched.
* BOX art, frame order, 9 / 4 / 18 ticks, 0.55× / 1.00× rates, speed, loop length and on-screen size
  are unchanged (the same assertions pass); the per-frame path is the PART S path — the sand is a
  static shader, the grain is built once, and the wall layout is written only on a preset/gate change.
* **Not verified:** the GitHub Actions preview deployment and the public URL (needs the preview
  repository and `PREVIEW_DEPLOY_TOKEN`); Chromebook / iPhone touch and real-device capture; and the
  owner's look decision on the grain amplitude, the 24 % deck marker and whether the walls want a
  contact shadow or night tint (still unshaded cards, unchanged from PART S).

## PART N — Night composition mockup, `night_mockup` (2026-11-29)

Owner brief: compose the **approved Night shot** — two Jamaican sound-system stacks either side of
the DJ rack, on the painted Night beach — as a **separate StageLayout profile** that is **OFF by
default**, so the production layout, the production export and the existing suites are untouched
until the owner approves. It supersedes the earlier booth/tower-behind-the-booth placement brief.

| Item | Value |
| --- | --- |
| Profile id | `StageLayout.PROFILE_NIGHT_MOCKUP` = `"night_mockup"` (production stays `PROFILE_PRODUCTION`) |
| Switch | key **M** in `?sprite=1`; boot state OFF |
| Shot URL | `?sprite=1&shot=night_mockup` → profile ON, BOX PLANT held, HUD off |
| Shot frame | timeline index **2**, `box_03_plant.png`, authored **tick 6** (`shot_frame` export override) |
| Reference (placement only) | `godot/assets/reference/stage_night.png` — never game art, excluded from BOTH presets |
| Plate (drawn) | `godot/assets/stages/stage_night.jpg` — see the asset gap below |
| Stacks | 2 × `assets/models/props/jamaican_speaker.glb` (slot + empty `rasta_speaker` slot, mirrored yaw) |
| Rack | `assets/models/props/dj_rack.glb`, SHA-256 `4877117e05f9d12b4b0cb6794d15b0c1ce1317fce81e7deada63aa4fd66a0b4e` — the amp-and-turntable rack, recovered from `2ffc4ce` where it was replaced by the thatched hut. The thatched `dj_booth.glb` is NOT used here. |

### N1. Placement, solved by projection (not by eye)

Neutral fight camera (fov 30°, 16:9, at y 1.0 / z 4.10). The painting's own measured boxes are the
targets; `StageLayout.night_mockup_solve()` inverts the camera so the delivered props' **projected**
boxes land on them. One depth for the whole set because the painting shows one ground line.

| Key point | Target (frame) | Projected | Error |
| --- | --- | --- | --- |
| ground line | 0.713 | 0.7130 | 0.0000 |
| stack top | 0.265 | 0.2650 | 0.0000 |
| stack left / right | 0.093 / 0.323 | 0.0931 / 0.3229 | 0.0001 |
| rack top | 0.505 | 0.5050 | 0.0000 |
| rack base | 0.713 | 0.7130 | 0.0000 |
| rack centre | 0.5065 | 0.5065 | 0.0000 |
| rack left / right | 0.355 / 0.658 | 0.3846 / 0.6284 | 0.0296 *(see N2)* |

* Ground row 0.713 → **z −4.661** for every cabinet.
* Stacks: **x ∓2.437 m, z −4.661 m, yaw ±32° inward, uniform scale 1.108** (2.103 m tall,
  1.916 m projected width). The delivered speaker's own 0.886 width/height ratio becomes the
  painting's 0.912 at 32°, which is why both axes land together.
* Rack: **x 0.054 m, z −4.661 m, yaw 3° (+180° front turn for a −Z authored model), scale 1.074**
  (0.977 m tall, 2.034 m wide).
* Perspective scale: stack 1.108, rack 1.074 — both under the brief's **1.6×** cap.
* Clear sand strip to the nearest cabinet face: **3.90 m** (brief: ≥ 2.5 m). No prop is inside the
  fighters' play volume; nothing new occludes the camera→fighter rays (the props sit behind z −3.8).
* Second stack: the same `jamaican_speaker.glb` mounted in the empty `rasta_speaker` slot turned by
  the mirrored yaw (`StageLayout.mirror_into_empty_rasta_slot`) — a rotation, never a negative scale.

### N2. The one target that cannot be met, and why

The delivered rack is **2.085 : 1** wide-to-tall (1.893 × 0.908 m). The painted rack box
(0.303 × 0.208 of the frame at 16:9) is **2.590 : 1**. Both cannot be matched at one ground line:
matching the painted height leaves the rack **0.030 of frame width short per side** (76 px total),
matching the painted width would make it 24 % too tall and cover the horizon. The height (the
skyline the shot reads) is what is matched; the width residual is asserted in the suite as the best
attainable value for the delivered AABB rather than passed off as a target hit. A wider rack export
would close it with no code change.

### N3. Backdrop plate

> **Superseded by PART O** (2026-11-29): the stand-in plate and the 22.10 m fit described below were
> replaced by the delivered `stage_night_alone.png` at 18.40 m. The numbers here are history.

* The plate is drawn on its own unshaded `ShaderMaterial`-free `StandardMaterial3D` (albedo texture,
  `disable_fog`, no shadow) on a quad of **22.10 × 12.33 m at (0, 1.409, −15)**. It overscans the
  18.196 × 10.235 m visible window at that plane, leaving 1.952 m a side — more than the
  `tan(5.7°) × 19.1 m` = 1.907 m the lean/accent yaw ceiling swings into view, so no plane edge can
  show. The arena's painted quad and the 2D stand-in walls stand down while the profile is on.
* The plate's sea line is placed on the reference's horizon row **0.460** (measured exact).
* **Seam:** the playable floor's far edge projects to row **0.6124**; the plate row that lands there
  is **0.627**, sampled at sRGB **(127,176,193)**. The sand shader converges its last 1.6 m
  (`seam_start_z −10.9` → `seam_end_z −12.5`) onto that colour: **measured luminance step 0.8 %**
  (brief: ≤ 8 %).
* Environment: linear tonemap, glow off, a 0.92 saturation / 1.03 contrast grade while the profile
  is on, restored exactly from captured values when it is off.
* **Compression:** kept **lossless**. A simulated single-pass BC1/S3TC (what `VRAM compressed` would
  do to this 1376×768 plate) measures **37.79 dB PSNR** on the dark sky band and collapses the red
  channel from **252 to 93 distinct levels** — visible banding on exactly the gradient the owner
  looks at — for **194 KB** saved (688 KB VRAM+mips vs 882 KB source) on a 69.6 MB pack. Not worth it;
  the plate imports as delivered and is not downscaled.

### N4. Night look

* Muted grade on the delivered albedo (multiplier 0.88/0.86/0.82 on the speaker and rack materials)
  — no texture is repainted, cropped or resampled.
* One low cool moon key (`99b3ff`, 0.55, shadows ON) aimed down and toward the backdrop so the
  cabinets' shadows fall **away** from the fight strip, plus **three** warm shadowless omnis (0.62,
  range 2.2 m) under the painted string lights at the two stack tops and over the rack. The set is
  on its own render layer (`NIGHT_MOCKUP_LAYER = 4`), so the arena's sun / fill / rim never touch it
  and **every cabinet sees at most 2 lights** (cap 4). Coloured Night beams: **0** spots.
* The moon's cull mask reaches the sand (so cast shadows land) and the omnis' does not (so no warm
  dots appear under the fighters); the fighter's own contact-shadow region is therefore unchanged.
* Soft contact ellipses (the existing procedural radial-gradient `contact_shadow` shader, profile
  only) sit under each cabinet where it meets the sand.
* Sand: the existing `night_sand.gdshader` gained a profile-gated (`near_strength`, `seam_strength`)
  warm foreground gradient and the seam blend. Both are 0.0 for the production Night pass, so the
  earlier Night-approval frame is untouched.

### N5. ASSET GAP — `stage_night_alone.png` never arrived

The brief names `stage_night_alone.png` as the clean beach backdrop and the game backdrop. It is
**not in the repository** (`git ls-files | grep -i stage_night` finds only the reference PNG and the
existing `stage_night.jpg`), so the profile draws the project's existing clean, prop-free Night
painting, `assets/stages/stage_night.jpg`, and every plate number above is measured off that file.
Consequences, all measured and asserted rather than hidden:

* **Palm crown headroom is 0 %, not 8 %.** The stand-in painting is itself cropped at its own top
  edge (its topmost foliage is row 0.000), and at this framing its crown row lands **−14.3 %** above
  the frame. The reference's full-palm composition needs the missing plate.
* The plate's moon, string-light layout and sea band are its own, so the sky is not the reference's.
* The seam colour is the stand-in's shoreline, not `stage_night.png`'s.

Dropping `stage_night_alone.png` in at `godot/assets/stages/` and changing `NIGHT_MOCKUP_PLATE_TEX`
(one line) is the whole swap; `PLATE_SRC_HORIZON` / `PLATE_SRC_SHORE` / `PLATE_SRC_CROWN` would need
re-measuring.

### N6. Suites, exports, packs

* `headless_roster_check` **505 / 0** · `live_match_check` **676 / 0** · `facing_audit` **310 / 0** ·
  `animation_feel_audit` **444 / 0** · `sprite_stage_check` **222 / 0** (was 162; the +60 cover the
  profile's off state, the projection targets, the rack-aspect residual, the clear strip, the scale
  cap, the mirrored yaw, the plate's coverage/horizon/crown, the seam luminance step, the light
  counts, the shot state, the URL gate, the full off-restore, the production hash and the export
  filters).
* Export filters: `assets/reference/*` is excluded from **both** presets (the reference is never
  game art); `assets/models/props/dj_rack.glb` **and its extracted `dj_rack*.png` textures** are
  excluded from the **production** preset and kept in **Web Preview**, so the production build
  carries no mockup asset.
* Pack delta, measured by exporting both presets:
  * **Web Preview** `index.pck` **69,575,996 B**, against the previously shipped 56,436,308 B =
    **+13.14 MB**, which is the 12.29 MB rack GLB plus its imported resources.
  * **Production (Web)** `index.pck` **51,648,176 B**. Adding the rack-texture exclusion after a
    first production export removed **12,985,696 B** from it, so the mockup's model and textures
    are genuinely out of the production build, not just named in the filter.
* Feedback is untouched: same `PITCHER_PIXEL_SIZE` per frame, same 9 / 4 / 18 ticks, same 0.55× /
  1.00× rates, same loop. The suite asserts all of it across a full profile on/off cycle.

### N7. Stills (committed, ≤ 2 MB total = 1.11 MB)

`godot/qa/night_shot.png` (1280×720), `godot/qa/night_side_by_side.png`
(reference over shot), `godot/qa/night_shot_guides.png` (target lines and boxes over the shot).
Captured from the exported Web Preview build in the Cloud browser at a 1280×720 canvas (the browser
screenshot is taken at 1.25× device scale and downscaled once), not from a software-GL harness.

### N8. Progress (night shot)

1. **Baseline** — `preview/sprite-test` at `24f29d8` (owner's `stage_night.png` upload), five suites
   green at 505 / 676 / 310 / 444 / 162, `--import` clean.
2. **Measured the reference** instead of using the fallback percentages: horizon 0.460, ground 0.713,
   left stack 0.093–0.323 × 0.265–0.713, rack 0.355–0.658 × 0.505–0.713, moon (0.625, 0.095), open
   sand from 0.713. The fallback numbers were within ~2 % except the rack width (0.303 vs 0.28).
3. **Recovered the rack GLB** from git history (`4877117e…`), verified its AABB, built the profile
   solver, and got the stack box to 0.0001 of the painting.
4. **First render** exposed three things: the shot still showed the "SHOW HUD [O]" restore button,
   the plate clipped its own palm crowns, and the sand read pale. Fixed the first with a
   capture-clean HUD flag; measured and logged the second; added the warm foreground gradient for
   the third and re-captured.
5. **Not fixed / not verified** — see N5 and the list below.

**Not visually verified:** a second look at the same still on Chromebook / iPhone hardware; the
GitHub Actions preview deployment (`PREVIEW_DEPLOY_TOKEN` setup is still the owner's); whether the
moon-cast shadows on the sand read as soft enough at the fighters' feet in motion (the still shows
them only at the cabinets); and the owner's eye on the mute level (0.88 albedo multiplier) and on
the 0.46 horizon choice, which is the painting's own line pushed down by the plate's 1.204 zoom.

## PART O (2026-11-29) — The delivered clean plate, the plant frame, and a *measured* join

The owner reviewed the PART N still and sent back three defects: cropped palms, a pale foreground,
and speaker faces too dark to read the flag — and asked for the plate they had actually delivered,
one clean shot with the HUD off, paused on the first frame where Feedback's lead foot plants.

### O1. Where the plate came from

* `git fetch origin` on every branch, then `ls-tree` over all of them: `stage_night_alone.png` exists
  in exactly one place — the **root of `origin/main`** (commit `f69ecff`, "Add files via upload").
  It is not in any other branch and not under `godot/`.
* Copied byte-identical to **`godot/assets/stages/stage_night_alone.png`**
  (SHA-256 `c4e37d6d585762f8c5e0fda17d442e40595f1beda15fb08c2a3e4490d6c536a4`, 2,089,687 B,
  **1672 × 941**). Nothing was repainted, cropped or resampled; the profile fits it with plane
  position and scale only, exactly as the brief requires.
* `stage_night.png` (the approved composition) stays a placement reference at
  `godot/assets/reference/stage_night.png` and is still excluded from both presets. The new plate is
  excluded from the **production** preset (it is shot-only) and kept in **Web Preview**.

### O2. The fit, and the sign bug the old stand-in was hiding

`night_plate_placement()` computed `centre_row = horizon + (PLATE_SRC_HORIZON − 0.5) · zoom`. That
is only correct when the plate's own sea line sits at exactly 0.5 — which the old `stage_night.jpg`
did, so the bug could not show. The delivered painting's sea line is at **0.474**, so the offset had
to be `(0.5 − horizon)`; with the old sign it would have pushed the plate 2.6 % the wrong way.

* Plate **18.40 × 10.36 m**, zoom **1.0117**, centre row **0.4863**, sea line **0.4600** (exact),
  bottom edge 0.992 — it covers the frame and hides its own last 0.8 % behind the playable sand.
* **Palm crowns: 3.8 % headroom**, both fully inside the frame with sky above them. The previous
  22.10 m plate bought a lean margin the shot camera never needed: `StageCamera` is built with
  `rotation = ZERO` and only slides in x with the actor, so the 5.7° yaw margin belonged to the
  arena's match camera, which this stage freezes. The check now asserts the unrotated camera *and*
  a covered width, instead of buying margin that costs the crowns.

### O3. The join is sampled, not averaged

Measuring the first capture of this pass found a **48 % luminance step at row 0.611** — the "pale
strip". Cause: `seam_colour` was one averaged colour, but the beach under the floor's far edge runs
from deep palm shadow at the edges to the wet reflection in the middle; an average matches neither.

* `night_sand.gdshader` now takes `plate_tex`, `plate_u_center`, `plate_u_per_m`, `plate_cam_x` and
  `plate_seam_v`, and samples the **plate's own column at the seam row** for every floor pixel, so
  the join continues the painting per column. The sample only happens when `seam_strength > 0.0`;
  every other preset and the production Night pass take the untouched path.
* Re-measured on the new capture in the open sand bands: **7.3 % left, 7.1 % right** (brief: ≤ 8 %),
  against 48 % / 34 % before.
* The floor's warmth now starts **at** the join instead of replacing it: near gradient runs from
  z −12.0 to +2.0 with `NIGHT_MOCKUP_NEAR_SAND = (0.48, 0.285, 0.17)` (the delivered painting's own
  sunlit sand, sRGB 166/95/58 to 200/113/57), so the ground reads as one stretch of beach from the
  waterline to the lens with no pale card in front of a warm backdrop.

### O4. The frame: first lead-foot plant

The BOX sequence plants on **different feet** in different frames, which is what the previous shot
got wrong. Measured on the delivered sprites (solid-alpha columns whose lowest pixel sits on the
frame's own pivot row):

| index | file | pivot row | ground contact | lead sole |
|---|---|---|---|---|
| 2 | `box_03_plant.png` | 1356 | rear foot only (x 209–261) | **in the air** — the frame used in PART N |
| **3** | **`box_04_contact.png`** | **898** | **x 898–945, the lead foot** | **planted** |
| 4 | `box_05_followthrough.png` | 900 | lead foot, rear foot dragged | planted |

`shot_frame` is now **3** (`box_04_contact.png`, authored tick **9**). The check asserts
`shot_frame == 3` and `tick == 9`, and the still's feet crop confirms both soles on the sand with
contact shadows.

### O5. What did not move

Fight camera, `StageCamera` fov/position, Feedback's `pixel_size` per frame, the 9/4/18-tick BOX
timing, every `_durations`/`_pivots` entry, the solved stack/rack placement (x ∓2.437, rack 0.054,
z −4.661, yaws ±32° / 3°, scale 1.108 / 1.074) and the entire light rig — the moon key, the three
string-light omnis and their energies are untouched, so the backdrop is the only variable the owner
is judging. The speaker faces are still dark on purpose for this pass.

* Suites: roster 505, live 676, facing all pass, feel 444, **sprite 227 (0 FAIL)**.
* Packs: Web Preview **71,183,780 B** (69,575,996 before, +1.6 MB for the 2.09 MB plate — it is the
  shot's whole backdrop); production **51,649,200 B**, with the plate, the rack and the rack's
  textures all excluded and asserted in `_preset_block`.
* Stills (1.58 MB total): `godot/qa/night_shot.png`, `night_side_by_side.png`, `night_shot_guides.png`.

### O6. Progress (night shot, pass 2)

1. Fetched every branch, located `stage_night_alone.png` at the root of `origin/main`, copied it in.
2. Measured the plate: sea 0.474, wet shore 0.625, right crown 0.057, sand 0.152/0.359/0.251 → 0.65/0.37/0.23.
3. Repointed the profile, fixed the horizon sign, refit to 18.40 m, 3.8 % crown headroom.
4. Found the plant frame by measuring sole rows, moved `shot_frame` to 3.
5. Captured, measured a 48 % join step, replaced the averaged seam with a sampled one, recaptured (7.1–7.3 %).
6. Re-ran the sprite suite (227 / 0) and both exports, rebuilt the three stills, updated this file.

## PART P (2026-11-29) — `night_painted`: the approved painting as the whole backdrop

The owner's next instruction after PART O: use `godot/assets/reference/stage_night.png` itself as the
full illustrated backdrop for a Night-only comparison, hide the 3D speakers and rack so nothing
doubles up, and show one clean shot.

### P1. What the profile is

* New profile **`night_painted`** (`StageLayout.PROFILE_NIGHT_PAINTED`), key **B**,
  URL `?sprite=1&shot=night_painted`, OFF at boot and exclusive with `night_mockup` — turning either
  on turns the other off. Night + beach only: `night_painted_active()` refuses any other preset, so
  Sunset and Afternoon cannot inherit it.
* It places nothing. The painting already has the angled Jamaican stacks and the low rack, so the
  profile draws **no props at all** and has no solver — that is the whole point of the comparison.

### P2. The fit is 1:1, which is what makes the painted set and the fighter share a floor

* The plate is `stage_night.png` (the owner's upload, SHA-256 `0c9ea2d0…`) drawn **18.196 m** wide —
  exactly the fight camera's visible width at the backdrop plane — so **zoom is 1.0005** and the
  painting's own pixels land on the rows this camera projects.
* Measured off the painting: sea line **0.460**, painted ground line (the bases of the painted
  cabinets) **0.713**. Both land exactly there (0.4600 / 0.7130), so Feedback's soles stand on the
  same line the painted stacks stand on instead of floating in front of it.
* Same shared fit helper as the mockup (`_plate_placement_for`), same one plate node: the texture,
  the quad size and the centre swap when the profile changes, and swap back when it is off.

### P3. What stands down, and what does not move

Hidden while the profile is on: the 3D towers and the rack (`night_mockup_root`), their contact
ellipses, the mounted 2D speaker walls, the arena's own painted quad, and the **playable floor and
its mounds** — the floor's far edge would cut the painted cabinets off at row 0.612, so the
painting's own foreground sand is the ground for this mode.

Untouched: the fight camera transform, Feedback's `pixel_size`, the 9/4/18-tick BOX timing, the moon
key and the environment grade. The stage runs no hit FX, so there is nothing to switch off.

* `_apply_sand()` and `_apply_speaker_walls()` both honour the new profile, otherwise the sand
  toggle or the 2D-wall toggle would put the doubling straight back.
* `night_shot_kind()` now resolves both shot URLs; `should_boot_night_shot()` is its boolean.
* `set_night_mockup()` / `set_night_painted()` clear each other, and both re-apply the sand and the
  walls.

### P4. Exports

* The painting is now **drawn**, so the **Web Preview** preset carries `assets/reference/` — its
  old exclusion is removed and the check that asserted "excluded from both presets" now asserts
  "production excludes it, preview carries it".
* Measured: Web Preview `index.pck` **73,021,012 B** (71,183,780 before; +1.84 MB = the 1672×941
  painting). Production **51,649,328 B**, +128 B of code over the previous run and **no** larger by
  the painting; the pack's dependency table still lists the path (a zero-length entry next to the
  other mockup-only assets) but no art of it is embedded.

### P5. Evidence

* `sprite_stage_check` **247 / 0** (was 227; +20 for this profile), and the other four suites
  unchanged: roster 505, live 676, facing all pass, feel 444.
* Stills: `godot/qa/night_painted_shot.png` (the clean shot, HUD off, frame 3) and
  `godot/qa/night_painted_vs_backdrop.png` (the painting and the shot side by side).
* Not verified: the rendered look beyond the one captured frame (no GPU in the suite), other aspect
  ratios, and whether the owner wants the painted props separated into layers next. The separation
  the owner described — painting stays, painted props become their own layer so they can rattle —
  is NOT started; this pass only proves the composition.

### P6. Progress (painted comparison)

1. Added the profile constant, the plate texture preload and the 1:1 fit constants.
2. Refactored the plate fit into `_plate_placement_for` so both profiles share one solver.
3. Wired the exclusivity, the sand/wall gates, key B, the URL gate and the status line.
4. Moved `assets/reference/` into the Web Preview export; asserted the production exclusion stays.
5. Added 20 checks, exported both presets, captured `?sprite=1&shot=night_painted`, wrote the stills.

---

## PART R — Night lighting pass on Feedback (2026-11-29)

Owner: *"do a lighting pass on Feedback only in night_painted. Bring down the broad highlights on his
palm, face, and Clarks. Keep the red jacket readable, with cooler shadows and a subtle warm edge on
the hat and shoulders from the string lights. Keep enough light on the palm for the BOX to read at
fight distance."* Scope was the comparison shot only; the painted set is untouched, nothing is
separated, and the match, the other presets and the delivery PNGs are unchanged.

### R1. What was built

A Night-only **sprite grade of the same five drawings**, shipped as one graded copy per frame in
`assets/sprites/legacy_feedback/night_grade/`, and swapped in by the preview only while
`night_painted` draws. Reversible by construction: key **N** (or `&fighter_light=0` on the shot URL)
puts the delivery PNG back on the identical frame, and every other preset/state never swaps at all.

* `tools/bake_night_fighter_grade.py` — the bake (numpy/Pillow). Writes the five PNGs plus
  `night_grade/grade.json` (parameters, each frame's own pivot row and pixel scale, source and
  output SHA-256, before/after measurements). `--check` re-bakes in memory and fails if the shipped
  set no longer matches the code or if a source PNG changed.
* `SpriteStageTest.gd` — `NIGHT_GRADE_TEXTURES` preloads the set next to `FRAME_TEXTURES`;
  `_set_frame()` picks the graded copy while `night_fighter_light_active()`; `_apply_night_fighter_light()`
  is the whole swap. No material override, no modulate change, no scale/anchor change.

### R2. Why baked copies and not a shader

The shader was written first (`night_fighter_light.gdshader`, spatial, unshaded, eight alpha-ring
taps) and removed after measuring it in the actual Web build: with a `ShaderMaterial` as
`Sprite3D.material_override` the whole frame renders as the clear colour — a uniform grey canvas,
no Godot error in the console, and it never recovers (30 s+, cold and warm cache). A one-line
passthrough with the same render modes reproduced it, and a `StandardMaterial3D` override on the
same node rendered normally, so the failure is the custom spatial shader on this sprite in the
gl_compatibility/WebGL2 backend, not the grade maths. Baked copies need no shader at all and render
exactly like the delivery art, so that is what shipped. If a shader is ever wanted here, it has to
be re-tested on the web target first — the headless suite cannot see this class of failure.

### R3. The grade, and what it measures

Same four ideas, in this order, in sRGB: cooler shadows (per-channel R-down/B-up gain weighted to
the darks), broad highlights down (luma knee 0.58→0.92, −30 % at the top), the knee attenuated by red
dominance so burgundy keeps its value, and a silhouette-only warm edge weighted by **world height**
(0.94 m → 1.14 m above each frame's own sole row; the rim's thickness is 8 mm in world space, so it
is not three times thicker on the 1536×1024 contact canvas than on the 1024×1536 wind-ups).

Measured by the bake, per frame (highlights = pixels above 0.72 luma on the framed figure):

| frame | canvas | highlights | red jacket | shadow b/r |
| --- | --- | --- | --- | --- |
| `box_01_knee_lift` | 1024×1536 | −25.2 % | +1.6 % | 0.572 → 0.730 |
| `box_02_stride_out` | 1024×1536 | −24.7 % | +0.0 % | 0.571 → 0.747 |
| `box_03_plant` | 1024×1536 | −24.2 % | +0.3 % | 0.553 → 0.723 |
| `box_04_contact` | 1536×1024 | −20.9 % | −0.8 % | 0.389 → 0.520 |
| `box_05_followthrough` | 1536×1024 | −22.8 % | −2.1 % | 0.494 → 0.653 |

The alpha channel is copied byte for byte, so the silhouette, the sole row and the per-frame pixel
scale are identical to the delivery art (the suite compares the alpha bbox of every pair). On the
rendered contact shot the fighter region moves on 13.2 % of its pixels, highlights 0.822 → 0.703
(−14.4 %), the red pixels 0.414 → 0.414 (−0.1 %); the crown silhouette's mean r−b goes 0.039 → 0.314,
which is the string-light edge.

### R4. What did not change

Feedback's `pixel_size`, anchors, the 9/4/18-tick BOX timing, the fight camera, the painted plate,
the sand and the light rig. The grade is Night + painted + beach only: leaving the profile, cycling
the light off Night, or pressing N all hand the delivery PNG straight back (asserted).

### R5. Exports

* **Web Preview** `index.pck` **76,885,328 B** (73,021,012 before; +3.86 MB = the graded set).
* **Production** `51,649,840 B` (+512 B of script/uid metadata): `assets/sprites/legacy_feedback/*`
  and `tools/*` are already excluded, so no graded PNG and no bake tool ships.

### R6. Evidence

* `sprite_stage_check` **267 / 0** (was 247; +20 for this pass), other suites unchanged — roster 505,
  live 676, facing all pass, feel 444. `tools/bake_night_fighter_grade.py --check` → 5 frames, OK.
* Stills: `godot/qa/night_painted_light_before_after.png` (frame 3, tick 9, before/after at 1280×720
  plus a 1:1 detail of palm/face/Clarks/shadow side),
  `godot/qa/night_painted_light_loop_1x.png` (all five poses at 1.00×, HUD hidden),
  `godot/qa/night_painted_light_loop_1x.gif` (the same six timeline entries at the authored 1.00×
  holds — a pose flipbook, not a real-time capture: the cloud browser only manages ~1 frame/s).
* Not verified: the look beyond these captures (no GPU in the suite, and the browser here is a
  software WebGL), other aspect ratios, and motion at 1.00× in a real browser.

### R7. Progress (lighting pass)

1. Wrote the shader pass, ran the suites green, exported, then found the Web build blank.
2. Bisected it to any `ShaderMaterial` on the Sprite3D (passthrough reproduced, StandardMaterial3D
   did not) and removed the shader.
3. Re-built the grade as an offline bake with provenance (`grade.json`) and a texture swap.
4. Added 20 checks that measure the shipped pixels (highlight drop, jacket held, cooler shadows,
   warm edge) and assert the swap's reversibility.
5. Exported both presets, captured the before/after and the five 1.00× poses, wrote the stills.


## PART S — WIDER FIGHT LENS, 95 % PAINTED RACK & A PLAYING PREVIEW LINK (2026-11-29, `preview/sprite-test`)

Owner request, executed autonomously: on the current painted Night preview, try a slightly wider
fight camera so the fighters read about 10 % smaller; check jump headroom with the HUD visible and
keep the painting filling the frame; leave the fighter art scale, the hitboxes and the BOX timing
alone; make the painted DJ booth about 5 % smaller on the same ground line so the two Jamaican
stacks feel bigger, keeping both stacks at their current size relative to the beach and using the
painted booth art; and hand back a link that plays the full pitcher BOX loop at 1.00× on load, with
a before-and-after still of the same BOX frame. Baseline: `1f86d3f` (PART R) on
`preview/sprite-test`. This part supersedes nothing in Q/R; the loop contents, the 0.55× review
rate, the grade and the painted profile all stand.

### S1. The wider lens is a dolly, not a wider angle

* `FIGHT_DISTANCE` 4.10 → **4.56 m** at the same `FIGHT_FOV` 30°, so the fighter's screen height goes
  **505.3 → 454.3 px (−10.1 %)** — measured through `Camera3D.unproject_position`, not restated.
* Pulling the camera back was chosen over widening the angle on purpose: the fighters sit on the
  plate plane's *forward* side, so at their plane the view grows 11.2 % while at the backdrop plane
  (z −15) it grows only 2.4 %. Widening the FOV would have blown every painted element up 10 %; the
  dolly leaves the painting at its approved size (S2).
* `LONG_DISTANCE` 7.8206 → **8.6938 m** and `ORTHO_SIZE` 2.1971 → **2.4437 m**, the same vertical
  framing at 16° and in ortho: key C still prints 454.3 / 454.3 / 454.3 px.
* Preview only. `Arena3D.CAMERA_DISTANCE` stays **4.10 m**, `CAMERA_FOV` 30°, `PX_PER_M` 140, and the
  jump constants are untouched, so match framing, hitboxes and BOX timing are byte-identical
  (asserted against the arena's own constant map). No sprite PNG, pivot, anchor or tick table
  changed: the frame table is still 9 / 4 / 18 ticks with contact on tick 9.

### S2. Every backdrop width is now derived from the camera

* The painted plate was a frozen `NIGHT_PAINTED_PLATE_W := 18.196`. With the wider lens that would
  have left 2.1 % of clear colour down both edges, so it is now
  `night_painted_plate_width() = 2·tan(15°)·(distance + 15)·16/9` = **18.635 m**, zoom **1.0005**,
  and one plate pixel still covers **0.7656** screen pixels — the whole painting, both stacks and the
  beach included, draws at exactly the size the owner approved.
* The 3D-set mockup plate follows the same window plus its old 0.11 m a side (`+ 0.22 m`, 18.855 m),
  so that comparison mode keeps its framing instead of growing a border.
* The preview's own Night sky quad was frozen at 18.20 m for the 4.10 m lens. It is now
  **18.639 m** (window + 4 mm) with the height following the 1376×768 art and the centre derived
  from the floor seam, so nothing is stretched and the quad still covers the frame in every
  non-painted mode.
* The floor's far edge therefore lands 3 rows lower on the plate (row 0.598 → **0.609**), so the
  sand's seam colour was **re-sampled** off `stage_night_alone.png` at that row (sRGB 105,93,111)
  instead of restated: the measured join is a **0.0 %** luminance step (was 9.5 % before the
  re-sample).

### S3. The painted rack at 95 %, on its own ground line

* New art file `godot/assets/stages/stage_night_painted_booth95.png` (1672×941) plus its provenance
  `…booth95.json`, both written by `godot/tools/paint_booth_scale.py` (`--check` re-verifies them).
  The owner's `assets/reference/stage_night.png` is never written to; the manifest records its
  sha256.
* Method: find the rack's silhouette (neutral grey against warm sand and blue sea: saturation
  < 0.30, luma < 0.72, hole-filled), scale that **0.95 about its own bottom-centre**, rebuild the
  thin band it vacates (top 5 %, sides 2.5 %) by mirroring the sea and sand just outside the
  silhouette, and paste the smaller rack back over it.
* Touched region: x 596…1077, y 471…675 on the canvas. Outside that box **163,942 sampled pixels
  are identical** in both files — the two stacks, the palms, the surf and the sand are the owner's
  own pixels, so the stacks keep their exact size relative to the beach.
* Measured: silhouette **477×198 px → 453×189 px (95.0 %)**, ground row **673 → 673**, centre line
  836, i.e. **365 → 347 px** wide on a 1280 px frame.

### S4. Jump headroom, measured on the real match

* New `godot/tools/diag_jump.gd` boots the shipped match through `QAMatch` and launches p1 with its
  own `jump_velocity` (−1000 px/s) under its own gravity (2800 px/s²): **44 frames of flight,
  187.1 px = 1.336 m of rise** at 140 px/m, so the crown reaches **2.878 m** above the sand.
* The frame's top edge over the fighter's plane is `1.0 + tan(15°)·distance`: **2.098 m → 2.222 m**,
  so the clear air above the crown goes **0.56 → 0.68 m**.
* Honest limit: a full jump is *taller than this frame* at both distances — the crown leaves the top
  edge by ~193 px, and holding it would need **7.0 m** of dolly (the match camera dollies out to
  9.0 m when the fighters spread; this fixed shot does not). The check asserts that known
  consequence rather than pretending the jump fits, so the number cannot drift silently.
* With the HUD visible the panel ends at **496 px**, 144 px clear of the fighter's centre column, so
  a jump is never behind it (`qa/night_painted_wider_camera_hud.png`).

### S5. The preview link

* `?sprite=1&shot=night_painted&play=1` boots the painted profile **playing**: the same BOX frame
  the still holds (cursor 3, tick 9) then straight on through the five poses and the rest beat at
  **1.00× full match** (`review_speed` off), HUD hidden for a clean loop; O brings the HUD back and
  it reads `PAUSE: OFF · RATE: 1.00× FULL MATCH`. Verified in the cloud browser: the HUD shows
  `rest 0 · box_05_followthrough.png · tick 42` a few seconds after load, i.e. the loop ran on its
  own from the shot frame.
* `play=0`, a bare `play` and any near miss keep the held still (strict parse, checked).

### S6. Checks, stills, exports

* `sprite_stage_check` **284 / 0** (was 267; **+17** for this pass: lens numbers, plate refit,
  headroom, HUD clearance, rack measurement and pixel identity, manifest, play gate). The rack
  measurement is done the tool's way — row coverage ≥ 45 % for the rack's rows, the body's own rows
  for its edges, so the cast shadow cannot inflate the width.
* `paint_booth_scale.py --check` → OK; `diag_jump.gd` → the numbers in S4.
* Other suites: roster **505 / 0**, live match **676 / 0**, facing all pass. `animation_feel_audit`
  is **flaky at the baseline**: 444 / 0 on some runs, 443 / 1 on others with the same
  `+0.0103 m` HITSTUN (or WALK) sole against a 0.01 m tolerance. Reproduced on the untouched
  `1f86d3f` tree, so it is not this pass's regression, and it was left alone.
* Stills: `godot/qa/night_painted_wider_camera_before_after.png` (the same BOX frame — frame 3,
  tick 9, 1280×720 — before and after, captioned with the lens, the fighter height and the rack
  scale) and `godot/qa/night_painted_wider_camera_hud.png` (the wider framing with the HUD on).
* **Web Preview** `index.pck` **78,715,348 B** (76,885,328 before; +1.83 MB = the rack plate).
  **Production** `51,650,968 B` (+1,128 B of script metadata): the rack plate is added to the `Web`
  preset's exclude list next to the reference painting, so nothing preview-only ships.
* Not verified: the look beyond these two captures (no GPU in the suite, the cloud browser is
  software WebGL), other aspect ratios, and whether the owner wants the fixed shot to hold jumps
  at all — that is a design question this pass answers with numbers only.

### S7. Progress (wider lens)

1. Measured the real jump first (`diag_jump.gd`) so the headroom claim had a number behind it.
2. Pulled the dolly to 4.56 m, derived both plate widths and the sky quad from the camera, and
   re-sampled the seam colour at its new row.
3. Recomposited the rack at 95 % on a copy of the painting, with provenance and a pixel-identity
   audit outside its box.
4. Added the `&play=1` gate and 17 checks; ran every suite, exported both presets.
5. Captured the before/after sheet at the same BOX frame and the HUD-visible still, then wrote this.

## PART T — PITCHER BOX TIMING A/B, GROUNDED CLARKS & A SOFT RIM (2026-11-29, `preview/sprite-test`)

Owner request, executed on the painted Night preview: compare two BOX timings (A · 333 default, B · 423
from the HUD, 432 as a URL-only fallback), add a 0.25× close-review rate, step exactly one drawing per
press, soften Feedback's Night lighting (thin feathered rim on the hat and shoulders, a Clarks highlight
cap with a sand bounce), and ground his feet with a per-pose contact shadow. Baseline: `68026f1` (PART S)
on `preview/sprite-test`.

### T1. Timing variants — only the holds move

* `BOX_VARIANTS`: **333** (3/3/3) default and HUD A side; **423** (4/2/3) HUD B side, where the extra tick
  is held on `box_01_knee_lift` (the peak knee lift) and the stride-out becomes a genuine two-tick flash;
  **432** (4/3/2) fallback, reachable only with `&box=432`. `cycle_box_variant()` (HUD **TIMING** button, key
  **K**) walks A ↔ B and can never land on 432.
* Every variant keeps **9 startup ticks, palm contact starting on tick 9, 4 active and 18 recovery**, plus
  the existing half-beat rest, so `_start_ticks` is the only thing that changes: A `0/3/6/9/13/31`,
  B `0/4/6/9/13/31`, F `0/4/7/9/13/31`.
* Playback: `PLAYBACK_RATES = [0.55, 1.00, 0.25]`; boot 0.55× review, **S** steps the cycle. Tick readout is
  now derived from the timeline position (`authored_tick()`), so 0.25× still reports authored ticks 0…30.
* **PREV / NEXT** pause and step exactly **one drawing** (the rest beat re-uses the follow-through texture
  and is skipped, so a press never seems to do nothing), and the HUD names that drawing's authored range.
  Both are HUD buttons, so the whole comparison is touch-drivable.

### T2. Where the weight actually is (`tools/box_pose_measure.py`)

Measured from the alpha channel in the bottom 32 % of each figure (the two Clarks separate there; the legs
join above it), sole column = mean x of the lowest 12 rows, gap against the drawing's own pivot row:

| drawing | lead sole | weight-bearing sole |
| --- | --- | --- |
| `box_01_knee_lift` | **39.1 cm up** | rear, x −0.001 m |
| `box_02_stride_out` | **8.3 cm up** | rear, x +0.003 m |
| `box_03_plant` | **9.0 cm up** | rear, x +0.003 m |
| `box_04_contact` | on the sand | lead, x +0.015 m |
| `box_05_followthrough` | on the sand | lead, x +0.011 m |

`box_03_plant.png` is therefore correctly named for the REAR foot only: the lead sole first touches in
`box_04_contact.png` on **tick 9**, which the owner's earlier review had already found. Reported numbers,
verified against the art and unchanged by the viewing rate: **lead-foot airborne startup ticks 9 / 9 / 9**
and **last airborne hold 3 / 3 / 2** for 333 / 423 / 432.

### T3. Lighting: a rim you can barely see, and Clarks that sit on the sand

* Rim: 8 mm / 0.52 → **5 mm / 0.34**, weighted into a ring by a second wider tap (`rim_feather` 0.62) so it
  fades inward. It is refused on **bare skin** and outside 0.30 m of the drawing's own **body axis** (the
  midpoint of the two soles) — that is what keeps the oversized BOX palm, which reaches shoulder height and
  is the topmost thing in `box_04`, out of the rim while the hat and shoulders keep it.
* Clarks: a soft luminance **cap** at 0.60 (knee 0.38) applied multiplicatively so the shoe keeps its hue,
  plus an 8.5 % **warm sand bounce** near the ground line. Measured on the delivered pair, brightest shoe
  pixel 0.98 → 0.67 on `box_02`, 0.95 → 0.63 on `box_04`; the shoe's mean r−b rises (0.45 → 0.51), so it
  cools nowhere and reads warmer, not flatter.
* Crown-edge r−b rises on every frame (e.g. `box_03` 0.148 → 0.160) while skin r−b barely moves
  (0.444 → 0.438), which is the "faint on the hat, nothing on the palm" claim in numbers.
* `&lit=0` is the baseline gate (`&fighter_light=0` still works); `N` flips it live.

### T4. Contact shadow, per pose

Three quads share the arena's `contact_shadow` shader: a tight dark **core** on the weight-bearing sole
(1.45 × the measured sole width, min 0.26 m), the **faint wide** layer underneath (2.6 ×), and a **trail**
that keeps a last bit of darkness under the rear foot across the tick-9 handover. The handover is
`SHADOW_TRANSFER_TICKS = 2` (0 reproduces the hard cut as the control): the core travels between the two
anchors and the trail fades, so the darkest point is always under the loaded shoe. Honest note: every
drawing's pivot was already authored under its weight-bearing shoe, so the anchors sit within 1.5 cm of the
origin — the transfer is a small shift plus a stance-width change, not a big jump.

### T5. Checks, stills, exports

* `sprite_stage_check` **317 / 0** (was 284; +33 for this pass: variants, start ticks, the 432 gate, the
  measured airborne table, per-pose anchors, the core/wide/trail layers, the transfer window and the 0-tick
  control, `&lit`). Other suites: roster **505 / 0**, live match **676 / 0**, facing **310 / 0**, feel
  **444 / 0** — the intermittent foot-pin failure did not recur in this run.
* `tools/box_pose_measure.py` (new), `tools/box_pose_strips.py` (new). `bake_night_fighter_grade.py` rebuilt
  with the new parameters and `--check` passes.
* Stills: `qa/box_timing_333.png`, `qa/box_timing_423.png`, `qa/box_timing_432.png` (labelled strips: tick
  range, weight-bearing shoe, lead-sole height), `qa/box_1x_A.png` / `qa/box_1x_B.png` (one cell per authored
  tick at 1.00×), `qa/night_painted_lit_tick9_before_after.png` (tick 9, HUD hidden, lit 0 vs 1 + 1:1 detail).
* **These stills are composites, not screenshots.** This workspace has no GPU (no libGL/X), so Godot cannot
  render here: the strips place the shipped PNGs on the shipped painting with the scene's own camera maths
  and draw the contact ellipses from the same anchors/opacities. The interactive link is the real render.
* **Web Preview** `index.pck` **78,739,108 B** (was 78,715,348 B; +23,760 B of script + measured table).

### T6. Progress (this pass)

1. Measured the drawings first (`box_pose_measure.py`), which corrected a tan-colour first attempt that read
   the cream sole as empty and put the lead foot 25 cm up instead of 9 cm.
2. Added the variant table, the 0.25× rate, authored-tick readout and one-drawing stepping; wired the HUD's
   TIMING control and both touch buttons.
3. Re-baked the grade with the thin feathered rim, the palm refusal and the Clarks cap/bounce; extended the
   param table and its drift check.
4. Built the three-layer contact shadow with the two-tick transfer and a 0-tick control case.
5. Ran every suite, exported the Web Preview, composed the review stills and wrote this.

### T7. Live check on the deployed build (signed out)

Pushed `199f28b` to `preview/sprite-test`; the workflow republished `Geefense/Sound-Clash-Brawl-Preview`
(served `index.pck` **78,739,108 B**, the exact size of the local `Web Preview` export, `index.wasm`
`application/wasm`). Opened `?sprite=1&shot=night_painted&play=1` in a signed-out cloud browser — no GPU, so
software WebGL at a few frames a second, which is a browser limit, not the build's:

* Boot state, read off the live HUD: `RATE 1.00x MATCH`, `TIMING A · 333`, `PAUSE: OFF`, `night_painted`,
  `fighter light on`, `box 3 · box_04_contact.png · tick 9` — the `&play=1` gate does start the loop at match
  speed on load. Six samples 0.9 s apart produced **5 distinct frames** with one repeat, i.e. the loop is
  cycling, and a paused step run captured each drawing in authored order (A: 0-2/3-5/6-8/9-12/13-30).
* `K` moved the HUD to `TIMING B · 423` and the stride-out to **tick 4**, which is the extra knee-lift tick
  showing up where it should. **432 never appeared** through the HUD cycle.
* Real-render lighting, same paused tick 9, HUD hidden, `lit=1` vs `N` (off), 1024x768: palm mean luma
  115.3 vs 116.9 (unchanged, max 235 both) — the rim still refuses the palm; jacket mean 59.5 vs 65.2 and
  max 189.8 vs **255.0**; hat 51.3 vs 52.2; shoe mean 99.6 / 108.1 vs 95.0 / 105.5 while shoe **max luma falls
  244.5 → 167.1** — the blown cream sole edge is gone and the shoe stays warmer, not flatter; sand unchanged.
* Files: `qa/live_1x_A.png`, `qa/live_1x_B.png` (real engine cells, one per drawing, tick ranges labelled),
  `qa/live_lit_tick9_before_after.png` (real lit/lit=0 pair + 2x Clarks detail), `qa/live_lit_tick9.png`,
  `qa/live_unlit_tick9.png`, `qa/live_A_hud.png`, `qa/live_B_hud.png` (HUD proof of variant + rate).
* Reading A vs B at 1.00x: the drawings are identical art, so the only difference is hold length — A holds the
  peak knee lift 3 frames and the stride-out 3; B holds the lift 4 and the stride-out **2 frames (33 ms)**.
  One extra frame of load is not worth a stride-out you can miss, so **A · 333 stays the default** and B
  stays a HUD comparison; 432 remains URL-only.

## PART U — THE "A TOUCH MORE LEAN" KNEE-LIFT SETTLE (2026-11-29, `preview/sprite-test`)

Owner request, executed: restore the BOX windup from the take he picked in the original comparison —
**"a touch more lean"**. He reviewed both originals and prefers that one, and the detail to recover is
the slight leftward settle over the rear Clarks while the lead foot is raised, just before Feedback
drives forward. Scope: the windup only. The approved stage, camera (4.56 m), lighting/grade, contact
shadows, the delivery illustrations and every timing control stay as PART T left them — this part lands
ON TOP of PART T on the same branch, and the two are one timeline, not two features.

### U1. Which take, and where it is in the file

`Feedback_Baseball_Pitch_BOX_Lean_Comparison.mp4` (1600×540, H.264, 60 fps, 10.78 s, 703,743 B; also at
`artifacts/sound-clash/art-source/references/` and `.../feedback/box-handoff-2026-11-13/`) is two
side-by-side panels of the SAME five BOX poses: the red panel **`A TOUCH MORE LEAN`** on the left and the
grey panel **`PREVIOUS SUBTLE LEAN`** on the right, both footer-stamped
`POSE / TIMING TEST · APPEARANCE PENDING`; the knee-lift panel alone adds
`KNEE LIFT - MOVEMENT CANDIDATE` / `APPEARANCE CLEANUP STILL PENDING`.

Decoded with the `imageio-ffmpeg` 9.0.2 binary in a scratch venv (this VM has no system ffmpeg): all 647
frames were extracted and grouped by their burned-in headers. The knee lift holds at frames
**1 / 151 / 361 → t = 0.00 / 2.50 / 6.00 s**. No MP4 pixel becomes a runtime texture — the video is
measurement only.

### U2. What the two takes differ by (measured, not described)

Both panels come from the same render pipeline at the same figure height (335 px crown-to-sole) and are
already aligned on the planted rear shoe, so they subtract directly. Re-aligned on the sole
(centre x 179.5, sole row 359), knee-lift hold:

| band | more-lean minus subtle |
| --- | --- |
| hat → waist, alpha centroid | **−4.4 px = −1.3 %** of figure height |
| head + torso centroid | **−5.0 px = −1.5 %** |
| torso principal axis | **+2.6°** further back |
| waist → sole centroid | **+0.1 px = 0.0 %** — legs and rear Clarks do not move |

Poses 2–5 measure the same both ways (0.1–1.2 %, no consistent sign): **only the knee lift differs**, and
it differs exactly as the owner remembers — the body above the waist settles back over the planted foot
while the lead foot is up.

### U3. Why a bake is the faithful recovery, and what it touches

`box_01_knee_lift.png` is byte-identical (SHA-256 `66503f8e…`) to `Subtle lean knee-lift sprite.png` — the
SUBTLE take. The more-lean original drawing is **not in this repository** (the `box-handoff-2026-11-13`
folder, both alternate knee lifts there, the five-pose continuity sheet, `Feedback_Forward_Prepared_Transparent.zip`
and the other worktrees were all checked); its only record is inside the 1600×540 video at 335 px, which
is not a usable 1024×1536 texture.

So **`tools/paint_lean_settle.py`** copies the delivery illustration through a per-row horizontal shift
that is **0 at the waist row** (805) and smoothsteps to **−21.7 px = 1.8 % of the 1204 px figure** at the
crown — the video's own measured lean:

| file | crown shift at scale | role |
| --- | --- | --- |
| `box_01_knee_lift_lean50.png` | −11 px (50 %) | the authored in-between |
| `box_01_knee_lift_lean100.png` | −22 px (100 %) | the selected take |

Pixels are COPIED, never resampled (an integer row shift cannot blur the drawing); alpha is carried
through, the opaque texel count is unchanged (310,706), the sole row 1406 is byte-identical, and canvas,
pivot (424, 1406) and pixel scale are the pose's own — the anchor, the footprint and PART T's contact
shadow therefore do not move. `--check` re-bakes and compares; `box_01_knee_lift_lean.json` records the
source SHA-256, the measurements and the video provenance. `bake_night_fighter_grade.py` grades all seven
frames and `--check` reports `night_grade: 7 frames, OK`.

### U4. In PART T's timeline — the knee beat is three drawings, contact still tick 9

`_rebuild_timing()` now splits the variant's OWN knee tick count across the three settle drawings:
**A · 333 → 1 / 1 / 1**, **B · 423 and F · 432 → 1 / 1 / 2**, so B's extra load tick lands on the settled
lean — the pose that longer hold exists to show. Stride, plant, contact and the rest keep their ticks, so
every variant is still **9 startup ticks with palm contact on tick 9**, 4 active, 18 recovery, and the loop
is 8 timeline entries and **0.74 s**. `_start_ticks` is `[0, 1, 2, 3, 6, 9, 13, 31]` (A) /
`[0, 1, 2, 4, 6, 9, 13, 31]` (B) / `[0, 1, 2, 4, 7, 9, 13, 31]` (F).

Playback is PART T's rate cycle, unchanged: boot 0.55× review, **S** steps 0.55× → 1.00× → **0.25× close
review**, and `&rate=0.25` boots straight into the close review (`close_rate_query`, exact value only).
At 1.00× the settle is three 60 Hz frames; at 0.25× it is twelve. Keys **1–8** hold the eight entries —
**2** and **3** are the 50 % and full lean — and PREV/NEXT now walk 7 drawings.

### U5. Checks, stills, exports

* `sprite_stage_check` **327 / 0** (PART T's 317, +10). The re-based assertions are the honest part: the
  variant holds are now asserted as knee-total + stride + plant (A 1+1+1 / 3 / 3, B 4-total with the
  settled lean on 2, F the same), the start-tick tables above, contact's `durations[5]`, the stepped
  drawing's authored tick 1, and the settle's own pixel measurements (crown/waist/sole, opaque count).
* Suites: roster **505 / 0**, live match **676 / 0**, facing **310 / 0**, `animation_feel_audit`
  **444 / 0 on one run and 443 / 1 on two others** — the SAME intermittent `feedback WALK facing -1`
  foot-pin PART T recorded, unrelated to this loop (four runs were taken and one was clean).
* `paint_lean_settle.py --check` OK (2 files), `bake_night_fighter_grade.py --check` 7 frames OK.
* Stills, re-shot on THIS build so they carry PART T's grade and shadow: `qa/box_windup_lean_before_after.png`
  (2552×1368 — ticks 0 / 1 / 2 / 3 / 6 / 9, the delivered windup above, "A TOUCH MORE LEAN" below; the
  before row repeats the delivery drawing for ticks 1–2 because that is exactly what shipped) and
  `qa/box_windup_lean_closeup.png` (the knee lift at 1:1, delivery vs full lean).
* **Web Preview** `index.pck` **82,927,776 B** (PART T 78,739,108 + the two drawings and their graded
  copies). **Production** `51,652,024 B` (+544 B of script): the new PNGs stay out of the `Web` preset
  with the rest of `legacy_feedback/`.
* Verified live in the cloud browser on the merged build: `FRAMES 7/7 PNGs · all imported`,
  `box 0 · box_01_knee_lift_lean100.png 1024×1536 · tick 2 · 1.00× full match · PAUSED · night_painted ·
  fighter light on`, `RATE: 0.25× CLOSE` after two S presses, `TIMING: A · 333`.
* **Not verified here:** GPU rendering and other aspect ratios (1280×720 software WebGL only), and
  whether the settle reads at 1.00× on a real 60 Hz display in person — that is the owner's call, which
  is what 0.25× is for.

## PART V — THE BOX PRACTICE DRILL (2026-11-29, `preview/sprite-test`)

Owner request, executed: a **preview-only practice drill** where he controls Feedback, presses **K**, and
throws the approved pitcher BOX at a **stationary, non-attacking defender** on the painted Night stage.
Real heavy input, real combat resolution: the poses are driven by the attack's own combat ticks, the
shipped hitbox/hurtbox/hitstop/defender reaction decide every outcome. Two repeatable attempts: one inside
reach that lands, a Reset that moves the same defender just outside reach for a clean miss. Nothing about
shared combat timing, hitboxes or `scripts/BaseFighter.gd` changed — the audit's byte-identical SHA-256 pin
still passes.

### V1. Where it lives, and the two links

The drill is a mode of the SAME `SpriteStageTest` scene, not a second stage: `?sprite=1&shot=night_painted&drill=1`.
`shot=night_painted` gives it the approved camera (30°, 4.56 m, centred on Feedback), the painted plate, the
Night grade and the stage's own contact-shadow code; `drill=1` adds `BoxDrill` and nothing else. `drill_query`
accepts only the exact value `1`, so a near miss keeps the review loop.

* Review loop, unchanged: `…/?sprite=1&shot=night_painted&play=1` (+ `&rate=0.25`).
* Drill: `…/?sprite=1&shot=night_painted&drill=1`.

One bug came out of the browser test: that link's clean-capture profile hides the HUD, so the drill arrived
with no buttons. `start_drill()` now takes the HUD back (`set_capture_clean(false)`, `set_hud_visible(true)`)
and the suite asserts it, so the two touch controls cannot silently disappear again.

### V2. Real input, real combat — and why `BaseFighter.gd` is untouched

The first cut briefly added a `movement_locked` flag to `BaseFighter.gd`. The animation-feel audit failed it
on the pinned SHA-256, which is the point of that pin: **the drill does not need combat changed, it needs its
own action set.** `BoxDrill` registers `drill_<command>` for every command `BaseFighter`'s local poll asks
for and binds exactly ONE event — `drill_heavy` ← `K` (`physical_keycode`). No movement, jump, guard, crouch,
taunt or grab action has an event, so Feedback stands on his mark; pressing K goes K → action → latch →
`_start_attack(&"strong")`, the shipped path, and the shared `p1_*` defaults are never rewritten. Both bodies
are the shipped `BaseFighter.tscn`: p1 local input, p2 `use_local_input = false` + `input_locked = true`, no
AI, no guard, no events. The drill has no combat rules of its own.

Reach is read from the shipped data, not tuned: hitbox 108×54 at x 96 → far edge 150 px; hurtbox 70 wide
(±35) → a contact needs **7…185 px**. Attempt 1 = **160 px**; Reset = **196 px**, where the hurtbox's near
edge (161) sits **11 px** past the hitbox's far edge. Timing is the current default **A · 333**: 9 startup,
4 active, 18 recovery, BOX 15 damage, hitstop 6, hitstun 22, knockback (260, −60).

### V3. The drawings follow the combat ticks, not a second clock

`_update_feedback()` reads `p1.state` + `p1.state_frame` and the attack's own tick budget; the drawing table
is the illustrated sequence from 6c3a412 (knee lift 50 % / full lean → stride out → plant → slap → follow
through). Contact is the first ACTIVE tick, **tick 9**, and the hitstop freezes `state_frame`, so the palm
holds **10 ticks** (4 active + 6 hitstop) — the same freeze the match has. Recovery ticks 0–17 draw the
follow-through. The stage's cursor/frame-age pair is derived from the tick so its two-tick shadow handover
lands on the same tick here. The knee-lift lean and the mic-hand elbow tuck in the startup are the approved
drawings, unchanged.

The defender draws `night_grade/idle_01.png` and swaps to `night_grade/16_gut_punch.png` while its own FSM is
HITSTUN/KNOCKDOWN/KO/THROWN. Both are new bakes from the same grade script (`bake_night_fighter_grade.py`
now has 9 frames with a per-frame source path; `--check` → `night_grade: 9 frames, OK`), so the ready stance
and the defender sit on the painted Night's own value. No spark, note, callout or shockwave is built.

### V4. Two attempts, and a Reset that flips the spacing

`Reset / Change spacing` (R, or the on-screen button) re-marks BOTH bodies through the match controller's own
`reset_for_round` — no stale hitbox, buffered press or hitstop can survive it — restores both healths and
flips 160 ↔ 196 px. Attempt 1 lands, attempt 2 from 196 px misses, Reset again returns to attempt 1. A landed
BOX shoves the defender to ~221 px, so the HUD says `ATTEMPT RE-MARK · press Reset` until the pair is re-marked
rather than pretending the old spacing still stands.

The HUD drill panel (470 px at 10,300, review panel hidden) carries `TIMING A · 333 · 9 startup / 4 active /
18 recovery · painted NIGHT · FX off`, the attempt/gap/verdict line, the result line (`LANDED · 15 damage ·
hitstop 6 ticks · Reset for the clean miss` or `MISS · follow-through completed · Reset to bring attempt 1
back`) and the throw/land/miss count. The two buttons are stacked full-width 450×46, so touch and keyboard
reach the same two entry points (`drill_press_box()`, `drill_reset()` → the drill, never the FSM directly).

### V5. Checks, browser run, sizes

* `sprite_stage_check` **377 / 0** (PART U's 327, +50). New assertions: only heavy is bound and the shared
  `p1_*` set is untouched, the HUD takes itself back from the clean-capture profile, the two buttons and both
  entry points, the tick→drawing table (startup 0/1/2/3/3/3/4/4/4, active 5, recovery 6), contact on tick 9,
  10 contact ticks, one landing, 15 damage, 6-tick hitstop, the defender's FSM **and its swapped drawing**
  (`16_gut_punch.png`), the sprite travelling >0.2 m with the knockback, the 196 px miss with 0 hits / no
  hitstop / defender IDLE and untouched, full follow-through to recovery tick 17, and repeats after Reset.
* Suites: roster **ALL CHECKS PASSED**, live match **676 / 0**, facing **310 / 0**, `animation_feel_audit`
  **444 / 0** — including the `BaseFighter.gd` byte-identical pin.
* Verified in the cloud browser on the exported build: the drill boots on the painted stage with both figures
  grounded and the two buttons on screen; **K** and the on-screen BOX button both land attempt 1 (15 damage,
  the defender bent over in its hitstun drawing, palm through the contact, pushed back); the on-screen Reset
  button moves the defender to 196 px; K from there is a clean miss with the defender untouched and the
  follow-through completed; Reset returns to 160 px.
* **Web Preview** `index.pck` **83,211,544 B**. Production keeps stripping `legacy_feedback/`, so the two new
  PNGs cost it nothing.
* **Not verified here:** the feel of the impact itself (that is the owner's approval call), anything above
  software WebGL at 1280×720, and a real touch device — the buttons were clicked with a synthetic pointer,
  which exercises the same Godot `Button` path but not a thumb.

### V6. The point/poke fix — the drill boots ready and J plays the point (2026-11-30)

Owner report: on the published Chromebook link the drill opened on the big-hand BOX contact and **J did
nothing**. Cause, reproduced on that link and in the headless suite: `62ec4dd`'s new line
`var pointing := tick >= 0 and p1.get("_attack_id") == &"jab"` cannot infer a type — `get()` is untyped —
so `BoxDrill.gd` failed to PARSE, `SpriteStageTest.gd` (which preloads it) then failed to load, and
`start_drill()` died at `DRILL_SCRIPT.new()` with `Invalid call. Nonexistent function 'new' in base
'GDScript'`. The stage stopped after `hud.set_drill_mode(true)`: the HUD buttons appeared, the review loop
stayed frozen on its last pose, and no K/J/R input reached anything. The suite showed it as its one red
line (330 checks, 1 FAIL).

The fix, in two places:

* **Type the read.** `var attack_id: StringName = p1.get("_attack_id")` and
  `var pointing: bool = tick >= 0 and attack_id == &"jab"`.
* **Hold the point for the whole light attack.** The `09_point.png` branch used to fire only while
  `State.ATTACK_ACTIVE`, so J showed the drawing for 3 ticks and drew the ready stance for the 4 startup
  and 9 recovery ticks — a flash that reads as nothing. It now covers startup/active/recovery and hands the
  ready stance back when the attack ends. The light attack's own timing is unchanged (the jab's 4/3/9).
* **A point is not a BOX attempt.** `_begin_attempt`/`_finish_attempt` now key off
  `_attack_id == &"strong"`, so J cannot bump THROWS / LANDED / MISS or the attempt log. It still runs the
  shipped light attack, hitbox and hitstun.

Nothing else moved: the painted timber stage, fight camera, fighter scale, contact shadows, BOX timing
(A · 333, 9/4/18), Reset spacing (160/196 px) and FX-off state are untouched, and `BaseFighter.gd` is still
byte-identical.

* `sprite_stage_check` 330 → **389 / 0**. New assertions: the drill boots on its graded ready stance
  (`night_grade/idle_01.png`, drawing 7) and not on a BOX drawing; J arrives through the drill's own
  `drill_light` action; the point covers startup, ACTIVE and recovery and every one of those ticks draws
  `09_point.png`; the ready stance returns when the attack ends; the BOX counters and verdict are
  untouched by the point; the drill is left on attempt 1 at 160 px.
* `animation_feel_audit` **444 / 0**, including the byte-identical `BaseFighter.gd` pin.
* Browser, Chrome 1280×820, **WebGL 2.0** (`WebGL 2.0 (OpenGL ES 3.0 Chromium)`), on the locally served
  Web Preview export: boot = ready stance, `ATTEMPT 1 OF 2 · IN REACH · 160 px` / `READY · press K`; **J** =
  `09_point` with the arm out, the defender taking the shipped hitstun, then back to the ready stance;
  **K** = the full BOX and `LANDED · 15 damage · hitstop 6 ticks`; **R** = `2 OF 2 · OUT OF REACH · 196 px`,
  K from there = `MISS`; **R** again = `1 OF 2 · IN REACH · 160 px`.
* **Not verified here:** the owner's own hardware, and whether the point's 16-tick hold is the pose he
  wants (that is his call, not a measured result).

### PART W. Gym overlay: live boxes, feet, rear-heel lock and pose readout — November 30, 2026

**Commit `c4f3980` on `preview/sprite-test`.** A preview-only debug overlay in the existing
gym/review view (`?sprite=1`). It is off at boot; `U` (a letter, no F-key), the new HUD
`OVERLAY` button, or `&overlay=1` turns it on. The drill refuses it, and the match never loads
the stage, so neither changes. With the overlay off the stage draws exactly what `f6ae207`
drew: tick 2/9 × lit 0/1 clean captures are pixel-identical (diff bounding box `None`, max
channel delta 0). The one always-visible addition is a HUD button in the previously empty 22nd
grid cell (the panel does not resize), plus the layer panel only while the overlay is on.

* **Layer 1 — boxes.** Collision (`stand_size`/`crouch_size`) and hurt (`hurt_rect()`) are read
  from a live `BaseFighter.new()`, not a copied constant; the attack rectangle is read from
  `attacks[&"strong"]` and drawn **only** on active ticks 9–12 (startup 9, active 4,
  recovery 18). Cyan solid, green dashed, magenta solid, each labelled with size and offset.
  The scene's stale `Hurtbox` (70×170) is deliberately not used; the fighter's `Body` shape is
  60×160 at y −80.
* **Layer 2 — feet.** One marker per foot at the measured sole centre, plus the contact
  shadow's own anchor line (`contact_shadow_anchor`) and its height/gap.
* **Layer 3 — rear heel.** A vertical line through the rear heel, locked on the knee-lift
  drawing (entry 2, drawing 3) and held there while poses step; the label reports the lock and
  drift in screen px from the current rear heel. Turning the layer back on re-locks.
* **Layer 4 — soles.** Lowest opaque row per foot, from the drawing's alpha (bottom 32 % band,
  8-connected blobs ≥ 2500 px, sole = lowest 12 rows), cached per file name. First enable
  measures in ~65 ms.
* **Layer 5 — pose HUD.** Tick, pose name/drawing/phase, chain (`A · 333` or `B · 423`), and
  hat/shoulder px offsets from the rear heel, measured in drawing px at the 0.00316 m/px
  drawing scale. The same overlay follows both BOX chains; B is checked in the suite.
* **Each layer is switchable** from five touch buttons in a panel clear of the review grid;
  works with 0.25×, Previous/Next and ghost. No gameplay, hit logic, BOX timing/lean/elbow
  tuck, lighting, camera, stage, shadow or match value was changed.
* **Verified:** `sprite_stage_check` 434/0, `headless_roster_check` 505/0, `live_match_check`
  676/0, `facing_audit` 310/0. `animation_feel_audit` has a pre-existing flaky sole check
  (WALK/TAUNT facing −1, 1.02–1.12 cm against a 1 cm tolerance) and was not touched.
* **QA captures:** `godot/qa/gym_overlay/` (`overlay_tick{2,9}_lit{0,1}.png`,
  `overlay_hud.png`, baseline and new-build off frames).
* **Not verified:** the owner's hardware/touch; the public deploy is only reported after it is
  loaded signed out.

### PART X. Proposed HURT and palm ATTACK rects, overlay-only — November 30, 2026

**Branch `preview/sprite-test`, based on `f6a8de9`.** This is a preview-only sixth overlay layer
(`proposed`, default ON, `PROPOSED` touch button; `U` still hides all of it). No value the match
reads was touched: `BaseFighter.gd`, collision/hurt/attack data, startup/active/recovery, damage,
hitstop, lean, elbow tuck, lighting, camera, stage and shadows are unchanged. With the overlay
off the stage is pixel-identical to `f6a8de9` on all four clean captures (tick 2/9 × lit 0/1:
diff bounding box `None`, max channel delta 0, 0 differing pixels).

**Proposed HURT, per drawing.** Measured from each drawing's alpha: union of the two shoe x-spans,
the central hip/leg run and the crown run nearest the torso axis. This keeps the head/hat and
feet and excludes the extended arm, the palm and the mic cable. Match px at 140 px/m, relative to
the actor root (x, y = top-left):

| drawing | pose | x | y | w | h |
|---|---|---:|---:|---:|---:|
| `box_01_knee_lift.png` | knee lift | −35.14 | −215.52 | 60.07 | 215.70 |
| `box_01_knee_lift_lean50.png` | half lean | −36.76 | −215.52 | 61.68 | 215.70 |
| `box_01_knee_lift_lean100.png` | full lean | −38.37 | −215.52 | 63.29 | 215.70 |
| `box_02_stride_out.png` | stride out | −12.55 | −205.66 | 125.51 | 205.84 |
| `box_03_plant.png` | plant | −13.90 | −208.71 | 125.15 | 208.89 |
| `box_04_contact.png` | contact | −150.85 | −215.00 | 175.18 | 215.44 |
| `box_05_followthrough.png` | followthrough | −151.74 | −214.55 | 176.51 | 215.00 |

Drawn orange per pose as the review keys 1–8 step the set, labelled `PROPOSED HURT`.

**Proposed palm ATTACK.** Largest 8-connected skin component, cut at its bbox x midpoint and
keeping the right half at full component height: middle of the oversized palm to the fingertips,
excluding wrist, heel, forearm and sleeve. The timeline holds `box_04_contact.png` for all four
active ticks (start 9, then 13 and 31), so **FOLLOW and FIXED are the same rect**:

| tick | FOLLOW x, y, w, h | FIXED x, y, w, h |
|---|---|---|
| 9 | 102.19, −214.11, 61.05, 84.05 | 102.19, −214.11, 61.05, 84.05 |
| 10 | 102.19, −214.11, 61.05, 84.05 | same |
| 11 | 102.19, −214.11, 61.05, 84.05 | same |
| 12 | 102.19, −214.11, 61.05, 84.05 | same |

Current rect stays drawn magenta: 108×54 at (96, −125), i.e. x 42…150. The proposal overlaps
**20.44 %** of its own area with the current rect and the fingertips reach **+13.24 px** past the
current right edge (far edge 163.24). **Recommend FIXED**: all four active ticks show the same
drawing, so FOLLOW is identical but carries per-tick bookkeeping with no extra accuracy; FIXED is
the exact box for the held art. Geometry check, not changed: at the drill's 196 px spacing the
defender's near hurt edge is 166 px (60-wide hurtbox), so the current far edge 150 misses by 16 px
and the proposal reaches 163.24, still missing by 2.76 px. At 160 px the near edge is 130 px and
both land. So FIXED does not flip the drill's 196 px clean miss; it narrows that margin from 16 px
to 2.8 px. Do not switch the match to either proposal without the owner's call.

**Overlay fixes.**
* **a) Chain labels.** The pose HUD now names the art chain separately from timing:
  `ART pitcher 5-pose / 7-drawing set (this loop)` and
  `MATCH 12_backhand_windup / foot-off upload / 14_followthrough`, with `TIMING A · 333`
  (or `B · 423`) on its own line.
* **b) Drift.** The HUD was right for its viewport: at 1280×720 the fight camera is 295 px/m, so
  rear-heel drift is **−297 px = −1.010 m**. The audit's −257 px corresponds to a ~622 px render
  height (254.6 px/m), not 720. The report is corrected, not the HUD; the HUD now prints the
  world delta and the px/m it used, so the screen number can be checked.
* **c) Collision offset.** Not intentional. It was an overlay bug: `body_world` used
  `_body_pos.x` as the left edge while the hurt rect is centred. It now uses
  `_body_pos.x - size.x * 0.5`; collision and hurt are both 60×160 at (−30, 0), identical.

**Audit answers.**
* **a) K in the timber drill.** K runs the real `strong` attack: match chain
  `12_backhand_windup / foot-off upload / 14_followthrough`, startup 9, active 4, recovery 18.
  Tick 9 is the first active tick, so yes, tick 9 applies. The drill's visual override replaces
  that chain's art with the pitcher 7-drawing set (tick 9 = `box_04_contact.png`). The approved
  lean and elbow tuck are baked into the pitcher knee-lift drawings (the lean50/lean100 startup
  poses) used by that override; they are **not** in the match chain's 12/14 art, which a real
  match still plays.
* **b) Roster swap.** `godot/scripts/fighters/FighterRoster.gd` lines **53–58**: the `attack_anims`
  block, lines **55–57**, map Feedback's `jab` startup/active/recovery to `open_slap`. The roster
  swap is real and the match's light attack uses `open_slap`. **However, J does not play the point
  in the deployed drill.** Tested signed out (0 cookies) on the public link at 1280×720: K lands,
  but J at 100 ms and at 700 ms leaves the fighter in READY with THROWS 0 / LANDED 0 / MISS 0 and
  no `09_point.png`. `BoxDrill` binds `p1.input_prefix = "drill_"` and `BaseFighter` reads
  `drill_light`, and the headless check still passes; the public web build nevertheless did not
  respond to J in three tries (tap, 100/700 ms, held 120 ms), and the fighter stayed in READY.
  This is a browser-input discrepancy, not a roster failure; the root cause was not established
  here and no fix was attempted (out of this task's scope). The point must be treated as not
  working in the deployed signed-out browser.

**Verified.** `sprite_stage_check` **446 / 0**; `headless_roster_check` **505 / 0**;
`live_match_check` **676 / 0**; `facing_audit` **310 / 0**; `animation_feel_audit` **444 / 0**
(the known WALK/TAUNT sole flake did not flip). Browser captures at 1280×720, fight camera, FX
off, lit: `godot/qa/gym_overlay/prop_tick{2,9,10,11,12}_lit1.png`; off baselines and new-build
off frames `f6a8de9_off_*` / `prop_off_*`; `prop_tick9_lit1.png` shows the current magenta rect,
the cyan FOLLOW rect and the lavender dashed FIXED rect together. Public signed-out captures:
`deployed_prop_tick9.png`, `deployed_k_signed_out.png`, `deployed_j_point_signed_out.png`;
GitHub Actions run `46405440716` on `902f909` succeeded, and the public page loaded with 0
cookies before the overlay and drill checks.

## PART W — THE SLOT PRE-CONTACT SHOULDER-TURN POSE (2026-11-30, `preview/sprite-test`)

**Ask.** Put the owner's shoulder-turn drawing into the BOX startup *immediately before* the palm
contact, keyed to clean alpha like the other BOX PNGs, graded for the Night stage, preloaded
statically, anchored on its measured lead Clarks sole, and given its own per-pose PROPOSED HURT
rect in the overlay / `&rects=1` drill table — while keeping the exact 9 startup / 4 active / 18
recovery ticks with palm contact strictly on tick 9.

**The upload is a JPEG.** `5ce354f`/`fcc0252` ("Add files via upload") landed
`godot/assets/sprites/legacy_feedback/box_03b_precontact.jpg` on top of `bc37b44`: 1264×848, RGB,
no alpha, solid white paper (corner pixels 251–255). The request names a `.png`, so the JPEG is
kept byte-identical as the source of record (SHA-256
`70d915d5bb75c76a5e72ed3c3dd28db4adb43eebb053075c3c2b498967871783`) and
`tools/key_white_background.py` writes `box_03b_precontact.png` beside it (SHA-256
`d34d129e37b5dc6294e836a257fa643e3f00546a7dca8289d266ec896b622ffc`, 1264×848, 93.2 % fully
transparent, 6.5 % fully opaque).

**Keying rule, and why a flood fill was not enough.** The paper is white, and so are Feedback's
sleeve stripes, his grin and the Clarks' crepe sole — a global luminance key would punch holes in
all three. A border-connected flood fill was tried first and left a white hole between the legs
and inside the mic-cable loops, because the pose and the cable enclose them. What works is a
*TIGHT* white test (every channel ≥ 244, channel spread ≤ 6): the paper passes it, every drawn
light detail fails it. So the tight white is background wherever it appears, the 3 px anti-aliased
fringe gets an alpha ramp from its own darkness and is unpremultiplied against white, and isolated
JPEG specks are dropped. Checked visually on magenta: stripes, teeth and sole intact, the leg
pocket and both cable-loop holes empty. The tool carries its own `--check` (a fresh key must match
the shipped PNG byte for byte), and the suite independently asserts the delivered alpha geometry
below, so a hand-edited PNG cannot slip through unnoticed.

**Night grade.** `tools/bake_night_fighter_grade.py` gained the frame (its own pivot and pixel
scale) and re-baked `night_grade/`: 10 frames now, `grade.json` records the new source SHA-256,
canvas, pivot (740.5, 743.0) and pixel size 0.003561200923787529. Measured on the pair: highlights
−24.6 %, jacket −0.8 %, shadow b/R 0.527 → 0.705 — the same grade as its neighbours.

**Anchor and scale.** The drawing is its own one-drawing set. Alpha ≥ 0.22 spans rows 315–747, so
its figure is 433 px and its scale is 1.542 / 433 = **0.0035612 m/px** (it renders 1.542 m tall,
like every other BOX frame). The pivot is the **LEAD Clarks sole**: its lowest row 743, centred on
column 740.5 → `pivot = (740.5, 743.0)`, placed by the same `centered Sprite3D` maths as the rest.
The REAR sole sits 4 px (1.4 cm) lower in the art, so the lead sole, not the rear, is what the
frame stands on — which is what the ask specified. `qa/box_pose_measure.json` records: lead sole
x 691–787 (97 px, 0.345 m), lowest row 743, gap 0.000 m (DOWN); weight-bearing = that same lead
sole, anchor +0.0006 m from the actor origin.

**Startup split (9 ticks, contact still on tick 9).** Four startup drawings now, and the variants
were renamed to say what they are, because their old names described the old splits:

| Variant | knee lift | stride | plant | pre-contact | total |
| --- | --- | --- | --- | --- | --- |
| **A · 3222** (default, HUD "A") | 3 (1/1/1 settle) | 2 | 2 | 2 | 9 |
| **B · 4212** (HUD "B") | 4 (1/1/2) | 2 | 1 | 2 | 9 |
| **F · 4311** (URL only) | 4 (1/1/2) | 3 | 1 | 1 | 9 |

The authored tick starts in A are therefore 0 / 1 / 2 / 3 / 5 / 7 / 9 / 13 / 31 (knee ×3,
stride, plant, **pre-contact ticks 7–8**, contact 9–12, recovery 13–30, rest 31). Palm contact is
still tick 9 exactly, 4 active and 18 recovery are untouched, and `box_startup_ticks()` still
returns 9. **`&box=432` is gone**: the URL fallback is now `&box=4311`. Nothing else about the
attack, damage (15), hitstun (22), hitstop (6), the shipped hurt box or the match chain
(12_backhand_windup / foot-off upload / 14_followthrough) changed.

**The lead foot now lands two ticks early — on purpose.** `box_pose_measure.py` re-measured all six
drawings: the plant still has the lead sole 8.97 cm up and the rear foot loaded, while the new
drawing has the lead sole *on* the sand. So the lead lands on tick 7 rather than tick 9, and the
airborne accounting in `qa/box_pose_measure.json` says so (7 / 7 / 8 airborne startup ticks for
3222 / 4212 / 4311). The palm still arrives on tick 9; the foot simply gets there first, which is
what the drawing depicts.

**Shadows.** `BOX_SHADOW` gained a sixth pose entry for the new drawing (anchor +0.001 m,
sole 0.345 m, measured), so the contact shadow sits under *its* landing lead sole. The tick-9
handover now lerps from pose 3 (pre-contact) to pose 4 (contact) instead of 2 → 3 — same tick, same
two-tick fade, same shader, same opacities. The candidate back-Clarks ellipse keys moved 5,6 → 6,7
and deliberately **not** to the new drawing, whose lead sole has just landed and is already covered
by the per-pose shadow.

**Per-pose PROPOSED HURT.** The overlay's alpha measurement (`_proposed_body`: stance feet + the
central torso run + the crown run near the torso axis, so the extended rear arm and the mic cable
cannot widen it) measures the new drawing at **195.44 × 215.88 at (−171.76, −213.39) match px**
relative to Feedback's root. It is painted as `PROPOSED HURT d6/8` in the review overlay and is
index 5 of the drill's `&rects=1` HURT table (`_hurt_rects`), so with the switch on, Feedback's
live `hurt_override` is that box while the pre-contact drawing is on screen. The drill's contact
and palm indices moved with the insertion: contact drawing index 5 → 6, follow-through 6 → 7,
`IDLE_DRAWING` 7 → 8, and the rear-shadow candidate keys with them.

**Lighting, camera, stage, timings that must not move — did not.** No change to damage, hitstun,
hitstop, the BOX window, lighting params, camera, stage, 132 BPM, Crowd Hype or the 31 Patois
entries. `BaseFighter.gd` was not touched in this part.

**Checks.** `tools/sprite_stage_check.gd` grew to **473 checks / 0 FAIL**: the eight preloads and
nine timeline entries, the six-drawing order with `boxb` between plant and contact, the 9/4/18
holds and the tick-9 contact, the three renamed variants and their start ticks, the URL gate on
`&box=4311`, the measured pre-contact sole/pivot/height, the new shadow pose and the tick-9
handover, the per-pose HURT widths (adding 195.44 px for the new drawing), the explicit
pre-contact HURT rect, the Night-grade provenance for all eight drawings, the drill's pose track
(ticks 0–2 knee, 3–4 stride, 5–6 plant, **7–8 pre-contact**, 9 contact, 13–30 follow-through) and
the rear-shadow candidate staying on contact + follow-through only.

Other suites: `headless_roster_check` **ALL CHECKS PASSED**, `live_match_check` **676 / 0**,
`facing_audit` **310 / 0**, `animation_feel_audit` **444 / 0** (the known walk/taunt sole flake did
not flip). Tool self-checks: `key_white_background.py --check` OK, `box_pose_measure.py --check` OK,
`bake_night_fighter_grade.py --check` ("night_grade: 10 frames, OK").

**Files.** New: `godot/assets/sprites/legacy_feedback/box_03b_precontact.png` (+ `.import`),
`godot/assets/sprites/legacy_feedback/night_grade/box_03b_precontact.png` (+ `.import`),
`godot/tools/key_white_background.py`, `godot/qa/gym_overlay/precontact_tick7_sequence.png`.
Changed: `SpriteStageTest.gd`, `BoxDrill.gd`, `GymOverlay.gd`, `SpriteStageHud.gd`,
`sprite_stage_check.gd`, `box_pose_measure.py` (+ `qa/box_pose_measure.json`),
`bake_night_fighter_grade.py` (+ `night_grade/grade.json`), `box_pose_strips.py`,
`sprite_stage_metrics.gd`, and this file (root and `godot/AGENTS.md`, byte-identical).

**Not verified / known limits.** There is no GPU in the authoring container, so the rendered frame
was checked in the exported Web build in a cloud browser at 540×623: the new pose appears between
the plant and the contact with the contact shadow under the landing lead sole, and the overlay's
`d6/8` HURT rect tracks the body. No full-size 1280×720 capture of the new frame was taken. The
drill's `&rects=1` table now carries the new box, but its HIT/MISS spacings are still derived from
the contact palm (unchanged). The uploaded JPEG stays in the repo as the source of record.

### Every Feedback drawing in the repository — inventory, contact sheets and scale audit — December 1, 2026 (Toronto)

**READ-ONLY ART AUDIT. No artwork, animation timing, lighting, camera, rect or match behaviour was
touched.** The work sits on branch `preview/sprite-test` from `9534d3e` ("Add the owner's pre-contact
shoulder turn to the BOX startup") and is committed on top of it. `feature/3d-cel-shaded`, `main`
and the production `gh-pages` branch were not touched, no `/docs` export was committed, and no
source image was rekeyed, resampled, renamed or re-saved: every file in the scan was only ever read.

**Scope.** `godot/assets/sprites/feedback/`, `godot/assets/sprites/legacy_feedback/`, all of
`artifacts/sound-clash/art-source/feedback/` (`aligned/`, `imported-poses/`, `walk-four-keys/`
including `candidates/` and `comparison/`, `cable-candidates/`, `box-handoff-2026-11-13/`,
`selected-frames-2026-11-15/`, `selected-frames-2026-11-18/`, `walk-cycle-preview/`,
`walk-video-review/`, `review-2026-11-13/`, `sprite-test-2026-11-28/`), the 2026-11-13 handoff media
in `art-source/references/`, and the contents of
`art-source/references/Feedback_Forward_Prepared_Transparent.zip` — the swagger ZIP, read out of the
archive without extracting it. **217 image files resolved to 173 unique blobs and 106 distinct
Feedback drawings** once byte-identical copies were collapsed, plus **35 frames extracted from the
walk MP4** and **32 review composites / diff images** that are not drawings.

By pose type: **a) walk / swagger / skank 32**, **b) dodge / sway / guard 10**, **c) hit reaction /
knockback / knockdown 8**, **d) idle / taunt / mic-point / other strikes 56**. 38 of the 106 exist
more than once: the four walk keys three times each (`feedback/walk-four-keys/poses/`,
`legacy_feedback/walk_0x`, the art-source keys), the foot-off knee lift **four** times, the six
imported studies twice, and `aligned/` paired with `legacy_feedback/` for idle, guard, point, BOX
contact and BOX follow-through. Duplicates are byte-identical, so they are one row each with a copy
count, not several drawings.

**Findings the sheets put on one page.**

- **Transparency.** 103 of the 106 drawings carry clean alpha (alpha channel *and* four transparent
  corners). Three do not, and the sheets show exactly what a slicer would get:
  `box-handoff-2026-11-13/Stride pose with two loose mic loops.png` is RGBA but has **all four
  corners opaque** — a baked background inside an alpha-carrying file; `legacy_feedback/box_03b_precontact.jpg`
  has no alpha at all (it is the delivered upload and the source of record — the `.png` beside it is
  the keyed working copy); `feedback-crossed-arms-approved.jpeg` is a JPEG, so its approval covers
  the drawing, not a game-ready frame.
- **Scale against 1.542 m**, at each set's own committed scale. The 17-pose pack's standing poses
  cluster inside −1.6 … +2.5 % (idle +1.0, guard +2.1, BOX windup +2.5, BOX contact +1.2,
  follow-through +0.6, point +2.5, airborne fire −1.6); the pack's own idle measures 493 px against
  the 488 px constant the check plots it at, which is the +1.0 %, not a scale change. Two pack
  drawings fall outside that cluster: **`06_rear_salute.png` at +21.7 %** (a 594 px figure against
  the pack's 488 px standing constant, i.e. drawn about a fifth larger than its neighbours) and
  **`15_skank.png` at +6.5 %**. Grounded fire, gut-punch and dizzy all read −7.8 %, which is posture
  rather than a scale step, but those three are worth one owner look.
- **The four-key walk panel sits ~5 % under the pack** — −3.7 % (CONTACT B), −5.7 % (CONTACT A and
  PASS B), −7.2 % (PASS A) — consistently across all four keys, so it is the panel's set scale, not
  one bad frame. The pitcher / BOX family reads exactly 0.0 % because those rows use the
  crown-to-sole heights `tools/sprite_stage_check.gd` already declares, which remains the
  authoritative scale statement for that sequence. The eight cable-only candidates inherit pack
  scale and read within 0.1 % of the pack drawing they were drawn on (idle +1.0, guard +2.1,
  windup +2.5, contact +1.2, follow-through +0.6, v1 and v2 alike), which is independent
  evidence that those edits changed the cord and nothing else: their alpha boxes are identical
  to the base frames'. Non-standing rows read short as expected: crouch
  −19.1 %, seated landing −18.9 %, inverted C −13.6 %, C recoil −11.9 %, knockout −39.8 %.
- **63 of the 106 have no committed m/px** — the 1600×1280 imported studies, the 512 crops, the
  candidate redraws and the art-source originals are drawn at no declared scale, so the table prints
  their figure height in pixels and makes no metre claim instead of inventing one.
- **Mic and cable.** The pack's stored drawings still carry the floor-trailing cord the 2026-11-13
  audit reported, visible on every pack cell; the approved treatments remain the cable-only
  candidates (`01_idle-jacket-entry-v1`, `12_backhand_windup-cable-v2`,
  `14_followthrough-cable-v2`), and this audit added no route and changed no drawing. The four-key
  walk and the imported studies loop the cord back into the jacket, and the two superseded open-air
  cuts (`12_…-cable-v1`, `14_…-cable-v1`) stay distinguishable from the approved v2s. The column does
  **not** name an anatomical hand: cross-set mic handedness is still unresolved in this document,
  and every cell is a description of the pixels, not a handedness verdict.
- **The swagger ZIP** holds the six unprepared originals; they are not byte-identical to the
  prepared `imported-poses/` copies, so both are on the walk/swagger sheet and both are in the table.

**Contact sheets — unmounted QA, not in any `.pck`.** `godot/qa/feedback_inventory/` carries
`01_walk-swagger.png` (32), `02_sway-dodge-guard.png` (10), `03_hit-reactions-other.png` (64: the 8
reactions first, then the 56 idle/taunt/strike drawings) and `04_walk-video-study-frames.png` (35
extracted frames, labelled as extractions). Each cell prints the filename, the canvas size and the
own-scale height, over a checkerboard that exposes baked backgrounds. `qa/*` is in the
`exclude_filter` of **both** presets, so the Web / Web Preview `.pck` is unchanged by any of this.
`inventory.json` and `inventory.md` hold the machine and Markdown tables;
`build_feedback_inventory.py` regenerates all of it and exits non-zero, naming the file, if a future
drawing has no classification — so a new drawing cannot silently skip review.

**Checks.** `tools/sprite_stage_check.gd` **473 checks / 0 FAIL**. `headless_roster_check`
**ALL CHECKS PASSED**; `live_match_check` **676 / 0**; `facing_audit` **310 / 0**.
`animation_feel_audit` did **not** come back clean: `444 checks / 1 FAIL` in one run and `2 FAILS` in
the next on the same unchanged tree — `feedback ATTACK_ACTIVE facing -1 keeps the sole on the sand`
(lowest drawn y +0.0101 m; 1.0 cm) plus, intermittently, `600 frames of live callouts add no scene
node or resource` (nodes 151 → 152). Both are the known sole/callout flakiness in that suite, they
differ between two runs of an identical workspace, and this audit changed no runtime file, so they
are reported here as pre-existing, not as a regression of this change.

**Files.** New: `godot/qa/feedback_inventory/` (four sheets, `inventory.json`, `inventory.md`,
`README.md`, `build_feedback_inventory.py`) and this section, mirrored byte-identically into
`godot/AGENTS.md`. No existing file outside those two `AGENTS.md` copies was modified.

**Not verified / known limits.** There is no GPU here and no browser capture was taken, so these
sheets say nothing about any drawing at gameplay scale. The alpha, canvas and scale numbers are
measurements; the mic/cord column is a visual pass at sheet size (236 px thumbnails) plus the routes
already documented above, not a full-size pixel audit — the BOX and walk continuity audits in
`godot/qa/README.md` remain the full-size authority for those sequences. Nothing here approves or
rejects any drawing, and no approval status recorded elsewhere in this document changed.

**The complete categorized inventory** (one row per unique drawing, generated by
`build_feedback_inventory.py`; `Copies` counts byte-identical paths, `Cat` is the pose type,
and the last column is the own-scale height against 1.542 m):

Table paths: `feedback/...` and `legacy_feedback/...` sit under `godot/assets/sprites/`, and
`art-src/feedback/...` / `art-src/refs/...` are `artifacts/sound-clash/art-source/feedback/` and
`artifacts/sound-clash/art-source/references/`.

| # | Pose | Cat | Drawing (canonical path) | Copies | px | Alpha | Mic / cord | Own-scale height |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | PASS B prepared splice | a | `art-src/feedback/walk-four-keys/comparison/pass-b-prepared.png` | 1 | 460 x 620 | clean | 1 mic; cord loops back into the jacket | fig 462 px, no committed m/px |
| 2 | PASS B redraw v1 | a | `art-src/feedback/walk-four-keys/candidates/pass-b-redraw-v1.png` | 1 | 1079 x 1457 | clean | 1 mic; cord loops back into the jacket | fig 1427 px, no committed m/px |
| 3 | PASS B redraw v1 (aligned) | a | `art-src/feedback/walk-four-keys/candidates/pass-b-redraw-v1-aligned.png` | 1 | 460 x 620 | clean | 1 mic; cord loops back into the jacket | fig 459 px, no committed m/px |
| 4 | PASS B redraw v1 (mic scale) | a | `art-src/feedback/walk-four-keys/candidates/pass-b-redraw-v1-aligned-micscale.png` | 1 | 460 x 620 | clean | 1 mic; cord loops back into the jacket | fig 568 px, no committed m/px |
| 5 | PASS B redraw v1 (salvaged) | a | `art-src/feedback/walk-four-keys/candidates/pass-b-redraw-v1-salvaged.png` | 1 | 1079 x 1457 | clean | 1 mic; cord loops back into the jacket | fig 1427 px, no committed m/px |
| 6 | skank (pack) | a | `feedback/aligned/15_skank.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.64 m (+6.5%) |
| 7 | skank - skank bounce | a | `art-src/feedback/imported-poses/03_skank_bounce.png` | 2 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 8 | skank - skank bounce (ZIP original) | a | `art-src/refs/Feedback_Forward_Prepared_Transparent.zip::03_skank_bounce.png` | 1 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 9 | skank - skank point | a | `art-src/feedback/imported-poses/05_skank_point.png` | 2 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 10 | skank - skank point (ZIP original) | a | `art-src/refs/Feedback_Forward_Prepared_Transparent.zip::05_skank_point.png` | 1 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 11 | skank cycle 1/6 | a | `art-src/feedback/selected-frames-2026-11-15/skank/01.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |
| 12 | skank cycle 2/6 | a | `art-src/feedback/selected-frames-2026-11-15/skank/02.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 479 px, no committed m/px |
| 13 | skank cycle 3/6 | a | `art-src/feedback/selected-frames-2026-11-15/skank/03.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 510 px, no committed m/px |
| 14 | skank cycle 4/6 | a | `art-src/feedback/selected-frames-2026-11-15/skank/04.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 495 px, no committed m/px |
| 15 | skank cycle 5/6 | a | `art-src/feedback/selected-frames-2026-11-15/skank/05.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 498 px, no committed m/px |
| 16 | skank cycle 6/6 | a | `art-src/feedback/selected-frames-2026-11-15/skank/06.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 486 px, no committed m/px |
| 17 | swagger - come here swagger (ZIP original) | a | `art-src/refs/Feedback_Forward_Prepared_Transparent.zip::06_come_here_swagger.png` | 1 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 18 | swagger - come-here swagger | a | `art-src/feedback/imported-poses/06_come_here_swagger.png` | 2 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 19 | swagger - point swagger | a | `art-src/feedback/imported-poses/01_point_swagger.png` | 2 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 20 | swagger - point swagger (ZIP original) | a | `art-src/refs/Feedback_Forward_Prepared_Transparent.zip::01_point_swagger.png` | 1 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 21 | swagger - swagger challenge | a | `art-src/feedback/imported-poses/04_swagger_challenge.png` | 2 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 22 | swagger - swagger challenge (ZIP original) | a | `art-src/refs/Feedback_Forward_Prepared_Transparent.zip::04_swagger_challenge.png` | 1 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 23 | swagger - swagger step | a | `art-src/feedback/imported-poses/02_swagger_step.png` | 2 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 24 | swagger - swagger step (ZIP original) | a | `art-src/refs/Feedback_Forward_Prepared_Transparent.zip::02_swagger_step.png` | 1 | 1600 x 1280 | clean | 1 mic; cord loops back into the jacket | fig 1100 px, no committed m/px |
| 25 | walk CONTACT A | a | `art-src/feedback/walk-four-keys/poses/01_contact_a.png` | 3 | 460 x 620 | clean | 1 mic; cord loops back into the jacket | 1.45 m (-5.7%) |
| 26 | walk CONTACT A | a | `art-src/feedback/chat-movement-transfer-2026-11-13/movement-reference/01_contact_a.webp` | 1 | 460 x 620 | clean | 1 mic; cord loops back into the jacket | fig 460 px, no committed m/px |
| 27 | walk CONTACT B | a | `art-src/feedback/walk-four-keys/poses/03_contact_b.png` | 3 | 460 x 620 | clean | 1 mic; cord loops back into the jacket | 1.49 m (-3.7%) |
| 28 | walk CONTACT B | a | `art-src/feedback/chat-movement-transfer-2026-11-13/movement-reference/03_contact_b.webp` | 1 | 460 x 620 | clean | 1 mic; cord loops back into the jacket | fig 470 px, no committed m/px |
| 29 | walk PASS A | a | `art-src/feedback/walk-four-keys/poses/02_pass_a.png` | 3 | 460 x 620 | clean | 1 mic; cord loops back into the jacket | 1.43 m (-7.2%) |
| 30 | walk PASS A | a | `art-src/feedback/chat-movement-transfer-2026-11-13/movement-reference/02_pass_a.webp` | 1 | 460 x 620 | clean | 1 mic; cord loops back into the jacket | fig 453 px, no committed m/px |
| 31 | walk PASS B | a | `art-src/feedback/walk-four-keys/poses/04_pass_b.png` | 3 | 460 x 620 | clean | 1 mic; cord loops back into the jacket | 1.45 m (-5.7%) |
| 32 | walk PASS B (rear free arm) | a | `art-src/feedback/chat-movement-transfer-2026-11-13/movement-reference/04_pass_b_rear_arm.png` | 1 | 1080 x 1456 | clean | 1 mic; cord loops back into the jacket | fig 1371 px, no committed m/px |
| 33 | crouch / low guard | b | `feedback/aligned/07_crouch.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.25 m (-19.1%) |
| 34 | guard + jacket-entry cable v1 | b | `art-src/feedback/cable-candidates/08_block-cable-v1.png` | 1 | 1536 x 1024 | clean | 1 mic; cord into the jacket (approved treatment) | 1.57 m (+2.1%) |
| 35 | guard / block (pack) | b | `feedback/aligned/08_block.png` | 2 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.57 m (+2.1%) |
| 36 | lean-back groove / sway | b | `feedback/selected-frames-2026-11-18/02_lean-back-groove.png` | 1 | 432 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |
| 37 | mic-squeak defence 1/6 | b | `art-src/feedback/selected-frames-2026-11-15/mic-defence/01.png` | 2 | 512 x 512 | clean | 1 mic; short cord run into the jacket | fig 512 px, no committed m/px |
| 38 | mic-squeak defence 2/6 | b | `art-src/feedback/selected-frames-2026-11-15/mic-defence/02.png` | 2 | 512 x 512 | clean | 1 mic; short cord run into the jacket | fig 512 px, no committed m/px |
| 39 | mic-squeak defence 3/6 | b | `art-src/feedback/selected-frames-2026-11-15/mic-defence/03.png` | 2 | 512 x 512 | clean | 1 mic; short cord run into the jacket | fig 512 px, no committed m/px |
| 40 | mic-squeak defence 4/6 | b | `art-src/feedback/selected-frames-2026-11-15/mic-defence/04.png` | 2 | 512 x 512 | clean | 1 mic; short cord run into the jacket | fig 512 px, no committed m/px |
| 41 | mic-squeak defence 5/6 | b | `art-src/feedback/selected-frames-2026-11-15/mic-defence/05.png` | 2 | 512 x 512 | clean | 1 mic; short cord run into the jacket | fig 512 px, no committed m/px |
| 42 | mic-squeak defence 6/6 | b | `art-src/feedback/selected-frames-2026-11-15/mic-defence/06.png` | 2 | 512 x 512 | clean | 1 mic; short cord run into the jacket | fig 512 px, no committed m/px |
| 43 | C-shape recoil | c | `feedback/aligned/03_c_recoil.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.36 m (-11.9%) |
| 44 | dizzy bogle | c | `feedback/aligned/05_dizzy_bogle.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.42 m (-7.8%) |
| 45 | gut-punch fold | c | `feedback/aligned/16_gut_punch.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.42 m (-7.8%) |
| 46 | gut-punch fold (night grade) | c | `legacy_feedback/night_grade/16_gut_punch.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | fig 450 px, no committed m/px |
| 47 | hit reaction leanback | c | `art-src/feedback/selected-frames-2026-11-18/feedback_hit_reaction_leanback.png` | 1 | 1199 x 1312 | clean | 1 mic; cord loops back into the jacket | fig 1304 px, no committed m/px |
| 48 | inverted C tumble | c | `feedback/aligned/04_inverted_c.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.33 m (-13.6%) |
| 49 | knockout | c | `feedback/aligned/02_knockout.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 0.93 m (-39.8%) |
| 50 | seated landing | c | `feedback/aligned/17_seated_landing.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.25 m (-18.9%) |
| 51 | BOX contact | d | `feedback/aligned/13_box_palm.png` | 2 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.56 m (+1.2%) |
| 52 | BOX contact (legacy copy) (night grade) | d | `legacy_feedback/night_grade/box_04_contact.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.54 m (+0.0%) |
| 53 | BOX contact + cable v1 | d | `art-src/feedback/cable-candidates/13_box_palm-cable-v1.png` | 1 | 1536 x 1024 | clean | 1 mic; cord routed on the contact hand | 1.56 m (+1.2%) |
| 54 | BOX delivery - knee lift (foot-off contact) | d | `art-src/feedback/box-handoff-2026-11-13/Subtle lean knee-lift sprite.png` | 4 | 1024 x 1536 | clean | 1 mic; cord coiled above the crown | 1.54 m (+0.0%) |
| 55 | BOX delivery - knee lift (foot-off contact) (night grade) | d | `legacy_feedback/night_grade/box_01_knee_lift.png` | 1 | 1024 x 1536 | clean | 1 mic; cord coiled above the crown | 1.54 m (+0.0%) |
| 56 | BOX delivery - knee lift, 50 % lean | d | `legacy_feedback/box_01_knee_lift_lean50.png` | 1 | 1024 x 1536 | clean | 1 mic; cord coiled above the crown | 1.54 m (+0.0%) |
| 57 | BOX delivery - knee lift, 50 % lean (night grade) | d | `legacy_feedback/night_grade/box_01_knee_lift_lean50.png` | 1 | 1024 x 1536 | clean | 1 mic; cord coiled above the crown | 1.54 m (+0.0%) |
| 58 | BOX delivery - knee lift, full lean | d | `legacy_feedback/box_01_knee_lift_lean100.png` | 1 | 1024 x 1536 | clean | 1 mic; cord coiled above the crown | 1.54 m (+0.0%) |
| 59 | BOX delivery - knee lift, full lean (night grade) | d | `legacy_feedback/night_grade/box_01_knee_lift_lean100.png` | 1 | 1024 x 1536 | clean | 1 mic; cord coiled above the crown | 1.54 m (+0.0%) |
| 60 | BOX follow-through | d | `feedback/aligned/14_followthrough.png` | 2 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.55 m (+0.6%) |
| 61 | BOX follow-through (legacy copy) (night grade) | d | `legacy_feedback/night_grade/box_05_followthrough.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.54 m (+0.0%) |
| 62 | BOX follow-through + cable v1 | d | `art-src/feedback/cable-candidates/14_followthrough-cable-v1.png` | 1 | 1536 x 1024 | clean | 1 mic; cord cut in open air (superseded) | 1.55 m (+0.6%) |
| 63 | BOX follow-through + cable v2 | d | `art-src/feedback/cable-candidates/14_followthrough-cable-v2.png` | 1 | 1536 x 1024 | clean | 1 mic; return around the arm (approved) | 1.55 m (+0.6%) |
| 64 | BOX handoff - knee lift (coiled cable) | d | `art-src/feedback/box-handoff-2026-11-13/Knee-Lift Pitcher with Coiled Mic Cable.png` | 1 | 1024 x 1536 | clean | 1 mic; cable drawn per frame | fig 1244 px, no committed m/px |
| 65 | BOX handoff - rear-view windup, cable wraps | d | `art-src/feedback/box-handoff-2026-11-13/Rear-view windup sprite with cable wraps.png` | 1 | 1536 x 1024 | clean | 1 mic; cable drawn per frame | fig 973 px, no committed m/px |
| 66 | BOX handoff - stride, two loose cable loops | d | `art-src/feedback/box-handoff-2026-11-13/Stride pose with two loose mic loops.png` | 1 | 1024 x 1536 | 4/4 corners opaque (baked background) | 1 mic; cable drawn per frame | fig 1536 px, no committed m/px |
| 67 | BOX handoff - subtle lean knee lift | d | `art-src/feedback/box-handoff-2026-11-13/Subtle Lean Knee-Lift Windup.png` | 1 | 1024 x 1536 | clean | 1 mic; cable drawn per frame | fig 1469 px, no committed m/px |
| 68 | BOX plant | d | `art-src/feedback/box-handoff-2026-11-13/Rear-view stride with looping mic cable.png` | 2 | 1024 x 1536 | clean | 1 mic; cable loops behind the stride | 1.54 m (+0.0%) |
| 69 | BOX plant (night grade) | d | `legacy_feedback/night_grade/box_03_plant.png` | 1 | 1024 x 1536 | clean | 1 mic; cable loops behind the stride | 1.54 m (+0.0%) |
| 70 | BOX pre-contact | d | `legacy_feedback/box_03b_precontact.png` | 1 | 1264 x 848 | clean | 1 mic; cable loop at the hip | 1.54 m (+0.0%) |
| 71 | BOX pre-contact (night grade) | d | `legacy_feedback/night_grade/box_03b_precontact.png` | 1 | 1264 x 848 | clean | 1 mic; cable loop at the hip | 1.54 m (+0.0%) |
| 72 | BOX pre-contact (uploaded JPEG) | d | `legacy_feedback/box_03b_precontact.jpg` | 1 | 1264 x 848 | baked background (no alpha channel) | 1 mic; cable loop at the hip | n/a (no alpha) |
| 73 | BOX stride out | d | `art-src/feedback/box-handoff-2026-11-13/Pitcher-inspired stride-out windup pose.png` | 2 | 1024 x 1536 | clean | 1 mic; cord coiled above the crown | 1.54 m (+0.0%) |
| 74 | BOX stride out (night grade) | d | `legacy_feedback/night_grade/box_02_stride_out.png` | 1 | 1024 x 1536 | clean | 1 mic; cord coiled above the crown | 1.54 m (+0.0%) |
| 75 | BOX windup | d | `feedback/aligned/12_backhand_windup.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.58 m (+2.5%) |
| 76 | BOX windup + cable v1 | d | `art-src/feedback/cable-candidates/12_backhand_windup-cable-v1.png` | 1 | 1536 x 1024 | clean | 1 mic; cord cut in open air (superseded) | 1.58 m (+2.5%) |
| 77 | BOX windup + cable v2 | d | `art-src/feedback/cable-candidates/12_backhand_windup-cable-v2.png` | 1 | 1536 x 1024 | clean | 1 mic; lead enters the sleeve (approved) | 1.58 m (+2.5%) |
| 78 | Clarks kick | d | `feedback/selected-frames-2026-11-18/04_clarks-kick.png` | 1 | 447 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |
| 79 | Lightah fire (airborne) | d | `feedback/aligned/10_fire_airborne.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.52 m (-1.6%) |
| 80 | Lightah fire (grounded) | d | `feedback/aligned/11_fire_grounded.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.42 m (-7.8%) |
| 81 | Lightah fire 3 | d | `art-src/feedback/selected-frames-2026-11-15/lightah/03.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 503 px, no committed m/px |
| 82 | Lightah fire 4 | d | `art-src/feedback/selected-frames-2026-11-15/lightah/04.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |
| 83 | Sparta stomach kick 1/6 | d | `art-src/feedback/selected-frames-2026-11-15/sparta-kick/01.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |
| 84 | Sparta stomach kick 2/6 | d | `art-src/feedback/selected-frames-2026-11-15/sparta-kick/02.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |
| 85 | Sparta stomach kick 3/6 | d | `art-src/feedback/selected-frames-2026-11-15/sparta-kick/03.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |
| 86 | Sparta stomach kick 4/6 | d | `art-src/feedback/selected-frames-2026-11-15/sparta-kick/04.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |
| 87 | Sparta stomach kick 5/6 | d | `art-src/feedback/selected-frames-2026-11-15/sparta-kick/05.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |
| 88 | Sparta stomach kick 6/6 | d | `art-src/feedback/selected-frames-2026-11-15/sparta-kick/06.png` | 2 | 512 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |
| 89 | crossed arms (approved) | d | `art-src/feedback/feedback-crossed-arms-approved.jpeg` | 1 | 1024 x 1536 | baked background (no alpha channel) | not readable at sheet size | n/a (no alpha) |
| 90 | double-palm shove | d | `feedback/selected-frames-2026-11-18/01_double-palm-shove.png` | 1 | 512 x 511 | clean | 1 mic; cord loops back into the jacket | fig 511 px, no committed m/px |
| 91 | extended shove | d | `art-src/feedback/selected-frames-2026-11-18/feedback_extended_shove.png` | 1 | 1024 x 1536 | clean | 1 mic; cord loops back into the jacket | fig 1358 px, no committed m/px |
| 92 | five-pose continuity sheet | d | `art-src/feedback/box-handoff-2026-11-13/Five-pose microphone and slap continuity sheet.png` | 1 | 2172 x 724 | clean | 1 mic, 1 cable across five poses | fig 691 px, no committed m/px |
| 93 | front kick | d | `art-src/feedback/selected-frames-2026-11-18/feedback_front_kick.png` | 1 | 1179 x 1334 | clean | 1 mic; cord loops back into the jacket | fig 1299 px, no committed m/px |
| 94 | hand reach | d | `feedback/selected-frames-2026-11-18/06_hand-reach.png` | 1 | 512 x 454 | clean | 1 mic; cord loops back into the jacket | fig 454 px, no committed m/px |
| 95 | high uppercut / anti-air | d | `art-src/feedback/selected-frames-2026-11-18/feedback_high_uppercut_anti_air.png` | 1 | 1536 x 1024 | clean | 1 mic; cord loops back into the jacket | fig 1007 px, no committed m/px |
| 96 | idle | d | `feedback/aligned/01_idle.png` | 2 | 1536 x 1024 | clean | 1 mic; cord into the jacket (approved v1) | 1.56 m (+1.0%) |
| 97 | idle (1600 x 1280 render) | d | `art-src/feedback/feedback-idle-1600x1280.png` | 1 | 1600 x 1280 | clean | not readable at sheet size | fig 1100 px, no committed m/px |
| 98 | idle (legacy copy) (night grade) | d | `legacy_feedback/night_grade/idle_01.png` | 1 | 1536 x 1024 | clean | 1 mic; cord into the jacket (approved v1) | fig 493 px, no committed m/px |
| 99 | idle + jacket-entry cable v1 | d | `art-src/feedback/cable-candidates/01_idle-jacket-entry-v1.png` | 1 | 1536 x 1024 | clean | 1 mic; cord into the jacket (approved, preferred) | 1.56 m (+1.0%) |
| 100 | idle + jacket-entry cable v2 | d | `art-src/feedback/cable-candidates/01_idle-jacket-entry-v2.png` | 1 | 1536 x 1024 | clean | 1 mic; cord into the jacket (explicit route, not preferred) | 1.56 m (+1.0%) |
| 101 | mic point / poke | d | `feedback/aligned/09_point.png` | 2 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.58 m (+2.5%) |
| 102 | open-hand strike | d | `art-src/feedback/selected-frames-2026-11-18/feedback_open_hand_strike.png` | 1 | 1230 x 1278 | clean | 1 mic; cord loops back into the jacket | fig 1270 px, no committed m/px |
| 103 | open-palm slap | d | `feedback/selected-frames-2026-11-18/03_open-palm-slap.png` | 1 | 491 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |
| 104 | palm push (owner-approved) | d | `art-src/feedback/selected-frames-2026-11-18/feedback_palm_push_approved.png` | 1 | 1536 x 1024 | clean | 1 mic; cord loops back into the jacket | fig 1017 px, no committed m/px |
| 105 | rear salute (taunt) | d | `feedback/aligned/06_rear_salute.png` | 1 | 1536 x 1024 | clean | 1 mic; cord trails past the sole to the canvas edge | 1.88 m (+21.7%) |
| 106 | sky fist | d | `feedback/selected-frames-2026-11-18/05_sky-fist.png` | 1 | 370 x 512 | clean | 1 mic; cord loops back into the jacket | fig 512 px, no committed m/px |

## PART X — THE CONSISTENT FEEDBACK KIT AND THE MOVE SHOWCASE (2026-12-02, `preview/sprite-test`)

**Ask.** From the 106 catalogued drawings, choose the cleanest, transparent-alpha, visually
consistent frames for IDLE, WALK, SWAY/DODGE/GUARD, HIT/KNOCKDOWN and POINT/LIGHT STRIKE; copy them
byte-identically into `legacy_feedback/`, bake them for Night, measure every foot pivot and canvas
scale so the character stays 1.542 m with the sole on Y = 0, and add a Move Showcase (M key, HUD
button, `&move=`) while the approved BOX stays the default on every existing URL.

**The kit (12 drawings, all in `godot/assets/sprites/legacy_feedback/`).**

| Category | Drawing | Source | Canvas | Own figure | Applied m/px | Rendered |
| --- | --- | --- | --- | --- | --- | --- |
| idle | `idle_01.png` | `feedback/aligned/01_idle.png` (already a copy) | 1536×1024 | 488 px | 0.003159836 | **1.542 m** |
| walk | `walk_01_contact_a.png` | `feedback/walk-four-keys/poses/01_contact_a.png` | 460×620 | 460 px | 0.003352174 | **1.542 m** |
| walk | `walk_02_pass_a.png` | `…/02_pass_a.png` | 460×620 | 453 px | 0.003352174 | 1.519 m |
| walk | `walk_03_contact_b.png` | `…/03_contact_b.png` | 460×620 | 470 px | 0.003352174 | 1.576 m |
| walk | `walk_04_pass_b.png` | `…/04_pass_b.png` | 460×620 | 460 px | 0.003352174 | **1.542 m** |
| sway/guard | `move_guard_block.png` | `art-source/feedback/cable-candidates/08_block-cable-v1.png` | 1536×1024 | 495 px | 0.003159836 | 1.564 m |
| sway/guard | `move_guard_crouch.png` | `feedback/aligned/07_crouch.png` | 1536×1024 | 390 px | 0.003159836 | 1.232 m |
| hit | `move_hit_gut_punch.png` | `feedback/aligned/16_gut_punch.png` | 1536×1024 | 445 px | 0.003159836 | 1.406 m |
| hit | `move_hit_recoil.png` | `feedback/aligned/03_c_recoil.png` | 1536×1024 | 426 px | 0.003159836 | 1.346 m |
| hit | `move_hit_dizzy.png` | `feedback/aligned/05_dizzy_bogle.png` | 1536×1024 | 446 px | 0.003159836 | 1.409 m |
| hit | `move_hit_knockout.png` | `feedback/aligned/02_knockout.png` | 1536×1024 | 286 px | 0.003159836 | 0.904 m |
| point | `09_point.png` | `feedback/aligned/09_point.png` (already a copy) | 1536×1024 | 497 px | 0.003159836 | 1.570 m |

The guard uses the **approved jacket-entry cable (v1)** rather than the pack's `08_block`, whose
cord trails off the canvas edge — same pose, same pixels, the approved cord. The idle already is
the v1 treatment. The four hit drawings and the point keep the pack's own cord, which ends at the
canvas edge (the pack-wide issue recorded in §1 and PART V); that is the one continuity defect the
kit still carries and it is called out below, not hidden.

**Why one scale per family, not one per frame.** The pack is drawn at 488 px to the metre and the
walk panel at 460 px, so a single number renders the walk 5.7–7.2 % short next to the idle — the
"shrinking across moves" complaint. But per-frame normalisation is worse: it would flatten the
walk's bob (PASS is shorter because the knee is bent) and inflate the 0.904 m knockdown by 66 %.
So the pack shares 1.542/488 and the walk panel 1.542/460, and `qa/move_pose_measure.json` records
each pose's OWN 1.542 m scale beside the applied one, so the disagreement stays visible. Result:
the five standing silhouettes land at 1.542 / 1.542 / 1.564 / 1.570 / 1.542–1.576 m — inside 2.2 %
of the model — and the crouch and the hit poses read shorter for the right reason.

**Pivots: one column per family, one row per pose.** Horizontally every drawing uses its family's
authored anchor column (the pack's manifest 768, the walk panel's 229.7, both already used by the
shipped art), so no move slides left and right between its own poses. Vertically each frame uses
its OWN lowest drawn alpha row (alpha ≥ 0.22), so the sole — or, for the knockdown, the body's
underside — sits exactly on Y = 0: 12/12 measured, 12/12 seated at 0.0000 m. The measured sole
column rides along as `anchor_x_m` and drives the contact shadow.

**Outliers flagged for the owner (no redraw attempted).**
* **No dodge/sway drawing in the pack's render generation.** The only sway candidate is
  `feedback/selected-frames-2026-11-18/02_lean-back-groove.png` (432×512): softer shading, no dark
  ink outline, visibly a different art pass. It is deliberately NOT in the kit, so "sway" is the
  held guard + crouch until a matching sway/dodge is drawn.
* **The 512- and 1600-px families are a different render generation** — `skank/01–06`,
  `mic-defence/01–06`, `sparta-kick/01–06`, `lightah/03–04`, `clarks-kick`, `open-palm-slap`,
  `hand-reach`, `sky-fist`, `double-palm-shove`, and the imported swagger studies: crisper
  outlines, brighter palette, different hat brim and trousers. They are consistent with each other
  and not with the pack. One matching redraw would unify walk/guard/hit/point with them, or vice
  versa; nothing here guesses which the owner wants.
* **The high-res painterly frames** (`feedback_hit_reaction_leanback`, `feedback_open_hand_strike`,
  `feedback_front_kick`, `feedback_extended_shove`, `feedback_palm_push_approved`,
  `feedback-idle-1600x1280`) are a third look and are not selected.
* `06_rear_salute.png` stands 21.7 % taller than the model at the pack scale — an outlier, unused.
* `crossed-arms-approved.jpeg` and `Stride pose with two loose mic loops.png` have baked
  backgrounds (no alpha channel), so they cannot join a transparent kit.
* The **walk panel** is the only complete cycle in the repository but is drawn smaller (1.41–1.49 m
  at the pack scale); the per-family scale above fixes the size, not the drawing generation.
* The pack's **cord-to-canvas-edge** on `03_c_recoil`, `05_dizzy_bogle`, `02_knockout`, `16_gut_punch`
  and `09_point` is the known §1 continuity issue; the guard and idle are the approved v1 cord.

**The showcase.** `scripts/sprite_test/MoveShowcase.gd` is its own `Node3D`: one billboard
`Sprite3D`, one contact shadow, the twelve `preload`s, their Night-graded twins, and a compact
panel. It is built at boot and left OFF, so `?sprite=1`, `&play=1`, `&drill=1` and `&overlay=1` boot
exactly as they did; with it on, the BOX actor, its ghost and its three shadow quads are hidden (one
Feedback on the plane, never two) and the BOX clock is frozen, not reset, so coming back resumes the
same hold. Controls: **M** toggles (the Night composition mockup, previously on M, moved to **J**;
its `&shot=night_mockup` URL is unchanged), the HUD's new **MOVES** button does the same, **1–6**
pick idle/walk/sway/hit/point/all, **S** cycles 0.55× review ↔ 1.00× match, **←/→** step the hold,
and the panel's own buttons duplicate all of it for touch. **`&move=idle|walk|sway|hit|point|all`**
boots straight into one move; `&move=box` and every near miss boot the approved BOX.

**A real bug fixed on the way.** `bake_night_fighter_grade.py` wrote `NaN` into `grade.json` for
the knockdown: the 0.904 m frame has no pixels above the 1.14 m rim band, and `np.mean([])` is NaN.
Godot's JSON parser refuses the whole file, so the suite could not read the manifest at all. The
metrics now use a `_mean()` that returns 0.0 for an empty selection ("a pose with no crown has no
crown measurement"), and the manifest is valid JSON again.

**Checks.** `tools/move_pose_measure.py` prints and ships the pivot/scale table (and `--check` fails
if a drawing changes under it); `tools/bake_night_fighter_grade.py` now bakes 21 frames (10 BOX +
the 11 new move drawings, the idle shared) and `--check` re-bakes them all. `sprite_stage_check`
grew from 473 to **593 checks / 0 FAIL**, including, for all twelve: ResourceLoader load (no
`PlaceholderTexture2D`), the declared pivot IS the measured lowest alpha row, the declared figure
height matches the pixels, the sole maps to Y = 0 within 0.1 mm, the applied scale is one of the
two measured family scales, the rendered height is inside 0.90–1.58 m, and a Night-graded copy
exists at the same canvas; plus the move→drawing ranges, the walk's four-key order and wraparound,
every move selectable, the Night grade following the stage switch, the actor/shadow hand-over in
both directions, the HUD's MOVES button, and the `&move=` parser (including `box` and a near miss).
Other suites: `headless_roster_check` ALL PASSED, `live_match_check` 676 / 0, `facing_audit`
310 / 0, `animation_feel_audit` 444 / 0. Tool self-checks: `move_pose_measure --check` OK,
`bake_night_fighter_grade --check` "21 frames, OK".

**Files.** New: `scripts/sprite_test/MoveShowcase.gd`, `tools/move_pose_measure.py`,
`qa/move_pose_measure.json`, `qa/move_showcase/categories_idle_walk_sway_hit.png`, the five new
`legacy_feedback/move_*.png` copies and their `.import` files, and the eleven new
`night_grade/*.png` copies. Changed: `SpriteStageTest.gd` (showcase build/switch/URL/keys, M → J for
the mockup, shadow/ellipse guards), `SpriteStageHud.gd` (MOVES button + state label),
`bake_night_fighter_grade.py` (+ the 11 frames and the NaN fix), `night_grade/grade.json`,
`tools/sprite_stage_check.gd`, and this file (root and `godot/AGENTS.md`, byte-identical).

**Not verified / known limits.** The authoring container has no GPU: the kit was inspected in the
exported Web build in a cloud browser at 540×623 (idle / walk / guard / hit / point / all captured),
which proves it draws, scales and switches — not that every frame reads well at 1280×720. The
airborne recoil is seated on its lowest drawn pixel (a preview convention, not an animation
verdict), the walk keeps its drawn bob, and the showcase never touches `BaseFighter.gd`, the
attacks' frame data, damage, hitstun, hitstop, the 132 BPM reference, Crowd Hype or the 31 Patois
entries.

## PART XI — THE 3D BAKE IS REMOVED AND THE 2D BOX BASELINE IS RESTORED (2026-12-02, `preview/sprite-test`)

Owner decision: the rigged-GLB bake is out. The approved hand-drawn Feedback is the only Feedback in
the sprite stage again, and nothing in the repo, the URL parser, the HUD or the headless check still
knows the bake existed. The bake was shipped in `6fa2296` ("Bake KOF-style 2.5D sprites from the
rigged Feedback GLB") and this rollback is the commit after it — its own write-up went out with the
code, so there is no PART for it any more; this section is the record of what it was and why it went.

**How it was removed.** `git revert --no-commit 6fa2296`, then committed as one rollback. The tree
after the revert is byte-identical to `58a65d8` ("Add the consistent Feedback kit and a Move
Showcase"), which is the approved 2D baseline: 248 files, **16 insertions / 10,888 deletions**. No
history rewrite, no force-push: the rollback is a new commit, so `main`, `feature/3d-cel-shaded` and
the production `gh-pages` are untouched and the bake stays recoverable in history if it is ever
wanted back.

**Deleted.** `godot/assets/sprites/feedback_baked/` (118 PNGs — 59 cel frames + 59 Night twins — and
their 110 `.import` files), `scripts/sprite_test/BakedFrames.gd` (the generated 118-`preload`
table), `tools/bake_3d_to_2d_sprites.gd` (the 673-line CPU skinner/rasteriser), `tools/
frame_baked_showcase.py` (its generator), and `qa/feedback_baked_measure.json` (the m/px, ground-row
and per-frame alpha table). No `baked_*.png` twin was ever written into
`assets/sprites/legacy_feedback/night_grade/` — the bake kept its graded copies inside its own
folder, so that directory is back to the 21 illustrated Night frames and nothing else.

**Wiring removed.** `MoveShowcase.gd` loses `BAKED`, `BAKED_NAME`, `is_move()`, the baked frame
table, `_apply_baked_frame()`, the panel's BAKED row and the pose-height readout;
`SpriteStageTest.gd` loses `set_move_mode()`'s baked branch, `toggle_baked()` and **key 7**;
`SpriteStageHud.gd` loses the **BAKED 2.5D** button and its state label. `&move=baked` is no longer
a value: `&move=box`, any near miss and a bare `?sprite=1` all boot the approved BOX, exactly as
before. `&drill=1&rects=1`, `&overlay=1`, the Night painted stage, the 0.55×/1.00× toggle and keys
1–6 / S / ←→ are unchanged — the revert touched none of them.

**The grade tool is 2D-only again.** `tools/bake_night_fighter_grade.py` loses the `feedback_baked`
pass and the `_max()` empty-selection guard that only the knocked-down baked frame needed, and
`night_grade/grade.json` is back to its pre-bake bytes. `--check` → **"night_grade: 21 frames, OK"**
(10 BOX + the 11 move drawings), i.e. it grades the illustrated sprites and nothing else.

**Checks.** `tools/sprite_stage_check.gd` drops the `_check_baked()` block (102 lines) and is back to
**593 checks / 0 FAIL, ALL SPRITE STAGE CHECKS PASSED** — every 2D BOX frame still loads as a real
texture, each pivot is still the measured lowest alpha row, each sole still maps to Y = 0, the BOX
key order and hold, the Night grade following the stage switch, the actor/shadow hand-over in both
directions, the HUD's MOVES button, the drill HUD and the `&move=` parser (including `box` and a
near miss) all pass. Other suites: `headless_roster_check` **ALL CHECKS PASSED**, `live_match_check`
**676 / 0**, `facing_audit` **310 / 0**, `animation_feel_audit` **444 / 0** (the known WALK/TAUNT
sole flake did not flip this run). Zero per-frame allocations were introduced — the rollback only
deletes code.

**Branch note.** After the bake push, `origin/preview/sprite-test` was found rewound to `f13df2d`
(a strict ancestor of `6fa2296`), so the rollback was pushed fast-forward from `6fa2296` with no
force. Anyone reading the remote's reflog will see the bake arrive and then the rollback land on top.

**Not verified.** The deployed signed-out page after this rollback was checked for load and console
errors in the cloud browser only (this container has no GPU, so review is at 540×623); the 2D kit's
own look was approved in earlier parts and is unchanged by a revert.

# PART XII — K's reach pinned, then the real match's K art (2026-12-03)

**Step 1 — K reach tests, no gameplay change.** `live_match_check` had no K geometry case at all,
so a rect or art change could pass silently. It now runs a real K press (`command.heavy` on the
parked sparring P1) against Feedback, L!ckshot and L!kkle Moore as defenders at neutral 160 px, the
drill's HIT 190.31 px and MISS 250.94 px, plus a crouching defender at neutral, and pins today's
numbers: the shipped attack rect 108 × 54 at (96, −125), the stand/crouch hurt boxes, the overlap in
x and y, and hit/miss. **Today's result:** K lands at 160 px on all three standing defenders
(20 × 54, 21 × 54, 16 × 33 px of overlap), whiffs from 190.31 px on every one, and every crouch
already ducks it (the 108 × 54 rect's underside is at −98, crouch boxes are 96/98/79 tall). A
**PENDING** block prints — never fails — the future targets: a standing L!kkle must still connect, a
crouching L!kkle must evade, and `box_03b_precontact`'s hurt box must cover torso/head/lead leg and
not the trailing space at x = −172. `live_match_check` went 676 → 733 checks, 0 FAIL.

**Step 2 — the real match plays the pitcher chain.** `FighterRoster.USE_PITCHER_BOX_CHAIN` (one
line, `false`, restores the shipped art) selects a per-tick drawing table copied from the drill's
A · 3222 data: eight Night-graded pitcher PNGs, holds 0 / 1 / 2 / 3 / 5 / 7 / 9 / 13 (contact on
authored tick 9, the first active tick, follow-through 13..30), the gym's authored sole-row pivots
and crown-to-sole figure heights. `BaseFighter._apply_box_chain_frame()` picks the drawing from
`attack_tick() − 1`, sets the offset from the pivot and the scale from the figure height, and plays
one of eight one-frame animations built once into a private copy of the fighter's own sheet (the
shipped sheet resource is never mutated; no per-frame allocation). Timing, rects, damage, hitstun,
hitstop, J and every other fighter are untouched — the attack data still says 9 / 4 / 18 and the
`live_match_check` K cases still measure the same rects at the same ticks. Because hitstop freezes
`state_frame`, the contact drawing holds exactly through the 6-tick freeze without extra code.

**Paths.** BaseFighter is the single source, so player, CPU/AI and any 2D presentation draw the
chain; `FighterBillboard3D` mirrors `sprite.sprite_frames` and picks it up unchanged. The drill and
gym already drew this set themselves.

**Correction (2026-12-03) — what a real match actually plays.** Earlier text here said a real
match still plays the `12_backhand_windup` / foot-off upload / `14_followthrough` art. That was
wrong once the shared `BaseFighter` was used by both presentations, and it is now stated exactly:

* **Real match, switch OFF (shipped default, `FighterRoster.USE_2D_FEEDBACK = false`):** Feedback
  is the skinned 3D FBX body (`FighterModel3D`, `feedback_rigged.fbx`). K plays the Mixamo
  `right-hook` take (`MixamoClips.ROLE_FILES["feedback"]["strong"]`) over the procedural
  lunge — **not** the pitcher chain, and not the 12 / foot-off / 14 art. The 2D chain is still
  written into the hidden `AnimatedSprite2D` and is not on screen.
* **Real match, switch ON (`&fighter=2d` or `TestArena.fighter_2d`):** Feedback — player or CPU —
  is built as the 2D illustrated fighter through the existing `FighterBillboard3D` in box-art
  mode, so the drawn art is the fighter's own 2D sprite and K is the same 8-drawing pitcher BOX
  chain the drill plays (contact on tick 9, 6-tick hitstop, follow-through 13-30) at the 1.542 m
  figure height `FighterModel3D.measured_height()` reports for this arena. Only Feedback takes the
  2D branch, so a mixed match is 2D Feedback against a 3D L!ckshot on the same arena, camera,
  lights and contact shadows.
* **Cause of the missing body, and the fix (2026-12-03, resolved).** The 2D body drew nothing in
  the web export. It was bisected in one local build (a headless `export-release` served from a
  local static server and loaded in the cloud browser) with a single on-screen `&dbg=N` probe,
  never one hypothesis per deploy, and the answer is the renderer: **`Sprite3D` never rasterises
  in this Web export.** `rendering_method.web` is `gl_compatibility` (single-threaded WebGL2, no
  SharedArrayBuffer); there, a plain `Sprite3D`, a `Sprite3D` with an explicit material, an
  untextured `Sprite3D` and any billboard built on it all draw nothing, while a textured
  `MeshInstance3D` quad at the same position, same layers and same camera draws. The billboard is
  therefore a `MeshInstance3D` with a unit `ArrayMesh` quad — an `ArrayMesh`, not a
  `PrimitiveMesh`, so the "no programmer art on a character" audit keeps applying to everything
  else — and an unshaded `StandardMaterial3D` (`BILLBOARD_ENABLED`, `billboard_keep_scale`,
  alpha scissor 0.22, cull disabled); the node scale carries the drawing's size, which also keeps
  the face mirroring. The second half of the bug was the offset sign: 2D sprites are y-down and
  this plane is y-up, so the authored 2D offset is applied with **y negated**, which puts the
  drawn sole on the sand instead of `~0.77 m` above it. Nothing else moved: no lighting, camera,
  stage, BOX, damage, hitstun, hitstop, J or other-fighter code, and with the switch off the
  arena builds exactly the 3D FBX body it always did.
* **Signed-out capture.** `&qa_k=1` presses P1's K for a screenshot run with no keyboard. It now
  retries the press (every 0.35 s, at most 20 tries) until a K actually starts, because a round
  can still be locked or announcing when the 1 s delay expires and a swallowed press used to lose
  the capture; it stops as soon as a K is running and is inert without the parameter.

**Checks.** `live_match_check` **753 / 0** (742 as before plus 11 for the 2D switch: the `&fighter=2d`
and `&qa_k=1` parse gates accept the exact value only, switch off still builds the 3D FBX body,
switch on builds the billboard while L!ckshot keeps its 3D body, the billboard is a billboarded
quad and not a `Sprite3D`, it draws the 1.542 m figure, keeps the fighter's own sole placement,
mirrors the fighter's 2D frame on every tick and keeps one figure size across K); `sprite_stage_check` **598 / 0**; `headless_roster_check`
**505 / 0**; `facing_audit` **310 / 0**; `animation_feel_audit` **444 / 0** after re-pinning
`FighterRoster.gd` (the new `USE_2D_FEEDBACK` static; the known WALK/TAUNT sole flake did not flip).

**Not done / limitations.** No pixel diff of the switch-off build: this container has no GPU and
the headless renderer draws nothing, so "flag off is identical to 4e824a7" is proven as an exact
tuple comparison of the drawn texture path, offset and authored scale on K ticks 1, 9 and 13 (all
three match the shipped `12_backhand_windup` / foot-off upload / `14_followthrough` triple), not as
pixels. The visible body was verified in the screenshots instead: the illustrated fighter stands on
the sand with his contact shadow beside the 3D L!ckshot, facing him, and his crown-to-sole figure
measures 505 px against L!ckshot's 518 px for 1.542 m against 1.58 m (327.5 vs 327.8 px per metre,
under 0.1 % apart). Night is round 2's grade and was not captured in the browser; the change touches
only the fighter's draw node, not the lighting. The K was frozen on its contact drawing (chain 4)
rather than captured tick by tick: the web capture harness could hold one drawing per page load, so
the chain's rects and drawings are covered by `live_match_check`'s per-tick K cases, not by a strip.
The visible palm still does not line up with the 108 × 54 rect — expected until the rect steps.


## PART XIII — K's VANISHING DRAWING, THE BILLBOARD TURNAROUND AND THE PAINTED NIGHT LOCK (2026-12-04, `preview/sprite-test`)

**Chromebook playtest fixes on `cbeeda5`. Presentation only.** Branch `preview/sprite-test` from
`cbeeda5` (which already contains `f13df2d`, the Feedback inventory, so the push is a fast-forward —
nothing was force-pushed). `feature/3d-cel-shaded`, `main` and `gh-pages` untouched, no `/docs`
export committed, `/tmp` cleaned to the files this container's user owns.

Not one hitbox, hurtbox, attack rect, damage value, hitstun, hitstop, BOX timing number
(3222 = 9 startup / 4 active / 18 recovery, contact tick 9), J/L/I/S/U frame datum, other fighter,
light, camera or stage constant was edited. Switch-off behaviour is the `cbeeda5` build: the new
`&shot=night_painted` mode is off without its exact query value, `FighterRoster.USE_2D_FEEDBACK`
still defaults false, and the billboard changes only exist inside `FighterBillboard3D.match_2d`.
Two fixes were allowed per problem and each problem took one.

### 1. K (BOX) and hit reactions disappeared — the chain's offset y sign

**Cause, measured, not guessed.** `BaseFighter._apply_box_chain_frame()` placed each pitcher
drawing with `sprite.offset = Vector2(w*0.5 - pivot.x, pivot.y - h*0.5)`. `Sprite2D.offset` puts
the texture centre at the offset (y DOWN), so texture row `v` sits at `offset.y - h/2 + v` and the
authored pivot only lands on the fighter origin when `offset.y = h/2 - pivot.y`. The x term was
already right; **y was flipped**, which drew every pitcher drawing `2*(pivot.y - h/2)` px below the
origin — 1276 px at the chain's own scale on the 1024x1536 knee-lift, about 2 m under the sand. The
3D floor hid it, so the fighter simply vanished the moment K started. The pack's own `ANIM_OFFSET`
table is written the correct way (`H/2 - sole_row`), which is why S/J/L/I/U never showed the bug.

**Fix (one line + comment).** `sprite.offset = Vector2(w*0.5 - pivot.x, h*0.5 - pivot.y)`.
Nothing else about the chain changed: same eight files, same 3/2/2/2 tick split, same pivots and
figure heights.

**Measured after the fix** (live `TestArena`, `&fighter=2d`, drawn body's alpha bounds mapped
through the quad, world y in metres, sole on y 0):

| Drawing | anim | drawn body y |
| --- | --- | --- |
| idle | `idle` | 0.017 … 1.537 |
| 0–4 knee lift / stride / plant | `box_chain_0…4` | 0.000 … 1.537 |
| pre-contact | `box_chain_5` | −0.011 … 1.517 |
| contact | `box_chain_6` | 0.006 … 1.517 |
| follow-through | `box_chain_7` | 0.016 … 1.504 |
| hit reaction | `hitstun` | 0.093 … 1.471 |

Hit reactions were re-measured rather than assumed: they were never sunk by this sign (their
offsets come from `ANIM_OFFSET`), but they share the billboard and are now asserted on every run, so
"disappears when hit" cannot come back unnoticed. The suite's own pivot check used to invert the
same wrong formula (`pivot = offset.y + h/2`), which is exactly why 753 green checks did not catch
this; it now inverts the renderer's real convention (`h/2 - offset.y`).

### 2. The side swap — billboarding throws a negative node scale away

**Cause.** `_place()` mirrored the drawing with `quad.scale.x = -size.x`. Godot's billboard path
rebuilds the model-view basis from the camera and re-applies the node scale through `length()`
terms, which are always positive (that is what `billboard_keep_scale` means), so the sign never
reached the GPU: the fighter kept his back to the opponent after a side swap.

**Fix.** The mirror is a fragment-side UV flip on the same material —
`mat.uv1_scale.x = -1`, `mat.uv1_offset.x = 1` — and the node scale stays positive. That is also a
closer match to the 2D sprite, whose `flip_h` mirrors the drawing *inside the same drawn rect*
(the silhouette mirrors in place, the quad's centre does not move).

**Measured.** P2 walked from P1's right to his left: `facing +1 → mirrored false, uv1_scale.x 1.0`,
then `facing −1 → mirrored true, uv1_scale.x −1.0`, with the quad's x position unchanged (−0.000 m
both sides), which is the clean mirror-in-place the 2D sprite has.

### 3. `&shot=night_painted` in a real match — the painting as the stage, locked

`TestArena` now reads `shot` from the same query the other preview switches use
(`should_lock_night_painted`, exact value only). When it is on:

* **The painting is the stage.** `Arena3D` gains a `NightPaintedPlate` — a unit `QuadMesh` scaled
  every presented frame, never re-meshed — carrying the owner's
  `assets/stages/stage_night_painted_booth95.png`. Fitted **1:1 to the frame** at its own plane
  (18.09 × 10.18 m at z −14.90 for the neutral lens), so the whole approved composition is visible:
  both painted sound-system stacks, the painted DJ rack and booth, the painted sand and shore.
  It sits behind the fighters and in front of the arena's own night plate, which still fills any
  letterbox at other aspects.
* **Nothing doubles.** The 3D towers, the booth and its DJs, their stage contact shadows, the
  playable sand floor and its fourteen mounds all stand down while the plate is on (20 nodes). That
  is why the owner's complaint "just the bare background plate" happened: the painted set was
  behind the 3D set, and the floor's far edge would have cut the painted cabinets off at row 0.612.
* **Locked across ALL rounds.** `set_time_of_day()` coerces every request to phase 2
  (`Late-Night Sound Clash`), so the round controller's round-2 and round-3 lighting asks resolve to
  the Night the painting was made for; `_on_round_started` re-asserts the plate on every round
  (including each rematch); and **N** can no longer cycle away from it — the press re-asserts the
  lock and toasts `NIGHT PAINTED · LOCKED`. Off (every other URL) the stage cycles exactly as
  shipped.
* The painted ground line (row 0.713 of the painting) lands at screen row 0.713 while the fighters'
  feet project at 0.955: the painted set reads as the midground behind them, on the painted sand,
  with the 3D contact shadows still on the fighting plane.

### Checks added (`tools/live_match_check.gd`, 15 new, 753 → 768, 0 FAIL)

* all 8 pitcher drawings draw a live, non-null texture with a positive mesh scale and their lowest
  solid pixel on the sand (`−0.08 … 0.28 m`, body top > 1.2 m) — on a real K from the real match;
* a real P2 jab into P1's HITSTUN draws on the sand too, and KNOCKDOWN and the K.O. pose after it;
* the billboard's mirror matches `facing` both ways across a side swap;
* `&shot=night_painted` gate (exact value; near misses leave the shipped stage);
* the plate is visible, carries the painting, is 1:1 to the frame, stands behind the fighters;
* every 3D node the painting replaces is stood down (0 still visible);
* phase requests 1/2/0 and N all resolve to Night while locked, and the plate survives a round
  start; without the shot the shipped stage has no plate and no stood-down set.

`tools/animation_feel_audit.gd` keeps its combat-data guard, but `BaseFighter.gd`'s recorded hash
had to move for that one presentation line; the guard's comment records exactly what changed.

**Suites after the fixes (all on the committed tree).** `live_match_check` **768 / 0** (753 + the
15 above), `sprite_stage_check` **598 / 0**, `headless_roster_check` **all passed**,
`facing_audit` **310 / 0**, `animation_feel_audit` **444 / 0** (no flake this run; the only edit was
the `BaseFighter.gd` hash note above).

**Not done / limitations.** This container has no GPU, so every number above is the headless
renderer's geometry (texture, quad placement, alpha bounds, projection) and the Web build was
checked by loading the deployed page signed out, not by a pixel diff of each of the eight K
drawings. A per-tick K strip in the browser still needs a capture harness; the chain is covered
per tick by `live_match_check` instead. The painted plate is 1:1 at 16:9 and zooms with the lens (so
the painting never parallaxes against the fighters); a non-16:9 viewport keeps the painting's aspect
and lets the arena's own night plate fill the sides.

### Follow-up from the deployed signed-out playtest (2026-12-03, live 2D match at `393f877`)

Driving the published preview with `?fighter=2d&shot=night_painted` exposed one defect the five
suites could not see, because every one of them samples at the neutral lens. **The painted plate
passed behind the arena's own night backdrop whenever the camera leaned.** The lens turns up to 6°
(4° exchange lean + 2° accent) and the plate turns with it, so its far corner retreats by
`half_width × sin(lean)` — 0.88 m at the steady 4.10 m dolly, 1.14 m at the widest 9.0 m dolly. From
the shipped `−14.9` plane that corner reached `z −16.04`, behind the 30 m backdrop quad at
`z −15.0`, and the backdrop clipped the painting's right end: both painted stacks, the painted sky
and the painted sea on the right of the seam vanished and the arena's bare night plate showed
through — for as long as the lean held, i.e. exactly while Feedback was driving the box chain.
(The painting itself was fine; `live_match_check`'s 1:1 test compares the plate against its own
placement, so it agreed with a plate that was about to be clipped.)

* **Fix.** `NIGHT_PAINTED_PLANE_Z` moves from `−14.9` to `−13.5`. The plate is scaled from its own
  plane's depth every frame, so the 1:1 fit is unchanged; what changes is the clearance, and the far
  corner now sits at `−14.28` (steady dolly) … `−14.62` (widest dolly) — 0.36 … 0.72 m in front of
  the backdrop at the deepest lean. Nothing else moved: the painting's ground row, the stand-down
  list, the phase coercion and the N lock are untouched.
* **Check added.** `live_match_check` now leans the camera to
  `AnimationFeel.CAMERA_YAW_MAX_DEG + CAMERA_ACCENT_YAW_DEG`, re-places the plate and reads the far
  corner of the plate's world AABB, asserting it stays in front of the backdrop (`−15.0 + 0.25`).
  **768 → 769 checks, 0 FAIL**; the other four suites are unchanged (`sprite_stage_check` 598 / 0,
  `headless_roster_check` all passed, `facing_audit` 310 / 0, `animation_feel_audit` 444 / 0).

**Correction to the limitation above.** A non-16:9 viewport does not "keep the painting's aspect and
let the arena's night plate fill the sides" for free any more than a lean does: the plate covers the
frame because it is sized from the frame's own height, so the aspect is whatever the lens is. What
was wrong was the *plane*, not the size.

## PART XIV — CRISP 2D FEEDBACK, FULL 2D L!CKSHOT, THE UNIFORM BOX BODY AND THE ROUND-2 NIGHT LOCK (2026-12-03, `preview/sprite-test`)

Base: `e857bb2`. This PART is the commit that adds it on `preview/sprite-test`. Owner direction:
the real match's `&fighter=2d` shot must show two crisp illustrated fighters on the painted Night
stage, Feedback's K must not grow him, his hit reactions must read in stages, and the painted stage
must survive round 2. Nothing here touches the Character Select or Title screens.

### 1. Feedback's 2D art is the full-resolution set (no more capped, blurry idle)

The match drew Feedback from the scene's `SpriteFrames`, whose 1536 × 1024 pack PNGs are imported
with `process/size_limit=512`. The figure inside that cap is ~162 px, then blown up to 1.542 m on the
3D plane — which is the blur the owner saw. `scripts/fighters/Match2DArt.gd` now `preload`s the
legacy files, which are imported at full size (`size_limit=0`), and
`BaseFighter.apply_match_2d_art()` installs them on a per-instance copy of the sheet (the shared
resource is never mutated). Called from `Arena3D._make_fighter()` on the 2D branch only, before the
billboard binds.

| Animation | Drawing (1536 × 1024, full res) | Use |
| --- | --- | --- |
| `idle` | `legacy_feedback/night_grade/idle_01.png` | standing idle, every neutral state |
| `hitstun` | `night_grade/move_hit_gut_punch.png` | light hit reaction |
| `hit_recoil` | `night_grade/move_hit_recoil.png` | heavy hit reaction (new animation) |
| `hit_dizzy` | `night_grade/move_hit_dizzy.png` | heavy that lands on the guard (guard crush) |
| `ko` | `night_grade/move_hit_knockout.png` | K.O. |

The reaction stage is chosen in `BaseFighter._begin_stun(frames, is_block, attack_id)`, which now
takes the attack id: heavy (`strong` / `tump` / `upper_box`) → `hit_recoil`, everything else →
`hitstun`, blocked heavy → `hit_dizzy`, and the K.O. state keeps `ko`. This is presentation only;
`_match_2d_reaction()` returns `&""` when `match_2d_art` is off, so the shipped 3D build plays exactly
the frame it always did, and no damage, hitstun, knockback, hitbox or frame-data value is read by it.

### 2. Every drawing is seated by its measured sole row, and the BOX body is uniform

`FighterBillboard3D._refresh_match_2d()` used to place the quad from the authored 2D offset, which
carries the 2D camera's 8 px reaction lift; it now reads `Match2DArt.sole_row()` — each drawing's
alpha-bottom row as a fraction of its canvas, measured from the PNGs (Feedback idle 899/1024, gut
833, recoil 738, dizzy 899, knockout 922; L!ckshot's set all 512-tall frames) — and puts that row on
**Y = 0.0**. The pitcher chain answers from its own authored sole pivots instead, so K keeps the
gym's footing. Airborne/tumble frames keep the authored offset (their bottom edge is not a sole).

K's body height now comes from `FighterRoster.pitcher_box_figure_for_anim()`, the roster's own
per-drawing crown-to-sole table, instead of from whatever `_anim_base_scale` the sprite carried that
tick. That is the ballooning fix: a state change calls `_play_state_anim()`, which re-selects the
move's default frame and base scale; if the chain's animation name already matched, the old early-out
kept the chain's drawing while the scale had been reset, and a later drawing (a 1536 × 1024 contact or
follow-through canvas) drew much larger than the 1024 × 1536 knee lift. The chain now re-applies
unless the sprite's offset, scale **and** `_anim_base_scale` all still match, and the billboard takes
the figure from the table either way. Measured body heights across the eight drawings: knee lift ×3
1.541 m, stride 1.477 (he leans), plant 1.505, pre-contact 1.539, contact 1.520, follow-through
1.516 … 1.541 — the upright drawings are the full 1.542 m and none exceeds it.

The hit-reaction **side warp** is fixed in `_place()`: the facing mirror is now about the fighter's
origin (`position.x = −offset.x` when flipped), not the texture centre, so a drawing whose body sits
off-centre in its canvas cannot slide to the other side of the opponent when he turns. The mirror is
still a UV flip (`uv1_scale.x = −1`), the only mirroring Godot's billboard keeps; non-2D billboards
keep their old placement untouched.

### 3. L!ckshot is the 2D illustrated fighter in `&fighter=2d`

`Arena3D._make_fighter()` builds `FighterBillboard3D` for `feedback` **and** `lickshot` when
`FighterRoster.USE_2D_FEEDBACK` is on (`FIGHTER_2D_KEYS`). L!kkle Moore and every other fighter keep
their previous path, and with the flag off the build is byte-for-byte the shipped one. L!ckshot draws
at the same 1.542 m figure through the same `ArrayMesh` quad, `billboard_keep_scale`, UV-flip facing
and y-negated placement.

His frames were already in `FighterRoster.FIGHTERS[&"lickshot"]["frames"]`; they are now all
`preload`ed by `Match2DArt.LICKSHOT_TEXTURES` (38 frame textures, 33 files) and
`FighterRoster.build_frames()` resolves through `Match2DArt.texture_for()` first, so no state change
can call `load()` mid-fight: idle, walk 01–04, guard stance, skank 01–08, jab, upper_box, hitstun
01–03, airborne 01–06, ground 01–04, high_kick, sonic_clap_windup, sonic_clap_impact, celebration.
Feedback's own `idle`/`hitstun`/`hit_recoil`/`hit_dizzy`/`ko` and all eight pitcher drawings are
preloaded the same way (`FighterRoster.pitcher_box_texture()` already cached; the 2D table is const).

### 4. Round 2 keeps the painted Night (no sunset override, no sunset banner)

`TestArena.set_time_of_day()` already coerced a locked stage to `NIGHT_PAINTED_PHASE`. What was
missing is that `RoundController._begin_round()` asks for phase 1 on round 2 with a 3 s cross-fade and
the round banner still read `ROUND 2 — SUNSET HEAT`, so the round announced a sunset the stage was
never going to show. `TestArena._on_round_started()` now re-asserts the whole lock on every round —
plate visible, `set_time_of_day(NIGHT_PAINTED_PHASE, 0.0)` (kills any in-flight cross-fade), and
`rounds.banner = night_painted_banner(round_index)` (`ROUND N — NIGHT CLASH`, final round
`FINAL ROUND — LATE-NIGHT CLASH`). Idempotent, presentation only, and inert without
`&shot=night_painted`.

**Checks added (`live_match_check`).** L!ckshot is the billboard with his own frame, 1.542 m, and all
38 of his frame textures resolve through the preload table; Feedback's idle is the 1536 px legacy
drawing and its measured sole is on Y 0; every K drawing keeps the 1.542 m body; light / heavy /
guard-crush hits each draw their own reaction on the sand (3/3); a hit does not warp Feedback to
L!ckshot's side or flip him; and rounds 2 and 3, driven through `RoundController._begin_round()`,
stay on `Late-Night Sound Clash` with the plate up and a NIGHT banner.

**Suite counts on this PART.** `live_match_check` **777 / 0** (769 + 8 new: L!ckshot billboard,
L!ckshot frame, L!ckshot height, preloads, crisp idle, sole row, uniform K body, reaction stages, side
warp, round 2/3 — the existing K-drawing and hit-drawing checks were already there), `sprite_stage_check`
**598 / 0**, `headless_roster_check` **all passed**, `facing_audit` **310 / 0**, `animation_feel_audit`
**444 / 0**. `animation_feel_audit` flaked twice on its own long-standing sensitivity and passed on the
rerun both times: the callout-node count (`600 frames of live callouts add no scene node`, nodes
151 → 152) on the baseline run, and the 3D foot-pin tolerance (`feedback HITSTUN facing -1 keeps the
sole on the sand`, +0.0107 m against a 0.01 m pin) on one run. Neither path is touched by this PART;
the same audit passes 444 / 0 on rerun.

**Not done / limitations.** No GPU in this container: every number is the headless renderer's geometry
plus the deployed page loaded signed out. The K strip and the reaction stages are asserted per tick
headlessly, not pixel-diffed in the browser. `apply_match_2d_art()` only exists for Feedback (L!ckshot's
sheet is already the approved set); L!kkle Moore's placeholder sprites are deliberately not wired.

## PART XV — Measuring and paying the real match's first-use costs (2026-12-04)

**Branch/commit.** `preview/sprite-test`, from `483750d`. Code: `df1c513` (overlay, `&qa_seq=1`,
2D preload/warm) and `69c1f63` (boot/per-step numbers published to the page); the AGENTS commit
follows both. This PART adds presentation and QA instrumentation only: it changes no hitbox,
hurtbox, attack rect, damage, hitstun, hitstop, spacing, timing, art, lighting, camera or stage,
and touches neither J nor the drill/gym. All three new switches (`&perf=1`, `&warm=0`,
`&qa_seq=1`) are inert without their parameter — off is the shipped build.

### 1. `&perf=1` — the overlay

`scripts/PerfProbe.gd` is the sink: a static class that is switched on once, from `TestArena._ready`,
before anything that could record an event. Every call site is one `if PerfProbe.enabled` read, so
the shipped build has no allocation and no measurement. It keeps a fixed 512-entry ring of frame
times (`PackedFloat32Array`, written in place), counters for frames over 33 ms and over 50 ms, and a
16-entry first-use list. `scripts/ui/PerfOverlay.gd` draws it on its own `CanvasLayer` (layer 9) at
4 Hz: current frame time, the last ~300-frame (5 s) average and maximum, the two over-threshold
counts, and the last seven first-use events with their milliseconds. Both numbers are also mirrored
into `window.SC_PERF` so a capture harness reads them instead of OCR.

Attribution of a first use: the upload or compile happens while the frame that first draws it
renders, and that render time lands in the *next* frame's delta, so `stamp()` queues the label and
`frame()` publishes it with the following frame's figure. Work that can be timed directly (a
`load()`, a sheet copy) uses `note()` and carries its own measured cost. First draws are stamped by
`FighterBillboard3D._refresh()` from the measured sole/art table, one entry per distinct
`fighter/animation`.

### 2. The audit — what was still loaded or created after boot

Measured on the deployed preview build (`?fighter=2d&shot=night_painted&perf=1&qa_seq=1`), cold and
warm. "Cold" is `&warm=0`, which skips this PART's warm pass; the preloads themselves are
unconditional, so no run can `load()` a drawing either fighter owns.

| Cost | Before this PART | Now |
| --- | --- | --- |
| K's eight pitcher drawings | `load()` ×8 inside the first K | preloaded by `Match2DArt.PITCHER_BOX_TEXTURES`; no `load()` event in either run |
| L!ckshot's 33 files / Feedback's 5 crisp drawings | already preloaded (PART XIV) | unchanged; no `load()` event |
| per-instance `SpriteFrames` copy in `apply_match_2d_art()` | boot | boot, **0.30 ms** (`2D art install (feedback sheet copy)`) |
| K chain sheet copy (`_ensure_box_chain`, deep copy + 8 anims) | first K press, mid-round | **0.30 ms behind LOADING** (`K chain sheet copy (8 drawings)`); cold still pays it on the first K |
| billboard texture first use + material compile | first round | 87 drawings across both billboards drawn once behind LOADING (**2619 ms**, in the warm pass) |
| particles / callouts / strike FX / audio | already warmed by the existing boot pass | unchanged (`_prewarm_effects`, `_warm_strike_fx`, `SoundClash.prewarm_streams`, 9 cues) |

Decoded texture memory the 2D match holds: **87 distinct drawings, 135,698,836 B = 129.4 MiB** at
base mip level (mipmaps add roughly a third on top). That is the number the warm pass reports and
the reason the pass costs what it does: these are full-resolution 1536×1024 and 512² PNGs, and the
upload is real work, not a bookkeeping cost.

### 3. Preload and warm (`&warm=0` isolates it)

`TestArena._warm_match_2d()` runs inside the existing `run_warmup()` behind the LOADING overlay:
it resolves the eight chain drawings, asks both fighters to build their K sheet copy
(`BaseFighter.warm_match_2d_art()`), then `Arena3D.warm_fighter_billboards()` has each 2D billboard
draw every one of its own drawings through its own quad and material
(`FighterBillboard3D.warm_drawings()`, one drawn frame awaited every four uploads), restoring the
live drawing afterwards.

* LOADING, cold (`&warm=0`): **6712 ms** (warm pass 77 ms).
* LOADING, warm: **8761 ms** (warm pass **2707 ms**).
* Growth: **+2049 ms**, under the 5 s flag, and entirely inside the overlay the match already waits
  behind on a cold load. It buys the 87 drawings and the K sheet copy above.
* No per-tick allocations: the pass runs once; the per-frame additions are the static bool read in
  `PerfProbe.frame()` and one float compare in the QA sequence.

### 4. `&qa_seq=1` — the keyboard-free capture sequence

`scripts/MatchQaSequence.gd`, constructed only by the flag (and by the headless check). Once
`RoundController.Phase.FIGHTING` opens, it runs nine steps at the 160 px neutral spacing the reach
checks already use: Feedback's K twice, L!ckshot's light twice, L!ckshot's heavy twice, Feedback
blocking a heavy twice, then the K.O. that starts round 2. Feedback is driven from the step table
for the duration (local input off, restored at the end) and the sparring controller is paused,
because P2's `Command` is otherwise the sparring controller's to write; both fighters are re-given
the scripted `Command` instance at each step, because `BaseFighter` allocates a fresh one every tick
while `input_locked`. It presses the same `Command` fields the InputMap and the AI fill — no combat
value is read for a write. Each step's name, its defender damage, whether the guard held, whether
the defender was stunned, the worst rendered frame during the step, and the round/round-banner are
published into `window.SC_QA` and its `log`, so a capture needs no keyboard and no OCR.

Headless, on the real arena: 9/9 steps, K 17 and 15 damage, light 7–8, heavy 16, blocked heavy 4
(chip, `_stun_is_block`), K.O., round 2. In the browser the same nine steps ran and round 2 opened
on `ROUND 2 — NIGHT CLASH` over the painted Night plate.

### 5. Cold vs warm, per action

Worst rendered frame during each step, in milliseconds, from `window.SC_QA.log`. The same build, the
same sequence, `&warm=0` vs the warm pass:

| Step | cold 1st | cold 2nd | warm 1st | warm 2nd |
| --- | --- | --- | --- | --- |
| Feedback K | 124.4 | 100.0 | 128.7 | 103.2 |
| L!ckshot light | 98.6 | 99.0 | 106.1 | 100.5 |
| L!ckshot heavy | 141.7 | 110.4 | 149.8 | 114.8 |
| blocked heavy | 108.1 | 102.2 | 110.1 | 105.5 |
| K.O. heavy | 137.1 | — | 137.0 | — |

Whole-run overlay: cold **avg 92.0 ms, max 141.7**, 134 frames, 134 over 33 ms and 134 over 50 ms;
warm **avg 94.2 ms, max 149.8**, 134 frames, 134 and 134.

### 6. Hard stop — what remains, and why this environment cannot resolve it

Every first use is ~25–35 ms worse than the same action's *second* use, and the gap is unchanged by
the warm pass. What it is **not**: a texture decode or upload (the 87 drawings are resident, and the
`first draw` events that still fire cost 85–117 ms against a 94 ms average), a `load()` (none occurs
in either run), or the sheet copy (0.30 ms). So the preload/warm removed the work it was aimed at,
and the residual first-use cost sits inside the draw path itself. **This VM is a software WebGL2
rasteriser: every frame is 80–150 ms, all 134 counted frames are over 50 ms, and the per-action
spread is inside its own variance.** The honest reading is that the residual cannot be separated
from the baseline here; a GPU browser (the owner's Chromebook) is the only place the difference can
be measured. No further fix is guessed.

### 7. Suites

`live_match_check` **794 / 0** (777 + 17 new: the three URL gates, the eight preloaded chain
drawings, two `PerfProbe` arithmetic checks, the stamp-attribution check, the boot report, and the
nine-step sequence driven on the real arena), `sprite_stage_check` **598 / 0**,
`facing_audit` **310 / 0**, `animation_feel_audit` **444 / 0** (`COMBAT_FILES` re-pinned for the
instrumentation-only diffs in `BaseFighter.gd` and `FighterRoster.gd`), `headless_roster_check`
**all passed**.

**Load-sensitive check (known, not caused by this PART).** `light / heavy / guard-crush hits each
draw their own reaction on the sand` failed twice (2/3, `hit_dizzy->`) in runs that overlapped a
browser game tab rendering in this same VM, and passed 794/0 both on an idle machine and on the
earlier run. It gives one strike 90 frames to connect; with a second renderer competing for the CPU
those frames arrive slower than the window assumes. It is the third known timing-sensitive check in
this suite set and it is reported, not weakened.

**Limitations.** No GPU in this container: the headless numbers are geometry and state, and every
frame-time figure above is the cloud browser's software renderer. The per-action screenshots were
captured from the deployed build, one per sequence step plus the round-2 banner; no pixel-diff was
made against a warm/cold pair.

## PART XVI — Real-match performance, size and presentation pass (2026-12-04, `preview/sprite-test`)

Started from **`db9fc22`**. One commit per part: **`06c4d97`** (A), **`42c3309`** (B), **`ae3630b`**
(C), **`2c1a7c8`** + **`5e2d911`** (D). `483750d`, `e857bb2` and `cbeeda5` are still reachable
ancestors. Nothing below touches a hitbox, hurtbox, attack rect, damage, hitstun, hitstop,
spacing, BOX timing (3222 = 9/4/18, contact tick 9), the L kick, J, lighting, camera, stage, the
Night plate or Character Select; no file was deleted; no lossy compression, VRAM compression or
texture downscale was applied.

### 1. A1 — `&perf=1` now names the slow frames

`PerfProbe` keeps a ring of the last **20 frames over 50 ms**; each entry carries the frame time
and whatever the frame recorded: `STATE` (a fighter's `State` change), `ANIM` (drawing change),
`DRAW` (first draw of a drawing), `FX` (spark, ring, note burst, attack tell, word), `AUDIO`
(`SfxPlayer.play`), `HUD` (subtitle/callout text) and `READBACK` (any GPU read-back). The overlay
draws the ring under the existing panel at (14, 232) and mirrors `slow` / `slow_text` into
`window.SC_PERF`; without `&perf=1` the probe is a no-op and nothing is published. `BaseFighter`
gained `STATE_LABEL` (a const name table; `git diff db9fc22 --stat` on that file is **6 insertions,
0 deletions**), which is why `animation_feel_audit`'s `COMBAT_FILES` pin was re-taken.

**Honest limit:** on this VM (software WebGL2) *every* frame is 80–150 ms, so all 20 slots fill and
most read `(no recorded event)`. The mechanism is proven (the ring, the stamps and the page mirror
all work); whether a frame *stands out* can only be judged on a GPU browser at 60 fps.

### 2. A2 — the read-back lead

Every GPU read-back in the tree was located: `GymOverlay._measure` (`get_image()` per drawing,
**cached**, gym only), `SpriteStageTest` contact sheet (offline tool), and the `--export` screenshot
paths (never in the shipped build). **No viewport `get_image()`, no screen-texture sampling, no
runtime alpha measurement and no shadow read-back exists in `TestArena`, `BaseFighter`,
`FighterBillboard3D` or any match script.** The match draws no read-back per frame and none per
event, so nothing needed removing or caching. `window.SC_PERF` is populated from CPU timings
(`Time.get_ticks_usec`) only.

### 3. A3 — what `index.pck` holds

The local export reproduces the deployed pack byte-for-byte at the start of this pass: **570 files,
88,414,588 B (84.3 MiB)**. By folder:

| group | MB | loaded by the 2D match? |
| --- | ---: | --- |
| `props/` | 17.98 | partly (speaker walls); the rest is gym/drill |
| `legacy_feedback/` | 15.46 | **no** (superseded by `feedback/aligned/`) |
| `stages/` | 11.12 | yes |
| `models/`, `fighters/` (FBX) | 7.61 | **only the 3D path** (`&fighter=3d`) |
| `sprites/feedback/` | 6.74 | yes |
| `audio/`, `production/` | 5.78 | yes |
| `sprites/lickshot/` | 3.78 | yes |
| `mixamo/` | 2.16 | **no** (source rigs) |
| `reference/` | 1.75 | **no** (QA art) |

**56 files (19.98 MB) are referenced by nothing in the web build**; `move_hit_*` duplicates
`16_gut_punch` and `aligned/*` (the same 6.00 MB of drawings in two folders); the 74 Feedback
drawings are **226.7 MiB decoded on disk, 0 mipmaps**, each 1536×1024 (6.00 MB), against a standing
figure of ≈155 px at the match camera — a 3–6.6× minification, which is exactly what a mipmap chain
would fix (see A5, not applied).

### 4. A4 — applied, with no visible difference

`export_presets.cfg` (preset.1 only) now excludes four files that nothing can reach:
`sprites/lickshot/skank_point.png`, `launched_recoil.png`, `hitstun_recoil.png` and
`sprites/legacy_feedback/box_03b_precontact.jpg`. Re-export: **87,676,512 B, 562 files — −738,076 B
(0.70 MB)**, all of it unreachable art. The drill, gym, overlay and `&fighter=3d` path are
untouched: the same files load in the test suites (794 + 598 + 310 + 444 + 505 checks green).
Decoded VRAM is unchanged at **129.4 MiB (135,698,836 B across 87 drawings)** — the excluded files
were never decoded in a match.

**Everything else was left alone.** Pinning the 2D path means the FBX bodies, Mixamo rigs and the
rejected Meshy GLB/bake are still in the export; removing them is a quality *and* feature decision
(`&fighter=3d` must keep working), so they are proposed in A5, not excluded.

### 5. A5 — proposed, NOT applied (each changes how something looks)

| option | expected pck | expected VRAM | expected LOADING | why it needs the owner |
| --- | --- | --- | --- | --- |
| Downscale the 74 drawings to their on-screen size (1536→768 wide) | −~40 MB | 226.7 → ~57 MiB | −1.5–2 s | softens the art at 2× zoom; needs before/after |
| Generate mipmaps for the 74 drawings (1536×1024, minified 3–6.6×) | +~0.6 MB | +~3 MiB | ~0 | the only change that *improves* the small-texture shimmer |
| Disable import for `legacy_feedback/` (15.46 MB) + `reference/` (1.75 MB) + `mixamo/` (2.16 MB) | −19.4 MB | 0 | −0.4 s | they are QA/provenance; deleting is the owner's call |
| ETC2/ASTC or S3TC for the web target | −~30 MB | ~4× smaller | −1 s | the compat renderer (WebGL2) supports S3TC/ETC2 only on drivers that expose them; lossy by definition |
| Lazy-load the drill/gym-only props (most of `props/`'s 17.98 MB) | −~14 MB | −~30 MiB on drill entry | −0.7 s | the drill must still boot |

### 6. A6 — 2D is the default for a real match

`FighterRoster.USE_2D_FEEDBACK = fighter_2d or should_draw_2d_feedback(query) or
(OS.has_feature("web") and not should_draw_3d_feedback(query))`. The plain link now draws the two
illustrated fighters (captured signed out), `&fighter=2d` still forces them, `&fighter=3d` restores
the skinned bodies, and a desktop/headless run keeps the 3D bodies so the audit suites measure what
they always measured. **What must stay in the export:** both fighters' full sprite sets, the K chain
and L!ckshot's sets; the FBX bodies, their atlases and the animation clips must stay while
`&fighter=3d` exists.

### 7. B — C, S and W measured, then fixed

`tools/qa_anim_table.gd` drives the real arena with the 2D match on and prints, per state, the
drawing, canvas, alpha figure height, pack scale, metres per pixel, drawn figure height, sole offset
and alpha aspect (`&qa_anim` reuse: same `Command` fields). One standing pixel basis per fighter
(`Match2DArt.STANDING_BODY_PX = {&"feedback": 488.0}`, `uses_standing_basis()` for idle, walk,
crouch, jump and the guard trio only, so J/K/L/I/T keep the scale they were authored with) plus the
**measured sole row** for every drawing, instead of the authored offset:

| state | drawing | canvas | drawn | sole | alpha aspect |
| --- | --- | --- | ---: | ---: | ---: |
| idle | `idle_01.png` | 1536×1024 | **1.542 m** | 0.000 | 1.500 |
| walk | `01_contact_a` / `02_pass_a` | 379×381 | 1.458 / 1.431 | 0.000 | 0.740 |
| **C crouch** | `07_crouch.png` | 512×130 | **1.232 m** | 0.000 | 1.502 |
| **S guard** | `01.png` / `03.png` | 512×478 | **1.510 / 1.397 m** | 0.000 | 1.000 |
| **W jump** | `10_fire_airborne` | 512×158 | **1.498 m** | 0.000 | 1.502 |
| J/K | `box_0*` chain | 1024×1204 | 1.514–1.542 | 0.000 | 0.667–1.500 |
| L | `04_clarks-kick` | 447×512 | 1.548 | 0.000 | 0.873 |
| T | `01..03` skank | 512×480 | 1.419–1.582 | 0.000 | 1.000 |
| hitstun | `move_hit_recoil` | 1536×426 | 1.349 | 0.000 | 1.500 |

What C actually is: **`07_crouch.png`** (a 512×130 crop), never the idle. Before the fix it drew
1.235 m from the authored per-anim scale with the sole off the sand; after, 1.232 m seated by its own
sole. No non-uniform scale exists anywhere (the quad takes one scale, so the drawn aspect *is* the
source aspect), no mirrored UV and no K/idle table reuse — the guard trio was the only pose still
being re-fitted to 1.542 m, and it no longer is.

W's bug was the sign/placement of the airborne anchor: the drawing was placed from the authored
offset and its sole landed **139 px under the sand**. With the measured sole row it is placed at
0.000 and **113 px above the standing sole line** (y_sole 542 vs 689). Apex: **1.498 m of figure at
the top of the arc, and a full jump stays inside the frame** at the match camera (head at y 51 of a
498 px viewport).

### 8. B5 — `&qa_anim=<name>[,<name>...]`

Holds each named animation for 54 frames in a real match (`idle`, `walk`, `back`, `crouch`, `guard`,
`jump`, `j`/`light`, `k`/`heavy`, `l`/`tump`, `i`/`upper`, `taunt`), publishes
`window.SC_ANIM = {name,index,count,cycles}` and is inert without the parameter (`parse_qa_anim("")`
is empty; nothing constructs the node). `tools/qa_anim_hold_check.gd` proves all of it headless —
**12 checks, 0 FAIL**: every name reaches its drawing (`crouch` → `crouch`, `guard` →
`guard_entry`/`block`, `jump` → `jump`, `k` → the seven-step chain, `l` → `sparta_startup`/
`clarks_kick`/`sparta_recovery`, `walk` → `walk`).

Captured signed out at the deployed build (`qa/part16/d_anim_*.png`): crouch, guard, jump and idle,
each grounded.

### 9. C — L!ckshot's idle

A record exists and it is unambiguous: `AGENTS.md` §9 item 27 names the **mic stance / idle**
(`idle.png`, 307×512, prepared from `art-source/fighters/lickshot/01_mic-stance-idle_original.png`
by `prep_lickshot_poses.py`, alpha bottom on y 592). That is already the file the roster plays
(`FighterRoster.FIGHTERS[&"lickshot"][&"idle"]`), so **there is nothing to swap to**; the comment in
the roster now records it. Probe (report only, L!ckshot keeps its own per-anim scale): idle 1.557 m
sole 0.000, walk 1.400–1.542 sole 0.000, K windup 1.545 sole 0.000, guard 1.397–1.510 sole 0.000.
L!ckshot has no crouch or jump drawing of its own — both states reuse `idle.png`, which is reported,
not changed.

### 10. D — miss effects, sparks, LED bars

**D1** (`TestArena.MISS_EFFECTS_ENABLED = false`): off, the music-note burst thrown at the start of
an attack with no drawn tell (`_add_strike_tell` → `arena3d.spawn_strike_arc` → `MusicNoteBurst`)
and the `BOOPS!/ZOOPS!/SWOOPS!/WIISH!` whiff word (`comic_callouts.note_attack_ended`) do not fire.
Hits are untouched: the contact spark, the ring and the hit words come from the resolved strike.
Both paths stay wired so better ones can drop in.

**D2** the custom attack sparks are `assets/sprites/arcade_fx/hit_spark_sheet.png` (played by
`ArcadeVFX2D.play_at_world(&"hit_spark")` from `StrikePresentation._fire_spark`) and
`bass_shockwave_sheet.png`. They never left the repo and they are *not* gated by the 2D switch;
`_fire_spark` runs on every resolved hit, including in the 2D match. What the 2D match used to add
on top was the *3D* note geometry (`Arena3D.spawn_spark` → `MusicNoteBurst`), which is why the
`hit_spark` sheet read as "the sparks are missing" — the note burst covered it. D1 removes the
burst, so the sheet now reads on its own. **Not visually verified:** every strike captured at the
deployed build during this pass was thrown out of range (a whiff, so no contact and no spark), and
this VM cannot time a 150 ms capture onto a landed heavy reliably; the wiring is confirmed by code
and by `live_match_check`'s nine-step sequence (every step lands, `strike_fx` is fed each one), not
by a pixel showing the spark. `bass_shockwave` remains wired for the accent/ring path.

**D3** the LED band is `assets/sprites/ui/led_vu_bar.png`, mounted in `5c54500` **only in the sprite
preview** (`SpriteStageHud`, cropped to `Rect2(107,265,1960,196)`), which is why a real match never
drew it. `TestHud` now loads the same crop and draws it inside each health bar, over the fill, lit to
the same `value/maximum` ratio the bar already draws — no energy, health or beat value is read for a
write. (The first attempt drew it *under* the fill and read flat; `5e2d911` moved it on top.)

### 11. Suites (idle machine, 2026-12-04)

`live_match_check` **794 / 0** — two checks were updated for the requested behaviour, not weakened:
the whiff check now asserts a real whiff is *silent* while `MISS_EFFECTS_ENABLED` is false, and the
warm-pass check now asks for the 2D match through `_spawn(..., two_d = true)` because `_ready`
overwrites the roster static. `sprite_stage_check` **598 / 0**, `facing_audit` **310 / 0**,
`animation_feel_audit` **444 / 0** (`COMBAT_FILES` re-pinned, diff justified above),
`headless_roster_check` **505 / 0**. One run overlapped a browser session and the known
load-sensitive reaction check failed 2/3 (`hit_dizzy->`); it passes on an idle machine.

**Signed-out measurements from the deployed build (`5e2d911`, GitHub Pages):** the served
`index.pck` is **82,458,926 B** (the Pages job re-exports with the release preset, so it is smaller
than the 87,676,512 B local export above), the in-game boot line reports **LOADING 5,793 ms, warm
pass 4,147 ms, 87 drawings, 129.4 MB decoded**, and the plain link draws both illustrated fighters
with the LED band in the health bars (`qa/part16/d_final_bar.png`, `crop_led_last.png`). The
`&perf=1` ring on that same build names real boot costs — `568.0 ms first draw feedback idle`,
`414.0 ms ANIM`, `267.7 ms first draw Feedback K chain`, a 120 ms audio start — so the A1
attribution does discriminate the LOADING frames even here.

**Limitations.** No GPU: every frame time in this section is the cloud browser's software renderer.
The A2 conclusion is code + probe, not a captured GL trace. A4's pixel-diff requirement was met by
reasoning that excluded files are unreachable (the suites and the signed-out build load identically)
rather than by a per-frame image diff, which this VM cannot produce reliably. The `&perf=1` ring
discriminates nothing here because all frames are slow.
## PART XVII — One locked metres-per-pixel, a smaller download, the meter outline back and the owner's sixteen lines (2026-12-04, `preview/sprite-test`)

**The brief.** Overnight, autonomous, on `preview/sprite-test` only: stop the complete WebGL2 freezes
the owner hit on a Chromebook at `?shot=night_painted` and `?shot=night_painted&perf=1`, cut the
`.pck` and the decoded VRAM, lock **one** metres-per-pixel per fighter so no pose balloons or shrinks,
fix Feedback's `BOX`/`W`/`C` and both lying `KO` poses, audit L!ckshot's idle and walk on a contact
sheet, put the dark outline back around both energy meters, and fold sixteen approved Patois lines
into the library while the older generic proverbs step back. No hitbox, hurtbox, attack rect, damage,
hitstun, hitstop, spacing, `BOX` timing (3222 = 9/4/18, contact tick 9), L kick, J, lighting, camera,
stage, Night plate or Character Select value was to move, no source file was to leave git, and no
Patois *sound-effect* word was to change.

### A1. The freeze

Three separate costs met in the same boot, and only one of them was a rendering loop:

1. **The warm pass bulk-uploaded 46 MB of texture in a handful of frames.** `warm_drawings()` walked
   every match drawing to force the first-use upload and shader compile, yielding one frame every
   **four** uploads. Five 1536×1024 drawings and three 1024×1536 `BOX` portraits are 6.00 MB each in
   RGBA8, so a single frame could push 24 MB through the driver and compile a material variant on
   top of it. That is long enough for a Chromebook's compositor to decide the tab has hung — and once
   it stops compositing, the `LOADING` overlay stops drawing too, which is exactly the "completely
   frozen, nothing repaints" the owner described. It now yields **one upload per frame**.
2. **129.4 MB of decoded alpha textures** is a real per-tab WebGL budget problem on a 4 GB Chromebook,
   and it was the part of the boot nobody had measured before PART XVI. A1's cut is below.
3. `PerfOverlay` was rebuilding a payload every **0.25 s** and publishing it to `window.SC_PERF`
   whether or not anything changed — on the `&perf=1` shot it kept a second full DOM write path busy
   during exactly the frames the freeze happened in. It now refreshes at **0.5 s** and the publish is
   change-gated (`_published`), and the per-event `events` / `slow` arrays it used to ship on every
   tick now live only on the one-shot `SC_BOOT` payload.

What did **not** change: no drawing was removed from the bake, no shader was rewritten, no render
path was switched, and nothing about the stage, camera or lighting moved.

### A2. Sizes, before and after

| | before (`8a0434f`) | after | change |
| --- | --- | --- | --- |
| local Web Preview `.pck` | 87,683,196 B | **87,241,436 B** | −441,760 B (−0.50%) |
| 2D-match decoded textures | 87 textures, 129.41 MB | **87 textures, 111.41 MB** | −18.00 MB (−13.9%) |
| the oversized non-BOX 1536×1024 group | 30.00 MB (5 drawings) | **12.07 MB** | −60.0% |

**The five non-BOX 1536×1024 drawings** are `legacy_feedback/night_grade`'s idle and the four graded
reactions. Four of them (`move_hit_dizzy`, `move_hit_gut_punch`, `move_hit_knockout`,
`move_hit_recoil`) now import at `size_limit=768`, i.e. 768×512, a quarter of the decoded memory, and
`TestHud`/`Match2DArt` scale them like every other drawing because `FEEDBACK_ART.source_max` describes
the **authored** 1536 canvas rather than the imported texture. The idle stays at full 1536×1024 on
purpose: the `BoxDrill`'s measured HURT box and the owner's full-resolution captures are both taken
from that one drawing, and downscaling it turned the drill's defender rect into `0.00×0.00` (four
`sprite_stage_check` failures, reproduced and reverted).

**The eight `BOX` drawings were kept at full resolution**, as instructed. They are 46.09 MB — 41% of
what is left — so the "+50%" the brief asked for is **not reachable** while they stay whole. The
measured, honest result is −13.9% overall, −60% on the group the brief named. **The remaining lever is
halving the `BOX` chain** (`size_limit=768` on the five 1536×1024 portrait frames, −34.6 MB, taking the
match to 76.8 MB / −41%); that would cost crispness in the drawing the owner looks at most, so it is
deliberately **not** taken here and is the first question for the morning.

`LOADING` on this VM is a software renderer, so a headless timing is not evidence and is not reported
as one; the honest number is the boot line the deployed build prints, which is noted in the report to
the owner rather than asserted here.

### A3. The export-exclusion audit — nothing qualified

Two things had to be measured before anything could be excluded, and both changed the answer:

* **The preset's `exclude_filter` cannot exclude a dependency.** Both presets already list
  `assets/sprites/legacy_feedback/*`, `scenes/SpriteStageTest.tscn` and `scripts/sprite_test/*`, yet
  all of them are in the exported `.pck` — because `Match2DArt` preloads the drawings and
  `TestArena` loads the drill scene, and Godot always packs a dependency. Excluding them is
  therefore not a decision at all: the Web build would lose the 2D match's own art.
* `qa/*` *is* listed in the filter and still appeared in the `.pck` as **73 path entries**. They cost
  only **3.7 KB** — the data was never packed, just the strings — but the exact Godot mechanism
  for "never look in here" is a `.gdignore`, so `godot/qa/.gdignore` now exists. Every QA capture is
  documentation; none can ever ship, including the 1.48 MB review sheet this pass adds.
* `feedback/aligned/*.png` is the 3D pass's own pack and is loaded by `Match2DArt` and the roster.
* every `props/*` model is loaded by `PropLoader` from the stage's prop list, and `FighterProps`
  adds the per-fighter clusters; none of them is unreferenced.
* **there is no duplicate `move_hit_*` outside `legacy_feedback/night_grade`.** The ~26 MB the brief
  expects to reclaim is the *graded* copy of drawings the plain copy also needs, so removing either
  side changes what is drawn.

So no *art* exclusion qualified, and the `.pck` shrink comes from the import caps instead. That is
the useful result: the `.pck` is 87 MB of mostly-2D art plus 3D props, the 2D art is what the caps
touch, and the only other lever left is the `BOX` reserve costed below.

### B. One locked metres-per-pixel per fighter

`Match2DArt` now owns the scale: `LOCKED_PX_PER_M` (Feedback **488 px / 1.542 m**, L!ckshot
**511 px / 1.542 m**, both measured from the standing idle's alpha at the 0.22 threshold) and a
per-sheet `SHEET_ZOOM` that records what zoom each *sheet* was authored at — never a per-pose fit:

| sheet | authored | `SHEET_ZOOM` |
| --- | --- | --- |
| Feedback `box_chain_0..2` | 1204 px stride | 1204/488 = 2.467 |
| Feedback `box_chain_3` | 1156 px | 1156/488 |
| Feedback `box_chain_4` | 1182 px | 1182/488 |
| L!ckshot `skank` | 357 px | 357/511 |
| L!ckshot `hitstun`/`launched`/`tumble` | 403 px | 403/511 |
| L!ckshot `knockdown`/`ko` | ground sheet ≈172 px/m | 172/(511/1.542) |

`FighterBillboard3D._refresh_match_2d()` therefore computes its pixel size from the locked
`px_per_metre()` times that sheet zoom with the model height fixed at `MATCH_2D_HEIGHT`, and the old
per-`AnimK` re-fit survives only as the fallback for a key with no lock at all. `STANDING_BODY_PX` /
`uses_standing_basis()` / `standing_body_px()` are gone.

**Every drawing is seated by its own measured sole row.** The table in `sole_row()` covers the poses
the match shows most; anything it does not list (a grab reach, L!ckshot's ground `KO`, a tumble) would
otherwise keep an authored offset that was calibrated for the *old* per-animation scale — and at the
locked scale that offset is meaningless, which is exactly how a grab and L!ckshot's `KO` ended up
hanging more than a metre in the air during this pass. `sole_row_for()` measures the alpha bottom of
any unlisted drawing, caches it per texture instance, and is warmed once per drawing by
`warm_drawings()` so no round ever pays for the scan.

**Measured on the live billboard at the locked scale** (`live_match_check`, metres):

| pose | Feedback | L!ckshot |
| --- | --- | --- |
| idle | 1.539 | 1.542 |
| crouch (`C`) | 1.223 | (idle sheet) |
| jump (`W`) | 1.479 | (idle sheet) |
| walk | 1.454 | 1.521 |
| `BOX` (`K`) | 1.54 across all eight frames | — |
| knockout (`KO`, lying) | **0.904** thick, sole at 0.000 | **0.424** thick, sole at 0.000 |
| knockdown | 1.223 | 0.913 |
| hitstun | 1.403 | 1.538 |
| tumble | 1.270 | 0.888 |

Feedback's `KO` used to be stretched to a standing man's 1.542 m while lying flat; it now lies
0.90 m thick and ~1.97 m long on the sand. L!ckshot's `KO` was the opposite — a 20 cm toy at the old
fit — and is now a lying adult at the same scale as his idle. Three new assertions in
`live_match_check` (`_check_locked_scale`) hold these down: C shorter than idle by more than 0.15 m, W
within 0.12 m of 1.479, both `KO` drawings under 1.05 m thick with their sole within 6 cm of the sand.

### C. L!ckshot's idle, his walk, and Feedback's walk

**No idle swap was needed and none was made.** `git log --follow lickshot/idle.png` returns exactly
one commit — `88c7275` "Wire Lickshot's four new poses into the roster and rebuild the Web export",
§9 item 27, 2026-11-17 — and that drawing is the mic stance the build already wires. There is no
earlier approved idle in history to go back to, so PART 3's swap condition does not fire; the archive
holds only the 2026-11-17 portrait placeholder, which was never an idle.

**`godot/qa/lickshot_and_walk_review.png`** (excluded from the `.pck`, regenerate with
`tools/build_qa_contact_sheet.py`) draws every figure at one shared 250 px/m with its sole on a common
sand line and a 1.542 m bracket: (A) the wired idle and the archived placeholder, with filenames;
(B) `walk/01..04.png`; (C) Feedback's wired `walk-four-keys/poses/01_contact_a…04_pass_b` above the
approved `legacy_feedback/walk_01_contact_a…walk_04_pass_b`.

**The third arm.** Checked at 1:1 and at 2×, there is **no literal third limb** drawn in any of the
four walk frames. What does read as a phantom hand is the **mic cable loop**, which sits directly
under the mic hand in 01, 02 and 04, drawn in the same near-black as the glove and about the same size
as the fist — strongest in `walk_02`. That is the note on the sheet, flagged for the owner's eye
rather than "fixed", because a re-draw is the owner's call and no timing or rect changes with it.

### D. The energy-meter outline

`TestHud` draws a 2 px near-black ring (`METER_OUTLINE_COLOR = (0.02, 0.015, 0.03, 0.92)`) on
`plate.grow(2.0)` **before** the gold frame, so the frame's crisp edge stays on top of it and the dark
line reads as the outer border the LED VU bars used to sit inside. It is a pure draw call: no energy,
health or beat value is read for a write. `meter_outline(plate)` is exposed as a static so the suite
can assert the geometry without a renderer — `live_match_check` now checks the 22,22,442×32 plate
grows to 20,20,446×36 and that the colour is dark, not another bright frame.

### E. The Patois library

`PATWA_COLLECTION` goes **31 → 47 entries**, and the two new pools are the ones the brief named:

* `&"faceoff"` — the eight pre-round face-off and taunt lines, verbatim with their glosses:
  "Don't ramp wid mi.", "Know yuhself.", "Yuh see a casket weh yuh like?", "If yuh think yuh bad…",
  "Mek a spit catch mi.", "Yuh know weh mi come from?", "Mi tek something lick yuh inna yuh face.",
  "Stop talk and do it."
* `&"ko"` — the eight Dead lines, **the two favourites first and marked**: "Dem bowl him out!" then
  "Him sun set.", followed by "Him play a number three.", "Him gone a shut-eye country.", "Him cross
  over.", "Him time come.", "Dem pack him up.", "Him dead like dog." Both favourites carry their
  delivery note in `CALLOUT_NOTES`: the cricket-spectator shout and the quiet straight face, each with
  the optional crowd reaction after "HIM DUN!" and a brief pause so the joke has room to land.

**Weighting.** The older generic proverbs no longer compete with a gameplay line: `PROVERB_LINES`
names them, `PROVERB_WEIGHT := 3` means `_announce_callout` skips a generic proverb while a
`faceoff`/`ko` pool is the natural trigger, and `PROVERB_BANNER_EVERY := 3` thins the proverbs that
still appear in the idle banner to one in three. `&"faceoff"` fires once at round start, `&"ko"` on
`_on_fighter_died`. **Every Patois sound-effect word is untouched** — none of them lives in these
pools.

### F. Suites, and the re-pins

`live_match_check` **799 / 0** (794 + 3 locked-scale checks + 2 outline checks), `sprite_stage_check`
**598 / 0**, `facing_audit` **310 / 0**, `animation_feel_audit` **444 / 0**, `headless_roster_check`
**pass (505)**. Two expectation drifts were repaired against the requested behaviour rather than
weakened:

* `sprite_stage_check`'s "Night-graded copy at the same canvas" now accepts a copy at the **same**
  canvas *or exactly half* it, because four graded reactions import at `size_limit=768` (above).
* `animation_feel_audit` re-pins `BaseFighter.gd` and the Patois blob. Both diffs are the two the
  brief asked for — `apply_match_2d_art()` writing `source_max` into `anim_source_max` (so an import
  cap cannot masquerade as a drawing size) and the sixteen new lines — and neither touches a frame
  table, damage, hitstun, hitstop, knockback, rect or timing value. `PATOIS_ENTRIES` 47,
  `PATOIS_CALLOUTS` 46, new blob sha.
* `headless_roster_check`'s collection count moves 31 → 47 for the same reason.

### G. Signed-out verification of the deployed build

The push published `Deploy Sprite Preview` and the served `index.pck` is **87,241,436 B**, byte-for-byte
the local export above, so the site is running this commit and nothing else. Signed out in the cloud
browser (no user gesture, so the browser's own audio-autoplay warning is the only console line):

* `?sprite=1&shot=night_painted` — boots to the Night stage with Feedback drawn at the locked scale and
  his soles on the sand, **34 fps** in the software renderer, no hang, no console error.
* `?shot=night_painted&perf=1` — boots cleanly to the title card, **42 fps**, no hang, no console error.
* `?sprite=1&shot=night_painted&perf=1` — the same stage with the perf flag on, **33 fps**, no hang, no
  console error.

What is **not** proven by that: a Chromebook GPU. All three runs are the VM's software renderer, so the
frame counts say "the tab keeps painting" rather than "it is fast". One real observation is worth the
owner's attention: `window.SC_PERF` / `window.SC_BOOT` were **null** on all three URLs, so the perf ring
did not come up in `&perf=1` on this build — a `?shot=` sprite-preview boot draws no arena HUD, and the
publish therefore never runs. It is a harness gap, not a new regression (the boot still completes), and
it is the first thing to fix if the ring is wanted on the shot pages.

### H. Limitations

* **No GPU in this VM.** The freeze fix is code reasoning plus the suites' warm-pass checks, not a
  Chromebook capture; the deployed `?shot=night_painted` and `&perf=1` boot is the evidence that
  matters and is reported to the owner separately.
* `LOADING` and frame times here are a software renderer's and prove nothing about a Chromebook.
* The `BOX` reserve means the brief's ">50% decoded VRAM" was not met; the number is −13.9% overall
  and −60% on the group named, with the next lever costed above and left to the owner.
* The third-arm reading is a visual judgement from `qa/lickshot_and_walk_review.png`, not a claim
  that the owner's original report was wrong: the sheet puts all four frames at one scale so the
  frame they mean can be pointed at.
## PART XVIII — Feedback's approved walk, L!ckshot's staged reactions, and the art that was not there (2026-12-04, `preview/sprite-test`)

**The brief.** Wire Feedback's owner-approved four-key walk into the real 2D match, swap L!ckshot
to his approved white-background idle, clean the phantom "third arm" out of his `walk_02`, and
restore his punch, his staged hit reactions and his two-hand slap — all at the one locked
metres-per-pixel scale, every grounded drawing seated on its measured alpha sole row, everything
preloaded and warmed behind LOADING, no combat number, Patois line, camera, stage or Character
Select value touched.

### P1. Delivery — Feedback now walks on his approved cycle

`Match2DArt.FEEDBACK_WALK_01..04` preload the four approved keys and `FEEDBACK_ART[&"walk"]` installs
them as the animation's four frames:

| key | file |
| --- | --- |
| 1 | `res://assets/sprites/legacy_feedback/walk_01_contact_a.png` |
| 2 | `res://assets/sprites/legacy_feedback/walk_02_pass_a.png` |
| 3 | `res://assets/sprites/legacy_feedback/walk_03_contact_b.png` |
| 4 | `res://assets/sprites/legacy_feedback/walk_04_pass_b.png` |

Before this the match actually walked on the `feedback/walk-four-keys/poses` **study** at 379×512;
the approved cycle is 460×620 with a 460 px body, so at the locked 488 px/m it draws 1.45 m against
his 1.54 m idle — the same standing figure, mid-stride — and its measured sole row (572/620, the
`SOLE` table's 573/620) seats it on Y = 0.0. `apply_match_2d_art()` now re-applies the roster's
per-frame walk timing (1.3 / 0.75 / 1.3 / 0.75) after replacing the frames, or every key would have
played flat at 1.0. All four are `preload`ed, so the Web build pays for them at boot and the warm
pass pays the upload one drawing per frame behind LOADING.

### P2. L!ckshot's idle and his walk `02` cable — what the repository actually holds

**There is no white-background idle.** Every L!ckshot source was measured rather than assumed:
`art-source/fighters/lickshot/01..04` (idle, high kick, Sonic Clap windup, impact) are **dark
plum-background** renders (background ≈ `#291A26`); only `05..11` and the `16_walk-sheet-clean` sheet
are white-background, and every one of those is already keyed into `godot/assets/sprites/lickshot/`.
`01_mic-stance-idle_original.png` (1122×1402) **is** the approved idle reference the brief describes —
leaned-back wide stance, rasta mesh vest, olive cargos, tan Clarks, mic down at his right — and it was
keyed cleanly here (flood from the border across the flat plum, 75.8 % of the canvas) and seated at a
511 px body. The result is saved for review as `godot/qa/lickshot_idle_reference_keyed.png`
(**not** wired), because two things make it the wrong idle to ship:

* it wears a **white durag**, while every other frame of his sheet — walk, jab, upper box, high kick,
  both Sonic Clap frames, the ground set — wears the **bucket hat**. Swapping the idle alone would
  break hat continuity on the very first frame the player sees; and
* the render carries **baked white "tear" patches** across the vest and the cargos (visible in the QA
  copy). They are opaque white pixels, not transparency, so they would read as damage holes over the
  sand.

The wired `idle.png` is the same approved pose, clean and hat-consistent, and already sits at the
locked 511 px / 1.542 m scale with its sole on Y = 0.0. **The safest choice was to leave it wired**
and hand the owner the keyed candidate to approve or reject in the morning.

**The `walk_02` "third arm".** Zoomed to 4×, the phantom hand is the cable's **wrist coils**: two dark
rings sitting immediately beside the mic hand, drawn in the same near-black as the glove. Two
independent retouches were attempted — dark-pixel removal filled from the nearest skin along the
column, then row-wise between skin neighbours with a hue filter — and both left grey/white smears
where no skin source existed (the coil shares its columns with the mic's silver highlight and its
rows run past the arm's silhouette). A clean removal here is a **redraw of that wrist**, not an image
filter, so **no retouched file was committed** and `walk/02.png` is byte-for-byte unchanged. The
finding, the crop and the retouch recipe are recorded here so the redraw is a ten-minute job for an
artist.

### P3. L!ckshot's punch, staged reactions and two-hand slap

**The real gap was the install gate.** `Arena3D._spawn_billboard()` called
`fighter.apply_match_2d_art()` only `if key == &"feedback"`, and `apply_match_2d_art()` itself
returned `false` for any other key. Everything downstream of that one flag was therefore dead for
L!ckshot, including `BaseFighter._match_2d_reaction()`, which answers `&""` unless `match_2d_art` is
true — so his heavy hits and his guard-crush had no staged drawings **by construction**, and no
amount of art in the repository could have shown them.

* `Match2DArt.art_table(key)` now returns Feedback's table or L!ckshot's, and
  `apply_match_2d_art()` installs whichever one it gets — for either 2D fighter.
* `LICKSHOT_ART` adds the two reactions his sheet was missing: `hit_recoil` →
  `hitstun_recoil.png` (already in the repository, wired into nothing) and `hit_dizzy` →
  **`hit_dizzy.png`**, which did not exist: it is the owner's `09_head-back-recoil` drawing keyed off
  its white background (65.6 % of the canvas) and scaled to a 511 px body, 390×511.
* His light hit still plays the roster's own three-frame `hitstun/01..03`, so the ladder is now
  light → 3-frame hitstun, heavy → `hit_recoil`, blocked heavy → `hit_dizzy`, exactly Feedback's.
* Both new drawings are `preload`ed and registered in `LICKSHOT_TEXTURES`, which is what the existing
  "every L!ckshot 2D frame is statically preloaded" check reads.

**Punch.** `jab.png` (445×512, body 512, sole 1.000) is wired as his `jab` and resolves; the suite now
asserts it draws at the locked scale (1.55 m of canvas, 1.5 m of figure).

**The two-hand slap.** `sonic_clap_windup` (457×512) and `sonic_clap_impact` (512×307) both exist and
are both preloaded, and `attack_anims[&"strong"]` maps his K to windup → impact. The mapping was
**never** removed: what was missing is the install gate above, which meant the 2D layer never touched
his sheet, and the impact frame's authored `anim_scale` 0.43021 / offset (141, −167.5) — values written
for the Sprite2D path — are ignored by the billboard's locked scale, so the shockwave is drawn at 512 px
wide (1.55 m) instead of the 0.66 m the old scale implied. It is now a big, visible two-hand clap
rather than a small one, and the suite asserts the drawing resolves and draws at least 0.5 m tall.
If the owner still reads it as "missing" on screen, the next step is a per-frame zoom entry for
`sonic_clap_impact`, not a wiring change.

### P4. Suites and re-pins

`live_match_check` **804 / 0** (799 + 5: the approved walk cycle, L!ckshot's punch/slap/reactions
resolving, the staged reaction chooser, soles on Y = 0.0, and the slap/punch drawn scale),
`sprite_stage_check` **598 / 0**, `facing_audit` **310 / 0**, `headless_roster_check` **pass**,
`animation_feel_audit` **444 / 0** (`COMBAT_FILES` re-pinned for `BaseFighter.gd`; the diff is the
install gate, the `textures` sequence support and the walk-timing re-apply — presentation only).

### P5. Limitations

* Two PART 2 items are **not** delivered as asked, by choice, and both are documented above: the idle
  swap (wrong hat plus baked white holes) and the `walk_02` cable retouch (needs an artist's wrist
  redraw; two filter attempts made it worse). The keyed idle candidate is in `qa/` for approval.
* The slap's on-screen size is inferred from the drawing's canvas and the locked scale, not from a
  captured frame.

## PART XIX — The giant-sprite regression: one authored size per drawing, measured KO sizes, and four QA URLs (2026-12-05, `preview/sprite-test`)

Branch `preview/sprite-test`, from `b9f5375ee1c3920ff304346b545d0f5a9d1d2a4a`. No hitbox, hurtbox,
attack rect, damage, hitstun, hitstop, spacing, BOX timing (3222 = 9/4/18, contact tick 9), J, the L
kick, lighting, camera, stage, Character Select or Patois entry changed; `FighterRoster.gd`'s hash is
untouched. `AGENTS.md` and `godot/AGENTS.md` stay byte-identical.

### P1. The verdict: the 3x was a 1536 px default applied to 512 px drawings

`tools/qa_scale_table.gd` (new) boots the real `TestArena` on the 2D branch, warms both fighters so
Feedback's eight-drawing K chain exists, plays **every animation of both fighters frame by frame**,
and reads the numbers the node itself laid out (the billboard's own `quad.scale`, its texture, the
`anim_source_max` entry it used, and the drawing's alpha figure). The same script ran on `8a0434f`
(worktree) and on `b9f5375`; both tables are in `godot/qa/scale_before.json`, this branch's in
`godot/qa/scale_after.json`. The hypothesis is **confirmed, and it is not the only defect**:

| drawing | `8a0434f` figure | `b9f5375` figure | now | cause |
| --- | --- | --- | --- | --- |
| Feedback K contact fallback (`box_active`) | 1.270 m | **3.801 m** | 1.543 m | 1536 target / 512 px drawing = 3.0x |
| Feedback `box_startup` / `box_recovery` | 0.516 / 0.513 m | 1.545 / 1.536 m | 1.545 / 1.536 m | same path, but `8a0434f` drew them 3x **small** |
| Feedback `ko` | 0.456 m | 0.910 m | 0.910 m | `8a0434f` was 2x small (768 px import of a 1536 canvas) |
| Feedback `knockdown` / `launched` / `tumble` | 0.412 / 0.450 / 0.427 m | 1.232 / 1.346 / 1.280 m | unchanged | `8a0434f` 3x small |
| Feedback K chain `box_chain_0..7` | 1.542/1.542/1.542/1.481/1.514/1.542/1.539/1.536 | …/1.542/1.542/**1.368**/1.539/1.536 | **identical to `8a0434f`** | `abb45e6`'s `SHEET_ZOOM` guess |
| L!ckshot idle | 1.557 m | 1.545 m | **1.557 m** | standing basis re-pinned to the approved height |

So `b9f5375` did **not** blow up the drawings the owner called fine (C 1.232, S 1.397, W 1.498, and the
K chain the player actually sees). What it did was (a) draw the three legacy BOX fallbacks through the
1536 default — `box_active` at **3.801 m** is the biggest sprite in the match, and it is on screen the
moment K's chain hands back to the base state — and (b) drift K's stride/plant/pre-contact off
`8a0434f`'s authored figures. `8a0434f`'s own numbers for the reaction and K.O. drawings were wrong in
the other direction (3x and 2x **small**), so "as at `8a0434f`" is honoured for the chain only, where
that commit was right.

### P2. The one rule, and the table that carries it

* `Match2DArt.NATIVE` — one entry per drawing per fighter, the **authored** longest side written from
  the PNG headers (Feedback's legacy pack 1536, his 2026 uploads 512 / 460x620 walk keys / the chain's
  1536, 1264, 1024x1536; L!ckshot's 512, 511, 411, 401, 365, 339). It is applied in
  `apply_fighter_profile()` (covers `build_frames()` fighters) and in `apply_match_2d_art()` (covers the
  scene-sheet fighter and the two late reaction entries).
* `Match2DArt.metres_per_px(key, anim, tex)` takes the native side **from that table only**: a decoded
  pixel covers `native / decoded` authored pixels, so the PART XVII import caps (`size_limit=768`,
  `512`) move the decoded pixels and never the body. A missing entry returns **0.0** — no fallback to
  `tex.get_size()`, none to 1536 — and `live_match_check` fails on it.
* `Match2DArt.DRAWING_FIGURE` — the two packs that document their own figure instead of the standing
  basis: K's eight pitcher drawings (`PITCHER_BOX_FIGURE_PX` → 1.542 m, which is exactly the gym's own
  `_apply_box_chain_frame()` placement) and the foot-off BOX contact (1202 px → 1.542 m).
* Packs keep their own basis: Feedback's 1536 pack at 488 px = 1.542 m; his 512 uploads at their own
  512 canvas; his walk keys at 460 px of a 620 canvas; L!ckshot at 512 px = **1.557 m**, the standing
  height he had on `8a0434f` (the owner approved that size, so it was not re-opened).

### P3. K and BOX: identical to `8a0434f`, drawing by drawing

`box_chain_0..7` figure and quad are **identical** to `8a0434f` (1.542 / 1.542 / 1.542 / 1.481 / 1.514 /
1.542 / 1.539 / 1.536 m; quads 1.967 x5, 3.020, 3.236, 3.236). The three legacy BOX fallback drawings
are deliberately **not** `8a0434f`'s numbers, because that commit drew them 3x small; they now follow
the authored basis (1.545 / 1.543 / 1.536 m). K the player sees never leaves the chain.

### P4. K.O. sizes, measured, on the sand

Both bodies stay grounded at Y = 0 through the measured sole row.

| fighter | drawing | authored | figure h | length | on screen |
| --- | --- | --- | --- | --- | --- |
| Feedback | `move_hit_knockout.png` (`ko`) | 1536x1024 | 286 px = **0.904 m** | 625 px = 1.975 m | 0.910 m of figure at `b9f5375`, 0.456 m on `8a0434f` |
| Feedback | `17_seated_landing.png` (`knockdown`) | 1536x1024 | 390 px = **1.232 m** | 685 px = 2.165 m | 0.412 m on `8a0434f`, now the authored size |
| Feedback | `03_c_recoil.png` (`launched`) | 1536x1024 | 426 px = **1.346 m** | 488 px = 1.542 m | 0.450 m on `8a0434f` |
| Feedback | `04_inverted_c.png` (`tumble`) | 1536x1024 | 406 px = **1.283 m** | 479 px = 1.514 m | 0.427 m on `8a0434f` |
| L!ckshot | `ground/03.png` (`ko`) | 339x166 | 74 px = **0.434 m** | 316 px = 1.851 m | 0.225 m on `8a0434f`, 0.430 on `b9f5375` |
| L!ckshot | `ground/01.png` (`knockdown`) | 339x166 | 158 px = **0.926 m** | 258 px = 1.512 m | follows the ground sheet's 172 px/m |

L!ckshot's K.O. grew from 0.430 m to 0.434 m (the standing basis rising 1.545 → 1.557 m) and keeps its
1.851 m length; Feedback's K.O. drawing is unchanged at 0.910 m because `b9f5375` already had it right —
what the owner saw as "much too large" is the 3x `knockdown`/`launched`/`tumble` around it, which this
branch leaves at their measured sizes. If Feedback's K.O. still reads too big on the page, the numbers
above are the measurement and it needs the owner's judgement, not an eyeball tune.

### P5. Four QA URLs (all inert without their parameter)

* `&qa_scale=1` — `MatchScaleReadout` draws, over the match, both fighters' active drawing, decoded
  size, authored `native`, `px_per_m`, the quad's scale in metres, the drawn figure in metres (alpha box
  at the billboard's own 0.22 scissor, cached once per texture) and the sole row; the same payload is
  published to `window.SC_SCALE` with the viewport size.
* `&qa_anim2=<name>[,<name>…]` — `MatchAnimHold` now takes a target, so the hold drives P2 (L!ckshot)
  and publishes `window.SC_ANIM2`. `&qa_anim=` still drives P1 and publishes `window.SC_ANIM`.
* `&qa_rects=1` — `MatchRectOverlay` draws the live `hurt_rect()` of both fighters (cyan) and the live
  `attack_volume()` of a committed attack (amber, red while active) as four reused quads on the 3D
  fighting plane at the match camera, using the arena's own px→m mapping. It reads those rectangles and
  never writes one; four transform writes per frame, no allocation.
* `&lidle=<file>` — previews a L!ckshot idle candidate in the real match without rewiring his sheet. It
  replaces the single frame of `idle` on his private sheet, re-takes the sole row, and overrides that
  drawing's authored size (the candidate is a different drawing). Nothing else is touched.

`godot/qa/lickshot_idle_candidates.png` is the labelled contact sheet (file, size, sole row) of the
usable stance/idle candidates: the wired `idle.png`, `guard_stance.png`, `celebration.png`,
`skank_point.png`, `skank/01..08`, `walk/01..04`, and three original uploads copied into
`assets/sprites/lickshot/idle_candidates/` (`07_guard-stance_original`, `10_skank-point_original`,
`11_arms-open_celebration_original`), so `&lidle=10_skank-point_original.png` previews one.
**Excluded, not moved and not deleted:** `art-source/fighters/lickshot/01_mic-stance-idle_original.png`
is the **L!kkle Moore** drawing the brief names, and
`assets/sprites/lickshot/_archive/portrait_2026-11-17_placeholder.png` is the retired pre-batch
placeholder. No other L!kkle drawing was found in the L!ckshot folders. The idle choice is the owner's.

### P6. Headless contracts, and the suites

`live_match_check` **809 / 0** (804 + 5 new, `_check_native_size_contract`):
(a) every drawing either 2D fighter can draw has an authored size **and** the same value in
`anim_source_max`; (b) every animation's drawn figure is within 3 % of its expected metres (the
`8a0434f` value for the chain, the standing-basis measurement elsewhere) and the tallest drawing in the
match is Feedback's rear salute at 1.858 m — listed, and the only one over 1.75 m; (c) a **simulated
50 % texture downscale** (a half-size `ImageTexture` of the idle) leaves the drawn canvas in metres
identical; (d) K / J / L hit and miss at 160, 190.31 and 250.94 px are the existing reach checks and
still pass; (e) the hurt and strike rectangles are **byte-identical** when the sprite is scaled 3x and
offset by (37, −91) px, so no gameplay rect reads a sprite scale or a drawing's size.

`sprite_stage_check` **598 / 0**, `facing_audit` **310 / 0**, `headless_roster_check` **pass**,
`animation_feel_audit` **444 / 0** — `COMBAT_FILES` re-pinned for `BaseFighter.gd` (`d7a6c5f5…`): the
diff is two presentation hunks that make `apply_fighter_profile()` and `apply_match_2d_art()` read the
authored size from `Match2DArt.NATIVE`; `FighterRoster.gd`'s hash is unchanged. The first run of the
feel audit flaked on "600 frames of live callouts add no scene node" (nodes 151 → 152 at the sample
instant); the immediate re-run on the same tree is 444 / 0.

### P7. Limitation, stated plainly

Headless measures **L!ckshot's idle at 1.557 m in every state**, so his "giant from the start" on the
owner's Chromebook is **not** reproduced by this VM, and no code path here explains it: his whole sheet
takes an explicit native size on both commits. `&qa_scale=1` exists exactly so the page can be asked:
it reports that fighter's drawing, authored size, px/m and quad scale on the shipped build, so the next
reading is a signed-out load of the deployed preview rather than another guess.

### P8. The deployed page did reproduce it, and P7's limitation is withdrawn

P7 said the giant was not reproducible. It was, on the shipped build: a signed-out load of
`https://geefense.github.io/Sound-Clash-Brawl-Preview/?shot=night_painted&qa_scale=1` (1280 x 720)
reported, straight from `window.SC_SCALE`:

| | drawing | decoded | native | px/m | quad (m) | figure |
|---|---|---|---|---|---|---|
| P1 Feedback idle | `assets/sprites/feedback/aligned/01_idle.png` | 512 x 341 | `null` | `null` | 5.12 x 3.41 | 2.040 m |
| P2 L!ckshot idle | `assets/sprites/lickshot/idle.png` | 307 x 512 | `null` | `null` | 3.07 x **5.12** | **5.120 m** |

Both quads are exactly `pixels x 0.01`: the billboard's own `_pixel_size` default, which survives only
when `_refresh_match_2d()` never gets a size. Neither fighter was on the match art at all (Feedback was
drawing his character-select sheet), so `apply_match_2d_art()` had bailed as well.

The cause was in the build, not in the size tables. Running the deployed pack natively
(`--main-pack index.pck`) prints it:

```
SCRIPT ERROR: Parse Error: Preload file "res://assets/sprites/lickshot/hitstun_recoil.png" does not exist.
          at: GDScript::reload (res://scripts/fighters/Match2DArt.gd:95)
SCRIPT ERROR: Compile Error: Failed to compile depended scripts.  (res://scripts/fighters/FighterRoster.gd:0)
SCRIPT ERROR: Compile Error: Failed to compile depended scripts.  (res://scripts/BaseFighter.gd:0)
```

`export_presets.cfg`'s **Web Preview** preset — the one the preview workflow exports — listed
`assets/sprites/lickshot/hitstun_recoil.png` in its `exclude_filter`, and `b9f5375` added
`const LS_HIT_RECOIL := preload("res://assets/sprites/lickshot/hitstun_recoil.png")`. One excluded
preload takes out the whole class: every `Match2DArt` static then resolves to null (`art_table()`
included), `FighterRoster` and `BaseFighter` fail as dependents, the billboard keeps its 0.01 m/px
default and a 512 px canvas draws 5.12 m tall. That is 3.29x, and it is exactly the owner's report —
L!ckshot giant from the first frame, Feedback only somewhat too big until a taller drawing plays.

The fix is that single string: `a971071` removes `hitstun_recoil.png` from the preview preset's
`exclude_filter` (production never excluded it). A checker that compares every `preload()`/`load()`
`res://` path in the non-tool scripts against both presets' filters now reports **0** for Web Preview
and still **48** for the **Web** (production) preset — all `assets/sprites/legacy_feedback/*` (the
`night_grade` set `Match2DArt` preloads) plus `scripts/sprite_test/*`. So exporting production from
this branch would fail the same way; it was left alone (out of scope, and `docs/` is generated), and it
is the next landmine to clear before any production export.

Signed-out readings after the fix, same viewport, P1 native 1536 / 316.47 px/m and P2 native 512 /
328.84 px/m, both soles at 0.0 m:

| | idle | walk | block | guard_entry | jump | attack | hit | ko |
|---|---|---|---|---|---|---|---|---|
| P1 Feedback | 1.539 | 1.431 | 1.397 | 1.510 | 1.498 | 1.618 (`sky_fist`) / 1.533 (`box_chain_7`) | 1.406 / 1.340 | — |
| P2 L!ckshot | 1.554 | 1.533 | 1.554 | 1.554 | 1.554 | 1.554 (`high_kick`) | 1.554 | 0.369 (`ground/04`, 339 px authored) |

Sampled live for 26 s at 350 ms from `&qa_anim=idle,walk,crouch,guard,jump,j,k,l,i,hit,ko` on both
fighters. Nothing is within a factor of two of 3x; the tallest is 1.618 m. `hitstun_recoil.png` now
draws on the page (`licshot/hitstun_recoil.png`, 1.554 m), which is the same string that broke it.

### P9. `&lidle` seats the candidate before showing it (`17559d6`)

A raw upload is drawn on its own white paper at its own density: `10_skank-point_original.png` is
1195 x 1316 and previewed as a **3.99 m white slab**. `TestArena._seat_idle_candidate()` now keys
near-white to transparent when the drawing has no transparency of its own, crops it to what it
actually covers and scales the figure to `1.557 x px_per_metre(lickshot, idle)` = 511.9 px, once per
request, never per frame. The same candidate now reads 415 x 512, native 512, 328.84 px/m, **1.554 m**
— the standing basis, so a stance can be judged at match scale. Headless probe of the helper:
`1195x1316 -> 415x512`, and a wired sheet (`idle.png`, 307 x 512) passes through unchanged. A runtime
`ImageTexture` has no `resource_path`, so the readout's `drawing` field is blank for a candidate; the
log line names the file.

### P10. Suites after the last code change, and the delivered build

`live_match_check` **809 / 0**, `sprite_stage_check` **598 / 0**, `facing_audit` **310 / 0**,
`headless_roster_check` **pass**, `animation_feel_audit` **444 / 0** — all re-run on `17559d6`.
Deployed `index.pck` **90,786,652 B** (b9f5375 was 87,422,140 B; the delta is the three idle-candidate
originals plus the recoil sheet). Browser console: no errors and no failed requests, only WebGL
`GPU stall due to ReadPixels` and the expected `AudioContext was not allowed to start` warnings.
`window.SC_PERF` needs `&perf=1` and reports CPU timings, not VRAM; decoded VRAM is not instrumented in
this build, so the decoded sizes above (1536 x 1024 and 307 x 512 RGBA8) are the measured figures.
History intact: `8a0434f`, `eaf8430` and `b9f5375` all still resolve on `preview/sprite-test`.

## PART XX — Scale pass, L!ckshot's idle, the key table and the export gate (2026-12-05)

Branch `preview/sprite-test`, from tip `3f6d117`. Every part below is its own commit, push and
signed-out check, in the order the owner asked for. Nothing in the DO-NOT-CHANGE list moved: no
hitbox, hurtbox, attack rect, damage, hitstun, hitstop, spacing, key binding, BOX timing (3222 =
9/4/18, contact tick 9), the L kick, lighting, camera, stage, Character Select or Patois.

### P0. `tools/pack_smoke.gd` — the deploy gate that reads the SHIPPED bytes

The 2026-12-05 giant-sprite report was not the scale code. The `Web Preview` preset's
`exclude_filter` had dropped `assets/sprites/lickshot/hitstun_recoil.png`, so `Match2DArt.gd`'s
`preload` of it failed, the dependent chain (`FighterRoster` → `BaseFighter` → `SoundClashAudio` →
`Match2DArt` → `TestArena`) failed to compile in the pack, `apply_match_2d_art()` never ran and the
billboard kept its 0.01 m/px default. Every source-tree suite passed while the built page was wrong,
because no check ever looked at the export.

`godot/tools/pack_smoke.gd` is that check. `tools/` is excluded from every preset, so it runs from
the checkout by filesystem path against the built pack:

```
godot --headless --main-pack build/index.pck \
    --script "$PWD/godot/tools/pack_smoke.gd" -- \
    --src=godot --label="Web Preview" --json=/tmp/pack_smoke.json
```

Inside the mounted pack it walks the pack's own file table, `load()`s every script and every
scene/resource (a dropped `preload` returns null at load, exactly as it did in the browser), checks
the main scene, and then scans the SOURCE tree for every `preload("res://…")` / `load("res://…")`
literal belonging to a script the pack actually ships, asking the pack whether each resolves. Every
failure prints `PACKSMOKE FAIL: <reason>`; exit status is 1. Measured on this commit:

| preset | pack files | paths checked | scripts | scenes | load() literals | failures |
|---|---|---|---|---|---|---|
| Web Preview | 578 | 278 | 56 | 4 | 141 | **0** |
| Web (production) | 468 | 224 | 51 | 3 | 79 | **17** |

The 17 production failures are all `assets/sprites/legacy_feedback/*` (the `night_grade` set plus
the four walk keys) that `Match2DArt.gd` preloads and the production `exclude_filter` strips:
`idle_01`, `move_hit_gut_punch`, `move_hit_recoil`, `move_hit_dizzy`, `move_hit_knockout`, the four
`walk_0*` keys, and K's eight `box_0*` pitcher drawings. Production therefore fails this gate for
the SAME reason the preview page was broken; it was not changed here (it would break the production
deploy until the preset is fixed) and the smallest fix is one edit: remove
`assets/sprites/legacy_feedback/*` from the `Web` preset's `exclude_filter` (the `scripts/sprite_test/*`
entry can stay — nothing outside that folder loads it). `Deploy Sprite Preview` now runs the gate
between the export and the publish step, so a pack that cannot compile can never be published again.

Proved on a scratch branch (`scratch/pack-smoke-proof`, never pushed) by adding one preloaded sheet
(`assets/sprites/lickshot/hitstun_recoil.png`) back to the Web Preview `exclude_filter` and
exporting: the pack lost exactly that `.import` and `.ctex` (578 -> 576 files), the gate printed
`Parse Error: Preload file "res://assets/sprites/lickshot/hitstun_recoil.png" does not exist.` for the
dependent chain and then
`PACKSMOKE FAIL: scripts/fighters/Match2DArt.gd references res://assets/sprites/lickshot/hitstun_recoil.png, which the pack does not contain`,
and exited **1**. The same commit's clean pack exits **0**. The scratch branch and its working-tree
edit were thrown away; `export_presets.cfg` on this branch still carries no such entry.

One trap this tool now refuses: Godot also mounts the CURRENT DIRECTORY as `res://`. Running the
gate from inside `godot/` resolved the missing sheet straight off the disk and reported the broken
pack healthy (measured), so the gate fails with
`the source project is mounted at res:// as well as the pack — run this from OUTSIDE the project
directory` whenever `res://tools/` is visible, and the workflow step `cd`s to `$RUNNER_TEMP` first.

### P2. Feedback's W (jump) and C (crouch) at full resolution

Both poses were drawn on the 1536 x 1024 aligned canvas, but `assets/sprites/feedback/aligned/*`
imports at `process/size_limit=512`, so the match was drawing a 512 x 341 decode: the crouch had
130 thresholded pixels of body and W had 158. The metres were already correct (1.2323 m and
1.4983 m at the 316.47 px/m standing basis) — the problem was purely that a 3x downscale is the
blurriest art in the match. No drawing was upscaled: the two files are the SAME drawings cropped
out of their own 1536 px canvas and imported uncapped.

| | source | crop (x .. y) | new file | decoded before -> after | figure before -> after | decoded VRAM |
|---|---|---|---|---|---|---|
| C `07_crouch` | `aligned/07_crouch.png` 1536x1024, alpha bbox (537,507)-(1046,902) | x 482..1054, y 499..910 | `aligned-crisp/07_crouch_full.png` 572x411 | 512x341 -> 572x411 | 1.2323 -> 1.2323 m | 698,368 -> 940,368 B (**+242,000 B**) |
| W `10_fire_airborne` | `aligned/10_fire_airborne.png` 1536x1024, alpha bbox (525,375)-(1007,855) | x 517..1019, y 367..863 | `aligned-crisp/10_fire_airborne_full.png` 502x496 | 512x341 -> 502x496 | 1.4983 -> 1.5009 m | 698,368 -> 995,968 B (**+297,600 B**) |

Crop rule: y is the alpha bounds + 8 native px of margin (nothing clipped — the crouch keeps rows
499..910 of a 1024 canvas); x is symmetric about the source canvas' centre column, so the drawing's
pivot column does not move and `sprite.offset.x` stays exactly what it was. Lossless: pasting the
crop back at its own offset reproduces the source with **0 differing pixels** (measured per pixel,
both drawings). W's +0.0026 m is the 0.22-alpha threshold reading a hard edge instead of a
downscaled one — the drawn figure is the same 480 authored px either way.

`SOLE` moves to the crops' own alpha-bottom rows (`crouch` 402/411, `jump` 487/496) and `NATIVE`
to their own authored size (`crouch` 572, `jump` 502), so `metres_per_px()` reads cap 1.0 and the
sole lands on Y = 0.0 exactly as before (readout: P1 sole -1.7e-8 and +4.9e-8 m). `FEEDBACK_ART`
installs both drawings on the 2D-match sheet. Take-off, arc and landing are untouched: the arc is
the fighter's own Y motion and the drawing is sole-anchored, so only its sharpness changed.

Pack: **90,786,652 -> 91,103,964 B** (+317,312 B, the two uncapped PNGs); the pack gate is green
(582 files, 280 paths, 0 failures). `live_match_check` **809 / 0**, native-size contract included.

### P3. Feedback's K measured against his idle — no rescale — and U put on its pack's basis

**K (no change made).** K keeps the eight pitcher drawings at their authored sizes. Measured off the
source PNGs at each drawing's own pixels-per-metre, with the idle as the reference (488 px = 1.542 m
at 316.47 px/m), figure height is crown-to-sole at the billboard's 0.22 alpha and hat height is the
run down the head's own centre column:

| combat tick | drawing | own px/m | figure px | figure m | vs idle | hat px | hat m | vs idle |
|---|---|---|---|---|---|---|---|---|
| idle | `idle_01` | 316.47 | 488 | 1.542 | — | 146 | 0.461 | — |
| 1 (startup) | `box_01_knee_lift` | 780.80 | 1204 | 1.542 | +0.0 % | 361 | 0.462 | +0.2 % |
| 3 | `box_01_knee_lift_lean100` | 780.80 | 1204 | 1.542 | +0.0 % | 361 | 0.462 | +0.2 % |
| 7 | `box_03_plant` | 780.80 | 1182 | 1.514 | -1.8 % | 354 | 0.453 | -1.7 % |
| 9 (first active) | `box_03b_precontact` | 280.80 | 433 | 1.542 | +0.0 % | — | — | — |
| 13 | `box_04_contact` | 316.47 | 487 | 1.539 | -0.2 % | 146 | 0.461 | 0.0 % |

**No body pop over 3 %**: the largest deviation anywhere is tick 7's 1.8 % of figure height (a stride
pose, shorter by construction) and 1.7 % of hat height. Tick 9 is the crouched pre-contact lunge —
its head is tucked between the shoulders, so the hat run does not resolve there; its figure height is
exactly 1.542 m. Torso width was measured too but is pose data, not scale data (tick 1 0.441 m as the
arm is raised away from the ribs, tick 7 0.560 m over the stride, tick 13 1.640 m because the
oversized slap hand joins the silhouette), so it is reported and not used as a scale test. The labelled
overlay is committed at `godot/qa/p20_k_overlay_idle_vs_k1.png` (idle over tick 1, both at
316.47 px/m, soles on one baseline, 1.542 m marker). Sole position is 0.0 m at every tick.

**U (`hand_reach`, the collar grab) — one line, one sheet.** U comes from the 2026-11-18 upload set,
whose upright drawings (`03_open-palm-slap`, `05_sky-fist`) draw a 512 px body, i.e. that sheet's own
standing density is 512 px per 1.542 m and not the legacy idle's 488. `SHEET_ZOOM[feedback][hand_reach]`
is now 512/488. Before -> after: **1.4282 m -> 1.3613 m** body (452 authored px at 316.47 -> 332.04
px/m), quad **1.6178 x 1.4346 m -> 1.5420 x 1.3673 m**, sole 0.0 m both ways. Only U: J's open slap,
L's Clarks kick, the palm shove, the lean back and the sky fist stay on the legacy basis, because
rescaling those would change J and L.

### P4. K.O. drawings measured — no rescale applied, and why

Everything below is measured on the source PNGs, converted at each drawing's own pixels-per-metre.

* **Feedback K.O.** (`move_hit_knockout.png`, 1536 x 1024, 158.24 decoded px/m — which is the
  standing 316.47 authored px/m through the 768 import cap, so the drawing IS at his standing basis).
  Head (crown to chin, lying) 135 authored px = 0.427 m, the same 135 px the idle's head measures
  (+0.0 %). Torso thickness 202 px = 0.638 m against the idle's 0.512 m, but that is a lying body seen
  across the chest and upper arm, not a change of scale.
* **L!ckshot K.O.** (`ground/03`, `ground/04`, 339 px canvases at 170.68 px/m — his ground sheet's own
  zoom, `SHEET_ZOOM` 172 px/m). Head 73 px = 0.428 m and 61 px = 0.357 m; the lying body is 316 px and
  331 px long = 1.85 m and 1.94 m.

The two L!ckshot numbers do not agree with each other's implied basis: matching the head to his idle
(≈ 0.29 m) would shrink the lying body to ~1.3 m, and matching the body to his 1.557 m standing height
would enlarge the head. **A change is only justified where the measurement is trustworthy, and this one
is not** — a head measured across a lying silhouette includes the hat brim, the dreads and the jaw at an
angle nothing else in the set is drawn at, and either fix would be "fit the drawing to a height", which
the standing-basis rule forbids. So no constant was added, no `&ko=old` was needed, and both K.O.s stay
exactly as they are until the owner rules on which invariant he wants (body length or head size). No
body is off the sand: both K.O.s read `drawn_sole_m` 0.0000.
### P5. L!ckshot's idle is now the approved arms-open stance

The owner picked `idle_candidates/11_arms-open_celebration_original.png` (1127 x 1396 upload with an
alpha-free white paper, 1,551,038 B, still exactly where it was — it was **copied**, never moved). Prep,
in `godot/assets/sprites/lickshot/idle_celebration_stance.png`:

1. **Key.** Every pixel whose smallest channel is above 236 becomes alpha 0 (hard edge, no feather), so
   the drawn outline survives at 1:1 and nothing of the paper does. The paper's own soft edge is what the
   idle's crown row is measured against below, not part of the figure.
2. **Crop.** Tight to the drawn body (alpha > 8): 701 x 1353 px.
3. **Scale — his standing basis, measured the way the pack measures it.** `headless_roster_check` defines
   a pose's body as crown-run-to-sole, and by that rule his approved `idle.png` stands **507 rows** tall
   (its alpha canvas is 512, but the top rows are sparse). The upload's body is 1352 rows, so the pose is
   reduced by **507/1352 = 0.3751** and lands at 263 x 507 with a body of exactly 507 rows — the same
   standing body his old idle and his walk frames have (walk's tallest stride measures 509). Nothing is
   fitted to a chosen height: the figure height falls where that one ratio puts it, and it lands at
   **1.5418 m** at 328.84 px/m (the old idle's 1.557 m was 507 rows counted a slightly different way; the
   rendered difference is 0.29 px, inside the 0.5 px the roster check allows). The raised arms are why the
   drawing is tall, not why the body is this size — the body is measured, the arms just add canvas.
4. **Margin.** Exactly **8 px on all four sides** of the body, so the canvas is 279 x 523 and the alpha
   bbox sits at (8,8)-(270,514).
5. **Wire.** `NATIVE.lickshot.idle = 523`, `SOLE.lickshot.idle = 517/523`, preload registered as
   `LS_IDLE_STANCE`, and the roster's `frames["idle"]` names the new file. `idle.png` stays preloaded and
   untouched: it still backs `jump` and `crouch`, which have no art of their own.
6. **Anchor.** The floor anchor is measured against the canvas centre, so the 8 px margin would lift the
   Wallabees 0.7 px; the roster's idle sprite offset moves by the 2.5 rows that cancels it exactly
   (`-281.9` -> `-279.4`). Sole back on **y 592.0**, `drawn_sole_m` **+0.00000** in the live 2D match.

Measured in the 2D match (`&qa_scale=1`): idle **1.5418 m**, 279 x 523 decoded (**583,668 B** of decoded
VRAM, no import cap — `size_limit=0`), quad 0.848 m x 1.590 m, sole 0. `&lidle` is no longer needed for
this file; the roster names it directly. The exported pck is **91,245,100 B**, up 141,136 B from the
91,103,964 the pack measured before this part, and the deploy gate reads
`PACKSMOKE Web Preview: 584 pack file(s) … 0 failure(s)`.

**The same drawing is already in the game elsewhere.** `celebration.png` — his collar-grab (U) pose and
his round-win / Hype Surge celebration — is this drawing, cropped and zoomed separately (266 x 512,
`SHEET_ZOOM.lickshot.celebration` 1.0). Normalised to a common 512 px height the two silhouettes have an
alpha IoU of 0.976 and a mean absolute pixel difference of 9.4/255, i.e. the same pose twice. **Those
states were not touched**: grab and win keep `celebration.png` with its own crop, offset and pivot, as the
brief requires. The visible consequence is that his idle now reads as his celebration, held all round.

**Hurtbox (report only, nothing changed).** `hurt_rect()` uses the roster's `stand_size` (62 x 162 world
px for him; the scene's own Area2D shape is 70 x 170) and it never looks at the drawing, so the pose
cannot change the box: the box is the box. What the pose changes is only how the body sits inside it, and
by how much the drawn figure moved — 507 rows then, 507 rows now, i.e. the standing body is unchanged in
the pack's own measurement (the alpha canvas grew 6 rows of margin, which is not body). The drawn
silhouette is not wider either: alpha bbox 263 px here against 306 for `idle.png`, and that 306 was the
mic cable trailing across the canvas, not an arm. Hit results at 160 / 190.31 / 250.94 px are identical to
the baseline (see the five suites below).

### P5b. The native-size check, and the one re-pinned hash

**New headless guard — `godot/tools/native_size_audit.gd`.** The standing-basis rule needs teeth: a drawing
with no `Match2DArt.NATIVE` entry silently falls back to the 1536 default and is drawn 3x too big (the PART
XIX regression). The tool collects every drawing a 2D-match fighter can actually draw — the roster's
`frames`, `Match2DArt.art_table()` and the K pitcher chain — reads each PNG's **authored** size straight
from its IHDR (so a 768 px import cap cannot hide the real one) and fails when an animation has no entry or
an entry names the wrong authored side. Run it from outside the project directory:
`godot --headless --path godot --script res://tools/native_size_audit.gd`. Current result:
**`NATIVESIZE OK: 52 drawing(s) checked`**, 0 missing, 0 wrong; `young_selecta` is reported as skipped
because he has no 2D-match art table at all and is drawn through the legacy path.

**`animation_feel_audit`'s combat-data guard was re-pinned, deliberately.** It hashes
`BaseFighter.gd` (unchanged, `d7a6c5f5…`) and `FighterRoster.gd`. P5 changed exactly two presentation
lines in the roster — `frames["idle"]` now names `idle_celebration_stance.png`, and the idle sprite offset
moved `-281.9` -> `-279.4` for the taller crop — so its hash is now `0a86193c…`. No move, damage, window,
hitstun, hitstop, spacing, key binding or timing value changed; the guard still fails on any further edit to
either file, which is the point of it.

## PART XXIII — Wide Night plate, jump-ready camera and jump-over movement (2026-12-06)

Branch `preview/sprite-test`. Stage B `f736b77`, Stage C `78b8dab`; both pushed fast-forward
(from the owner's `1f97f36` upload commit) and deployed to the GitHub Pages preview. **Stage D
(deterministic `&qa_seq=jump` hooks, the two-aspect capture set and the full suite report) was
NOT done** — see the handover note at the end.

### Stage B — plate and camera
* The owner's `Stage_Night_Wide.png` (1670x941, 1,903,030 B, uploaded at the repo root) is copied
  **byte-identically** to `godot/assets/stages/stage_night_wide.png`; the root file is untouched.
  Measured from the pixels: cabinet bases row **0.6854**, waterline **0.576**. `&stage=wide`
  (default, and `&shot=night_painted`) binds it; `&stage=old` restores
  `stage_night_painted_booth95.png`; `stage_night_alone.png` is untouched.
* Lens: **6.45 m** dolly, camera y **1.33 m**, fov **30**, no pitch (`CAMERA_DISTANCE`,
  `CAMERA_HEIGHT` in `Arena3D.gd`). Measured at 1280x720: soles **637 px**, crown **315.8 px**,
  figure **321.2 px = 44.6 %**; a 0.75 m jump's crown at **172.7 px**, i.e. **24.7 px** below the
  lowest top-HUD pixel (round pips, row 148) and **13 px** above the bottom key bar (row 650).
* The brief's "52–55 % at 5.2–5.6 m" and its own 24 px rule are arithmetically incompatible: a
  2.229 m apex needs 490 px of the 500 px between the HUD (148) and the key bar (650), which caps
  the standing figure at ~46 %. 44.6 % is that cap, not a preference. Reported to the owner.
* Jump lock (`JUMP_LOCK_MAX_SECONDS` 3 s): from any takeoff until every body is grounded, plus
  KO/round reset, the dolly, height, fov and punch v-offset are frozen; the clip guard may only
  widen. Verified corner-to-corner with one body at apex.

### Stage C — jump movement
* Per-fighter `jump_apex_height` **0.75 m**, `jump_air_ticks` **44** (unchanged), `jump_forward_speed`
  **220 px/s** (Feedback) / **205** (L!ckshot). `gravity` and `jump_velocity` are derived
  (`_apply_jump_arc()`: g = 8h/T² = 1562 px/s², v0 = 4h/T = 572.7 px/s). Measured 0.785 m over 47
  ticks (Euler overshoot).
* `jump_pass_height` **0.30 m**: above it a pushbox neither pushes nor is pushed. Landing overlaps
  untangle toward the far side at **260 px/s** and never leave the stage bounds.
* Facing: JUMP removed from `TURNABLE_STATES`; the turn happens once, on the landing frame.
* No new art. Rise/apex/fall keep the single `jump` drawing; the landing reuses `idle`; there is
  no takeoff/apex/landing drawing (listed, not invented). The shadow stays on the sand and shrinks.
* CPU: it never jumps (`SparringController` has no jump path), so no AI behaviour changed. The
  grounded K/J/L reach checks at 160 / 190.31 / 250.94 px are unchanged and pass.

### Checks (all run on `78b8dab`, headless, idle machine)
`live_match_check` **932 / 0 FAIL** (new `_check_jump_headroom`, `_check_jump_over`),
`sprite_stage_check` **598 / 0**, `headless_roster_check` all pass,
`facing_audit` **472 / 0**, `animation_feel_audit` **444 / 0** (hashes re-pinned for this pass),
`native_size_audit` **51 / 0**, pack smoke **566 files / 0 failures**.
Re-pinned assertions are listed in §B4 of the report and in both commit messages: the plate path
and `&stage` routing, the fist-silhouette threshold (absolute → ratio), the roster framing band
(66–74 % → 42–48 %), `sprite_stage_check.MATCH_CAM_Z` (4.10 → 6.45) and `JUMP_RISE_M`
(1.336 → 0.75), and the two combat-file hashes.

### Handover
Stage D is the outstanding work: `&qa_seq=jump` with `&qa_start=mid|corner` and `&qa_gap=<px>`,
the signed-out capture set at 1280x720 and one other aspect on the wide plate, the Web Preview
export's pack smoke (only the `Web` preset was smoked for B and C), and the public link list.

## PART XXIV — Stage 0 baseline, and the super-scale audit (2026-12-06, `preview/sprite-test`)

**The brief.** A fix pass before Step 3: L!ckshot's super scale, a non-destructive defringe,
per-drawing reaction facing, and sharpness/colour/audio diagnostics. Branch `preview/sprite-test`
from the deployed tip `77dd83d`. Every stage gets its own commit, push, deploy and signed-out
check. No hitbox, hurtbox, attack rect, damage, hitstun, hitstop, spacing, key binding, `BOX`
timing (3222 = 9/4/18, contact tick 9), L kick, jump number, camera, wide Night plate, lighting,
Character Select, Patois or tuner clamp may move; no reaction/knockdown/KO scale may move; no repo
file may be deleted or moved; no original sprite PNG may be overwritten; Stage 4 verdicts are
report-and-propose only. Two focused attempts per problem, then report the blocker. Nothing may be
called deployed until it has been loaded signed out in a real browser.

### Stage 0 — baseline (report only, nothing changed)

Tip at the start of this pass: **`77dd83d`**, deployed Pages `.pck` 92,675,104 B.

| Suite (headless, idle machine) | Result |
| --- | --- |
| `live_match_check` | **932 / 0 FAIL** |
| `sprite_stage_check` | **598 / 0** |
| `headless_roster_check` | all pass |
| `facing_audit` | **472 / 0** |
| `animation_feel_audit` | **444 / 0** |
| `native_size_audit` (before this pass) | **51 drawings / 0** |

Camera and figure, measured by `_check_jump_headroom` at 1280x720: dolly **6.450 m**, camera y
**1.330 m**, fov **30**, neutral standing figure **321.2 px = 44.6 %** of 720, soles **637.0 px**.
Corner: dolly **8.992 m**, figure **229.7 px = 31.9 %**.

Grounded reach, `K_SPACINGS` (`_check_punch_reach`) — these must be identical after every stage and
are unchanged by this pass:

| Gap | Feedback standing | L!ckshot standing | Likkle Moore standing |
| --- | --- | --- | --- |
| **160 px** (`neutral 160`) | lands, overlap 20x54 | lands, overlap 21x54 | lands, overlap 16x33 |
| **190.31 px** (`drill HIT`) | **whiffs today**, 0x0 | **whiffs today**, 0x0 | **whiffs today**, 0x0 |
| **250.94 px** (`drill MISS`) | whiffs, 0x0 | whiffs, 0x0 | whiffs, 0x0 |

Crouching ducks K at 160 px on all three. `J` (light) and `I` (upper box) land at 160 px for all
three fighters in both slots.

### Stage 1 — every drawing's scale, and why the super reads small

**1.1 The table.** `tools/anim_scale_table.gd` (new) prints, per drawing: the authored PNG size
from the IHDR, the decoded size after import, `Match2DArt.NATIVE`, the pixels-per-metre in use, the
measured alpha body (0.22 scissor) and the height it is actually drawn at. 51 drawing lines over
the two illustrated fighters on the pre-pass tables.

L!ckshot's whole 2D set, at his standing basis **328.84 px/m** (512 px = 1.557 m):

| Animation | Drawing | Authored | px/m | Body px | Drawn |
| --- | --- | --- | --- | --- | --- |
| idle | `idle_celebration_stance.png` | 279x523 | 328.84 | 507 | **1.542 m** |
| walk 01-04 | `walk/01..04.png` | 454x512 | 328.84 | 463-510 | 1.408-1.551 m |
| jump / crouch | `idle.png` | 307x512 | 328.84 | 512 | 1.557 m |
| jab | `jab.png` | 445x512 | 328.84 | 512 | 1.557 m |
| upper_box | `upper_box.png` | 438x512 | 328.84 | 512 | 1.557 m |
| high_kick (L) | `high_kick.png` | 429x512 | 328.84 | 512 | 1.557 m |
| **sonic_clap_windup (super)** | `sonic_clap_windup.png` | 457x512 | 328.84 | 510 | **1.551 m** |
| **sonic_clap_impact (super)** | `sonic_clap_impact.png` | **512x307** | 328.84 | **305** | **0.928 m** |
| celebration (Hype Surge / win) | `celebration.png` | 266x512 | 328.84 | 512 | 1.557 m |
| block / guard_entry / guard_recovery | `guard_stance.png` | 319x512 | 328.84 | 512 | 1.557 m |
| hit_recoil / hit_dizzy | `hitstun_recoil.png` / `hit_dizzy.png` | 303x512 / 390x511 | 328.84 | 512 / 511 | 1.557 / 1.554 m |
| hitstun 01-03 | `hitstun/01..03.png` | 283x411 | 259.34 | 391-403 | 1.508-1.554 m |
| skank 01-08 (taunt) | `skank/01..08.png` | 342x365 | 229.74 | 338-357 | 1.471-1.554 m |
| launched / tumble | `airborne/01..06.png` | 401x299 | 259.34 | 222-293 | 0.856-1.130 m |
| knockdown / ko | `ground/01..04.png` | 339x166 | 170.68 | 64-158 | 0.375-0.926 m |

There is **no animation named "super", "finisher", "intro" or "win"** in the 2D match. L!ckshot's
super is his signature special, `strong` (K): `sonic_clap_windup` -> `sonic_clap_impact` ->
`sonic_clap_impact` (11 / 3 / 22 ticks) plus the travelling `ProjectileWave`. His win/Hype-Surge
pose is `celebration`; the match intro is a banner, not a drawing. The only dynamically loaded
sheet is Feedback's eight-drawing K pitcher chain, and it is in the same table.

**1.2 Root cause of the shrink — and why the prescribed fix is already in force.** The
`sonic_clap_impact` drawing is authored on a **512x307** canvas: the artist drew the two-hand clap
at about **62 %** of the pack's density so the shockwave would fit beside it (`sonic_clap_windup` is
457x512 with a 510 px figure; the impact frame's figure is 305 px). `Match2DArt` measures every
drawing against the pack's standing basis, and `px_per_metre(&"lickshot", &"sonic_clap_impact")` is
**328.84**, the number the brief asks for. So the drawing is already on the pack's standing
pixels-per-metre and its 305 px figure is **0.928 m** — 60 % of his 1.542 m idle. Verified on the
deployed build, signed out, at 1280x720 (`&stage=wide&qa_anim2=k&qa_scale=1`, `window.SC_SCALE`):

* `sonic_clap_windup` figure **1.5479 m**, px/m 328.84
* `sonic_clap_impact` figure **0.9245 m**, px/m **328.84**
* idle **1.5479 m**; celebration **1.5540 m**

**329 px/m cannot make a 305 px figure taller than 0.93 m.** The two mandates in 1.2 — "put it on
the standing pixels-per-metre" and "do not fit any drawing to a target height" — are both
satisfied by the shipped state and together keep the shrink, because the shrink is in the export,
not in the scale table. Nothing was changed, so nothing was faked. The owner picks:

* **(A) Re-export at pack density.** A new, derived copy (the `07_crouch_full` / `_full` precedent)
  resampled 1.677x to **858x515**, so the body is 512 px = **1.557 m at 328.84 px/m**. Code changes:
  one `NATIVE` entry. Originals untouched. Cost: **+1.14 MB** decoded VRAM (0.63 -> 1.77 MB).
* **(B) Measured exception.** One `SHEET_ZOOM` entry of about **0.60** (≈196 px/m, the density this
  drawing was actually authored at) draws the same pixels at 1.55 m. No new file, no extra VRAM,
  but it puts the drawing off the standing basis, which the audit would then list as an exception
  with its measured value.
* **(C) Leave it** as a wide contact frame and accept 0.928 m.

**1.3 The audit now walks everything.** `native_size_audit` enumerated only the roster's `frames`
table, which is **empty for Feedback** — his animations live in `BaseFighter.tscn` — so it checked
29 animations and missed 25 he can draw, and it never looked at a drawing's density at all. It now:

* walks the scene's own `SpriteFrames` for a `uses_scene_frames` fighter, and lets `art_table` win
  where `apply_match_2d_art()` replaces a scene frame (Feedback's `crouch` 572 px and `jump` 502 px
  crisp crops are exactly that case — the 1536 px scene frames are never drawn);
* still checks every drawing's authored longest side against `Match2DArt.NATIVE`;
* **new:** fails when a drawing's pixels-per-metre is neither its pack's standing basis nor an entry
  in `PX_PER_M_EXCEPTIONS` with a measured value (0.5 px/m tolerance). The reaction and ground
  sheets go in unchanged — skank 229.74, hit-stun/airborne 259.34, ground 170.68, Feedback's
  2026-11-18 set 332.04 and his pitcher family 780.80 / 280.80 / 779.51 px/m.

**29 animations / 51 drawings -> 54 animations / 87 drawings.** A negative run (a bogus 100 px/m
exception for `feedback.idle`) fails as it must: `NATIVESIZE PX/M feedback.idle draws at 316.47
px/m, expected exception 100.00`.

### Checks after Stage 1 (`7bafed6`, headless, idle machine)

`live_match_check` **932 / 0** (a first run under load reported 2 transient fails; the idle re-run
and the baseline re-run are both 0), `sprite_stage_check` **598 / 0**,
`headless_roster_check` all pass, `facing_audit` **472 / 0**, `animation_feel_audit` **444 / 0**,
`native_size_audit` **54 / 87 / 0**. No changed assertion: the new audit only adds coverage, and no
gameplay file was edited. Deployed: Pages `.pck` **92,675,152 B** (04:06 UTC), loaded signed out.

### Handover

Stages 2, 3 and 4 of the brief are **not started** — they must follow a completed Stage 1, and
Stage 2's defringe has to know whether the super's art is re-exported (A) or stays as it is (C)
before it processes those drawings. The owner's ruling on 1.2 above unblocks them.

## PART XXV — The four-stage sprite pass: the Clap impact at full height, the white rim gone, the facing photographed, and what the canvas really is (2026-12-06, `preview/sprite-test`)

Base tip `7bafed6`; stages committed and deployed one at a time, each push checked in a real
browser signed out at 1280x720 before it was reported.

### 1B — `sonic_clap_impact` at L!ckshot's own body height (`a6475fa`)

`sonic_clap_windup` is 457x512 with a 510 px figure (1.551 m at the pack's 328.84 px/m);
`sonic_clap_impact` is 512x307 with a 305 px figure, capped so the shockwave fits. It is now drawn
at the same 1.551 m through a **measured authored-density exception**: `Match2DArt.DRAWING_FIGURE`
carries `305.0 px / 1.551 m` and the one helper `drawing_px_per_metre()` (196.65) feeds the
runtime, `native_size_audit` and `anim_scale_table`, so no second copy of the number can drift.
Sole at Y = 0 (`SOLE` 306/307), pivot and mirroring untouched, no re-import, no VRAM increase.
`native_size_audit` re-derives the target from the windup itself and FAILS if the drawing's
measured body stops matching (0.5 px), printing
`body 305 px, 196.65 px/m, 1.551 m (target frame sonic_clap_windup draws 1.551 m)`.
Magnification against the windup: **1.67x**. Signed-out proof: `window.SC_SCALE` p2
`sonic_clap_impact` reported `canvas_m 1.56117`, `figure_m 1.5459`, `drawn_sole_m -4.8e-10`
(it was 0.9336 m before). Side-by-side crops at the match camera (3x nearest):
`qa/super_scale_crop.png`, from `tools/super_scale_crops.gd`.

### 2 — The anti-aliased rim, removed in copies (`24fad70`)

The billboard's 0.22 alpha scissor draws any edge pixel above it fully opaque, so a white pixel in
the rim becomes a hard white outline. `tools/fringe_audit.gd` measures that on **all 99** drawings
either fighter can draw with integer maths over `get_data()` bytes and `get_used_rect()`: edge
pixels are alpha 0.02-0.98 within 3 px of transparency, and a fringe pixel has min channel >= 0.85
and is brighter than the 5 px opaque median. **57 drawings were dirty, 11,546 rim pixels** (worst:
Feedback's `01_double-palm-shove` 1661, `02_lean-back-groove` 1135, `06_hand-reach` 1129,
`04_clarks-kick` 1000; L!ckshot's skank/hit-stun/airborne/ground sheets 8-12 % of every edge pixel).

`tools/defringe_copies.gd` writes `<name>_df.png` beside each original (originals untouched, no
deletion, no move), decontaminating each rim pixel to the local median **body** colour instead of
bleeding the nearest opaque neighbour (the old `fix_alpha_edges()` approach left 1-18 px behind and
skipped the 242-248 alpha band). Every copy verifies **fringe 0, interior diff 0** (alpha >= 0.98
and > 3 px from transparency, so the jacket stripes, cream soles and hat band cannot move),
identical alpha, and idempotence; nothing eroded by more than 1 px. Report: `qa/defringe_report.json`,
counts: `qa/fringe_counts.json`. The four tables (`FighterRoster`, `Match2DArt` preloads,
`BaseFighter.tscn`, `MoveShowcase`) point at the copies — every changed line is a pure rename — and
the 57 superseded originals are **excluded from both export presets** (an export exclusion, not a
deletion). pck `92,675,584 -> 93,000,172 B` (+324,588, +0.35 %); `pack_smoke` OK on both presets
(Web 566 files, Web Preview 588 files, 0 failures). Signed out, `window.SC_SCALE` reports
`res://assets/sprites/lickshot/idle_celebration_stance_df.png`.

`tools/night_grade_port.gd` ports `bake_night_fighter_grade.py` to GDScript and passes the gate
(max channel diff **1/255**, 0 px over 2/255) — it exists so a defringed frame *can* be re-baked;
nothing needed re-baking, so no baked frame was touched. `tools/scissor_crops.gd` compares 0.22 /
0.35 / 0.50 at the match camera: raising it only thins the rim (303 / 622 px lost on the two test
files) while the copies remove it, so **0.22 stays**.

### 3 — The facing, photographed (`67f643e`)

`tools/reaction_facing_sheet.gd` renders `qa/reaction_facing_sheet.png`: all **21** reaction
drawings both fighters can show, each tile labelled with fighter, state, the side it was painted
toward, an arrow under the figure, the file, and an amber frame plus `?` for anything unreadable
(the label font is a built-in 3x5 bitmap because the cloud runner has no GPU). It reads the same
`AUTHORED_FACING` table the flip rule reads, so a name without a drawing is reported MISSING.
**2 UNSURE: both `tumble` drawings** — an inverted mid-air spin has no horizontal head end, so the
side cannot be read off the pose; they are flagged for the owner, and nothing about them changed.
The rest were read off their own silhouettes (hat brim and leading arm standing, head end for a
body on the sand) and agree with the table.

New hooks: `&qa_anim=hit|ko|recoil|dizzy|launch|tumble|knock` holds one reaction drawing through an
inert `BaseFighter.qa_pin_anim` (empty in every normal run, no state/health/timer touched), and
`&qa_side=left|right` parks the opponent on either side. `facing_audit` grew a K.O. entered from a
real strike from each side on both fighters — **480 / 0** (was 472).

### 4 — What the canvas actually is (report first; `b501a3c`)

`tools/stage4_report.gd` -> `qa/stage4_report.json`, 96 drawings. **No quality setting changed.**

* **Canvas/HiDPI.** Viewport 1280x720, stretch `canvas_items`, aspect `keep`, scale `fractional`,
  no window override — a **fixed 1280x720 render** that the browser scales to the canvas. Measured
  on the deployed page, signed out, with `&qa_scale=1` (`window.SC_SCALE.canvas`, the readout now
  publishes it):

  | window | canvas backing | CSS size | dpr | game viewport |
  |---|---|---|---|---|
  | 1280x720 | 1280x720 | 1279x719 | 1.00 | 1280x720 |
  | 1366x768 | 1366x768 | 1365x767 | 1.00 | 1280x720 |
  | 1920x1080 | 1920x1080 | 1919x1079 | 1.00 | 1280x720 |

  So the canvas follows the window (backing = CSS x dpr) while the game keeps rendering 1280x720:
  at 1366x768 it is upscaled 1.07x and at 1920x1080 1.5x, by the browser, with no mip chain to
  help. A HiDPI screen makes that worse in the right way — the backing store grows with dpr, but
  the render stays 1280x720, so the upscale factor grows too. An earlier 540x623 / 432x498 reading
  at dpr 1.25 was taken before the tab had been resized, which is why the readout now publishes the
  live numbers rather than a boot-time snapshot. Smallest fix (proposed, not applied): render at
  the canvas' backing size (a `viewport`-mode stretch driven by `DisplayServer.window_get_size()`
  times dpr), which costs no VRAM and removes the browser's resample.
* **Sharpness.** At dolly 6.450 m, 1 m = 207.5 screen px. Feedback idle is authored 316.47 px/m
  (**ratio 0.656**, minified 1.52:1, 6.00 MB decoded RGBA8; on a 1920x1080 window the browser then
  blows the whole 1280x720 frame up 1.5x on top of that), L!ckshot idle 328.84 (0.631, 0.56 MB),
  the Clap impact 196.65 (1.055, slightly magnified). `mipmaps/generate=false` on every sprite, so
  the minified idle is sampled with linear filtering only — this is the softness, and it is the
  browser resample above multiplied by 1.5x minification.
* **Compression.** All 96 drawings import `compress/mode=0` (lossless), `detect_3d/compress_to=1`,
  `fix_alpha_border=true`. **None is VRAM-compressed**; the detect_3d flag is the one that could
  start doing it silently, so it is recorded rather than touched.
* **Colour** (sRGB-encoded 8-bit, opaque pixels only). Pack means: Feedback sat 0.470 / lum 0.286,
  L!ckshot 0.699 / 0.329. The 45 frames over 15 % off their pack's idle split by provenance, not by
  state: Feedback's Night-graded/baked drawings (skank, block, guard entry/recovery, sparta,
  lightah, idle) read 0.35-0.43 saturation at 0.32-0.34 luminance while his raw drawings read
  0.51-0.66 at 0.24-0.27 — the bake lifts luminance about **+30 %** and drops saturation about
  **-10 %**, which is the washed-out look. Proposed (not applied): re-bake with a gamma-matched
  curve, or grade the raw frames with the ported `night_grade_port.gd`.
* **Audio.** Four streams, 6.61 MB (beat_01/02/03 mp3, click_132bpm.wav). A match plays one `Music`
  stream; the nine FX cues were already resolved by `SoundClashAudio.prewarm_streams()` at boot.
  The gap was the beat: it started one frame **before** the LOADING overlay, so its first mix landed
  on the frame the loader appeared in (the ~120 ms first-play entry). It now starts inside
  `run_warmup()` at -80 dB and is restored after two mixes — silent, behind the overlay, after the
  click that satisfies the browser autoplay rule. The cloud VM has no GPU and no audio device, so
  what it can show about this is the code path and the absence of a first-play entry; the frame
  numbers have to come from the owner's Chromebook.
* **Warm pass** already covers the look/phase loop, the three backdrops, the effect meshes, the 2D
  sheets and the strike FX; the material variants (alpha scissor, billboard flag, tuner ghost, HUD)
  compile inside that pass, and it stays throttled as it was.

### Suites at the end of the pass

`live_match_check` **932 / 0**, `sprite_stage_check` **598 / 0**, `headless_roster_check` all pass,
`facing_audit` **480 / 0**, `animation_feel_audit` **444 / 0**, `native_size_audit` **54 / 87 / 0**,
`qa_anim_hold_check` **15 / 0**, pack smoke **0 failures on both presets**. Grounded K/J/L identical
to the Stage 0 baseline. No hitbox, hurtbox, attack rect, damage, hitstun, hitstop, spacing, key
binding, BOX tick, jump number, camera, plate, lighting, Patois, tuner clamp or reaction scale moved;
the only gameplay-file edits are `qa_pin_anim` (inert) and the re-pinned hashes, which say so.

---

## PART XXVI — Feedback's jump-in, wake-up cross-up and standing jump-over (2026-12-06)

Measured on `preview/sprite-test` at **9d5c31b** (deployed, loaded signed out in a browser:
`canvas_items/keep`, viewport 1280×720, P1 `feedback/night_grade/idle_01.png`,
P2 `lickshot/idle_celebration_stance_df.png`, a real match running). Every number below was then
re-measured on the same code in headless Godot 4.5 with `tools/crossup_matrix.gd`, which boots the
real `TestArena.tscn` and drives the shipped FSM. The 3D yard cannot be rasterised on this VM (no
GPU), so the only frames in this pass are browser screenshots of the deployed build.

### Part 0 — the live baseline

| Jump number | Value | Where |
| --- | --- | --- |
| Apex rise (roster) | 0.75 m | `BaseFighter.jump_apex_height`, via `FighterRoster` |
| Apex rise (measured) | **0.786 m = 110.0 px**, at air tick 21 | discrete overshoot of ~0.036 m, unchanged since PART XXIII |
| Airtime (roster / measured) | 44 / **46 ticks** | takeoff tick 1, landing tick 46 |
| Takeoff speed / gravity | −572.7 px/s / 1562 px/s² | derived by `_apply_jump_arc()`: `v0 = 4h/T`, `g = 8h/T²` |
| Forward / back speed | **±220 px/s**, travel **±172.4 px** | velocity sampled at exactly ±220 on ticks 1-42; signed travel equal in both directions |
| Landing recovery | **0 ticks** | `_tick_jump()` changes to IDLE on the landing tick, so the next tick is actionable |
| Airborne pass-through | **on above 0.30 m sole height** | `jump_pass_height` (BaseFighter.gd:85) read by `TestArena._above_pass_height()` (TestArena.gd:1123) |

Nothing in this pass changed a jump number. The Stage B/C changes present are: the three-number arc
(`jump_apex_height` / `jump_air_ticks` / `jump_forward_speed`), 0.30 m pushbox pass-through,
facing locked for the whole arc and updated once on landing (`BaseFighter.gd:1011-1019`), the
64 px landing resolve at 260 px/s (`TestArena.LANDING_RESOLVE_SPEED`), and the jump-lock camera.

**Collision and facing.** Both fighters' simulation boxes are the roster's `stand_size`:
Feedback **60×160 px = 0.429×1.143 m**, L!ckshot **62×162 px (0.443×1.157 m)**; `hurt_rect()`
returns exactly that rectangle (`BaseFighter.gd`), and the scene's 70×170 `Hurtbox` shape is not
read by the simulation. There is no physical fighter-vs-fighter collider: the `Body` shape is layer
2 / mask 1, so fighters never collide with each other and the "pushbox" is `TestArena`'s
separation step (`BODY_GAP` 64 px, TestArena.gd:424) — it splits any overlap evenly, gives the free
body the remainder when one is pinned to a speaker stack, and switches off entirely while either
sole is above 0.30 m. Landing inside the 64 px gap is untangled toward the far side at 260 px/s,
never as a teleport.

Facing updates in every grounded neutral state (`TURNABLE_STATES`, BaseFighter.gd:409) *before*
the state tick; it is **locked** for the whole arc (`State.JUMP` is not turnable) and updated once
on the landing tick; a struck fighter also turns to its attacker inside `receive_strike()` so every
reaction drawing points at the opponent.

**Camera and HUD at 1280×720.** Dolly **6.450 m**, fov **30°**, camera Y **1.33 m**, **208.3 screen
px/m** at the fighter plane, foot line row **637**, standing crown row **315.8**, figure **321.2
px**; the jump lock holds the lens for the whole arc. Against the screenshot estimates: round-clock
box x560 y14 160×66 → bottom **80** (estimate 77); AI panel x464 y66 352×50 → bottom **116**
(113); round pips centred on row 140, band **132-148** (145-150 is the pips' lower half); meters
y 52-96; bottom key bar top **650**. All four agree within 3 px.

**Guard and hit side.** `BaseFighter.gd:1682`:
`var blocked := _snap_guarding and signf(attacker.global_position.x - global_position.x) == float(facing)`.
That is *S held* **plus** the attacker being on the facing side, read from the pre-resolution
snapshot on the impact tick — it uses **relative position compared against facing**, not facing
alone. Because a grounded fighter re-faces every tick before the strike resolves, a cross-up cannot
turn this guard off while the defender is in a turnable state; it can only beat a *locked* facing
(hitstun, an attack, a jump). On top of it sits the Record Static Parry: a guard tapped on the beat
negates a strike inside `PARRY_WINDOW_TICKS` (10).

**Wake-up.** Knockdown holds **36 ticks** (`KNOCKDOWN_FALL_TICKS`) with **full invulnerability** —
`receive_strike()` ignores every hit while `State.KNOCKDOWN` — then stands with the normal
`stand_size` box and no invulnerability. Reproducible force: `change_state(State.KNOCKDOWN)`, the
same legal transition a knockdown strike makes. `&qa_seq=1` exists and runs a fixed nine-step
capture sequence (`MatchQaSequence`); **`qa_start` and `qa_gap` do not exist** in this build — the
matrix tool stages positions itself.

**Setup used for every trial.** Real `TestArena.tscn`, round controller disabled, sparring AI
paused, `use_local_input` off on both fighters, L!ckshot parked with a blank command (guard held in
the guard arm only), Feedback driven through the real takeoff (`command.jump` + `move_x`).

### Part 1 — the preview air mic swing

The live build has **no air attack**: `LEGAL[State.JUMP]` reaches only IDLE / HITSTUN / KNOCKDOWN /
KO / GRABBED. The hook is therefore additive and URL-gated:

* `&airswing=1` arms it (exact value only). `&aw_start=<tick>` (default 8), `&aw_active=<ticks>`
  (default 4), `&aw_rect=w,h,x,y` (default `96,46,34,-118`, size then offset from the feet origin).
  Off is the shipped build: no node, no armed volume, no per-tick work.
* Reuses Feedback's shipped `10_fire_airborne` jump drawing — no new art.
* The box is anchored to the **torso**: a rectangle offset forward/up from the feet origin, mirrored
  by the **facing latched when the swing opens**. It is not attached to the drawn mic hand.
* One swing per airtime, one hit per swing (`_aw_hit`). Damage/hitstun are **TEMP values copied from
  J (8 / 14 ticks)**; knockback is zero so the swing never moves the defender and the crossing
  geometry stays readable. The strike resolves through the ordinary `_pending_strikes` path, so
  guard, parry, hitstop (4 ticks via the `jab` id), reactions and the one-hit registry are
  unchanged.
* `MatchRectOverlay` draws it as a fifth, green rectangle whenever `&airswing=1` is on;
  `MatchAirSwing` publishes `window.SC_AW` (per-tick rows + summary) for a signed-out capture.

**Swing box, measured before and after a side switch.** A torso-anchored box at −118 px rides the
body's own lift: with the swing opening at air tick 26 (the apex) the box sits at world rows
354-400 while a standing L!ckshot's hurt box tops out at 438 — it passes **11 px over his head**
(the trace at ticks 26-28 shows the box live with 0 px of overlap on an IDLE defender). It only
re-enters his box below about **0.58 m** of sole height, i.e. air tick 33. Every scenario below
therefore swings at tick 34, which is still the descent. After a **deep** side switch the locked box
points away from him and the swing whiffs (`crossed_whiff` at 80 px); after a **shallow** one his
62 px body is still inside the box and the far-side blow lands (`far_side_hit` at 120 px). That is
the swing-box issue the brief asked to look for: with the facing locked, the box does not follow the
side switch, so a deep cross-up cannot be converted into a mic hit.

### Part 2 — the matrix (108 trials: 3 scenarios × 2 sides × 3 placements × 6 gaps)

Both sides and every placement produce the same result line, so one line per scenario:

| Start gap | 80 | 120 | 160 | 200 | 260 | 320 |
| --- | --- | --- | --- | --- | --- | --- |
| **A. Front jump-in** | crossed_whiff | far_side_hit | **front_hit** | **front_hit** | whiff | whiff |
| **B. Wake-up cross-up** | crossed_whiff | far_side_hit | front_hit | front_hit | whiff | whiff |
| **C. Standing jump-over** | crossed_whiff | far_side_hit | front_hit | front_hit | pushbox_block | pushbox_block |

Per-scenario readings:

* **A. Front jump-in.** Connects only at **160-200 px**, landing on the same side with the box
  still pointing at L!ckshot. Below that the arc crosses (120 px: a far-side hit; 80 px: a deep
  crossing that the locked box cannot reach). Above it the arc lands short: at 260 px the swing's
  far edge is 717 and his hurt box starts at 739. Hitstun left when Feedback becomes actionable:
  **3 ticks at 160 px, 0 at 200 px** (`hitstun_left_at_actionable`), so J's 4-tick startup does not
  beat the recovery — the front jump-in is **not** a true combo.
* **B. Wake-up cross-up.** With the knockdown forced on the same tick the arc starts, L!ckshot
  rises at air tick ~33 and the swing opens at 34. 120 px gives the **far-side hit** (the blow that
  lands from the side he is not facing), 160/200 give a front hit and a deep 80 px crossing whiffs.
  The max recorded `min_gap_px` mid-air is 13 px, i.e. the bodies do almost stack during the cross.
* **C. Standing jump-over.** The side switch is a **close-range option only**: it crosses at
  **80 and 120 px** (172.4 px of travel, minus the 3-4 ticks the pushbox holds while the sole is
  below 0.30 m) and cannot cross 160 px or more, where the arc ends in `pushbox_block` at the 64 px
  gap. The extra `far_side_hit`/`front_hit` entries are the swing, not the jump: p1 stops short and
  the box still reaches.

Timing recorded for every trial: takeoff tick 1, apex tick 21 at 0.786 m, side switch (when it
happens) at ticks 16-24, first swing/defender overlap, hit tick, landing tick 46, first actionable
tick 46 (recovery 0). Facing is unchanged in the air in all 108 trials, and the lander ends facing
the opponent everywhere it crossed. Wall placements never produced a framing or wall failure: the
narrowest rest gap was the 64 px spacing, and a corner cross gives the free body the remainder.

**The cross-up guard replay** (identical setup, guard applied long before the first possible impact
tick, gap 120 px):

| Arm | Result |
| --- | --- |
| no guard held | **hit** (`far_side_hit`) |
| S held | **parried** — the guard started on the beat as he stood, so the 10-tick parry window swallowed the blow |
| S held, beat service detached | **blocked** (chip damage only) |

So the cross-up does **not** beat the guard: the two inputs are "no S" (hit) and "S held with the
attacker on the facing side" (block/parry). The direction test cannot fail while he is grounded
because he re-faces before resolution. Two side effects worth knowing: a held guard can
auto-parry a wake-up blow, and this build's guard reads facing rather than a fixed side, so a
cross-up only defeats a guard while the defender's facing is locked (hitstun, an attack, a jump).

### Part 3 — variants, one variable at a time (all default OFF, all restored after)

1. **Pass-through off** (`jump_pass_height` 9.9 m — no body is ever that high): **no crossing at
   any gap**; the pushbox holds p1 at the 64 px gap in all four trials, while the swing still
   reaches at 160/200. This is the single rule that makes the jump-over possible at all.
2. **Forward speed alone** at gaps 160/200/260: 240, 245, 250 and 255 px/s still do not cross 160;
   **260 px/s crosses 160** (far-side hit, rest gap 94) and 200; 300 crosses 200 as well; 260 px of
   gap is not crossed even at 340.
3. **Clearance alone** (+0.10 m steps at gap 160): apex 0.888 m and 0.993 m both still end in
   `pushbox_block` — clearance is not the limiter, travel is.

**Smallest recommended change:** `jump_forward_speed` **220 → 260 px/s** (+18 %), one roster
number, no hitbox, box, timing or art change. Evidence: at 160 px it turns `pushbox_block` into a
crossing (rest gap 94 px, side switch, lander facing the opponent, no wall or framing failure); it
leaves the front jump-in band (160-200 px) and the 0.75 m arc untouched. Assumption: the landing
gap it leaves (94 px) is acceptable spacing for the next exchange — that is an owner feel call, not
something this pass can measure. Note the swing box would still point away after such a crossing, so
the mic hit needs the box to re-aim (or the swing to be timed before the crossing) — reported, not
changed.

**Camera follow** was not triggered and not implemented: at the neutral dolly the highest crown of a
full arc draws at row **165.5**, 17.5 px below the top HUD's lowest pixel (148), the soles never
leave row 637, and no HUD rectangle is crossed. No working jump in the matrix clipped a fighter.

### Files, checks, and what is not verified

New: `scripts/MatchAirSwing.gd` (trace + `window.SC_AW`), `tools/crossup_matrix.gd` (baseline,
matrix, guard replay, variants, `qa/crossup_matrix.json` 469 KB). Edited:
`BaseFighter.gd` (the inert hook block, `_tick_jump()` call, two reset lines),
`TestArena.gd` (`&airswing`/`&aw_*`/`&jumpfwd`/`&jumpapex` parsing, `start_air_swing()`,
`_apply_jump_test_overrides()`, rectangles on with `&airswing=1`), `MatchRectOverlay.gd` (fifth,
green quad), `tools/animation_feel_audit.gd` (BaseFighter hash re-pinned, `d4eedab7…`, with the
diff named in place). No repo file was moved or deleted, no PNG touched, no hitbox, hurtbox, attack
rect, damage, hitstun, hitstop, spacing, key binding, BOX tick, jump number, camera, plate,
lighting, Patois, HUD layout or tuner clamp changed.

Suites at this tree: `live_match_check` **932 / 0**, `sprite_stage_check` **598 / 0**,
`headless_roster_check` all pass, `facing_audit` **480 / 0**, `animation_feel_audit` **444 / 0**
(re-pinned hash), `native_size_audit` **54 / 87 / 0**, `qa_anim_hold_check` **15 / 0**, pack smoke
**0 failures** on both presets (Web 568 files, Web Preview 590; pck 75,059,636 B / 93,010,248 B).
Grounded K/J/L parity holds: J lands at 160 px, K is measured at 190.31 (whiffs, as before) and
250.94 (whiffs), unchanged from the Stage 0 baseline.

Not verified: the 3D yard's rendered pixels in headless (no GPU — the JSON rows and camera
projections are real, the images are not); a second human-driven capture of a deep cross-up; and
the owner's feel call on the recommended 260 px/s and on the 94 px landing gap.

### Verified signed out on `817b8b5`

Loaded `https://geefense.github.io/Sound-Clash-Brawl-Preview/?v=817b8b5&airswing=1&aw_start=34&aw_active=600&qa_rects=1&qa_scale=1`
in a fresh browser (service worker unregistered, caches cleared), started the match from the title
screen and character select with the keyboard alone, walked into range and jumped forward. The
deployed build published `window.SC_AW`: **48 rows**, takeoff side −1, **one swing**, the swing
landing on **air tick 36**, landing tick 47, and the 96×46 box at +34/−118 px from the feet drawn
green in the QA overlay; `window.SC_SCALE` reported `canvas_items/keep 1280x720`. `&aw_active` is
clamped to 1-30 ticks (`&aw_active=600` was used only to hold the box past the landing for the
capture). `qa/airswing_deployed_817b8b5.png` is that frame. The deployed pck is **93,010,248 B**
(last-modified 11:53:27Z), byte-identical in size to the local Web Preview export. Reachability:
`7bafed6`, `720abab`, `9d5c31b` and `817b8b5` all resolve on `preview/sprite-test`.

## PART XXVII — Night Stage Wide restored, the invisible corners, and the jump-over reproduced (2026-12-06)

Branch `preview/sprite-test`. Commit `903bcf6` (stage pin, boundary and jump-over tooling) and
`77f39e4` (capture-only slow clock) on top of `5af7749`. Code and evidence below describe those
two commits; the deployed build verified signed out is named in the handoff at the end.

### 1. The approved stage is the only stage

The artwork the owner uploaded (`Stage_Night_Wide.png` at the repository root — the wide moonlit
beach with the two Jamaican stacks, the DJ rack set back on the shoreline, record crates and
cables, and moonlight on the water) was already copied verbatim to
**`godot/assets/stages/stage_night_wide.png`** (1670×941) and was already the default *plate*
(`Arena3D.night_plate_wide = true`, `NIGHT_WIDE_PATH`). What it was NOT was the default *stage*:
the plain link still opened on the afternoon beach and rotated afternoon → sunset → night across
the three rounds, and `N` cycled the time of day. This pass closes that gap:

- `TestArena.should_lock_night_painted()` now returns **true for every URL**, so the plain link,
  `&shot=night_painted`, `&stage=wide`, `&stage=old` and every near miss all resolve to the
  painted Night. `should_use_wide_plate()` returns true for every URL: **`stage_night_wide.png`
  is the only plate bound**. `Arena3D.night_plate_path()` returns the wide path unconditionally
  and `set_night_plate_wide(false)` is refused. `stage_night_painted_booth95.png` and
  `stage_night_alone.png` stay on disk, untouched and unused by the preview.
- `RoundController` no longer rotates the lighting: `_begin_round()` always asks for the Night
  phase (2) with no cross-fade, and `ROUND_BANNERS` now reads NIGHT CLASH / NIGHT CLASH /
  LATE-NIGHT CLASH, so a banner can never announce a sunset the stage does not show.
- **The stage-switch control is gone**: `N` (`cycle_time_of_day`) is removed from the match's
  input handler and from the HUD key bar (now 16 chips). The API stays for the audits and still
  coerces to the Night.
- The midday beach (`stage_afternoon.jpg`) and sunset (`stage_sunset.jpg`) backdrops remain in
  `Arena3D.PHASES` because the lighting rigs are real and still audited, but nothing in the
  preview reaches them.
- `headless_roster_check` releases the pin (`_night_painted = false`) before it measures the
  afternoon/sunset rigs, because it audits the RIGS, not the shipped stage.

### 2. The invisible corners, measured

`&qa_lim=1` builds `MatchBoundsOverlay`: two unshaded planes standing exactly on
`BaseFighter.STAGE_LEFT` (70 px) and `STAGE_RIGHT` (1210 px), magenta left / amber right, 3 m
tall, plus `window.SC_LIM` (both limits in px and m, the camera clamp, the live camera X, both
fighters' X and sole heights, the gap, and pinned flags).

What actually stops him is **not a clamp in the movement code**: `TestArena.tscn` has two
40×720 `StaticBody2D` walls (`WallLeft` at x 20, `WallRight` at x 1260). A 60 px-wide fighter
(half-width 30) therefore rests with its centre on **70.0 / 1210.0**, which is exactly
`STAGE_LEFT` / `STAGE_RIGHT`:

| walk | stop x | stop x (m) | tick | state | camera x |
| --- | --- | --- | --- | --- | --- |
| right | 1210.0 | +4.071 | 159 | WALK, velocity 0 | +0.003 m (free) |
| left | 70.0 | −4.071 | 159 | WALK, velocity 0 | −1.250 m (free) |

**The camera has its own limit, and the playable bodies can never reach it.** `Arena3D`'s clamp
is ±4.071 m, but the furthest pair *midpoint* is ±3.84 m (both bodies at one wall, 64 px apart:
1146 / 1210), so the camera tops out at ±3.82 m — 33 px short of its own clamp. In the live
captures the camera sits at +0.003 m and −1.250 m: it is framed by the fighters, never by the
stage edge.

The pushbox is the other corner: with L!ckshot parked mid-stage, walking right stopped Feedback
at **1122** after pushing him to **1186** — the pair limit is 64 px behind him, not the wall.

### 3. The jump-over reproduced (air swing off, no attack input)

`tools/jumpover_matrix.gd` plays the owner's three situations — parked mid-stage, backing away,
pinned on the limit — both directions, at the shipped **220 px/s** and the Part 3 **260 px/s**
variant. Per-tick traces in `qa/jumpover_matrix.json`.

| case (both directions agree) | 120 | 160 | 200 | 260 |
| --- | --- | --- | --- | --- |
| parked, 220 | crossed | pushbox block | pushbox block | pushbox block |
| backing, 220 | block | block | block | block |
| pinned, 220 | crossed | blocked | blocked | blocked |
| parked, 260 | crossed | crossed | block | block |
| pinned, 260 | crossed | crossed | blocked | blocked |

Measured at gap 160, shipped speed: takeoff x 560 / 720; **airborne pass-through ends on tick 40**
(first descent tick with the sole back at 0.30 m) with Feedback at **683** — 37 px short of
L!ckshot — so the 64 px separation re-engages and he lands at 692, still on his own side. In live
browser play from a 170 px gap the same thing happens in one frame: airborne he closes to gap 56,
then on re-entry the pair is shoved to exactly 64 px and both slide right together, still
un-crossed.

`L!ckshot`'s retreat is **449 px in 135 ticks (2.25 s)** from mid-stage to the limit (760 → 1209).
During the 46-tick (0.77 s) arc he gains ~160 px, which is the whole story: the jump's forward
travel is 172 px, so a retreating L!ckshot keeps the gap open and the pass-through window closes
before Feedback arrives. **What makes mid-stage crossings harder is his retreat, not the stage
position** — at any fixed start gap the result is identical mid-stage and at the wall.

Captures (`godot/qa/p27/`): `night_stage_wide_plain.png` (the plain link, signed out),
`bounds_left_end.png` / `bounds_right_end.png` (both limits with the HUD),
`jumpover_pass_1..8.jpg` (gap 120: crossed — frame 3 is directly over L!ckshot, gap 1 px, sole
0.63 m; lands at gap 105 on the far side) and `jumpover_blocked_1..8.jpg` (gap 170: blocked —
re-entry at 0.28 m shoves the pair to 64 px and he never crosses). The strips were photographed
with `&qa_slow=0.15`, which slows only the wall clock (the cloud browser draws ~1 frame per
1.4 s); ticks, timers and the arc are unchanged.

### 4. Checks

`live_match_check` **933/0**, `sprite_stage_check` **598/0**, `headless_roster_check` all pass,
`facing_audit` **480/0**, `animation_feel_audit` **444/0**, `native_size_audit` **54/87/0**,
`qa_anim_hold_check` **15/0**. Pack smokes: 0 failures — Web 570 files / 75,063,976 B,
Web Preview 592 files / 93,014,588 B. Grounded K/J/L, the 3222 BOX table, key bindings, damage,
hitstun, hitstop and the camera defaults are untouched.

## PART XXVIII — the playtest that looks stationary (2026-12-06)

**Owner report.** On Night Stage Wide (`9ee0e08`), holding forward into L!ckshot and jumping at him
with air swing off: both fighters look pinned in place, L!ckshot looks like he walks on the spot,
the backdrop never moves, and the `&qa_lim` marker creeps toward his back — then he can be jumped.
Both walls do it, and the plain link "feels tighter" for crossing and getting back across.

**Answer: three different things are moving, and the picture shows only one of them.**

- **Both bodies move in world space** — about 1 m/s, continuously, from the first grounded forward
  step until L!ckshot's centre reaches the wall.
- **The Camera3D moves with them** (`Arena3D._update_camera`: pair midpoint, `CAMERA_FOLLOW` 7.0,
  clamped to ±4.07 m), which is why their screen X barely changes.
- **The painted Night plate never moves.** `_place_night_painted_plate()` re-seats the plate on the
  lens every presented frame (`camera.position + forward * depth`), so the whole background is glued
  to the frame and cannot parallax.
- **The marker quad is the only world-fixed object in view** (`STAGE_RIGHT` 1210 / `STAGE_LEFT` 70),
  so the camera pan is the only motion visible on it. The 2D `Camera2D` (clamped 571–709, zoom
  1.035–1.125) drives only the hidden 2D layer and moves 77 px; it has nothing to do with the look.

**Measured, one run per wall, browser at `time_scale` 1.0, 6 jumps each.** Rows:
`qa/p28/rows_right.json`, `rows_left.json`; the same runs replayed headlessly to
`qa/staging_replay.json` and matched tick for tick.

| right wall, ticks 160–335 (2.92 s) | world | screen |
| --- | --- | --- |
| Feedback (airborne 98 % of ticks) | +524 px (180 px/s) | −17 px |
| L!ckshot (WALK 78 % of ticks) | +514 px (176 px/s) | −32 px |
| Camera3D | +536 px (3.83 m) | — |
| Painted plate | 0 | 0 |
| Marker | 0 (fixed at 1210) | −797 px |

Left wall mirrored: Feedback −547 world / −26 screen, L!ckshot −514 world / +23 screen, camera
−530 px, marker +788 px. In the same window L!ckshot **requested** +471 px and **got** +513 px:
his walk is real, and the push adds the rest — which is why his legs never match the ground.

**Per-jump, right wall** (raw forward input at takeoff, Feedback velocity as the FSM set it / last
airborne tick / first contact tick, both bodies' world and screen X, L!ckshot's requested vs actual
movement, camera X, marker screen X):

| jump | ticks | in | Feedback world | screen | vx takeoff / air / contact | L!ckshot world | screen | req / act (px) | gap min | camera (m) | marker |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 107–153 | +1.0 | 427→596 | 324→568 | 220 / 220 / 220 | 853→696 | 957→716 | −161 / −161 | 100 | 0.00→0.03 | 1488→1481 |
| 2 | 154–200 | +1.0 | 600→738 | 573→626 | 220 / 0 / **−853** | 696→802 | 716→722 | +79 / +106 | 28 | 0.03→0.76 | 1481→1329 |
| 3 | 201–247 | +1.0 | 741→892 | 632→637 | 220 / 205 / 212 | 805→956 | 727→733 | +137 / +154 | 31 | 0.76→1.81 | 1329→1110 |
| 4 | 248–294 | +1.0 | 896→1048 | 643→629 | 220 / 205 / 212 | 960→1112 | 738→724 | +140 / +156 | 45 | 1.81→2.97 | 1110→870 |
| 5 | 295–341 | +1.0 | 1052→1145 | 634→585 | 220 / −40 / 212 | 1116→1209 | 729→680 | +140 / +97 | 15 | 2.97→3.87 | 870→682 |
| 6 | 342–388 | +1.0 | 1146→1210 | 586→667 | 220 / 0 / 40 | **1210→1137** | 682→558 | +120 / **−72** | 1 | 3.87→3.94 | 682→667 |

Jump 6 is the crossing. The left wall reproduces every row mirrored (`left` rows in the same file):
jump 6 runs 131→70 with L!ckshot shoved 70→154 against his −120 px request.

**Why the crossing only works once he is pinned.** Jumps 2–5 fail the same way: L!ckshot retreats
while Feedback is above the 0.30 m pass height, so Feedback lands on him (gap min 28–45 px) and the
push separation throws him back out in one tick — jump 2 measures −853 px/s at contact — leaving him
on his own side again. At the wall (jump 6) L!ckshot cannot retreat: Feedback lands at 1210 with a
0.66 px gap and `_resolve_landing_overlap()` hands the far side to the lander; the wall pins the
lander, so L!ckshot yields instead, at `LANDING_RESOLVE_SPEED` (1210 → 1137 over the arc). That is
the "jump past" the owner sees, and it is why the marker has to reach his back first.

**Marker vs the wall, in screen X** (right wall, at the wall tick): marker (world 1210) **678.2**,
the 40 px StaticBody2D's inner face (1240) **722.9**, the wall body's centre (1260) **752.6**, and
L!ckshot's own centre **678.2** — the marker sits exactly on his projected X when he is pinned. The
44.7 px between marker and wall face is the fighter's half-width (30 px) plus the wall's half-width
(20 px): the marker is the **centre stop**, not the wall face, which is correct and is exactly what
makes it look like it touches his back.

**What the links actually load** (`window.SC_BOOT`, read in a signed-out browser on both URLs):
Feedback vs L!ckshot, `jump_forward_speed` **220**, apex 0.75 m, 44 ticks, takeoff −572.7 px/s,
walk 220, AI **Counter-Puncher / normal**, plate `stage_night_wide.png`, air swing **off**. The plain
link and `&qa_lim=1` differ only in `qa_lim`. There is no 260 px/s build — 260 was only the
`&jumpfwd=` trial override. Any difference in feel between the two URLs is the marker being there
as a reference, not a different rule.

**Hooks added (inert without their parameter).** `&qa_trace=1` writes one row per tick to
`window.SC_ROWS` (states, raw input, intent and actual velocity, world and projected screen X,
L!ckshot's requested vs actual movement, camera, and wall/face/limit with their projections) plus
`SC_JUMPS` and `SC_INFO`. `&qa_auto=right|left` replays the same held-forward + jump actions through
the same InputMap actions the keyboard drives; `&qa_wait=1` holds it until the page sets
`window.SC_GO = 1`. `window.SC_BOOT` publishes what the URL loaded, once, read-only.
`tools/staging_replay.gd` runs both runs headlessly and writes `qa/staging_replay.json`.

**Limits of this evidence.** The strips are ten frames per side — one per rendered frame of a
~1.5 fps cloud browser — so each jump arc is sampled about once. The tick rows are the timing
record, not the pictures. No gameplay value was changed: walk 220, jump 220 / 0.75 m / 44 ticks,
`jump_pass_height` 0.30 m, `BODY_GAP` 64, `LANDING_RESOLVE_SPEED` 260, the camera clamps and the
wide-plate pin are all as shipped, and nothing was retuned from this measurement.

**Build.** `60da951` on `preview/sprite-test` (the QA hooks above `9ee0e08`; no gameplay change).
Both links loaded signed out in the cloud browser, `SC_BOOT` read from each, and both runs recorded
and photographed. Evidence in `qa/p28/`: `right_00..09.jpg`, `left_00..09.jpg`, `strip_right.png`,
`strip_left.png`, `rows_right.json`, `rows_left.json`.

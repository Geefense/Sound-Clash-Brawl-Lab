# Bun Fi Bun • V33 Godot review

Extract the entire folder. Open game/project.godot in Godot 4 and run the main scene. It alternates the hit and miss automatically. Use 1 for direct hit, 2 for out of range, Space to pause, arrow keys for single frames and M to mirror the complete presentation.

## Scope

The flame is rendered at runtime on a camera-facing MeshInstance3D. V33's spatial shader uses the original fused and free-jet textures. The surrounding scene, character poses, lighting and cable are baked into frame-indexed JPEG streams from the approved renderer with the flame passes removed. This is a review tool, not a gameplay patch. Decoding plates from disk every tick is for desktop review only. Do not put this whole project or its binary plates in the production Web export.

## Live integration boundary

Only jet.gd, flame.gdshader, ink.png and fused.png under game/bun33 are candidate runtime files. Copy together into a preview-only directory. Add a jet.gd instance as a child of the 3D arena, then call present each visual tick after camera and billboard updates. Pass a zero-based attack tick, the locked clean-hit outcome, whether Feedback faces left, the world position of the lighter nozzle, the current camera basis and world units per reference pixel. Call present with -1 on cancellation or reset. Use an independent per-drawing nozzle marker. Preserve animation offsets, sole, UV facing and combat data.

Use the game simulation to supply the outcome at tick 41. The ignition uses ticks 39–40. The fused illustration includes L!ckshot, so hide his billboard only for that clean hit at ticks 41–70 and restore it on tick 71 or interruption. It is specific to this opponent and spacing. Other characters or distances require a matching illustration or separate anchors before enabling. The free jet runs on ticks 41–75. No hit, block, evasion, resource cost or balance rules are implemented. The demo mirror is a geometric check only. Verify both authored facings, live camera movement, range and the single-threaded WebGL2 export before integrating.

## Verification and rebuild

Godot 4.8 headless loaded the scene and checked 744 tick states including both directions. Run godot --headless --import then godot --headless --script check.gd from game. No GPU screenshot comparison, Godot 4.5.2 or browser benchmark is implied. The V33 master remains the visual authority.

To regenerate the review media, place the original extracted V33 folder alongside V33Port, then run python3 V33Port/prepare.py with the dependencies listed in the V33 README. The generator uses the trusted local V33 renderer and omits shader modes 16 and 32. It overwrites the review media only. The original archive SHA-256 is 9ca798c7b7053c5c2e361563f2cb6025d7d0672d95fe62cdcd395a790dbcb9fd.

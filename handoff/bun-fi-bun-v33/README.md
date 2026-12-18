# Champion Sound Clash • Bun Fi Bun V33

Freebuff handoff for Feedback versus L!ckshot. The checkpoint contains the approved direct hit and the out-of-range study. Its parent is the earlier Punt V12 handoff. Never merge the checkpoint into the integration checkout.

## Restore without switching branches

Run from the existing game repository with origin pointing to Geefense/Sound-Clash-Brawl-Lab. Keep the extracted files outside the working tree.

    git fetch origin refs/heads/checkpoint/bun-fi-bun-v33
    work=$(mktemp -d)
    git archive FETCH_HEAD handoff/bun-fi-bun-v33 | tar -xf - -C "$work"
    cd "$work/handoff/bun-fi-bun-v33"
    bash restore.sh

The script verifies and extracts the nine numbered parts, checks the MP4 against the original master and places both flame textures beside the Godot shader and script. Read V33/README.md and V33Port/README.md. No browser uploads or rendering tools are required for this step. Dependencies are Bash, GNU coreutils and unzip.

## Optional desktop review

Run `bash restore.sh preview` to regenerate the bulky review-only media from the verified archive. This uses Python 3, Pillow, Node, FFmpeg, EGL and GLES as described in V33/README.md. Exact generated media checksums can vary with toolchain. Open V33Port/game/project.godot. The review scene combines baked actors and stage with a live spatial shader. The demo is not a production attack implementation.

## Integration task

Protect local work first. Use a default-off preview in the current Godot checkout. Preserve authored facings, scale, sole rows, attack timing, microphones and cables. Use V33Port/game/bun33/jet.gd and flame.gdshader with fused.png and ink.png. Keep the review media outside the game. Match the nozzle to the live drawing. Test both facings, hit and miss, range boundaries, repeated use, interruption and visibility restoration. Do not stretch the silhouette to chase the target. Report gaps in live pose support, lighting, collision and Godot 4.5.2 WebGL2 performance. Do not publish, deploy, change balance or overwrite existing work.

#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-assets}" in assets|preview) ;; *) echo "Use bash restore.sh [assets|preview]"; exit 2;; esac
if [[ ! -f Bun-Fi-Bun-V33-Archive.zip ]]; then
  work=$(mktemp)
  trap 'rm -f "$work"' EXIT
  cat V33.part0{0..8} > "$work"
  echo "9ca798c7b7053c5c2e361563f2cb6025d7d0672d95fe62cdcd395a790dbcb9fd  $work" | sha256sum -c -
  mv "$work" Bun-Fi-Bun-V33-Archive.zip
fi
sha256sum -c Bun-Fi-Bun-V33-Archive.zip.sha256
unzip -nq Bun-Fi-Bun-V33-Archive.zip
(cd V33 && sha256sum --quiet -c SHA256SUMS)
cmp Bun-Fi-Bun-V33.mp4 V33/reference/Bun-Fi-Bun-V33.mp4
cp -n V33/blast/{ink,fused}.png V33Port/game/bun33/
cmp V33/blast/ink.png V33Port/game/bun33/ink.png
cmp V33/blast/fused.png V33Port/game/bun33/fused.png
echo "Master and source archive verified. Runtime candidates in V33Port/game/bun33/"
if [[ "${1:-assets}" == preview ]]; then
  python3 V33Port/prepare.py
  (cd V33Port && sha256sum --quiet -c SHA256SUMS)
  echo "Standalone Godot preview ready in V33Port/game"
fi

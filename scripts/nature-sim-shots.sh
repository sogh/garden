#!/usr/bin/env bash
# Fresh captures of nature-sim for a work-in-progress note.
#
#     scripts/nature-sim-shots.sh PATH_TO_NATURE_SIM [DATE] [NAME ...]
#
# Runs nature-sim's own `tools/shots` (its shot list is tools/shots.list over
# there; add a row to get a new picture) into src/assets/nature-sim/DATE/
# (default: today), then prints an MDX block — imports plus one figure per
# shot, captioned from the list — to paste into a note and edit.
#
# Works on a Mac with a display or in a Linux container without one (there it
# needs xvfb and Mesa's Vulkan driver; see nature-sim's tools/shots).
set -euo pipefail
SIM="$(cd "${1:?usage: scripts/nature-sim-shots.sh PATH_TO_NATURE_SIM [DATE] [NAME ...]}" && pwd)"
shift
DATE="${1:-$(date +%F)}"; [[ $# -gt 0 ]] && shift
GARDEN="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$GARDEN/src/assets/nature-sim/$DATE"

"$SIM/tools/shots" "$OUT" "$@" >&2

echo
echo "{/* paste into src/content/notes/<slug>.mdx */}"
"$SIM/tools/shots" --list | while read -r name about; do
  [[ -f "$OUT/$name.png" ]] || continue
  var=$(echo "$name" | perl -pe 's/-(.)/\u$1/g')
  echo "import $var from '../../assets/nature-sim/$DATE/$name.png';"
done
echo
"$SIM/tools/shots" --list | while read -r name about; do
  [[ -f "$OUT/$name.png" ]] || continue
  var=$(echo "$name" | perl -pe 's/-(.)/\u$1/g')
  cat <<EOF
<figure class="pixel-panel-figure">
  <img class="pixel-panel" src={$var.src} width={$var.width} height={$var.height} alt="TODO: describe the picture" />
  <figcaption>$about</figcaption>
</figure>

EOF
done

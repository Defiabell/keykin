#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
out="${1:?Provide a destination .icns file}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
setdir="$tmp/Keykin.iconset"
mkdir -p "$setdir"
for pt in 16 32 128 256 512; do
    for scale in 1 2; do
        suffix=""
        if [[ "$scale" == 2 ]]; then suffix="@2x"; fi
        sips -z "$((pt * scale))" "$((pt * scale))" "$root/Resources/Icon.png" \
            --out "$setdir/icon_${pt}x${pt}${suffix}.png" >/dev/null
    done
done
iconutil -c icns "$setdir" -o "$out"

#!/usr/bin/env bash
# design/src altındaki HTML kaynaklarını headless Chrome ile 2x çözünürlüklü PNG'ye çevirir.
set -euo pipefail
cd "$(dirname "$0")"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
python3 gen_diagrams.py
r() { "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
        --window-size="$2,$3" --screenshot="$PWD/../$4" "file://$PWD/$1" >/dev/null 2>&1; echo "✓ $4"; }
mkdir -p ../wireframes ../user-flow ../navigation ../mockups/yaklasim-b
r wireframes-portrait.html   1830 1320 wireframes/wireframe-dikey.png
r wireframes-landscape.html  1850 1230 wireframes/wireframe-yatay.png
r user-flow.html             1540 2080 user-flow/user-flow.png
r navigation-map.html        2040 1830 navigation/navigation-map.png
r approach-b.html            2080 1720 mockups/yaklasim-b/yaklasim-b-material.png

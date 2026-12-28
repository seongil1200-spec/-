#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
ICON=TradeBridgeUS/Assets.xcassets/AppIcon.appiconset/AppIcon
if [[ ! -f "$ICON.png" ]]; then
  base64 -D -i scripts/AppIcon.png.b64 -o "$ICON.png"
fi

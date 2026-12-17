#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=14.0
app="build/Keykin.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
plutil -lint Info.plist
cp Info.plist "$app/Contents/"
cp -R Assets/. "$app/Contents/Resources/"
xcrun swiftc -O Sources/*.swift -o "$app/Contents/MacOS/Keykin"
codesign --force --timestamp=none --sign "${CODE_SIGN_IDENTITY:--}" "$app"
codesign --verify --strict "$app"
echo "$PWD/$app"
if [[ "${1:-}" == "--test" ]]; then
    "$app/Contents/MacOS/Keykin" --check
fi

#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

export MACOSX_DEPLOYMENT_TARGET=14.0
mode="${1:-}"
case "$mode" in
    ""|--test|--archive) ;;
    *) echo "Usage: ./build.sh [--test|--archive]" >&2; exit 2 ;;
esac

mkdir -p build
work=$(mktemp -d "$PWD/build/work.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
app="$work/Keykin.app"
binary="$app/Contents/MacOS/Keykin"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
plutil -lint Info.plist
cp Info.plist "$app/Contents/"
cp LICENSE "$app/Contents/Resources/"
./scripts/icon.sh "$app/Contents/Resources/Keykin.icns"
for scene in Assets/*/; do
    mkdir -p "$app/Contents/Resources/$(basename "$scene")"
    cp "$scene"*.png "$app/Contents/Resources/$(basename "$scene")/"
done

if [[ "$mode" == "--archive" ]]; then
    for arch in arm64 x86_64; do
        xcrun swiftc -O -target "$arch-apple-macosx$MACOSX_DEPLOYMENT_TARGET" Sources/*.swift -o "$work/$arch"
    done
    xcrun lipo -create "$work/arm64" "$work/x86_64" -output "$binary"
    xcrun lipo "$binary" -verify_arch arm64 x86_64
else
    xcrun swiftc -O Sources/*.swift -o "$binary"
fi
codesign --force --timestamp=none --sign "${CODE_SIGN_IDENTITY:--}" "$app"
codesign --verify --strict "$app"
if [[ -n "$mode" ]]; then
    "$binary" --check
fi

if [[ "$mode" == "--archive" ]]; then
    version=$(plutil -extract CFBundleShortVersionString raw Info.plist)
    file="Keykin-$version-macOS-universal.zip"
    ditto -c -k --norsrc --noextattr --keepParent "$app" "build/$file"
    (cd build && shasum -a 256 "$file" | tee "$file.sha256")
else
    if [[ -e build/Keykin.app ]]; then
        mv build/Keykin.app "$work/previous.app"
    fi
    mv "$app" build/Keykin.app
    echo "$PWD/build/Keykin.app"
fi

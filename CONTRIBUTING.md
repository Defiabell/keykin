# Contributing to Keykin

English and Chinese are welcome. 中文或英文都可以。

## Share an idea or report a bug

[Search open issues](https://github.com/Defiabell/keykin/issues) before [opening a report](https://github.com/Defiabell/keykin/issues/new/choose). For a new scene, describe what the character does when you press **A**, **L** and **Space**. A rough sketch is fine.

For bugs, include your macOS and Keykin versions, the scene and a short reproduction. For example, “In Garden, clicking the cat waters the plant, but pressing L in a blank text document does nothing.” Avoid private text, raw keystrokes, recordings of conversations and unredacted logs.

## Work on a change

1. Create a branch from `main`. Use a Mac with Xcode or Apple's Command Line Tools.
2. Run `./build.sh --test` from the repository root, then `open build/Keykin.app`.
3. Test the changed behavior with clicks and keys. If the change affects microphone reactions, try starting and stopping dictation while typing. The automated checks simulate these inputs and cannot verify your system permissions.
4. In your pull request, explain the change and how you tested it. Include a cropped screenshot or short animation for visual changes. Keep the English and Chinese interface labels and guides in sync.

## Draw a scene

Each folder in `Assets/` contains **16 transparent 384 × 256 PNGs**, numbered `0.png` through `15.png`. Frame 0 is the resting pose. Keep the character's feet and stationary props aligned across frames. To try a reskin, replace one folder's images locally and rebuild.

To add a scene, register the folder name, bilingual title and three moves in `Sources/main.swift`. The default moves use frames 1–5, 6–10 and 11–15. Check that the poses read clearly at 160 pt. See `Sources/Impact.swift` for visual accents and `Sources/Voice.swift` for microphone activity.

Please include artwork provenance, disclose AI-generated assets and only contribute work you can share under the [MIT license](LICENSE).

## Package a build

Run `./build.sh --archive` to create a universal ZIP and its SHA-256 file in `build/`. The script checks both architecture slices and runs tests on the host architecture. Verify the checksum from that directory with `shasum -a 256 -c Keykin-*.zip.sha256`.

Local builds use ad hoc signing by default. A rebuild may require granting Input Monitoring again. For a consistent signing identity, set `CODE_SIGN_IDENTITY` to a certificate you control. Keep certificates, keys and credentials out of the repository.

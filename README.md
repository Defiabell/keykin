# Keykin

Type to launch a jetpack, tend a garden or choreograph a cartoon duel on your Mac desktop.

[中文说明](README.zh-CN.md) · macOS 14+ · Swift & AppKit · [MIT](LICENSE)

![A tabby boxes a bulldog, trades spells with a raven and duels a rabbit with bamboo swords](docs/duels.gif)

## Try it

With Apple's Command Line Tools or Xcode installed, run these commands from the repository root.

```sh
./build.sh --test
open build/Keykin.app
```

Click the characters to cycle through moves, or drag them anywhere. Open the **paw** in the menu bar to switch scenes, resize the window, let clicks pass through, or quit. The menu follows your Mac's English or Chinese language preference.

| Trigger | Reaction |
| --- | --- |
| Left-side keys like A | First move |
| Right-side keys like L | Second move |
| Space, Return or eight quick taps | Third move |
| An app starts using audio input | Automatic rounds with cyan sparks |
| Typing during an automatic round | Gold sparks and immediate keyboard priority |

## What the app can see

**Keyboard reactions are opt-in.** Choose **Enable keyboard reactions** in the paw menu, then allow Keykin under **System Settings → Privacy & Security → Input Monitoring**. Reopen if prompted. Keykin uses a listen-only event tap to map physical key codes to moves. It never reads typed text, saves keystrokes or blocks input. Secure input can suspend reactions.

**Microphone reactions** are on by default on macOS 14.2 and later. Keykin checks Core Audio's input activity flags. It never captures audio. A muted call or a virtual audio device may still keep input active. Toggle this feature separately in the paw menu.

Keykin works offline. The app stores preferences locally and includes all 80 animation frames. It has no network client, analytics or runtime dependencies outside macOS.

## Packaging

Run `./build.sh --archive` to create a universal ZIP for Apple silicon and Intel plus a SHA-256 checksum in `build/`. The self-test runs on the host architecture. By default the archive is ad hoc signed and has no Apple notarization. macOS may block downloaded copies. You can review the source and build locally with the steps above.

## Build and customize

The build script compiles for your Mac and signs locally. Rebuilding with the default ad hoc signature may require granting Input Monitoring again. Set `CODE_SIGN_IDENTITY` to a signing identity you control for a consistent signature. The self-test exercises all five scenes and simulated keyboard and microphone activity without requesting keyboard access.

To redraw a scene, replace its 16 transparent 384 × 256 PNGs under `Assets/`. Frame 0 is the resting pose. Change the frame sequences in `Sources/main.swift` to adjust the choreography. `Voice.swift` handles input activity and `Impact.swift` draws the sparks.

The bundled character art was generated with AI and prepared as animation sprites. Code and bundled art are distributed under the [MIT license](LICENSE).

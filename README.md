<p align="center"><img src="docs/icon.png" width="120" alt="Keykin tabby"></p>
<h1 align="center">Keykin</h1>
<p align="center">A little orange tabby lives on your Mac. Your keyboard directs the show.</p>
<p align="center">
  <strong><a href="https://keykin.defiabell.com/">Play in your browser</a></strong> ·
  <strong><a href="https://github.com/Defiabell/keykin/releases">Download the Mac beta</a></strong> ·
  <a href="README.zh-CN.md">中文说明</a>
</p>
<p align="center">
  <a href="https://github.com/Defiabell/keykin/actions/workflows/build.yml"><img alt="macOS build and tests" src="https://github.com/Defiabell/keykin/actions/workflows/build.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-35785b"></a>
</p>

![The tabby fires up a jetpack and grows a sunflower](docs/solo.gif)

## Pick a scene

Try **A**, **L**, then **Space**. On a phone, tap the buttons in the [web demo](https://keykin.defiabell.com/). It reacts only on the page and never uses your microphone.

| Scene | A | L | Space |
| --- | --- | --- | --- |
| [Jetpack](https://keykin.defiabell.com/#mecha) | Charge a plasma blast | Unfold wings | Take off and flip |
| [Garden](https://keykin.defiabell.com/#garden) | Sow a seed | Water the sprout | Sniff the flower and sneeze |
| [Boxing](https://keykin.defiabell.com/#box) | Throw a jab | Dodge and counter | Double knockout |
| [Spell swap](https://keykin.defiabell.com/#spell) | Cast a spell | Bounce it back | Steal the wizard's hat |
| [Bamboo duel](https://keykin.defiabell.com/#bamboo) | Block a strike | Leap and duck | Make the swords bloom |

![Boxing with a bulldog, casting spells with a raven and fencing with a rabbit](docs/duels.gif)

## Try it

Requires macOS 14 or later.

1. In [Releases](https://github.com/Defiabell/keykin/releases), expand **Assets** and download the **macOS-universal.zip** build for Apple silicon or Intel. The beta is ad hoc signed and **not notarized by Apple**. If macOS blocks it, try the [source build](#build-from-source).
2. Unzip, move **Keykin.app** to Applications, then open it. Click the characters to cycle through moves, or drag them to another corner.
3. Open the **cat** in the menu bar (a paw in 2.4) to switch scenes, resize, play a demo or quit. Choose **Enable keyboard reactions** for system-wide play, then allow Keykin in **System Settings → Privacy & Security → Input Monitoring**. Reopen if prompted.

Left and right letter keys trigger different moves. Return or eight quick taps also trigger the third move. Typing takes priority during automatic rounds.

## What the app can see

The Mac app works offline. It saves preferences locally and has no analytics. Keyboard and microphone reactions have separate switches.

- **Clicks work but typing does nothing?** Keyboard reactions are off by default. When enabled, a listen-only event tap maps physical key codes to moves. Keykin never saves keystrokes or reads typed text. Test in a regular text field because secure input can suspend reactions. After a rebuild, check Input Monitoring again.
- **Still playing during a muted call?** Microphone reactions are on by default on macOS 14.2+. Keykin checks Core Audio input activity without capturing audio. Muted calls and virtual devices can keep input active. Turn off **Microphone reactions** in the menu.
- **Can't drag the cat?** Disable **Click through** or choose **Reset position** in the menu.

## Build from source

Install Xcode or Apple's Command Line Tools, then run in the repository root.

```sh
./build.sh --test
open build/Keykin.app
```

The self-test checks all five scenes and simulates keyboard and microphone activity without requiring Input Monitoring. See [Contributing](CONTRIBUTING.md) for packaging, signing and custom artwork.

[Report a bug or suggest a scene](https://github.com/Defiabell/keykin/issues/new/choose) · [MIT license](LICENSE) for the code and bundled artwork. The character art was generated with AI and prepared as animation sprites.

# TheftPad

<p align="center">
  <strong>Grand Theft Auto 2 on iPhone and iPad, running natively on ARM64 through reG2.</strong><br>
  Touch controls and controller support, a three-dot menu, and on-device import of your own copy of the PC game.
</p>

<p align="center">
  <img src="apple/ios/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="180" alt="TheftPad app icon: a red cartoon getaway car seen from above on an orange and purple city grid">
</p>

<p align="center">
  <img alt="iOS and iPadOS 16+" src="https://img.shields.io/badge/iOS%20%2F%20iPadOS-16%2B-0A84FF?logo=apple">
  <img alt="Native ARM64" src="https://img.shields.io/badge/native-ARM64-5E5CE6">
  <img alt="OpenGL ES 3.0 renderer" src="https://img.shields.io/badge/renderer-OpenGL%20ES%203.0-FF9F0A">
  <img alt="Simulator tested" src="https://img.shields.io/badge/iOS%20Simulator-tested-30D158">
  <img alt="Physical device not yet tested" src="https://img.shields.io/badge/physical%20iPad-not%20yet%20tested-8E8E93">
  <img alt="Game data not included" src="https://img.shields.io/badge/game%20data-not%20included-FF453A">
</p>

TheftPad packages [reG2](https://github.com/reG2-project/reG2), the SDL3
port of the [gta2_re](https://github.com/CriminalRETeam/gta2_re)
decompilation of Grand Theft Auto 2, as a universal iPhone and iPad app. The
original game logic runs as native ARM64 code at its original 30 steps per
second; reG2's OpenGL ES 3.0 renderer draws it at the screen's resolution and
refresh rate. There is no emulator, JIT, Wine, streaming or browser involved.

Around reG2, TheftPad adds the iOS app: a first-launch import of the game data
from your own copy, the touch controls and three-dot menu from my other
native ports (adapted from SunPad's overlay), physical controller support
through SDL, and the iOS lifecycle work an OpenGL ES game needs. This
repository contains that app, the patch TheftPad applies to reG2, and the
build scripts. It does **not** contain Grand Theft Auto 2, its data, music,
movies or executables.

## Current status

| Area | Current result |
|---|---|
| Native app | Universal arm64 iPhone and iPad app; reG2 builds as `reg2.framework`, loaded once the game data is installed |
| Rendering | reG2's OpenGL ES 3.0 renderer on SDL's view, full screen at native resolution; intro movie, start menu and the first city render in the iOS Simulator |
| Game data | First-launch import through reG2's own installer: a GTA2 folder, its `data` folder, the CD, an `.iso`, a `.zip` or `.7z`, or the 2004 Rockstar Classics installer |
| Touch | Movement and aiming sticks, FIRE, JUMP/H-BRAKE, ENTER/EXIT, HORN, weapon cycling, analog GAS, BRAKE and PAUSE; context-sensitive labels and driving controls; move, resize, opacity, left-handed layout |
| Controllers | Any SDL-supported controller drives reG2's gamepad support (analog driving, twin stick, menus); the touch overlay hides when one connects |
| Menu | The three-dot menu: resume, touch control settings, game data and saves, diagnostic log, about |
| Lifecycle | No OpenGL ES drawing in the background; a game in progress pauses when the app is interrupted |
| Distribution | Audited unsigned IPA and a development-signed device build; private, never published |

Verified in the iOS Simulator (iPad Pro 13-inch, iOS 27.2, and iPhone 17 Pro,
iOS 26.5): the import from Files, the engine loading with your data, the
intro with sound, the game at the screen's native resolution with the HUD
inside the safe area, and, with the touch controls alone, the way from the
intro into Downtown, walking, firing, jumping, cycling weapons, getting into a
car and driving it with GAS, BRAKE and steering, saving with SAVE AND QUIT and
loading that save after a relaunch, and pausing and resuming from the
three-dot menu. Residential and Industrial load too. Leaving for another app
and coming back stops and resumes drawing and pauses the game. The Simulator
draws OpenGL ES in software, a few frames a second, so missions, controllers,
simultaneous touches and performance still need a physical iPhone or iPad.
See [the testing ledger](docs/TESTING.md).

## Build from source

You need an Apple Silicon Mac with Xcode, CMake, Ninja and XcodeGen
(`brew install cmake ninja xcodegen`), and your own copy of Grand Theft Auto 2
for PC.

```sh
./scripts/bootstrap-dependencies.sh            # reG2 at the pinned revision + TheftPad's patch, library sources
./scripts/ios-build-deps.sh all                # SDL3.framework and the import libraries
./scripts/ios-build-engine.sh device           # reg2.framework
./scripts/ios-build-app.sh device Release      # TheftPad.app (unsigned)
./scripts/package-ios.sh                       # dist/TheftPad-0.1.0-unsigned.ipa, audited
```

To sign for your own iPhone or iPad directly:

```sh
TP_DEVELOPMENT_TEAM=<team-id> ./scripts/ios-build-app.sh device Debug
xcrun devicectl device install app --device <udid> \
  build/ios-app/device/DerivedData/Build/Products/Debug-iphoneos/TheftPad.app
```

Use `simulator` in place of `device` for the iOS Simulator. See
[`docs/BUILDING.md`](docs/BUILDING.md) for every step, the Simulator tests and
the macOS reference build.

## First launch

TheftPad never downloads or bundles game data.

![TheftPad's first-launch screen asking for the GTA2 folder or file](docs/readme/theftpad-first-launch.png)

1. Open TheftPad. It asks for your copy of GTA2.
2. Choose **Choose GTA2 Folder or File…** and pick your GTA2 folder (the one
   holding `data`), its `data` folder, a `.zip` of it, the disc image or the
   installer.
3. Or copy the folder into **Files › On My iPad › TheftPad › Import** (from a
   Mac, `./scripts/prepare-game-data.sh <GTA2 folder> --device <udid>` does it)
   and choose **Import from TheftPad Folder**.
4. TheftPad copies and checks the data, then the game starts.

The import copies into a staging folder and checks the essential files before
it replaces anything; a failed import leaves the previous data in place. The
music and radio (the 22 `GTAudio` tracks) and the intro movie are imported
when the copy has them. Saves and settings stay separate and are never
overwritten. **••• › Game Data & Saves** imports again, backs the saves up to
Files, or removes the game data.

## Touch controls

The overlay is SunPad's, with GTA2's controls:

- **Left:** movement stick (walking, steering, menus), weapon back, BRAKE.
- **Right:** aiming stick, FIRE, JUMP, ENTER, HORN, weapon forward, GAS.
- **Top:** PAUSE on the left, the **•••** menu on the right.

The controls follow the game. In the start menu FIRE becomes OK and JUMP
becomes BACK, and the other buttons hide. In a vehicle JUMP becomes H-BRAKE,
ENTER becomes EXIT, and GAS and BRAKE appear. GAS is SunPad's pressure
slider: touch further right to accelerate harder, and the last quarter is
full throttle. The aiming stick follows reG2's CONTROLS setting. With
TWIN STICK, the player walks with the left stick and aims and shoots with the
right one. CLASSIC is the original tank-style control. It also turns the roof
gun of the fire truck, tank and gun jeep.

**••• › Touch Control Settings…** sets opacity and size, hides the overlay
while a controller is connected, keeps GAS and BRAKE on screen all the time,
mirrors the layout for left-handed play, and **Move controls** lets every
control be dragged and resized. Layouts are saved separately for iPhone and
iPad.

The touch controls are an SDL virtual gamepad, so reG2 reads them exactly
like a controller. Its own **OPTIONS › CONTROLS** menu rebinds them, and every
gameplay setting (TWIN STICK, AUTOSAVE, the graphics presets, the minimap)
lives in reG2's in-game options.

## Supported game data

| Release | Status |
|---|---|
| Steam (app 12180) | Development copy; imported and run in the Simulator |
| Original 1999 CD, 2004 Rockstar Classics installer | Read by reG2's installer; not yet tried with TheftPad |

reG2 needs the PC 10.5-era data: the three cities' maps, styles and scripts,
`fstyle.sty`, `nyc.gci`, the sound banks and at least one language. The
Steam release has English and Spanish text.

## How it fits together

```text
Your GTA2 folder or file
        ↓  first-launch import (reG2's installer, on the device)
Library/Application Support/TheftPad/GTA2   ← data, settings, saves
        ↓
TheftPad.app ── SDL3.framework ── reg2.framework (gta2_re game code + reG2 port + TheftPad patch)
        ↑
Touch overlay → SDL virtual gamepad      Physical controller → SDL GameController
```

## Frequently asked questions

### Does this repository include Grand Theft Auto 2?

No. You need your own copy of the PC game. Do not open issues asking for game
data or download links.

### Is TheftPad an emulator?

No. reG2 is the GTA2 game code rebuilt from its decompilation, compiled to
native ARM64. TheftPad is the iOS app around it.

### Does it work offline?

Yes. Nothing is uploaded or downloaded; reG2's update check is off on iOS.

### Can I download an IPA?

No. TheftPad is private and its builds are not distributed: the gta2_re game
code inside every build has no licence (see
[`docs/LEGAL_AND_PROVENANCE.md`](docs/LEGAL_AND_PROVENANCE.md)). Build it for
your own devices.

### Is everything finished?

No. Physical-device play, performance, every city and the missions, saving
and loading on iOS, and controllers on hardware are still to be tested. See
[`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md).

## Project map

| Path | Purpose |
|---|---|
| [`apple/ios/`](apple/ios/) | The app: entry point and engine loading, import screen, touch overlay and menu, virtual gamepad, settings |
| [`apple/ios-uitests/`](apple/ios-uitests/) | Simulator UI tests that play through the touch controls |
| [`patches/reG2/`](patches/reG2/) | TheftPad's patch to reG2's port (iOS framework, entry point, presentation, background) |
| [`scripts/bootstrap-dependencies.sh`](scripts/bootstrap-dependencies.sh) | Pinned reG2 checkout with the patch, library sources |
| [`scripts/ios-build-deps.sh`](scripts/ios-build-deps.sh) | SDL3.framework, libarchive, unshield, zlib and xz for iOS |
| [`scripts/ios-build-engine.sh`](scripts/ios-build-engine.sh) | `reg2.framework` |
| [`scripts/ios-build-app.sh`](scripts/ios-build-app.sh) | The app, from [`apple/ios/project.yml`](apple/ios/project.yml) |
| [`scripts/package-ios.sh`](scripts/package-ios.sh), [`scripts/audit-ios-package.sh`](scripts/audit-ios-package.sh) | Unsigned IPA and its audit |
| [`scripts/prepare-game-data.sh`](scripts/prepare-game-data.sh) | Check a GTA2 install on the Mac and send it to a device or Simulator |
| [`docs/`](docs/) | Building, testing, known issues, status, legal and provenance |
| `ref/` | Ignored local game data |

## Credits

- [reG2](https://github.com/reG2-project/reG2) by the reG2 project, AGPL-3.0:
  the SDL3 port, renderer, menus and saves TheftPad runs. Based on reG2.
- [gta2_re](https://github.com/CriminalRETeam/gta2_re) by the CriminalRETeam:
  the decompiled game code reG2 is built on.
- [SDL](https://libsdl.org), [OpenAL Soft](https://github.com/kcat/openal-soft),
  [libbink](https://github.com/raynorpat/libbink),
  [ENet](http://enet.bespin.org), [libarchive](https://github.com/libarchive/libarchive),
  [unshield](https://github.com/twogood/unshield), zlib and xz. See
  [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
- The touch overlay, three-dot menu and settings panel come from
  [SunPad](https://github.com/chrissotraidis/sunpad).

## Legal

TheftPad is an unofficial project and is not affiliated with or endorsed by
Rockstar Games or Take-Two Interactive. Grand Theft Auto and GTA2 are
trademarks of Take-Two Interactive. No game data, executable, music, movie or
artwork from GTA2 is included in the repository or in any build; you supply
your own copy on your device. TheftPad's own code is licensed under
AGPL-3.0-or-later, as the reG2 code it builds on; see [`LICENSE`](LICENSE),
[`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) and
[`docs/LEGAL_AND_PROVENANCE.md`](docs/LEGAL_AND_PROVENANCE.md). The decompiled
game code has no licence, which is why the repository and its builds stay
private.

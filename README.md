# TheftPad

<p align="center">
  <img src="apple/ios/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="128" height="128" alt="TheftPad icon: a red cartoon getaway car seen from above on an orange and purple city grid">
</p>

<p align="center">
  <img alt="iOS and iPadOS 16+" src="https://img.shields.io/badge/iOS%20%2F%20iPadOS-16%2B-0A84FF?logo=apple">
  <img alt="Native ARM64" src="https://img.shields.io/badge/native-ARM64-30D158">
  <img alt="Built on reG2" src="https://img.shields.io/badge/engine-reG2-FF9F0A">
  <img alt="Physical iPad not yet tested" src="https://img.shields.io/badge/physical%20iPad-not%20yet%20tested-8E8E93">
  <img alt="Game data not included" src="https://img.shields.io/badge/game%20data-not%20included-FF453A">
</p>

<p align="center">
  <a href="#get-theftpad"><strong>Get TheftPad</strong></a> ·
  <a href="#touch-controls">Touch controls</a> ·
  <a href="#current-status">Status</a> ·
  <a href="#frequently-asked-questions">FAQ</a>
</p>

**Grand Theft Auto 2 on iPhone and iPad, running natively.** TheftPad brings
touch controls, controller support and the three-dot menu of my other ports to
GTA2. You build it on your Mac and import your own copy of the PC game on the
device.

The game runs on [reG2](https://github.com/reG2-project/reG2), the SDL3 port of
the [gta2_re](https://github.com/CriminalRETeam/gta2_re) decompilation of
GTA2, compiled to ARM64 at the game's original 30 steps per second and drawn by
reG2's OpenGL ES renderer at the screen's resolution. There is no emulator, JIT
or streaming. TheftPad provides the iOS app, controls and integration. See
[credits](#credits).

> **AI disclosure:** TheftPad uses substantial AI assistance for code, tests,
> documentation, debugging and maintenance. The maintainer reviews accepted
> changes. Build, test and device records describe what was checked. Upstream
> authors are not responsible for TheftPad-specific changes.

![TheftPad's first-launch screen asking for the GTA2 folder or file](docs/readme/theftpad-first-launch.png)

## Get TheftPad

TheftPad is private and has no download: you build it on an Apple Silicon Mac
with Xcode, CMake, Ninja and XcodeGen (`brew install cmake ninja xcodegen`).

```sh
./scripts/bootstrap-dependencies.sh            # reG2 at the pinned revision + TheftPad's patches
./scripts/ios-build-deps.sh all                # SDL3, OpenAL Soft and the import libraries
./scripts/ios-build-engine.sh device           # reg2.framework
TP_DEVELOPMENT_TEAM=<team-id> ./scripts/ios-build-app.sh device Debug
xcrun devicectl device install app --device <udid> \
  build/ios-app/device/DerivedData/Build/Products/Debug-iphoneos/TheftPad.app
```

For an unsigned IPA to re-sign, run `./scripts/ios-build-app.sh device Release`
then `./scripts/package-ios.sh`. Every step, the Simulator tests and the macOS
reference build are in [`docs/BUILDING.md`](docs/BUILDING.md); re-signing is in
[`docs/INSTALL_IPA.md`](docs/INSTALL_IPA.md).

## First launch

1. Open TheftPad. It asks for your copy of GTA2 for PC: the Steam release, the
   original CD or the 2004 Rockstar Classics installer.
2. Choose **Choose GTA2 Folder or File…** and pick the GTA2 folder, its
   `data` folder, a `.zip` of it, the disc image or the installer.
3. Or copy the folder into **Files › On My iPad › TheftPad › Import** (from a
   Mac: `./scripts/prepare-game-data.sh <GTA2 folder> --device <udid>`) and
   choose **Import from TheftPad Folder**.

TheftPad checks the files, copies them into its own storage and starts the
game. Saves and settings stay separate and are never overwritten. **••• ›
Game Data & Saves** imports again, backs your saves up to Files or removes the
game data.

## Touch controls

The overlay is MeleePad's, slot for slot: its stick, its A/B/X/Y cluster and
colours, its L, R and START pills and its sizes, with GTA2's actions on the
slots whose role they share and a symbol in place of each letter.

![Every TheftPad touch control on iPad, as the layout editor shows them, without the game behind](docs/readme/theftpad-touch-layout.png)

| MeleePad slot | TheftPad control | Does |
|---|---|---|
| Main stick | Move stick (floating: it centres where your thumb lands) | Walk, steer, move through menus |
| A, large green | Target | Fire (✓ in menus) |
| B, red | Arrow | Jump (P: handbrake in a vehicle; back in menus) |
| X, light | Car | Get in a vehicle (walking figure: get out) |
| Y, light | Speaker | Horn |
| L pill | « | Previous weapon |
| R pill | » | Next weapon on foot |
| START pill | ⏸ | Pause |
| C-stick (yellow) | Aim stick | Off unless you turn it on (below) |
| In a vehicle | Accelerator slider and purple brake, bottom right | Touch further right for more throttle; the last quarter is full |
| Top right | **•••** | The menu; opening it pauses the game |

The aim stick is off: GTA2's controls never need it. Turn it on with **•••
› Controls › Aim Stick**, or choose TWIN STICK in the game's **OPTIONS ›
CONTROLS**, which shows it on foot and in vehicles with a roof gun.

**••• › Controls › Touch Control Settings…** sets opacity and size, the
floating stick, left-handed play and hiding the overlay while a controller is
connected. **Move controls** lets you drag and resize every control; iPhone
and iPad layouts are saved apart.

A controller works as soon as it connects, and the touch controls hide. The
touch controls are themselves a gamepad to the game, so its own **OPTIONS ›
CONTROLS** menu rebinds both.

## Current status

| Area | State |
|---|---|
| Game | Native ARM64 build of reG2; all three districts load and play in the iOS Simulator |
| Touch | On foot, driving, menus, pause and resume, layouts checked for size, overlap and HUD clearance on iPhone and iPad Simulators |
| Saves | SAVE AND QUIT and load after a relaunch, by touch, in the Simulator |
| Sound | Music, radio stations and 3D sound load; not yet heard on a device |
| Device | Development-signed build and audited IPA ready; **not yet run on a physical iPhone or iPad** |

The Simulator draws OpenGL ES in software, so speed, feel, simultaneous
touches and controllers wait for a device. The dated evidence is in
[`docs/TESTING.md`](docs/TESTING.md); open problems in
[`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md).

## Frequently asked questions

Common questions about game data, installing, the controls, saves and
licensing are answered in [`docs/FAQ.md`](docs/FAQ.md).

## Build and contribute

| Path | Purpose |
|---|---|
| [`apple/ios/`](apple/ios/) | The app: engine loading, import, touch overlay and menu, virtual gamepad, settings |
| [`apple/ios-uitests/`](apple/ios-uitests/) | Simulator UI tests that play through the touch controls |
| [`patches/reG2/`](patches/reG2/) | TheftPad's patches to reG2's port |
| [`scripts/`](scripts/) | Dependencies, engine, app, packaging, game-data and test scripts |
| [`docs/`](docs/) | Building, testing, status, FAQ, legal |

Never attach game data, saves or game screenshots to an issue or commit.

## Credits

- [reG2](https://github.com/reG2-project/reG2), AGPL-3.0: the port, renderer,
  menus and saves TheftPad runs. Based on reG2.
- [gta2_re](https://github.com/CriminalRETeam/gta2_re) by the CriminalRETeam:
  the decompiled game code.
- [SDL](https://libsdl.org), [OpenAL Soft](https://github.com/kcat/openal-soft),
  [libbink](https://github.com/raynorpat/libbink), [ENet](http://enet.bespin.org),
  [libarchive](https://github.com/libarchive/libarchive),
  [unshield](https://github.com/twogood/unshield), zlib and xz
  ([`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)).
- The touch overlay, menu and settings panel come from
  [SunPad](https://github.com/chrissotraidis/sunpad) and
  [MeleePad](https://github.com/chrissotraidis/meleepad).

## Legal

TheftPad is unofficial and not affiliated with or endorsed by Rockstar Games
or Take-Two Interactive. Grand Theft Auto and GTA2 are trademarks of Take-Two
Interactive. No game data, executable, music, movie or artwork from GTA2 is in
this repository or any build; you supply your own copy. TheftPad is
AGPL-3.0-or-later, as the reG2 code it builds on ([`LICENSE`](LICENSE)). The
decompiled game code has no licence, which is why the repository and its
builds stay private ([`docs/LEGAL_AND_PROVENANCE.md`](docs/LEGAL_AND_PROVENANCE.md)).

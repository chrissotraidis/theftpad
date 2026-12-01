# TheftPad status

The state a later session resumes from. Keep it short and current.

## Upstream

- reG2 `049db766aeafe257fe32656629dbeb3da4c54a9e` (main, 2026-12-01), checked out
  by `scripts/bootstrap-dependencies.sh` into `build/upstream/reG2` on a local
  `theftpad` branch with `patches/reG2/*.patch` applied.
- Change reG2 in that checkout, commit on `theftpad`, then
  `scripts/export-patches.sh`.

## Build

| Step | Command | State |
|---|---|---|
| Upstream and sources | `scripts/bootstrap-dependencies.sh` | works |
| iOS libraries | `scripts/ios-build-deps.sh [device\|simulator]` | Simulator built; device pending |
| Engine | `scripts/ios-build-engine.sh [device\|simulator]` | Simulator built |
| App | `scripts/ios-build-app.sh [device\|simulator] [Debug\|Release]` | Simulator Debug built |
| Simulator UI tests | `scripts/ios-uitest.sh [test]` | menus test passes |
| macOS reference | reG2's `port/packaging/deps.sh macos` and `build.sh macos` | built universal `reg2.app`, arm64 slice played |

## Verified

| What | Where | Evidence |
|---|---|---|
| reG2 builds and plays natively on arm64 macOS: intro, CHOOSE YOUR STYLE, start menu, Downtown gameplay, HUD, audio to file | MacBook Air M2, macOS 27.2 | headless run with `GTA2_INPUT`, frame captures |
| Engine loads in the app, enters the game folder, finds complete data (22/22 music) | iPad Pro 13-inch (M5) Simulator, iOS 27.2 | `TheftPad.log` |
| OpenGL ES 3.0 on SDL's view framebuffer, frames on screen | Simulator | `GTA2GL_CAPTURE` read-back, XCUITest screenshots |
| Intro movie with sound (CoreAudio) | Simulator | log, screenshots |
| First-launch import screen | Simulator (portrait) | screenshot |
| Three-dot menu and Touch Control Settings panel over the running game | Simulator, landscape | `testMenusAndSettings` |

## Not yet verified

Physical device anything; import through the picker; entering a city by touch;
driving; missions; saving and loading; all three cities on iOS; physical
controllers; backgrounding; performance on hardware (the Simulator renders
OpenGL ES in software and is far too slow to judge).

## Known defects and limits

- reG2's `deps.sh macos` ends with `lipo -verify_arch` taking two files, which
  this Xcode's `lipo` rejects (upstream, harmless: the libraries are built).
- No OpenAL Soft on iOS yet: 2D sound only, reG2's 3D SOUND option has no effect.
- The development Mac is a MacBook Air M2 (24 GB), not Excalibur; no physical
  iPad was visible to `devicectl`.

## Decisions

- **Engine:** reG2 over gta2_re directly: it is gta2_re plus a complete SDL3 and
  OpenGL ES 3.0 port with 64-bit support checked step for step against i686.
- **Renderer:** reG2's OpenGL ES 3.0 renderer on SDL's EAGL view (no Metal
  rewrite). Two patches make it present on iOS: the view's framebuffer instead
  of 0, and its renderbuffer bound before the swap.
- **Loading:** `reg2.framework` is loaded with `dlopen` after the import, so
  reG2's start-up (game folder, then the game's global constructors that read
  settings) runs unchanged with `GTA2_DIR` set.
- **Touch foundation:** SunPad's `SunPadGameOverlay` (also vendored by KartPad
  and BallPad): two sticks, buttons, the analog pressure trigger, layout
  editing, opacity and size, controller auto-hide and the three-dot `UIMenu`.
  GTA2's twin-stick on foot and analog driving map onto it directly.
  ETPad's GoldenPad overlay was the other candidate (SDL engine like reG2) but
  is smaller and Swift-only.
- **Input path:** the overlay drives an SDL virtual gamepad, which reG2 opens like
  a controller: no engine input changes, and twin stick, analog throttle,
  menus and rebinding work as they do with a pad.
- **Overlay placement:** inside SDL's root view controller's view (re-parented
  when SDL swaps in its GL view); outside a view controller UIKit does not
  present the button's menu.

## Next objective

Enter a city through the touch controls in the Simulator
(`testTouchControlsPlayTheGame`), then build for device and package.

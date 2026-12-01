# Testing

Last updated: 2026-12-01

## Principles

- A build, a launch or a menu screenshot is not gameplay.
- Record the target, OS, build, revision, commands and evidence of each check.
- Simulator results prove function. Only a device says anything about speed.

## Game under test

Grand Theft Auto 2, Steam release (app 12180), the author's copy in the
ignored `ref/` folder: 24 of 24 essential files, 22 of 22 music tracks,
intro movie, English and Spanish (`scripts/prepare-game-data.sh`).

## macOS reference (2026-12-01)

MacBook Air (M2, 24 GB), macOS 27.2.1, Xcode 27.2. reG2 `049db766` built
universal with its own `deps.sh`/`build.sh macos`; the arm64 slice run with
`arch -arm64`, `GTA2_DIR` at a copy of the data, SDL's disk audio driver and
`GTA2_INPUT=100:Return,…`.

| Check | Result |
|---|---|
| Universal `reg2.app` builds (arm64 + x86_64) | Pass |
| OpenGL 4.1 (Metal) context | Pass |
| Intro movie, CHOOSE YOUR STYLE, start menu | Pass (frame captures) |
| Downtown (wil) loads, HUD and pedestrians draw | Pass (frames 1000 and 1400) |
| Audio written (18 MB F32 stereo in 1500 steps) | Pass |

## iOS Simulator (2026-12-01)

Debug Simulator builds of revision `8bc869e` and later; arm64 Simulator,
OpenGL ES 3.0 "Apple Software Renderer".

| Check | Device | Result | Evidence |
|---|---|---|---|
| App installs and launches | iPad Pro 13-inch (M5), iOS 27.2 | Pass | `simctl launch` |
| First-launch import screen, landscape layout, empty Import folder message | iPhone 17 Pro, iOS 26.5 | Pass | `testFirstLaunchScreen` |
| Engine loads with `dlopen` after the data is present, enters `GTA2_DIR`, finds complete data | iPad | Pass | `TheftPad.log` |
| OpenGL ES 3.0 on SDL's view framebuffer and renderbuffer, frames on screen | iPad | Pass | XCUITest screenshots, `GTA2GL_CAPTURE` |
| Intro movie with CoreAudio sound | iPad | Pass | log, screenshots |
| Touch overlay attaches, frontend labels (OK, BACK) | iPad | Pass | screenshots, accessibility tree |
| Three-dot menu opens over the running game | iPad | Pass | `testMenusAndSettings` |
| Touch Control Settings panel | iPad | Pass | `testMenusAndSettings` |
| OK presses alone: intro → start menu → new game → Downtown's first frame | iPad | Pass | log: "Retry: a new game", "First game frame presented" |
| Game resolution is the screen's pixels (2622×1206 on iPhone 17 Pro), edge to edge; HUD inside the safe area | iPhone 17 Pro, iOS 26.5 | Pass | log "Vid_SetMode 9: 2622x1206", screenshot |
| Background (Settings opened) and return: no drawing while away, same process, pause menu open on return | iPhone 17 Pro | Pass | log "iOS: in the background", "iOS: in the foreground" |
| Import from Files › TheftPad › Import, then the game starts | iPhone 17 Pro | Pass | `testImportFromTheftPadFolder` |
| In-game touch (walk, fire, weapons) | iPad | Not measurable | each accessibility snapshot takes ~50 s at software-rendered frame rates |
| Touch only, start to finish: OK through the intro and start menu into Downtown, the movement stick walks the player into the next block, FIRE, JUMP, WPN ▶, the three-dot menu pauses the game (reG2's pause menu behind it), Resume Game closes it | iPhone 17 Pro, iOS 26.5 | Pass | `testTouchControlsPlayTheGame` screenshots |
| 3D SOUND loads OpenAL Soft | iPhone 17 Pro | Pass | log "3D sound: OpenAL Soft" |
| Three-dot menu actions: About (version, reG2 revision, data summary), Back Up Saves to Files (dated folder in Files › TheftPad › Save Backups), Share Diagnostic Log (share sheet) | iPhone 17 Pro | Pass | `testMenuActions` |
| Residential (ste) and Industrial (bil) load and play, with their arrival messages | iPhone 17 Pro | Pass | `scripts/sim-play-city.sh ste\|bil`, log "First game frame presented", screenshots |
| Driving by touch: ENTER into a parked car, EXIT/H-BRAKE/GAS/BRAKE take over, full GAS drives several blocks, steering, BRAKE, H-BRAKE, EXIT back on foot with the driving controls hidden | iPhone 17 Pro | Pass | `testDrivingByTouch` |
| Saving by touch: PAUSE, QUIT GAME tapped on the screen (menu items take taps), SAVE AND QUIT with AUTOSAVE on | iPhone 17 Pro | Pass | `testSaveAndQuitByTouch`, `player/plyslot0_auto_downtown.svg`, log "Autosave: save and quit" |
| Loading by touch after a relaunch: PLAY, LOAD GAME, the Downtown autosave, back in the city | iPhone 17 Pro | Pass | `testLoadSavedGameByTouch` |
| Music and radio: on foot in Residential the game streams `GTAudio/12.wav`; in the car it switches to the station `GTAudio/3.wav`, and back on foot to `12.wav` | iPhone 17 Pro | Pass (files opened; not listened to) | `lsof` on the app process during `testDrivingByTouch` |

## Device builds (2026-12-01)

| Check | Result |
|---|---|
| `reg2.framework`, `SDL3.framework` for arm64 iOS 16 | Pass (`vtool`) |
| Unsigned Release app → `dist/TheftPad-0.1.0-unsigned.ipa`, audit | Pass |
| Development-signed Debug app (team `VKDH2T9UTF`, wildcard profile), `codesign --verify --deep --strict` | Pass |
| Clean clone → `bootstrap-dependencies.sh`, `ios-build-deps.sh all`, `ios-build-engine.sh device`, `ios-build-app.sh device Release`, `package-ios.sh` | Pass (audited IPA; not byte-identical to another build) |
| Install and play on the iPad Pro 12.9-inch (M2) | Not run: no device connected |

## Remaining acceptance checks

On the iPad Pro 12.9-inch (M2), then an iPhone:

1. Import from Files (folder, `.zip`) and from the Import folder.
2. Intro, CHOOSE YOUR STYLE, start menu by touch and by tapping menu items.
3. Each city: Downtown, Residential, Industrial.
4. On foot: walk, run, jump, fire, cycle weapons, TWIN STICK and CLASSIC.
5. Driving: enter, GAS pressure, BRAKE and reverse, H-BRAKE, steering, exit,
   horn, radio stations.
6. A job: phone, completion and failure; respect; wanted levels.
7. Church save, quit, relaunch, load; AUTOSAVE.
8. Pause from the menu, Control Center, the app switcher, background and
   return; relaunch.
9. A Bluetooth controller: connect and disconnect mid-game, overlay hiding.
10. Frame rate and temperature over a 20-minute session.

# Known issues

Last updated: 2026-12-01

1. **No physical-device run yet.** The development-signed device build exists
   and verifies, but no iPhone or iPad was connected while it was built. Device
   rendering, touch feel, simultaneous touches, performance, audio and
   lifecycle on hardware are unverified.
2. **The Simulator is too slow to play.** It renders OpenGL ES on the CPU: the
   intro and menus run at a few frames a second and a city takes minutes to
   start, with reG2's ambient occlusion pass alone taking several. Simulator
   runs prove function, never speed. `scripts/sim-seed-game-data.sh` turns
   ambient occlusion off for tests.
3. **No 3D sound.** reG2 loads OpenAL Soft at run time for its 3D SOUND
   option; it is not built for iOS yet, so the game uses its 2D mix. Music,
   radio and effects play through SDL's CoreAudio output.
4. **Changing the game data closes the app.** reG2 runs from the game folder and
   is loaded once, so a reimport or removal from the three-dot menu ends with
   **Close TheftPad**; open it again to continue.
5. **Simultaneous touches untested by automation.** XCUITest drives one finger
   at a time. Each stick and button tracks its own touch, as in SunPad, but
   stick + FIRE or GAS + steering together needs hands-on testing.
6. **reG2's network game is compiled in.** MULTIPLAYER stays in reG2's start
   menu; TheftPad does not test or support it.
7. **Upstream:** reG2's `port/packaging/deps.sh macos` fails its final
   `lipo -verify_arch` check with current Xcode after building everything;
   reG2 has never run its arm64 macOS build before (`port/docs/64bit.md`), and
   TheftPad's macOS reference run is the first such run recorded here.

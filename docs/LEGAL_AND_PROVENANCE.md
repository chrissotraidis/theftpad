# Legal and provenance

TheftPad is an unofficial, private compatibility and preservation project. It
runs Grand Theft Auto 2 natively on iPhone and iPad from a copy of the PC game
that its owner supplies on the device. It is not affiliated with or endorsed by
Rockstar Games or Take-Two Interactive. Grand Theft Auto and GTA2 are
trademarks of Take-Two Interactive.

## What this repository contains

| Part | Origin | Licence |
|---|---|---|
| `apple/`, `scripts/`, `cmake/`, `docs/` | Written for TheftPad; the touch overlay, menu and settings adapt SunPad's `SunPadGameOverlay` and `SunPadSettings` by the same author | AGPL-3.0-or-later (`LICENSE`) |
| `patches/reG2/` | TheftPad's changes to the platform layer in reG2’s `port/`, including iPad display resizing | AGPL-3.0-or-later under the reG2 port notice |
| App icon | Original AI-generated artwork (`apple/ios/Assets.xcassets/AppIcon.appiconset/PROVENANCE.md`) | Part of TheftPad |

TheftPad is AGPL-3.0-or-later because it modifies and links reG2's port code,
which reG2 licenses under the AGPL 3.0 or later with a "Based on reG2"
attribution (`port/NOTICE`). SunPad's GPL-3.0-or-later code is the same
author's and is relicensed here under the AGPL, which GPL 3.0 section 13
permits combining with.

## What it builds on

- **reG2** (`https://github.com/reG2-project/reG2`), pinned at
  `049db766aeafe257fe32656629dbeb3da4c54a9e`. Its `port/` (SDL3 platform layer,
  OpenGL ES renderer, menus, saves) is AGPL-3.0-or-later.
- **gta2_re** (`https://github.com/CriminalRETeam/gta2_re`), the decompilation of
  GTA2 PC version 10.5 that reG2 vendors in `Source/`. It has **no licence**:
  neither gta2_re nor reG2 grants rights to it, and reG2 says that code "is not
  ours to license". It reconstructs Rockstar's game code function by function.
- SDL 3.4.18, libbink, ENet, libarchive, unshield, zlib and xz under their own
  licences (`THIRD_PARTY_NOTICES.md`).

## Concrete concerns, recorded rather than resolved

1. **The game code has no licence.** Any build of TheftPad contains compiled
   gta2_re code. Using it privately on one's own devices is the owner's
   decision; distributing a build (an IPA, a TestFlight build, a release)
   passes on code that nobody has licensed. **Keep the repository and every
   build private** until that has been reviewed. TheftPad does not publish,
   release or submit anything.
2. **The AGPL applies to reG2-derived code.** Sharing a modified build, or
   letting others use it over a network, requires offering the corresponding
   source (this repository plus the pinned reG2 revision and patches).
3. **libbink is LGPL 2.1 and linked statically** into `reg2.framework`. The
   source that allows relinking is this repository and reG2's.
4. **Game data stays with its owner.** No GTA2 file (maps, styles, scripts,
   text, audio, music, movie, executables) is in this repository, in the app
   bundle or in any package the scripts produce. `.gitignore` excludes `ref/`
   and the game's file types, and `scripts/audit-ios-package.sh` rejects a
   package that contains one.
5. **App Store distribution is out of scope.** The unlicensed game code and the
   trademarks make it unsuitable without permission from the rights holders.

## Recipe-only distribution

The two PadMint recipe assets contain JSON build instructions and a checksum.
A player would also need access to this repository at the tagged revision.
The current six reG2 patches touch only `port/`. The iOS event pump applies
pending display changes after UIKit returns to the foreground. Earlier Git
history still contains patch context from `Source/winmain.cpp`. Use a
history-free export of the current tree for source review. Changing the
visibility of this repository would expose those earlier revisions.
The pinned upstream notice distinguishes its permission to combine the port
with the reconstructed game from permission to distribute the game code.
Review the source and patch contents separately from any proposed binary
distribution before changing this project's private status. [Upstream notice](https://github.com/reG2-project/reG2/blob/049db766aeafe257fe32656629dbeb3da4c54a9e/port/NOTICE)

## The owner's game data

The development copy is the author's Steam purchase of Grand Theft Auto 2
(Steam app 12180), kept in the ignored `ref/Grand Theft Auto 2` folder. It is
the 10.5-era data reG2 targets: the three cities' `.gmp`, `.sty` and `.scr`,
`fstyle.sty`, `nyc.gci`, the sound banks, English and Spanish text, the 22
`GTAudio` music tracks and `Movie/intro.bik`. TheftPad imports such a copy on
the device through reG2's own installer (`port/setup/install.cpp`); nothing is
downloaded, and no DRM or authentication is involved (the Steam release has
none to circumvent).

Pictures in `docs/readme/` show TheftPad's interface while the game runs from
that owned copy, with `docs/readme/city-backdrop.jpg` drawn over the game
(`scripts/readme-images.sh`). The backdrop is an original image generated
with OpenAI's image model for TheftPad. It shows a fictional city and no GTA2
artwork. Neither is part of any build.

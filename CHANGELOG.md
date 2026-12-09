# Changelog

All notable changes to this project will be documented in this file.

Reconstructed from this repository's git history: each release lists the
feature and fix commits it carried. Version bumps, screenshot additions
and CI syncs are left out.

## [1.4.2] - 2026-12-09

### Changed
- Picks up game-common 1.26.0: countdowns and timers measure fractions of a
  second (a round ends on time), and in the board zoom several short drags
  add up.

## [1.4.1] - 2026-12-09

### Changed
- Picks up game-common 1.25.0: board zoom with clue bands on every side,
  board refreshes through the screen.
- Thick grid lines from the shared Display setting (title-bar menu →
  Display) now reach the gaps between the tiles and the game-over frame.
  Thin grid lines draw exactly as before.

## [1.4.0] - 2026-12-09

### Added
- Daily Challenge (menu, and the Dashboard's daily rotation): the same 4×4
  game for everyone today, its new tiles drawn in the same order for every
  player (Undo does not change the next tile). Reaching 2048 solves it and
  ticks the Dashboard's Daily Challenge. Chosen again later in the day, it
  comes back as you left it, also after other games in between.
- Records (menu → Records): games that reached the winning tile, by size,
  the streak of days with one, and the best streak.

### Changed
- Picks up game-common 1.24.0: the shared Display setting (larger text,
  thicker grid lines, landscape controls on the left), Records and Daily
  Challenge solves, board zoom where cells are small.


## [1.3.8] - 2026-12-09

### Changed
- Picks up game-common 1.23.0: timers and play time stop while the reader
  sleeps, and a saved game that can no longer be read offers to start a new
  one instead of keeping the game from opening.

## [1.3.7] - 2026-12-09

### Changed
- Picks up game-common 1.22.1: the category table knows the games released
  on 2026-11-30. No change to this game.

## [1.3.6] - 2026-11-30

### Changed
- Picks up game-common 1.22.0: grid topology and hexagon drawing for the new
  board variants, and the Daily Challenge's board of the day. No change to
  this game.

## [1.3.5] - 2026-11-24

### Changed
- Picks up game-common 1.20.0: a deferred action no longer runs once the
  game is closed or a new game has started, and the game is saved a few
  seconds after a move instead of after every one, and at once on close,
  suspend or power-off.

## [1.3.4] - 2026-11-24

### Changed
- Picks up game-common 1.19.0: with the Dashboard installed, the title bar's
  close icon becomes a house that goes back to it.

## [1.3.3] - 2026-11-24

### Changed
- Picks up game-common 1.18.0: a status line cut off with "…" opens in full
  when tapped, so a long hint can be read.

## [1.3.2] - 2026-11-18

### Changed
- Picks up game-common 1.17.0 (a board redraw fix used by chess, binairo and
  tatami; no change in this game).

## [1.3.1] - 2026-11-12

### Changed
- Picks up game-common 1.16.0: games for two readers (new Two readers
  category) and the shared Start / Join dialog.

## [1.3.0] - 2026-11-05

### Fixed
- The 3×3 board can be won: it now wins at 512. A 2048 tile cannot be built
  on nine cells (merging two 1024s needs ten tiles on the board at once),
  so 3×3 games could only ever end in a loss. The rules say so too.

## [1.2.5] - 2026-11-04

### Fixed
- A game no longer crashes when an outdated plugin is installed alongside:
  shared modules left behind by an older plugin are replaced by this
  plugin's own copy instead of being used as they are.

## [1.2.4] - 2026-11-04

### Changed
- Uses less memory: the game loads when you open it, not when KOReader
  starts, so it no longer takes memory or startup time while unplayed.

## [1.2.3] - 2026-11-03

### Changed
- Picks up game-common 1.11.0: the shared on-screen keyboard (where used)
  gives every key the same letter size, and the no-repeat history helper.

## [1.2.2] - 2026-11-02

### Changed
- Picks up game-common 1.10.0: the shared Tools → Games menu also lists
  the games' new "· multiplayer" entries under Party & quiz.

## [1.2.1] - 2026-11-02

### Changed
- Listed under **Tools → Games**, grouped by category, instead of its own
  entry in the Tools menu (game-common 1.9.1).

## [1.2.0] - 2026-10-30

### Changed
- Redesigned play screen. The board fills the room the title bar and controls
  leave, with one edge instead of the frame's second outline around its own
  grey background, and the four small arrow buttons became a full-width action
  bar.
- The status line reads "4×4 · Score: … · Best: …" and wraps in landscape
  instead of being cut off. The "Max" part is gone: the board already shows
  the largest tile.
- The size entry in the title-bar menu reads "Size: 4×4" instead of a bare
  "4×4".
- Once the board is stuck, the action bar shows New game and Undo in place of
  the arrows, so the next round (or taking back the losing move) no longer
  needs the menu.
- The rules mention the arrow buttons as well as swiping.

### Fixed
- Tile numbers overflowed their tiles on high-DPI screens: their size was a
  fixed fraction of the tile, which `Font:getFace()` then scaled again by DPI.
  Each digit count now gets the largest size that fits, including a smaller
  one for five-digit tiles (65536), and the "Game over" banner is fitted the
  same way.

## [1.1.16] - 2026-10-07

### Fixed
- The Tools menu entry is translated again. `main.lua` took `_` from
  KOReader's `gettext`, which knows nothing of this plugin's strings, so the
  menu label stayed English while the game's own screen, which goes through
  `i18n`, was translated. `_` now comes from `i18n` here too.


## [1.1.15] - 2026-10-01

### Fixed
- Picks up game-common v1.5.0. Play statistics were recorded under a key no
  tool could match: `ReaderUI`/`FileManager:registerModule()` rewrite a plugin
  instance's `name` to `reader<id>` / `filemanager<id>` right after it is
  built, so this game's sessions were split across two rows and neither
  carried its plugin id. Rows written under the old keys are merged back on
  first read. The same release brings the `stopPlugin()` /
  `deletePluginSettings()` hooks KOReader 2026.07 calls when a plugin is
  deleted from the device (PR #15240).

  No change to this plugin's own code -- it inherits all of it from the
  shared library.

## [1.1.14] - 2026-08-05

### Added
- Add ES and DE translations

### Changed
- Add screenshot to README
- Add issue/PR templates and CONTRIBUTING.md

## [1.1.13] - 2026-08-04

### Changed
- Symlink common/ to shared game-common

## [1.1.11] - 2026-07-29

### Fixed
- Drop deprecated name field from _meta.lua

## [1.1.10] - 2026-07-29

### Fixed
- Keep score centered under board across width changes

## [1.1.8] - 2026-07-28

### Changed
- Add GPL-3.0 LICENSE

## [1.1.5] - 2026-07-21

### Added
- Own translations locally instead of via game-common

## [1.1.3] - 2026-07-15

### Added
- Adopt TitleBar header, sync common/ with game-common

## [1.1.2] - 2026-07-13

### Fixed
- OnBoardSwipe gesture arg was nil (crash on swipe) (v1.1.2)

## [1.1.1] - 2026-07-10

### Changed
- Remove ../game-common/ fallback from package.path

### Fixed
- Gesture tap detection (GestureRange range function)

## [1.1.0] - 2026-07-08

### Added
- I18n FR/EN translation + bump to 1.1.0

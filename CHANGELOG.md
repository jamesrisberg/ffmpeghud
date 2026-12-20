# Changelog

All notable changes to ffmpegHUD are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/); the current version is in [VERSION](VERSION).

## [Unreleased]

## [0.4.1] - 2026-12-20

### Fixed
- Rebuilt against HUDKit 0.6.1 (`HUDParking.restFrame` now anchors oversized frames to the top edge so the drag bar stays reachable).

## [0.4.0] - 2026-12-16

### Added
- Commands for MacHUD's search bar and Shortcuts page: Show ffmpegHUD (`⌃⌥F`) and Cancel All ffmpeg Jobs (with confirmation).

### Changed
- MacHUD now manages ffmpegHUD's shortcut while running; ffmpegHUD falls back to its default `⌃⌥F` when run standalone (HUDKit contract 0.6).

## [0.3.4] - 2026-11-14

### Changed
- Updated shared window handling with HUDKit 0.5.3.

## [0.3.3] - 2026-11-14

### Fixed
- Panels recover onto the current desktop when macOS leaves them on another desktop,
  while keeping keyboard focus in the app you are using.

## [0.3.2] - 2026-10-29

### Fixed
- Rebuilt with HUDKit 0.5.1 so animated hover shows retry desktop recovery when macOS
  still considers the panel open on another desktop or a hide is in progress. Hovering
  keeps focus in the app you are using.

## [0.3.1] - 2026-10-13

### Changed
- The panel's frosted backdrop is now the Mac's own blur of what is behind it under a light
  tint, the same as the rest of the MacHUD family.

### Fixed
- The panel is already frosted when a desktop switch lands, instead of showing opaque for a
  moment first.

## [0.3.0] - 2026-10-02

### Fixed
- `--snapshot` draws the panel only: it no longer starts the control socket under the app's default name (which clashed with the running app), registers the hotkey or adds a second menu bar icon.

## [0.2.0] - 2026-09-29

### Changed
- Built with HUDKit 0.2.0: `hello` reports contract version 0.2.0, and a socket request's
  `args` values that are JSON objects or arrays reach the app as JSON text.

## [0.1.0] - 2026-09-27

### Added
- `ffmpegHUDKit` (no UI): preset catalog (Convert format, Compress, Resize, Trim, Make a GIF,
  Extract audio, Remove audio, Change speed, Thumbnail, Join clips, Rotate / flip, Crop to
  aspect, Web-ready MP4, Change container, Normalize loudness), argv builder (never a shell;
  ffmpeg runs with `-n`), never-overwrite output naming, ffprobe media info, progress parsing,
  runner and a job queue that runs `jobs.concurrent` jobs at once; Cancel and Quit stop ffmpeg
  and remove partial outputs.
- Hover panel `tools` on HUD glass (Control-Option-F, menu bar, MacHUD dock): drop zone with
  ffprobe details, preset list (recent first, search, video-only presets dimmed for audio),
  prefilled form that marks encoders this ffmpeg lacks, live command preview with copy, jobs
  with progress, Cancel, Reveal and errors; 44 pt compact drop tile with a running-jobs badge
  and progress ring; parked mode. Dismiss hides, never quits.
- MacHUD contract through HUDKit: manifest (`xyz.machud.ffmpeghud`, dock `order` 3,
  `acceptsFileDrop`), settings schema (`output.folder`, `output.customFolder`, `naming.suffix`,
  `keepOriginal`, `jobs.concurrent`), `action drop|run|jobs|cancel|presets|snapshot`; slides out
  of the dock edge and never takes key on hover. Drops accept `file://` segments and decode
  HUDKit's `HUDDrop` encoding.
- Menu bar consolidation: while MacHUD runs, the app's menu appears in MacHUD's status menu
  (`menu`, `menu-invoke`) and its own icon hides; `menuBar.consumed` (default `true`) is kept in
  `<home>/menubar.json`. `hello` reports `statusItem`.
- App icon and menu bar icon from the MacHUD family set (`AppIcon.icns`, `MenuBarIcon.png`/`@2x`),
  with the SF Symbol `film.stack` as the fallback.
- `ffmpeghud` CLI: `drop`, `run` (with `wait=1`), `jobs`, `cancel`, `presets`, `watch`, plus the
  HUDKit verbs.
- `--snapshot <png>` (with `--snapshot-mode`, `--snapshot-delay`, `--drop`, `--preset`, `--run`)
  and `FFMPEGHUD_HOME` / `_SOCKET` / `_NO_HOTKEYS` isolation for testing.
- Repo layout per HUDKit's docs/CONVENTIONS.md: targets `ffmpegHUDKit`, `ffmpegHUD`,
  `ffmpegHUDCLI`, `ffmpegHUDKitTests`, `ffmpegHUDTests`; `build.sh` / `install.sh` call HUDKit's
  shared scripts; CI runs `swift test` on macOS.

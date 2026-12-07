# Changelog

All notable changes to AudioPilote.
Format based on [Keep a Changelog](https://keepachangelog.com/),
versioning follows [SemVer](https://semver.org/).

## [0.4.0] - 2026-12-07

### Changed

- Native Liquid Glass on macOS 26 and later. The binary recorded macOS 13 as its SDK version, which kept the app in compatibility mode with the old look. It now records the real SDK, so the popover, slider, toggle and menus use the system Liquid Glass.
- macOS 27: the Input/Output switcher uses the new tabs style (VoiceOver announces it as tabs).
- No material layered on top of the popover's glass anymore: the volume and settings blocks use a plain system fill, with corners concentric to the popover. Unchanged before macOS 26.
- The default-device highlight is now a capsule, concentric with the device circle.
- Building now requires Xcode 27 (the Command Line Tools alone can no longer build the app with the macOS 27 SDK).

### Fixed

- No more separator lines between devices.
- No focus ring on the help button when the popover opens.
- VoiceOver labels on every icon-only button.

## [0.3.1] - 2026-06-16

### Changed

- Clearer automatic-switching control: a title, a short menu (Off / Fallback / Top priority) and a one-line description of the selected mode. Fixes a cramped display.

## [0.3.0] - 2026-06-16

### Added

- Ignore a device: hide it from the list (hover the row, click the eye icon). Ignored devices appear in a collapsible section and can be restored.
- Auto-switch now has three modes, independent per input and output: Off, Fallback only (switch only when the active device disconnects, without stealing focus), and Always top priority (the previous behavior).

## [0.2.3] - 2026-06-16

### Added

- "Move to top" button on each device row, shown on hover

### Fixed

- Reordering: the row tap that set the default device was blocking drag, so reordering did nothing. It now works. Set a device as default by clicking its circle instead.

## [0.2.2] - 2026-06-16

### Added

- English and French localization, following the macOS system language

## [0.2.1] - 2026-06-16

### Added

- Application icon (Finder, Launchpad, Spotlight)

## [0.2.0] - 2026-06-15

### Added

- Context-aware volume slider (output volume, input gain)
- Real-time input level meter, triggered per input by a button
- Right-click menu on the menu-bar icon (Quit)
- Help and contact link to hugo-thiphaine.fr in the header
- Restyle inspired by Liquid Glass (translucent materials, default-device highlight)
- "dev" badge when the app is not running from the Applications folder

### Fixed

- Filtered out noise devices (no name, name equal to the UID, system aggregates)
- Smoother level meter (60 fps display, no more half-second lag)
- List scrolls back to the top when switching tabs

## [0.1.0] - 2026-06-15

First release (MVP).

### Added

- Menu-bar app (NSStatusItem + SwiftUI popover), no Dock icon
- Input and Output tabs
- Drag-to-reorder list defining the priority order
- Auto-switch to the highest-priority available device, independently enabled
  for input and output
- Cascading fallback on disconnect, following the priority order
- Manual switch on click (promote to top when auto-switch is on)
- Offline devices remembered and shown greyed out
- Launch at login via SMAppService
- Persistence of order and settings (UserDefaults)
- Build without Xcode (Swift Package Manager + Command Line Tools), ad-hoc signing

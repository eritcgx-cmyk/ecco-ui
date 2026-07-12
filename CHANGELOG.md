# Changelog

All notable changes to the Ecco UI library are documented in this file.

---

## [1.1.0] - 2026-07-12

### Added
- Reorganized codebase into clean, modular files inside the `/src` directory.
- Dynamic custom module `import` bootstrapper in `src/init.lua` loaded via `loader.lua`.
- Proxy objects and read-only metatables for `Window`, `Tabs`, and reserved system tabs (`Home`, `Movement`, `Settings`).
- Layout-level protection guards in `Components.lua` to block post-initialization UI injection into protected pages.
- Fallback remote configurations downloading from GitHub `/configs/default.json` if local saves are absent.
- Dynamic theme loading from `/themes` directory.
- Full API compatibility matching the Luna UI suite schema structure.
- Created `Sakura.json` and `Midnight.json` theme presets.

---

## [1.0.1] - 2026-07-12

### Fixed
- Fixed bug where custom themes threw a shadow transparency error on load if the value was nil.
- Resolved toggle state flags failing to persist correctly on script reload.

---

## [1.0.0] - 2026-07-11

### Added
- Initial release featuring the premium glassmorphic dock taskbar design.
- Built-in movement physics showcasing WalkSpeed, JumpPower, Fly, and NoClip controls.
- Settings system for switching themes, modifying accent colors, and toggling blur/animations.

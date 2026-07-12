# Changelog

All notable changes to this project will be documented in this file.

## [1.1.0] - 2026-07-12

### Added
- Reorganized codebase into clean, modular files inside the `/src` directory.
- Dynamic custom module `import` bootstrapper in `src/init.lua` loaded via `loader.lua`.
- Proxy objects and read-only metatables for `Window`, `Tabs`, and reserved system tabs (`Home`, `Movement`, `Settings`).
- Layout-level protection guards in `Components.lua` to block post-initialization UI injection into protected pages.
- Fallback remote configurations downloading from GitHub `/configs/default.json` if local saves are absent.
- Dynamic theme loading from `/themes` directory.
- Full API compatibility matching the Luna UI suite schema structure.

# Changelog

All notable changes to Ecco UI are documented here.

## [1.1.0] - 2026-06-14
### Added
- Read-only proxies on protected system tabs (Home, Movement, Settings)
- Layout guards preventing component injection into reserved frames
- GitHub-hosted config remote fallback for `configs/default.json`

### Changed
- Migrated internal build to modular source files ahead of obfuscation step
- Tightened slider snap rounding to respect `Increment` exactly at range boundaries

### Fixed
- Toggle flag not persisting correctly across executor reloads
- Dropdown multi-select occasionally dropping the last selected option on close

## [1.0.1] - 2026-05-02
### Fixed
- Keybind listener not unbinding old key when `CurrentBind` changed at runtime
- Color picker RGB sliders desyncing from hex input field

## [1.0.0] - 2026-04-18
### Added
- Initial public release
- Full component suite: Button, Toggle, Slider, Dropdown, Color Picker, Input, Keybind, Label, Paragraph, Section, Divider, Progress Bar, Group Box, Container, Badge, Image Button, Search Bar
- Dark and Light built-in themes
- Local JSON config persistence

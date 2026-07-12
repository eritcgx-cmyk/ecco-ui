# Contributing to Ecco UI

Thanks for taking the time to contribute. A few notes before you open an issue or PR.

## Reporting a bug

Open an issue with:
- Executor + version you're running (Synapse X, Krnl, Wave, Delta, Volt, etc.)
- The exact error text from the console, if any
- A minimal repro snippet — just the `CreateWindow` / component call that breaks, not your whole script

## Requesting a feature

Open an issue tagged `enhancement`. Describe the use case, not just the API shape you want — it helps us fit it into the existing component model instead of bolting on something inconsistent.

## Contributing a theme

Themes are plain JSON and are the easiest thing to contribute without touching any core code.

1. Copy `themes/Oceanic.json` as a starting template
2. Fill in the color tokens (background, accent, text, border, shadow)
3. Test it locally by pointing `ThemeTab:BuildThemeSection()` at your local file before submitting
4. Open a PR against `themes/` only — one theme per PR

## What we don't accept

- PRs against the compiled/obfuscated distributable (`ecco_dock_ui_obf.lua`) — this file is generated, not hand-edited. Source changes happen upstream and get rebuilt into this file on release.
- Reverse-engineered or de-obfuscated re-uploads of the library core.

## Code style (for theme JSON / config contributions)

- 2-space indentation
- Keys in `PascalCase` to match existing theme files
- No trailing commas

## Release process

Maintainers cut a release by bumping `CHANGELOG.md`, rebuilding the obfuscated distributable, and tagging the commit. Community contributions to core UI behavior go through the private development repo before being folded into a release here.

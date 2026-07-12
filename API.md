# Ecco UI — API Reference

This document lists every public method, its parameters, and its return value.
No implementation details are included — the library is distributed as a
compiled build, and this reference exists so integrators can use the API
without needing to see how it's built.

---

## Ecco (root)

### `Ecco:CreateWindow(options) -> Window`
Creates and returns the main window instance.

| Field | Type | Required | Description |
|---|---|---|---|
| `Name` | string | yes | Window title |
| `LoadingEnabled` | bool | no | Show loading splash on init |
| `LoadingTitle` | string | no | Splash title text |
| `LoadingSubtitle` | string | no | Splash subtitle text |
| `ConfigSettings` | table | no | `{ RootFolder, ConfigFolder }` for save/load |
| `KeySystem` | bool | no | Enable key-gate before window opens |
| `KeySettings` | table | no | `{ Title, Subtitle, Note, SaveKey, Key, SecondAction }` |

### `Ecco:Notification(options) -> void`
Shows a toast notification.

| Field | Type | Required |
|---|---|---|
| `Title` | string | yes |
| `Content` | string | yes |
| `Icon` | string (`success`\|`info`\|`warning`\|`error`) | no |
| `Duration` | number (seconds) | no |

---

## Window

### `Window:CreateTab(options) -> Tab`
| Field | Type | Required |
|---|---|---|
| `Name` | string | yes |
| `Icon` | string (emoji or asset id) | no |

### `Window:CreateHomeTab(options) -> void`
Populates the built-in, protected Home tab.

| Field | Type | Required |
|---|---|---|
| `SupportedExecutors` | string[] | no |
| `DiscordInvite` | string | no |

---

## Tab

### `Tab:CreateButton(options) -> Component`
`{ Name, Description, Callback }`

### `Tab:CreateToggle(options, flag) -> Component`
`{ Name, Description, CurrentValue, Callback }`, `flag: string` (config key)

### `Tab:CreateSlider(options, flag) -> Component`
`{ Name, Range: {min, max}, Increment, CurrentValue, Callback }`, `flag: string`

### `Tab:CreateDropdown(options, flag) -> Component`
`{ Name, Description, Options: string[], CurrentOption, MultipleOptions: bool, Callback }`, `flag: string`

### `Tab:CreateColorPicker(options, flag) -> Component`
`{ Name, Color, Flag, Callback }`, `flag: string`

### `Tab:CreateInput(options, flag) -> Component`
`{ Name, PlaceholderText, CurrentValue, Callback }`, `flag: string`

### `Tab:CreateBind(options, flag) -> Component`
`{ Name, CurrentBind, Callback, OnChangedCallback }`, `flag: string`

### `Tab:CreateLabel(options) -> Component`
`{ Text, Style: 1|2|3 }` — 1=Default, 2=Info, 3=Warning

### `Tab:CreateParagraph(options) -> Component`
`{ Title, Text }`

### `Tab:CreateSection(name: string) -> Component`

### `Tab:CreateDivider() -> Component`

### `Tab:CreateProgressBar(label: string, defaultPercent: number) -> Component`

### `Tab:CreateGroupBox(title: string) -> GroupBox`

### `Tab:CreateContainer(height: number) -> Container`

### `Tab:CreateBadge(label: string, badgeText: string, color) -> Component`

### `Tab:CreateImageButton(assetId: string, callback: function) -> Component`

### `Tab:CreateSearchBar(placeholder: string, callback: function) -> Component`

---

## Built-in Helpers

### `ThemeTab:BuildThemeSection() -> void`
Adds theme selector, accent picker, animation/blur toggles to the given tab.

### `ConfigTab:BuildConfigSection() -> void`
Adds save / load / reset profile buttons to the given tab.

---

## Protected System Pages

These tabs are reserved and cannot be modified via the public API:

| Tab | Description |
|---|---|
| Home | Full component showcase |
| Movement | WalkSpeed, JumpPower, Fly, NoClip, Presets |
| Settings | Theme, Accent, Scale, Blur, Config Save/Load, Credits |

Calling any `Create*` method against a protected tab raises:
```
"Cannot modify protected system tab '<TabName>'"
```

---

## Default Keybinds

| Action | Default Key |
|---|---|
| Hide / Show UI | `RightControl` |

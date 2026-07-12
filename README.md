# Ecco UI

> A premium glassmorphic Roblox UI library — dock-style taskbar, smooth animations, full component suite.

![Version](https://img.shields.io/badge/version-1.1.0-blue)
![License](https://img.shields.io/badge/license-All%20Rights%20Reserved-red)

---

## 📦 Installation & Setup

Ecco UI is packaged as a professional GitHub repository suitable for direct integration with Roblox executors and Studio.

### Method 1: Loadstring Bootstrap (Recommended for Executors)
Add this **one line** to the top of your script to load Ecco UI dynamically from GitHub:
```lua
local Ecco = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USERNAME/ecco-ui/main/loader.lua"))()
```

### Method 2: Single-File Distribution (Offline/Local)
Copy the unified unobfuscated [ecco_dock_ui.lua](ecco_dock_ui.lua) directly into your script environment.

---

## 🚀 Quick Start Guide

Here is a minimal guide to launching a window and creating a simple interaction tab:

```lua
local Ecco = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USERNAME/ecco-ui/main/loader.lua"))()

local Window = Ecco:CreateWindow({
    Name            = "Quick Start",
    LoadingEnabled  = true,
    LoadingTitle    = "Initializing",
    LoadingSubtitle = "Ecco UI v1.1.0"
})

local Tab = Window:CreateTab({ Name = "Main", Icon = "⚡" })

Tab:CreateButton({
    Name = "Trigger Notification",
    Callback = function()
        Ecco:Notification({
            Title = "Hello!",
            Content = "You clicked the quick start button.",
            Icon = "success"
        })
    end
})
```

---

## 📖 API Documentation & Schema

For the complete API reference including options, arguments, return structures, and default values, see the official [docs/API.md](docs/API.md) document.

---

## 🧩 Component Suite

Ecco UI provides a complete set of widgets:

| Widget | Method | Description |
|---|---|---|
| **Button** | `CreateButton({Name, Description, Callback})` | Text click button with ripple animations. |
| **Toggle** | `CreateToggle({Name, Description, CurrentValue, Callback}, flag)` | Switch toggle with local config saving. |
| **Slider** | `CreateSlider({Name, Range, Increment, CurrentValue, Callback}, flag)` | Snap slider. |
| **Dropdown** | `CreateDropdown({Name, Description, Options, CurrentOption, MultipleOptions, Callback}, flag)` | Multi/single select scrolling lists. |
| **Color Picker** | `CreateColorPicker({Name, Color, Flag, Callback}, flag)` | Full RGB slider palette. |
| **Input** | `CreateInput({Name, PlaceholderText, CurrentValue, Callback}, flag)` | Text input box. |
| **Keybind** | `CreateBind({Name, CurrentBind, Callback, OnChangedCallback}, flag)` | Hotkey listener. |
| **Label** | `CreateLabel({Text, Style})` | Labels: `1` (Default), `2` (Info), `3` (Warning). |
| **Paragraph** | `CreateParagraph({Title, Text})` | Formatted multi-line text container. |
| **Section** | `CreateSection("Name")` | Group label header. |
| **Divider** | `CreateDivider()` | Clean separator line. |
| **Progress Bar**| `CreateProgressBar("Label", defaultPercent)` | Visual percentage indicators. |
| **Group Box** | `CreateGroupBox("Title")` | Sub-layout card container. |
| **Container** | `CreateContainer(height)` | Scrolling list frame. |
| **Badge** | `CreateBadge("Label", "badgeText", color)` | Status pills. |
| **Image Button**| `CreateImageButton(imageId, callback)` | Graphic buttons. |
| **Search Bar** | `CreateSearchBar(placeholder, callback)` | Filter bar. |

---

## 🎨 Theme System

Ecco UI has a responsive theme manager. You can load or change themes at runtime:
- **Core Themes**: `Dark` and `Light` are pre-compiled within the library code.
- **Custom Themes**: Custom JSON layouts (like [themes/Oceanic.json](themes/Oceanic.json)) can be fetched dynamically.

```lua
-- Add a theme configuration section to any tab
ThemeTab:BuildThemeSection()
```

---

## 💾 Configuration System

Persist settings across executions:
- **Local Persistence**: Writes JSON profiles locally (e.g. `EccoUI/default.json`).
- **Remote Fallback**: If no local profiles exist on disk, the library fetches defaults from the GitHub repository (`configs/default.json`).

```lua
-- Add save/load profile buttons to any tab
ConfigTab:BuildConfigSection()
```

---

## 🔒 Protected System Pages

These tabs are owned entirely by Ecco UI and **cannot be modified by developers**:

| Tab | Description |
|-----|-------------|
| 🏠 Home | Full component showcase |
| 🏃 Movement | WalkSpeed, JumpPower, Fly, NoClip, Presets |
| ⚙️ Settings | Theme, Accent, Scale, Blur, Config Save/Load, Credits |

All modifications to reserved layouts or parent frames are blocked:
```
"Cannot modify protected system tab 'Home'"
"Cannot inject custom UI into protected pages."
```

---

## 📷 Screenshots & Visuals

Here is the premium glassmorphic interface layout:

```
+--------------------------------------------+
|  Ecco Showcase                             |
+--------------------------------------------+
|                                            |
|   [ Home Showcase / Exploits Panels ]      |
|                                            |
|                                            |
+--------------------------------------------+
|         [ 🏠 ]  [ 🏃 ]  [ ⚙️ ]  [ 📄 ]       |
+--------------------------------------------+
```

---

## ⏳ Version History

* **v1.1.0 (Current)**:
  - Shifted to modular source files in `/src`.
  - Added read-only proxies and layout guards.
  - Implemented GitHub config remote fallback.
* **v1.0.0**:
  - Legacy unified single-file release.

---

## 📜 Credits & License

Ecco UI is designed and maintained by the official Ecco UI development team. Distributed under the terms of the custom LICENSE file.

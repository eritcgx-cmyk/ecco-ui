# Ecco UI

> A premium glassmorphic Roblox UI library — dock-style taskbar, smooth animations, full component suite.

![Version](https://img.shields.io/badge/version-1.1.0-blue)
![License](https://img.shields.io/badge/license-All%20Rights%20Reserved-red)

<p align="center">
  <img src="ecco_showcase.png" alt="Ecco UI Showcase" width="500"/>
</p>

---

## 🚀 Quick Start (Loadstring)

Add this **one line** at the top of your script to load Ecco UI:

```lua
local Ecco = loadstring(game:HttpGet("https://raw.githubusercontent.com/eritcgx-cmyk/ecco-ui/main/loader.lua", true))()
```

---

## 📖 Full Usage Example

```lua
local Ecco = loadstring(game:HttpGet("https://raw.githubusercontent.com/eritcgx-cmyk/ecco-ui/main/loader.lua", true))()

local Window = Ecco:CreateWindow({
    Name            = "My Hub",
    LoadingEnabled  = true,
    LoadingTitle    = "My Hub",
    LoadingSubtitle = "by YourName",
    ConfigSettings = {
        RootFolder   = nil,
        ConfigFolder = "MyHub",
    },
    KeySystem  = false,
    KeySettings = {
        Title    = "Key Required",
        Subtitle = "Enter your key",
        Note     = "Get your key from our Discord!",
        SaveKey  = true,
        Key      = {"your-key"},
        SecondAction = {
            Enabled   = true,
            Type      = "Link",
            Parameter = "https://your-key-link.com"
        }
    }
})

-- Built-in Home tab
Window:CreateHomeTab({
    SupportedExecutors = { "Synapse X", "Krnl", "Wave", "Delta", "Volt" },
    DiscordInvite = "your-discord-code",
})

-- Custom developer tab
local Tab = Window:CreateTab({ Name = "Player", Icon = "🧍" })

Tab:CreateButton({
    Name     = "Do Something",
    Callback = function() print("clicked!") end
})

Tab:CreateToggle({
    Name         = "God Mode",
    CurrentValue = false,
    Callback     = function(v) print("Toggle:", v) end
}, "GodMode")

Tab:CreateSlider({
    Name         = "Walk Speed",
    Range        = {16, 200},
    Increment    = 2,
    CurrentValue = 16,
    Callback     = function(v)
        game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = v
    end
}, "WalkSpeed")
```

See [`example_usage.lua`](example_usage.lua) for the full documented API reference.

---

## 🧩 Components

| Component | API Method |
|-----------|------------|
| Button | `Tab:CreateButton({ Name, Callback })` |
| Toggle | `Tab:CreateToggle({ Name, CurrentValue, Callback }, flag)` |
| Slider | `Tab:CreateSlider({ Name, Range, Increment, CurrentValue, Callback }, flag)` |
| Dropdown | `Tab:CreateDropdown({ Name, Options, CurrentOption, MultipleOptions, Callback }, flag)` |
| Color Picker | `Tab:CreateColorPicker({ Name, Color, Flag, Callback }, flag)` |
| Input / TextBox | `Tab:CreateInput({ Name, PlaceholderText, CurrentValue, Callback }, flag)` |
| Keybind | `Tab:CreateBind({ Name, CurrentBind, Callback, OnChangedCallback }, flag)` |
| Label | `Tab:CreateLabel({ Text, Style })` — Style: 1=Default, 2=Info, 3=Warning |
| Paragraph | `Tab:CreateParagraph({ Title, Text })` |
| Section | `Tab:CreateSection("Section Name")` |
| Divider | `Tab:CreateDivider()` |
| Progress Bar | `Tab:CreateProgressBar("Label", defaultPercent)` |
| Group Box | `Tab:CreateGroupBox("Title")` |
| Container | `Tab:CreateContainer(height)` |
| Badge | `Tab:CreateBadge("Label", "text", color)` |
| Image Button | `Tab:CreateImageButton(assetId, callback)` |
| Search Bar | `Tab:CreateSearchBar(placeholder, callback)` |

---

## 🔒 Protected System Pages

These tabs are built-in and **cannot be modified by developers**:

| Tab | Description |
|-----|-------------|
| 🏠 Home | Full component showcase |
| 🏃 Movement | WalkSpeed, JumpPower, Fly, NoClip, Presets |
| ⚙️ Settings | Theme, Accent, Scale, Blur, Config Save/Load, Credits |

Attempting to add components to these tabs will throw a hard error:
```
"Cannot modify protected system tab 'Home'"
```

---

## 🎨 Built-in Helpers

```lua
-- Add a theme selector + accent picker + animation/blur toggles to any tab
ThemeTab:BuildThemeSection()

-- Add save/load/reset profile buttons to any tab
ConfigTab:BuildConfigSection()

-- Send a notification toast
Ecco:Notification({
    Title    = "Success",
    Icon     = "success",   -- "success" | "info" | "warning" | "error"
    Content  = "Your action completed.",
    Duration = 4
})
```

---

## ⌨️ Default Keybinds

| Action | Default Key |
|--------|-------------|
| Hide / Show UI | `RightControl` |

Configurable from the built-in Settings tab.

---

## 🗂️ Files

| File | Purpose |
|------|---------|
| `ecco_dock_ui.lua` | Raw unobfuscated source |
| `ecco_dock_ui_obf.lua` | **Encrypted distributable** (use this in your loadstring) |
| `loader.lua` | One-line loadstring snippet |
| `example_usage.lua` | Full documented API usage template |
| `obfuscate.js` | Build tool — re-run to re-encrypt source |

---

## 🔧 Rebuilding the Obfuscated File

If you update `ecco_dock_ui.lua`, re-run the obfuscator:

```bash
node obfuscate.js
```

Then push `ecco_dock_ui_obf.lua` to GitHub.

---

## 📜 License

All rights reserved. This library may not be copied, modified, or redistributed without permission.

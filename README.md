# Ecco UI

> A premium glassmorphic Roblox UI library — dock-style taskbar, smooth animations, full component suite.

![Version](https://img.shields.io/badge/version-1.1.0-blue)
![License](https://img.shields.io/badge/license-All%20Rights%20Reserved-red)



## 📦 Installation & Setup

Ecco UI is distributed as a compiled, obfuscated build. This repository is the
single source of truth for the loadstring — no raw source is published here
or anywhere else.

### Quick Start (Loadstring)

Add this **one line** to the top of your script:

```lua
local Ecco = loadstring(game:HttpGet("https://raw.githubusercontent.com/eritcgx-cmyk/ecco-ui/main/loader.lua", true))()
```

### Full Usage Example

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
    }
})

Window:CreateHomeTab({
    SupportedExecutors = { "Synapse X", "Krnl", "Wave", "Delta", "Volt" },
    DiscordInvite = "your-discord-code",
})

local Tab = Window:CreateTab({ Name = "Player", Icon = "🧍" })

Tab:CreateButton({
    Name     = "Do Something",
    Callback = function() print("clicked!") end
})
```

See [`API.md`](./API.md) for the full method reference.

---

## 🗂️ Files

| File | Purpose |
|---|---|
| `ecco_dock_ui_obf.lua` | Compiled distributable — loaded via `loader.lua`. This is the only script artifact in this repo. |
| `loader.lua` | One-line bootstrap used in the quick-start snippet above. |
| `API.md` | Full public API reference (signatures only — no implementation). |
| `CONTRIBUTING.md` | How to report bugs, request features, or contribute a theme. |
| `CHANGELOG.md` | Version history. |
| `themes/` | JSON theme definitions, loadable at runtime. |

No unobfuscated source is published in this repository. Core library changes
are developed privately, rebuilt, and released here as compiled updates.

---

## 📜 License

All rights reserved. Ecco UI may not be copied, modified, decompiled, or
redistributed without explicit permission from the author.

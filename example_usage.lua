-- ==============================================================
--             ECCO UI - Public API Usage Template
--   Replace YOUR_USERNAME in the URL with your GitHub username
-- ==============================================================
local Ecco = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USERNAME/ecco-ui/main/ecco_dock_ui_obf.lua", true))()

-- ---- Window ------------------------------------------------------------------
local Window = Ecco:CreateWindow({
    Name            = "My Hub",
    LoadingEnabled  = true,
    LoadingTitle    = "My Hub",
    LoadingSubtitle = "by YourName",
    ConfigSettings = {
        RootFolder   = nil,      -- optional: for multi-script hubs
        ConfigFolder = "MyHub",  -- folder name for saved profiles
    },
    KeySystem  = false,
    KeySettings = {
        Title     = "Key Required",
        Subtitle  = "Enter your key to continue",
        Note      = "Get your key from our Discord!",
        SaveKey   = true,
        Key       = {"your-key-here"},
        SecondAction = {
            Enabled   = true,
            Type      = "Link",
            Parameter = "https://your-key-link.com"
        }
    }
})

-- ---- Home Tab (built-in, auto-created) --------------------------------------
Window:CreateHomeTab({
    SupportedExecutors = {
        "Synapse X", "Krnl", "Fluxus", "Wave", "Delta", "Volt"
    },
    DiscordInvite = "your-discord-code",   -- e.g. discord.gg/XXXXXX
})

-- ---- Custom Tab -------------------------------------------------------------
local Tab = Window:CreateTab({ Name = "Player", Icon = "🧍" })

-- ---- Notification -----------------------------------------------------------
Ecco:Notification({
    Title    = "Hub Loaded",
    Icon     = "success",    -- "success" | "info" | "warning" | "error"
    Content  = "Welcome! Your hub has loaded successfully.",
    Duration = 4
})

-- ---- Button -----------------------------------------------------------------
local Button = Tab:CreateButton({
    Name        = "Do Something",
    Description = nil,
    Callback    = function()
        print("Button clicked!")
    end
})

-- ---- Toggle -----------------------------------------------------------------
local Toggle = Tab:CreateToggle({
    Name         = "Enable Feature",
    Description  = nil,
    CurrentValue = false,
    Callback     = function(Value)
        print("Toggle:", Value)
    end
}, "FeatureToggle")

-- ---- Section + Divider -------------------------------------------------------
Tab:CreateSection("Movement Settings")
Tab:CreateDivider()

-- ---- Slider -----------------------------------------------------------------
local Slider = Tab:CreateSlider({
    Name         = "Walk Speed",
    Range        = {16, 200},
    Increment    = 2,
    CurrentValue = 16,
    Callback     = function(Value)
        local char = game.Players.LocalPlayer.Character
        if char and char:FindFirstChildOfClass("Humanoid") then
            char:FindFirstChildOfClass("Humanoid").WalkSpeed = Value
        end
    end
}, "WalkSpeed")

-- ---- Color Picker -----------------------------------------------------------
local ColorPicker = Tab:CreateColorPicker({
    Name     = "Highlight Color",
    Color    = Color3.fromRGB(79, 140, 255),
    Flag     = "HighlightColor",
    Callback = function(Value)
        print("Color:", math.floor(Value.R*255), math.floor(Value.G*255), math.floor(Value.B*255))
    end
}, "HighlightColor")

-- ---- Input / Textbox --------------------------------------------------------
local Input = Tab:CreateInput({
    Name            = "Chat Message",
    Description     = nil,
    PlaceholderText = "Type a message...",
    CurrentValue    = "",
    Numeric         = false,
    MaxCharacters   = nil,
    Enter           = false,
    Callback        = function(Text)
        print("Input:", Text)
    end
}, "ChatMsg")

-- ---- Dropdown (single) -------------------------------------------------------
local Dropdown = Tab:CreateDropdown({
    Name            = "Target Mode",
    Description     = nil,
    Options         = {"Nearest", "Farthest", "Random", "Lowest HP"},
    CurrentOption   = {"Nearest"},
    MultipleOptions = false,
    SpecialType     = nil,
    Callback        = function(Options)
        print("Selected:", Options)
    end
}, "TargetMode")

-- ---- Dropdown (multi) -------------------------------------------------------
local MultiSelect = Tab:CreateDropdown({
    Name            = "Active Hacks",
    Options         = {"ESP", "Speed", "Fly", "NoClip"},
    CurrentOption   = {},
    MultipleOptions = true,
    Callback        = function(Options)
        print("Active:", table.concat(Options, ", "))
    end
}, "ActiveHacks")

-- ---- Keybind ----------------------------------------------------------------
local Bind = Tab:CreateBind({
    Name              = "Toggle Fly",
    Description       = nil,
    CurrentBind       = "F",
    HoldToInteract    = false,
    Callback          = function(BindState)
        print("Fly keybind fired!")
    end,
    OnChangedCallback = function(Bind)
        print("Keybind changed to:", Bind.Name)
    end,
}, "FlyBind")

-- ---- Labels -----------------------------------------------------------------
Tab:CreateLabel({ Text = "This is a default label",  Style = 1 })
Tab:CreateLabel({ Text = "This is an info label",     Style = 2 })
Tab:CreateLabel({ Text = "This is a warning label",   Style = 3 })

-- ---- Paragraph --------------------------------------------------------------
Tab:CreateParagraph({
    Title = "About",
    Text  = "Powered by Ecco UI v1.0.0 — a premium glassmorphic Roblox UI library."
})

-- ---- Built-in Theme & Config Tabs -------------------------------------------
local ThemeTab  = Window:CreateTab({ Name = "Theme",  Icon = "🎨" })
ThemeTab:BuildThemeSection()

local ConfigTab = Window:CreateTab({ Name = "Config", Icon = "💾" })
ConfigTab:BuildConfigSection()

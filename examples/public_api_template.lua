-- ==============================================================
--             Ecco UI - Public API Template Example
-- ==============================================================
local Ecco = loadstring(game:HttpGet("https://raw.githubusercontent.com/eritcgx-cmyk/ecco-ui/main/loader.lua", true))()

local Window = Ecco:CreateWindow({
	Name = "Ecco Example Window", -- The Title Of Your Window
	Subtitle = "A Glassmorphic Subtitle", -- A Subtitle next to the main title
	LogoID = nil, -- Asset ID for your custom logo overlay (set to nil if none)
	LoadingEnabled = true, -- Whether to enable the startup loading animation
	LoadingTitle = "Ecco UI Suite", -- Header for the loading screen
	LoadingSubtitle = "by eritcgx-cmyk", -- Subtitle for the loading screen

	ConfigSettings = {
		RootFolder = nil, -- Root directory on executor workspace
		ConfigFolder = "Big Hub" -- Folder where Ecco UI will store your config profiles
	},

	KeySystem = true, -- Enable key validation
	KeySettings = {
		Title = "Ecco Verification",
		Subtitle = "Key System",
		Note = "Get your key from our Discord! The key is 1234!",
		SaveKey = true, -- Automatically save key on user disk
		Key = {"1234"},
		SecondAction = {
			Enabled = true,
			Type = "Link", -- Type can be "Link" or "Discord"
			Parameter = "https://your-key-link.com"
		}
	}
})

-- 🏠 Create Built-in Home Tab (Populated internally, read-only)
Window:CreateHomeTab({
	SupportedExecutors = {
		"Volt",
		"Wave",
		"Delta",
		"Fluxus",
		"Script-Ware",
		"Electron"
	},
	DiscordInvite = "1234" -- Auto-adds prefix discord.gg/
})

-- 🧍 Create Custom Tab
local Tab = Window:CreateTab({
	Name = "Tab Example",
	Icon = "view_in_ar",
	ShowTitle = true
})

-- Notification
Ecco:Notification({
	Title = "Ecco Notification Example",
	Icon = "notifications_active",
	Content = "This is a preview of Ecco's dynamic notification system with estimated countdown progress bars."
})

-- Button
local Button = Tab:CreateButton({
	Name = "Button Example!",
	Description = "Click to run a callback action",
	Callback = function()
		print("Button Example Pressed!")
	end
})

-- Toggle
local Toggle = Tab:CreateToggle({
	Name = "Toggle Example",
	Description = "A binary state switch",
	CurrentValue = false,
	Callback = function(Value)
		print("Toggle state is:", Value)
	end
}, "Toggle")

-- Section and Divider
Tab:CreateSection("This Is a section, below is a divider")
Tab:CreateDivider()

-- Slider
local Slider = Tab:CreateSlider({
	Name = "Slider Example",
	Range = {0, 200},
	Increment = 5,
	CurrentValue = 100,
	Callback = function(Value)
		print("Slider value is:", Value)
	end
}, "Slider")

-- Color Picker
local ColorPicker = Tab:CreateColorPicker({
	Name = "Color Picker Example",
	Color = Color3.fromRGB(86, 171, 128),
	Flag = "ColorPicker1",
	Callback = function(Value)
		print("Selected Color RGB:", Value.R * 255, Value.G * 255, Value.B * 255)
	end
}, "ColorPicker")

-- Input Text Box
local Input = Tab:CreateInput({
	Name = "Dynamic Input Example",
	PlaceholderText = "Input Placeholder",
	CurrentValue = "",
	Callback = function(Text)
		print("Input box text:", Text)
	end
}, "Input")

-- Dropdown Options
local Dropdown = Tab:CreateDropdown({
	Name = "Dropdown Example",
	Options = {
		"Option 1", "Option 2", "Option 3", "Option 4", "Option 5"
	},
	CurrentOption = {"Option 1"},
	MultipleOptions = false,
	Callback = function(Options)
		print("Dropdown selected:", table.concat(Options, ", "))
	end
}, "Dropdown")

-- Keybind
local Bind = Tab:CreateBind({
	Name = "Bind Example",
	CurrentBind = "Q",
	Callback = function()
		print("Keybind activated!")
	end,
	OnChangedCallback = function(Bind)
		print("Keybind changed to:", Bind.Name)
	end,
}, "Bind")

-- Labels
Tab:CreateLabel({
	Text = "This is a Default Label",
	Style = 1
})

Tab:CreateLabel({
	Text = "This is an Information Label",
	Style = 2
})

Tab:CreateLabel({
	Text = "This is a Warning Label",
	Style = 3
})

-- Paragraph
Tab:CreateParagraph({
	Title = "Paragraph Example",
	Text = "This is a paragraph. You can type very long strings here and they will automatically fit!"
})

-- Theme configurations builder
local ThemeTab = Window:CreateTab({
	Name = "Theme Tab",
	Icon = "palette",
	ShowTitle = true
})
ThemeTab:BuildThemeSection()

-- Config file save/load builder
local ConfigTab = Window:CreateTab({
	Name = "Config Tab",
	Icon = "settings",
	ShowTitle = true
})
ConfigTab:BuildConfigSection()

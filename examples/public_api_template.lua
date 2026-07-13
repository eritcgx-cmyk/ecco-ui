-- Minimal boilerplate template to build your script UI with Ecco UI.
local Ecco = loadstring(game:HttpGet("https://raw.githubusercontent.com/eritcgx-cmyk/ecco-ui/main/loader.lua", true))()

local Window = Ecco:CreateWindow({
	Name            = "Ecco UI Boilerplate",
	LoadingEnabled  = false, -- Disabled for fast startup testing
	ConfigSettings = {
		ConfigFolder = "BoilerplateConfig"
	}
})

-- 🏠 Create Built-in Home Tab (Populated internally, read-only)
Window:CreateHomeTab({
	SupportedExecutors = { "Volt", "Wave", "Delta" },
	DiscordInvite      = "your-discord"
})

-- 🧍 Create Custom Tab
local Tab = Window:CreateTab({
	Name = "Main",
	Icon = "view_in_ar"
})

-- Button
local Button = Tab:CreateButton({
	Name        = "Action Button",
	Description = "Click this button to trigger callback",
	Callback    = function()
		print("Boilerplate Button Pressed!")
	end
})

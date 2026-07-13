--[[
	Ecco UI - Single File Distribution
	Compiled on 2026-07-13T00:43:15.267Z
]]

local modules = {}
_G.EccoModules = modules
local function import(name)
	return modules[name]
end

-- =============================================================
-- MODULE: Themes
-- =============================================================
modules["Themes"] = (function()
	local Themes = {
		Dark = {
			Background     = Color3.fromRGB(18, 18, 22),
			Surface        = Color3.fromRGB(26, 26, 32),
			SurfaceLight   = Color3.fromRGB(35, 35, 43),
			SurfaceLighter = Color3.fromRGB(45, 45, 54),
			Text           = Color3.fromRGB(235, 235, 240),
			SubText        = Color3.fromRGB(150, 150, 162),
			Stroke         = Color3.fromRGB(52, 52, 60),
			Success        = Color3.fromRGB(87, 201, 124),
			Warning        = Color3.fromRGB(255, 183, 77),
			Error          = Color3.fromRGB(255, 92, 92),
			ShadowTransparency = 0.55,
		},
		Light = {
			Background     = Color3.fromRGB(242, 243, 247),
			Surface        = Color3.fromRGB(255, 255, 255),
			SurfaceLight   = Color3.fromRGB(233, 234, 240),
			SurfaceLighter = Color3.fromRGB(222, 223, 230),
			Text           = Color3.fromRGB(24, 24, 28),
			SubText        = Color3.fromRGB(105, 105, 115),
			Stroke         = Color3.fromRGB(214, 215, 222),
			Success        = Color3.fromRGB(46, 160, 90),
			Warning        = Color3.fromRGB(217, 130, 8),
			Error          = Color3.fromRGB(214, 48, 48),
			ShadowTransparency = 0.75,
		},
	}
	
	return Themes
	
end)()

-- =============================================================
-- MODULE: State
-- =============================================================
modules["State"] = (function()
	local Themes = import("Themes")
	
	local State = {
		ThemeName           = "Dark",
		Theme               = Themes.Dark,
		Accent              = Color3.fromRGB(79, 140, 255), -- #4F8CFF
		Scale               = 1,
		AnimationsEnabled   = true,
		BlurEnabled         = true,
		HideKey             = Enum.KeyCode.RightControl,
		Visible             = true,
		Minimized           = false,
		ActiveTab           = "",
		ListeningForKeybind  = nil, -- callback waiting on next input
		
		-- Movement States
		WalkSpeed           = 16,
		JumpPower           = 50,
		Gravity             = 196.2,
		FOV                 = 70,
		SprintEnabled       = false,
		InfiniteJump        = false,
		Fly                 = false,
		NoClip              = false,
		
		-- Protection flag (true during setup, false afterwards)
		InitializingSystemUI = true,
	}
	
	return State
	
end)()

-- =============================================================
-- MODULE: Utility
-- =============================================================
modules["Utility"] = (function()
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local Lighting = game:GetService("Lighting")
	
	local State = import("State")
	
	local Utility = {}
	
	function Utility.New(className, props, children)
		local inst = Instance.new(className)
		if props then
			for k, v in pairs(props) do
				if k ~= "Parent" then
					inst[k] = v
				end
			end
		end
		if children then
			for _, c in ipairs(children) do
				c.Parent = inst
			end
		end
		if props and props.Parent then
			inst.Parent = props.Parent
		end
		return inst
	end
	
	function Utility.Round(inst, radius)
		return Utility.New("UICorner", { CornerRadius = UDim.new(0, radius or 12), Parent = inst })
	end
	
	function Utility.Stroke(inst, color, thickness, transparency)
		return Utility.New("UIStroke", {
			Color = color or State.Theme.Stroke,
			Thickness = thickness or 1,
			Transparency = transparency or 0,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = inst,
		})
	end
	
	function Utility.GradientStroke(inst, color1, color2, thickness, transparency)
		local str = Utility.New("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = thickness or 1.2,
			Transparency = transparency or 0,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = inst,
		})
		local grad = Utility.New("UIGradient", {
			Color = ColorSequence.new(color1, color2),
			Parent = str,
		})
		return str, grad
	end
	
	function Utility.Pad(inst, l, t, r, b)
		return Utility.New("UIPadding", {
			PaddingLeft = UDim.new(0, l or 8),
			PaddingTop = UDim.new(0, t or 8),
			PaddingRight = UDim.new(0, r or l or 8),
			PaddingBottom = UDim.new(0, b or t or 8),
			Parent = inst,
		})
	end
	
	function Utility.UpdateBlurState()
		local shouldBlur = State.BlurEnabled and State.Visible and not State.Minimized
		if shouldBlur then
			local blur = Lighting:FindFirstChild("EccoUIBlur") or Utility.New("BlurEffect", { Name = "EccoUIBlur" })
			blur.Size = 14
			blur.Parent = Lighting
		else
			local blur = Lighting:FindFirstChild("EccoUIBlur")
			if blur then blur:Destroy() end
		end
	end
	
	local EASE = Enum.EasingStyle.Quint
	function Utility.Tween(inst, time, props, style, dir)
		local info = TweenInfo.new(
			State.AnimationsEnabled and time or 0.001,
			style or EASE,
			dir or Enum.EasingDirection.Out
		)
		local tw = TweenService:Create(inst, info, props)
		tw:Play()
		return tw
	end
	
	-- Soft drop shadow using a 9-slice shadow image
	local SHADOW_IMAGE = "rbxassetid://5554236805"
	function Utility.AttachShadow(parent, transparencyOverride, size)
		local shadow = Utility.New("ImageLabel", {
			Name = "Shadow",
			Image = SHADOW_IMAGE,
			ImageColor3 = Color3.new(0, 0, 0),
			ImageTransparency = transparencyOverride or State.Theme.ShadowTransparency,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(23, 23, 277, 277),
			BackgroundTransparency = 1,
			Size = size or UDim2.new(1, 60, 1, 60),
			Position = UDim2.new(0.5, 0, 0.5, 4),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = parent.ZIndex - 1,
			Parent = parent,
		})
		return shadow
	end
	
	-- Ripple click effect for interactive surfaces
	function Utility.AttachRipple(button, colorOverride, connectionsRegistry)
		button.ClipsDescendants = true
		local conn = button.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			local pos = input.Position
			local abs = button.AbsolutePosition
			local size = button.AbsoluteSize
			local relX = pos.X - abs.X
			local relY = pos.Y - abs.Y
	
			local ripple = Utility.New("Frame", {
				BackgroundColor3 = colorOverride or State.Accent,
				BackgroundTransparency = 0.65,
				Size = UDim2.new(0, 0, 0, 0),
				Position = UDim2.new(0, relX, 0, relY),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = button.ZIndex + 1,
				Parent = button,
			})
			Utility.Round(ripple, 999)
			local maxSide = math.max(size.X, size.Y) * 2.2
			Utility.Tween(ripple, 0.5, { Size = UDim2.new(0, maxSide, 0, maxSide), BackgroundTransparency = 1 })
			task.delay(0.5, function()
				if ripple then ripple:Destroy() end
			end)
		end)
		if connectionsRegistry then
			table.insert(connectionsRegistry, conn)
		end
		return conn
	end
	
	function Utility.Round2(n, places)
		local mult = 10 ^ (places or 0)
		return math.floor(n * mult + 0.5) / mult
	end
	
	-- Executor detector utility
	function Utility.check_executor_name()
		if identifyexecutor then
			local name, version = identifyexecutor()
			return tostring(name) .. (version and (" " .. tostring(version)) or "")
		elseif getexecutorname then
			return tostring(getexecutorname())
		elseif syn then
			return "Synapse X"
		elseif krnl then
			return "Krnl"
		elseif fluxus then
			return "Fluxus"
		elseif Drawing then
			return "External"
		else
			return "Roblox Studio"
		end
	end
	
	-- Copy utility that works across Roblox executors
	function Utility.setClipboardText(text)
		if typeof(setclipboard) == "function" then
			setclipboard(text)
			return true
		elseif typeof(toclipboard) == "function" then
			toclipboard(text)
			return true
		end
		return false
	end
	
	return Utility
	
end)()

-- =============================================================
-- MODULE: Notification
-- =============================================================
modules["Notification"] = (function()
	local State = import("State")
	local Utility = import("Utility")
	
	local New = Utility.New
	local Round = Utility.Round
	local Stroke = Utility.Stroke
	local Pad = Utility.Pad
	local AttachShadow = Utility.AttachShadow
	local Tween = Utility.Tween
	
	local NotificationLayer
	local function ensureNotificationLayer()
		if not NotificationLayer then
			local parentGui = State.ScreenGui or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("EccoUI")
			NotificationLayer = New("Frame", {
				Name = "NotificationLayer",
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 320, 1, -40),
				Position = UDim2.new(1, -336, 0, 20),
				Parent = parentGui,
			})
			local NotifList = New("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = NotificationLayer,
			})
		end
		return NotificationLayer
	end
	
	local NotificationManager = {}
	local notifIcons = {
		Info = { icon = "ℹ", color = function() return State.Accent end },
		Success = { icon = "✓", color = function() return State.Theme.Success end },
		Warning = { icon = "⚠", color = function() return State.Theme.Warning end },
		Error = { icon = "✗", color = function() return State.Theme.Error end },
	}
	
	function NotificationManager.Notify(title, text, duration, kind)
		kind = kind or "Info"
		duration = duration or 4
		local meta = notifIcons[kind] or notifIcons.Info
		local layer = ensureNotificationLayer()
	
		local card = New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			LayoutOrder = -os.clock() * 1000,
			Parent = layer,
		})
		Round(card, 14)
		Stroke(card, State.Theme.Stroke, 1, 0.2)
		AttachShadow(card, 0.7)
		Pad(card, 14, 12, 14, 12)
	
		local layout = New("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = card,
		})
	
		local header = New("Frame", {
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Parent = card,
		})
		local iconBadge = New("Frame", {
			Size = UDim2.new(0, 20, 0, 20),
			BackgroundColor3 = meta.color(),
			BackgroundTransparency = 0.82,
			Parent = header,
		})
		Round(iconBadge, 999)
		New("TextLabel", {
			Text = meta.icon,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = meta.color(),
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = iconBadge,
		})
		New("TextLabel", {
			Text = title,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = State.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -24, 1, 0),
			Position = UDim2.new(0, 24, 0, 0),
			Parent = header,
		})
	
		New("TextLabel", {
			Text = text,
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextColor3 = State.Theme.SubText,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Parent = card,
		})
	
		local progress = New("Frame", {
			Size = UDim2.new(1, 0, 0, 3),
			Position = UDim2.new(0, 0, 1, -3),
			BackgroundColor3 = meta.color(),
			BorderSizePixel = 0,
			LayoutOrder = 3,
			Parent = card,
		})
		Round(progress, 2)
	
		-- entrance
		card.Position = UDim2.new(1, 40, 0, 0)
		card.BackgroundTransparency = 1
		Tween(card, 0.35, { Position = UDim2.new(0, 0, 0, 0) })
	
		Tween(progress, duration, { Size = UDim2.new(0, 0, 0, 3) }, Enum.EasingStyle.Linear)
	
		task.delay(duration, function()
			if not card or not card.Parent then return end
			Tween(card, 0.3, { Position = UDim2.new(1, 40, 0, 0) })
			local fadeChildren = card:GetDescendants()
			for _, d in ipairs(fadeChildren) do
				if d:IsA("TextLabel") then Tween(d, 0.3, { TextTransparency = 1 })
				elseif d:IsA("Frame") and d ~= card then Tween(d, 0.3, { BackgroundTransparency = 1 }) end
			end
			task.delay(0.3, function()
				if card then card:Destroy() end
			end)
		end)
	end
	
	function NotificationManager.Notification(options)
		if type(options) == "table" then
			local title = options.Title or "Notification"
			local text = options.Content or options.Text or ""
			local kind = options.Style or options.Icon or "Info"
			if kind == "notifications_active" or kind == "info" then
				kind = "Info"
			elseif kind == "check" or kind == "success" then
				kind = "Success"
			elseif kind == "warning" then
				kind = "Warning"
			elseif kind == "error" then
				kind = "Error"
			end
			NotificationManager.Notify(title, text, options.Duration or 4, kind)
		else
			NotificationManager.Notify("Notification", tostring(options), 4, "Info")
		end
	end
	
	return NotificationManager
	
end)()

-- =============================================================
-- MODULE: Tooltip
-- =============================================================
modules["Tooltip"] = (function()
	local State = import("State")
	local Utility = import("Utility")
	
	local New = Utility.New
	local Round = Utility.Round
	local Stroke = Utility.Stroke
	local Pad = Utility.Pad
	local Tween = Utility.Tween
	
	local TooltipFrame
	local TooltipLabel
	
	local function ensureTooltip()
		if not TooltipFrame then
			local parentGui = State.ScreenGui or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("EccoUI")
			TooltipFrame = New("Frame", {
				Name = "Tooltip",
				BackgroundColor3 = State.Theme.SurfaceLighter,
				Size = UDim2.new(0, 0, 0, 26),
				AutomaticSize = Enum.AutomaticSize.X,
				Visible = false,
				ZIndex = 500,
				Parent = parentGui,
			})
			Round(TooltipFrame, 8)
			Stroke(TooltipFrame, State.Theme.Stroke, 1, 0.3)
			Pad(TooltipFrame, 10, 4, 10, 4)
			TooltipLabel = New("TextLabel", {
				Text = "",
				Font = Enum.Font.Gotham,
				TextSize = 12,
				TextColor3 = State.Theme.Text,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Parent = TooltipFrame,
			})
		end
	end
	
	local Tooltip = {}
	
	function Tooltip.Attach(target, text, connectionsRegistry)
		ensureTooltip()
		local conn1 = target.MouseEnter:Connect(function()
			TooltipLabel.Text = text
			TooltipFrame.Visible = true
			TooltipFrame.BackgroundTransparency = 1
			TooltipLabel.TextTransparency = 1
			Tween(TooltipFrame, 0.15, { BackgroundTransparency = 0.05 })
			Tween(TooltipLabel, 0.15, { TextTransparency = 0 })
		end)
		local conn2 = target.MouseMoved:Connect(function(x, y)
			TooltipFrame.Position = UDim2.new(0, x + 16, 0, y + 18)
		end)
		local conn3 = target.MouseLeave:Connect(function()
			TooltipFrame.Visible = false
		end)
		
		if connectionsRegistry then
			table.insert(connectionsRegistry, conn1)
			table.insert(connectionsRegistry, conn2)
			table.insert(connectionsRegistry, conn3)
		end
	end
	
	return Tooltip
	
end)()

-- =============================================================
-- MODULE: Keybind
-- =============================================================
modules["Keybind"] = (function()
	local UserInputService = game:GetService("UserInputService")
	local State = import("State")
	
	local KeybindManager = {}
	KeybindManager.Binds = {} -- [name] = { key = Enum.KeyCode, callback = fn }
	
	function KeybindManager.Register(name, defaultKey, callback)
		KeybindManager.Binds[name] = { key = defaultKey, callback = callback }
	end
	
	function KeybindManager.Set(name, key)
		if KeybindManager.Binds[name] then
			KeybindManager.Binds[name].key = key
		end
	end
	
	local function initInputHooks(connectionsRegistry)
		local conn = UserInputService.InputBegan:Connect(function(input, processed)
			if State.ListeningForKeybind then
				if input.UserInputType == Enum.UserInputType.Keyboard then
					State.ListeningForKeybind(input.KeyCode)
					State.ListeningForKeybind = nil
				end
				return
			end
			if processed then return end
			if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			for _, bind in pairs(KeybindManager.Binds) do
				if bind.key == input.KeyCode then
					bind.callback()
				end
			end
		end)
		if connectionsRegistry then
			table.insert(connectionsRegistry, conn)
		end
	end
	
	KeybindManager.Init = initInputHooks
	
	return KeybindManager
	
end)()

-- =============================================================
-- MODULE: Config
-- =============================================================
modules["Config"] = (function()
	local HttpService = game:GetService("HttpService")
	local State = import("State")
	local NotificationManager = import("Notification")
	
	local ConfigManager = {}
	ConfigManager.Folder = "EccoUI"
	ConfigManager.Store = {} -- live key/value store components read/write to
	ConfigManager.Registry = {} -- key -> setter function mapping (repopulated by components)
	
	local function fsAvailable()
		return typeof(writefile) == "function" and typeof(readfile) == "function"
	end
	
	function ConfigManager.EnsureFolder()
		if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
			local split = string.split(ConfigManager.Folder, "/")
			local curr = ""
			for _, s in ipairs(split) do
				if s ~= "" then
					curr = curr == "" and s or curr .. "/" .. s
					if not isfolder(curr) then
						makefolder(curr)
					end
				end
			end
		end
	end
	
	function ConfigManager.Set(key, value)
		ConfigManager.Store[key] = value
	end
	
	function ConfigManager.Get(key, default)
		if ConfigManager.Store[key] == nil then return default end
		return ConfigManager.Store[key]
	end
	
	function ConfigManager.Save(profileName)
		profileName = profileName or "default"
		if not fsAvailable() then
			NotificationManager.Notify("Config", "Executor has no filesystem access — cannot persist to disk.", 4, "Warning")
			return false
		end
		ConfigManager.EnsureFolder()
		local ok, encoded = pcall(HttpService.JSONEncode, HttpService, ConfigManager.Store)
		if not ok then
			NotificationManager.Notify("Config", "Failed to encode configuration.", 4, "Error")
			return false
		end
		local path = ConfigManager.Folder .. "/" .. profileName .. ".json"
		local writeOk = pcall(writefile, path, encoded)
		if writeOk then
			NotificationManager.Notify("Config Saved", "Profile '" .. profileName .. "' written to disk.", 3, "Success")
			return true
		end
		NotificationManager.Notify("Config", "Write failed for profile '" .. profileName .. "'.", 4, "Error")
		return false
	end
	
	function ConfigManager.Load(profileName)
		profileName = profileName or "default"
		local dataLoaded = false
		local raw = ""
	
		-- 1. Try to read from local file
		if fsAvailable() then
			local path = ConfigManager.Folder .. "/" .. profileName .. ".json"
			if typeof(isfile) == "function" and isfile(path) then
				local ok, content = pcall(readfile, path)
				if ok then
					raw = content
					dataLoaded = true
				end
			end
		end
	
		-- 2. Fallback to GitHub /configs/default.json if local load fails
		if not dataLoaded then
			local baseUrl = getfenv(0).baseUrl
			if baseUrl then
				local url = baseUrl .. "configs/" .. profileName .. ".json"
				local ok, res = pcall(game.HttpGet, game, url)
				if ok then
					raw = res
					dataLoaded = true
					NotificationManager.Notify("Config", "Loaded default profile fallback from repository.", 3, "Info")
				end
			end
		end
	
		if not dataLoaded then
			return false
		end
	
		local decodeOk, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
		if not decodeOk then
			NotificationManager.Notify("Config", "Corrupted profile file.", 4, "Error")
			return false
		end
		
		ConfigManager.Store = decoded
		
		-- Apply loaded configurations to registered components
		for k, v in pairs(ConfigManager.Store) do
			local registrySetter = ConfigManager.Registry[k]
			if registrySetter then
				pcall(registrySetter, v)
			end
		end
	
		NotificationManager.Notify("Config Loaded", "Profile '" .. profileName .. "' restored.", 3, "Success")
		return true
	end
	
	function ConfigManager.Reset()
		ConfigManager.Store = {}
		NotificationManager.Notify("Config", "Live configuration cleared.", 3, "Info")
	end
	
	return ConfigManager
	
end)()

-- =============================================================
-- MODULE: ThemeManager
-- =============================================================
modules["ThemeManager"] = (function()
	local State = import("State")
	local Themes = import("Themes")
	local Utility = import("Utility")
	
	local Tween = Utility.Tween
	
	local ThemeManager = {}
	ThemeManager._subscribers = {}
	
	function ThemeManager.OnChange(fn)
		table.insert(ThemeManager._subscribers, fn)
	end
	
	function ThemeManager.RegisterTheme(inst, property, themeKey)
		local function update()
			if not inst or not inst.Parent then return false end
			local val = State.Theme[themeKey]
			if val then
				Tween(inst, 0.25, { [property] = val })
			end
			return true
		end
		ThemeManager.OnChange(update)
		update()
	end
	
	function ThemeManager.RegisterAccent(inst, property, factor)
		local function update()
			if not inst or not inst.Parent then return false end
			local color = State.Accent
			if factor then
				color = color:Lerp(Color3.new(1, 1, 1), factor)
			end
			Tween(inst, 0.25, { [property] = color })
			return true
		end
		ThemeManager.OnChange(update)
		update()
	end
	
	function ThemeManager.SetAccent(color)
		State.Accent = color
		local alive = {}
		for _, fn in ipairs(ThemeManager._subscribers) do
			local ok = pcall(fn, State.ThemeName, State.Accent)
			if ok then table.insert(alive, fn) end
		end
		ThemeManager._subscribers = alive
	end
	
	function ThemeManager.SetTheme(name)
		if not Themes[name] then return end
		State.ThemeName = name
		State.Theme = Themes[name]
		local alive = {}
		for _, fn in ipairs(ThemeManager._subscribers) do
			local ok = pcall(fn, State.ThemeName, State.Accent)
			if ok then table.insert(alive, fn) end
		end
		ThemeManager._subscribers = alive
	end
	
	return ThemeManager
	
end)()

-- =============================================================
-- MODULE: Components
-- =============================================================
modules["Components"] = (function()
	local UserInputService = game:GetService("UserInputService")
	local HttpService = game:GetService("HttpService")
	
	local State = import("State")
	local Utility = import("Utility")
	local ThemeManager = import("ThemeManager")
	local ConfigManager = import("Config")
	local Tooltip = import("Tooltip")
	local NotificationManager = import("Notification")
	local KeybindManager = import("Keybind")
	
	local New = Utility.New
	local Round = Utility.Round
	local Stroke = Utility.Stroke
	local GradientStroke = Utility.GradientStroke
	local Pad = Utility.Pad
	local AttachRipple = Utility.AttachRipple
	local AttachShadow = Utility.AttachShadow
	local Round2 = Utility.Round2
	
	local registerTheme = ThemeManager.RegisterTheme
	local registerAccent = ThemeManager.RegisterAccent
	
	local Components = {}
	local order = 0
	local function nextOrder()
		order += 1
		return order
	end
	
	-- Layout guard for protected pages
	local function verifyParentage(parent)
		if not State.InitializingSystemUI and parent and State.ProtectedPages then
			for protectedPage in pairs(State.ProtectedPages) do
				if parent == protectedPage or parent:IsDescendantOf(protectedPage) then
					error("Cannot inject custom UI into protected pages.")
				end
			end
		end
	end
	
	-- SECTION HEADER
	function Components.Section(parent, text)
		verifyParentage(parent)
		local holder = New("Frame", {
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		local lbl = New("TextLabel", {
			Text = text:upper(),
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = State.Accent,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Parent = holder,
		})
		registerAccent(lbl, "TextColor3")
		return holder
	end
	
	-- DIVIDER
	function Components.Divider(parent)
		verifyParentage(parent)
		local div = New("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = State.Theme.Stroke,
			BorderSizePixel = 0,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		registerTheme(div, "BackgroundColor3", "Stroke")
		return div
	end
	
	-- LABEL
	function Components.Label(parent, text, sub, style)
		verifyParentage(parent)
		local displayText = text
		local subText = sub
		local labelStyle = style or 1
		
		if type(text) == "table" then
			displayText = text.Text or ""
			subText = text.Description or text.SubText
			labelStyle = text.Style or 1
		end
	
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, subText and 34 or 18),
			BackgroundTransparency = 1,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		
		local accentColor = State.Theme.Text
		if labelStyle == 2 then
			accentColor = State.Accent -- Info
		elseif labelStyle == 3 then
			accentColor = State.Theme.Warning -- Warning
		end
	
		local lbl = New("TextLabel", {
			Text = displayText,
			Font = Enum.Font.GothamMedium,
			TextSize = 14,
			TextColor3 = accentColor,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 18),
			Parent = frame,
		})
		
		if labelStyle == 1 then
			registerTheme(lbl, "TextColor3", "Text")
		elseif labelStyle == 2 then
			registerAccent(lbl, "TextColor3")
		elseif labelStyle == 3 then
			registerTheme(lbl, "TextColor3", "Warning")
		end
		
		if subText then
			local subLbl = New("TextLabel", {
				Text = subText,
				Font = Enum.Font.Gotham,
				TextSize = 12,
				TextColor3 = State.Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 14),
				Position = UDim2.new(0, 0, 0, 18),
				Parent = frame,
			})
			registerTheme(subLbl, "TextColor3", "SubText")
		end
		return frame
	end
	
	-- PARAGRAPH
	function Components.Paragraph(parent, title, body)
		verifyParentage(parent)
		local card = New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(card, 10)
		local strokeInst = Stroke(card, State.Theme.Stroke, 1, 0.3)
		Pad(card, 12, 10, 12, 10)
		
		registerTheme(card, "BackgroundColor3", "Surface")
		registerTheme(strokeInst, "Color", "Stroke")
	
		New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })
		local lblTitle = New("TextLabel", {
			Text = title,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextColor3 = State.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 16),
			LayoutOrder = 1,
			Parent = card,
		})
		registerTheme(lblTitle, "TextColor3", "Text")
	
		local lblBody = New("TextLabel", {
			Text = body,
			Font = Enum.Font.Gotham,
			TextSize = 12,
			TextColor3 = State.Theme.SubText,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Parent = card,
		})
		registerTheme(lblBody, "TextColor3", "SubText")
	
		return card
	end
	
	-- BUTTON
	function Components.Button(parent, text, callback)
		verifyParentage(parent)
		local btn = New("TextButton", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = State.Theme.SurfaceLighter,
			BackgroundTransparency = 0.6,
			Text = text,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextColor3 = State.Accent,
			AutoButtonColor = false,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(btn, 8)
		local btnStroke = Stroke(btn, State.Theme.Stroke, 1, 0.4)
		registerTheme(btnStroke, "Color", "Stroke")
		registerAccent(btn, "TextColor3")
		AttachRipple(btn, Color3.new(1, 1, 1))
	
		targetConnections = {}
		local connEnter = btn.MouseEnter:Connect(function()
			Utility.Tween(btn, 0.15, { BackgroundTransparency = 0.4, BackgroundColor3 = State.Theme.SurfaceLighter })
		end)
		local connLeave = btn.MouseLeave:Connect(function()
			Utility.Tween(btn, 0.15, { BackgroundTransparency = 0.6, BackgroundColor3 = State.Theme.SurfaceLighter })
		end)
		local connClick = btn.MouseButton1Click:Connect(function()
			Utility.Tween(btn, 0.08, { Size = UDim2.new(1, -6, 0, 33) })
			task.delay(0.08, function() Utility.Tween(btn, 0.12, { Size = UDim2.new(1, 0, 0, 36) }) end)
			local ok, err = pcall(callback)
			if not ok then
				NotificationManager.Notify("Component Error", tostring(err), 4, "Error")
			end
		end)
		
		-- Note: if we want to cleanup, we can register them, but for standalone elements we bind to UI lifecycle.
		return btn
	end
	
	-- TOGGLE
	function Components.Toggle(parent, text, default, configId, callback)
		verifyParentage(parent)
		local value = default or false
		if configId then
			value = ConfigManager.Get(configId, value)
		end
	
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(frame, 10)
		local strokeInst = Stroke(frame, State.Theme.Stroke, 1, 0.3)
		Pad(frame, 12, 0, 12, 0)
	
		registerTheme(frame, "BackgroundColor3", "Surface")
		registerTheme(strokeInst, "Color", "Stroke")
	
		local label = New("TextLabel", {
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = State.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -50, 1, 0),
			Parent = frame,
		})
		registerTheme(label, "TextColor3", "Text")
	
		local track_ = New("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(0, 40, 0, 22),
			Position = UDim2.new(1, -40, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = value and State.Accent or State.Theme.SurfaceLighter,
			Parent = frame,
		})
		Round(track_, 999)
		registerTheme(track_, "BackgroundColor3", value and "Accent" or "SurfaceLighter")
	
		local knob = New("Frame", {
			Size = UDim2.new(0, 16, 0, 16),
			Position = value and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = track_,
		})
		Round(knob, 999)
	
		local api = {}
		function api:Set(v)
			value = v
			Utility.Tween(track_, 0.2, { BackgroundColor3 = value and State.Accent or State.Theme.SurfaceLighter })
			Utility.Tween(knob, 0.2, { Position = value and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) })
			if configId then
				ConfigManager.Set(configId, value)
			end
			if callback then pcall(callback, value) end
		end
		function api:Get() return value end
	
		track_.MouseButton1Click:Connect(function()
			api:Set(not value)
		end)
	
		ThemeManager.OnChange(function()
			if value then
				Utility.Tween(track_, 0.2, { BackgroundColor3 = State.Accent })
			else
				Utility.Tween(track_, 0.2, { BackgroundColor3 = State.Theme.SurfaceLighter })
			end
		end)
	
		if configId then
			ConfigManager.Registry[configId] = function(v)
				api:Set(v)
			end
		end
	
		-- Initialize
		api:Set(value)
	
		return api
	end
	
	-- SLIDER
	function Components.Slider(parent, text, min, max, default, suffix, configId, callback, increment)
		verifyParentage(parent)
		suffix = suffix or ""
		local value = default or min
		if configId then
			value = ConfigManager.Get(configId, value)
		end
	
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 46),
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(frame, 10)
		local strokeInst = Stroke(frame, State.Theme.Stroke, 1, 0.3)
		Pad(frame, 12, 6, 12, 8)
	
		registerTheme(frame, "BackgroundColor3", "Surface")
		registerTheme(strokeInst, "Color", "Stroke")
	
		local label = New("TextLabel", {
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = State.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -60, 0, 16),
			Parent = frame,
		})
		registerTheme(label, "TextColor3", "Text")
	
		local valueLabel = New("TextLabel", {
			Text = tostring(Round2(value, 1)) .. suffix,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextColor3 = State.Accent,
			TextXAlignment = Enum.TextXAlignment.Right,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 60, 0, 16),
			Position = UDim2.new(1, -60, 0, 0),
			Parent = frame,
		})
		registerAccent(valueLabel, "TextColor3")
	
		local bar = New("Frame", {
			Size = UDim2.new(1, 0, 0, 6),
			Position = UDim2.new(0, 0, 1, -10),
			BackgroundColor3 = State.Theme.SurfaceLighter,
			Parent = frame,
		})
		Round(bar, 999)
		registerTheme(bar, "BackgroundColor3", "SurfaceLighter")
	
		local fill = New("Frame", {
			Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
			BackgroundColor3 = State.Accent,
			Parent = bar,
		})
		Round(fill, 999)
		registerAccent(fill, "BackgroundColor3")
	
		local knob = New("Frame", {
			Size = UDim2.new(0, 14, 0, 14),
			Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			ZIndex = 2,
			Parent = bar,
		})
		Round(knob, 999)
		local knobStroke = Stroke(knob, State.Accent, 2, 0)
		registerAccent(knobStroke, "Color")
	
		local dragging = false
		local api = {}
	
		local function setFromAlpha(alpha)
			alpha = math.clamp(alpha, 0, 1)
			local rawVal = min + (max - min) * alpha
			if increment and increment > 0 then
				rawVal = math.round(rawVal / increment) * increment
			end
			value = math.clamp(rawVal, min, max)
			
			local visualAlpha = (value - min) / (max - min)
			fill.Size = UDim2.new(visualAlpha, 0, 1, 0)
			knob.Position = UDim2.new(visualAlpha, 0, 0.5, 0)
			valueLabel.Text = tostring(Round2(value, 1)) .. suffix
			if configId then
				ConfigManager.Set(configId, value)
			end
			if callback then pcall(callback, value) end
		end
	
		function api:Set(v)
			local alpha = (v - min) / (max - min)
			setFromAlpha(alpha)
		end
		function api:Get() return value end
	
		bar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				local alpha = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
				setFromAlpha(alpha)
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local alpha = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
				setFromAlpha(alpha)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
	
		if configId then
			ConfigManager.Registry[configId] = function(v)
				api:Set(v)
			end
		end
	
		-- Initialize
		api:Set(value)
	
		return api
	end
	
	-- DROPDOWN (single select)
	function Components.Dropdown(parent, text, options, default, configId, callback)
		verifyParentage(parent)
		local selected = default or options[1]
		if configId then
			selected = ConfigManager.Get(configId, selected)
		end
		
		local open = false
	
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			ClipsDescendants = true,
			LayoutOrder = nextOrder(),
			ZIndex = 1,
			Parent = parent,
		})
		Round(frame, 10)
		local strokeInst = Stroke(frame, State.Theme.Stroke, 1, 0.3)
	
		registerTheme(frame, "BackgroundColor3", "Surface")
		registerTheme(strokeInst, "Color", "Stroke")
	
		local header = New("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundTransparency = 1,
			Parent = frame,
		})
		Pad(header, 12, 0, 12, 0)
	
		local lbl = New("TextLabel", {
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = State.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(0.5, 0, 1, 0),
			Parent = header,
		})
		registerTheme(lbl, "TextColor3", "Text")
	
		local valueLabel = New("TextLabel", {
			Text = tostring(selected),
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextColor3 = State.Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Right,
			BackgroundTransparency = 1,
			Size = UDim2.new(0.4, -20, 1, 0),
			Position = UDim2.new(0.5, 0, 0, 0),
			Parent = header,
		})
		registerTheme(valueLabel, "TextColor3", "SubText")
	
		local arrow = New("TextLabel", {
			Text = "▼",
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextColor3 = State.Theme.SubText,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 20, 1, 0),
			Position = UDim2.new(1, -20, 0, 0),
			Parent = header,
		})
		registerTheme(arrow, "TextColor3", "SubText")
	
		local HEADER_HEIGHT, GAP, ITEM_HEIGHT, ITEM_GAP, LIST_PAD = 36, 8, 30, 4, 6
		local listContentHeight = (#options * ITEM_HEIGHT) + (math.max(#options - 1, 0) * ITEM_GAP) + (LIST_PAD * 2)
		local openHeight = HEADER_HEIGHT + GAP + listContentHeight
	
		local divider = New("Frame", {
			Size = UDim2.new(1, -24, 0, 1),
			Position = UDim2.new(0, 12, 0, HEADER_HEIGHT),
			BackgroundColor3 = State.Theme.Stroke,
			BackgroundTransparency = 0.4,
			Parent = frame,
		})
		registerTheme(divider, "BackgroundColor3", "Stroke")
	
		local listPanel = New("Frame", {
			Size = UDim2.new(1, -16, 0, listContentHeight),
			Position = UDim2.new(0, 8, 0, HEADER_HEIGHT + GAP - 4),
			BackgroundColor3 = State.Theme.SurfaceLighter,
			BackgroundTransparency = 0.02,
			Parent = frame,
		})
		Round(listPanel, 8)
		Pad(listPanel, LIST_PAD, LIST_PAD, LIST_PAD, LIST_PAD)
		registerTheme(listPanel, "BackgroundColor3", "SurfaceLighter")
	
		local list = New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Parent = listPanel,
		})
		New("UIListLayout", { Padding = UDim.new(0, ITEM_GAP), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
	
		local api = {}
		local optionButtons = {}
	
		for i, opt in ipairs(options) do
			local optBtn = New("TextButton", {
				Text = opt,
				Font = Enum.Font.Gotham,
				TextSize = 13,
				TextColor3 = opt == selected and State.Accent or State.Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundColor3 = State.Theme.Surface,
				BackgroundTransparency = 0,
				Size = UDim2.new(1, 0, 0, ITEM_HEIGHT),
				AutoButtonColor = false,
				LayoutOrder = i,
				Parent = list,
			})
			Round(optBtn, 7)
			Pad(optBtn, 10, 0, 10, 0)
			optionButtons[opt] = optBtn
	
			registerTheme(optBtn, "BackgroundColor3", "Surface")
			if opt == selected then
				registerAccent(optBtn, "TextColor3")
			else
				registerTheme(optBtn, "TextColor3", "SubText")
			end
	
			optBtn.MouseEnter:Connect(function()
				if selected ~= opt then Utility.Tween(optBtn, 0.15, { BackgroundColor3 = State.Theme.SurfaceLight }) end
			end)
			optBtn.MouseLeave:Connect(function()
				if selected ~= opt then Utility.Tween(optBtn, 0.15, { BackgroundColor3 = State.Theme.Surface }) end
			end)
			optBtn.MouseButton1Click:Connect(function()
				api:Set(opt)
			end)
		end
	
		divider.BackgroundTransparency = 1
		listPanel.Visible = false
		header.MouseButton1Click:Connect(function()
			open = not open
			frame.ZIndex = open and 10 or 1
			
			if open then listPanel.Visible = true end
			Utility.Tween(frame, 0.25, { Size = open and UDim2.new(1, 0, 0, openHeight) or UDim2.new(1, 0, 0, HEADER_HEIGHT) })
			Utility.Tween(divider, 0.25, { BackgroundTransparency = open and 0.4 or 1 })
			Utility.Tween(arrow, 0.25, { Rotation = open and 180 or 0 })
			if not open then
				task.delay(0.25, function() if frame.Parent then listPanel.Visible = false end end)
			end
		end)
	
		function api:Get() return selected end
		function api:Set(opt)
			selected = opt
			valueLabel.Text = tostring(opt)
			for o, b in pairs(optionButtons) do
				Utility.Tween(b, 0.15, { TextColor3 = (o == selected) and State.Accent or State.Theme.SubText })
			end
			if configId then
				ConfigManager.Set(configId, selected)
			end
			if callback then pcall(callback, selected) end
		end
	
		ThemeManager.OnChange(function()
			for o, b in pairs(optionButtons) do
				if o == selected then
					Utility.Tween(b, 0.15, { TextColor3 = State.Accent })
				else
					Utility.Tween(b, 0.15, { TextColor3 = State.Theme.SubText })
				end
			end
		end)
	
		if configId then
			ConfigManager.Registry[configId] = function(v)
				api:Set(v)
			end
		end
	
		-- Initialize
		api:Set(selected)
	
		return api
	end
	
	-- MULTI DROPDOWN
	function Components.MultiDropdown(parent, text, options, defaults, configId, callback)
		verifyParentage(parent)
		local selected = {}
		for _, d in ipairs(defaults or {}) do selected[d] = true end
		
		if configId then
			local saved = ConfigManager.Get(configId)
			if saved and type(saved) == "table" then
				selected = {}
				for _, opt in ipairs(saved) do
					selected[opt] = true
				end
			end
		end
	
		local open = false
	
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			ClipsDescendants = true,
			LayoutOrder = nextOrder(),
			ZIndex = 1,
			Parent = parent,
		})
		Round(frame, 10)
		local strokeInst = Stroke(frame, State.Theme.Stroke, 1, 0.3)
	
		registerTheme(frame, "BackgroundColor3", "Surface")
		registerTheme(strokeInst, "Color", "Stroke")
	
		local header = New("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundTransparency = 1,
			Parent = frame,
		})
		Pad(header, 12, 0, 12, 0)
		
		local lbl = New("TextLabel", {
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = State.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(0.5, 0, 1, 0),
			Parent = header,
		})
		registerTheme(lbl, "TextColor3", "Text")
	
		local countLabel = New("TextLabel", {
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextColor3 = State.Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Right,
			BackgroundTransparency = 1,
			Size = UDim2.new(0.4, -20, 1, 0),
			Position = UDim2.new(0.5, 0, 0, 0),
			Parent = header,
		})
		registerTheme(countLabel, "TextColor3", "SubText")
	
		local function refreshCount()
			local n = 0
			for _ in pairs(selected) do n += 1 end
			countLabel.Text = n .. " selected"
		end
	
		local HEADER_HEIGHT, GAP, ITEM_HEIGHT, ITEM_GAP, LIST_PAD = 36, 8, 30, 4, 6
		local listContentHeight = (#options * ITEM_HEIGHT) + (math.max(#options - 1, 0) * ITEM_GAP) + (LIST_PAD * 2)
		local openHeight = HEADER_HEIGHT + GAP + listContentHeight
	
		local divider = New("Frame", {
			Size = UDim2.new(1, -24, 0, 1),
			Position = UDim2.new(0, 12, 0, HEADER_HEIGHT),
			BackgroundColor3 = State.Theme.Stroke,
			BackgroundTransparency = 1,
			Parent = frame,
		})
		registerTheme(divider, "BackgroundColor3", "Stroke")
	
		local listPanel = New("Frame", {
			Size = UDim2.new(1, -16, 0, listContentHeight),
			Position = UDim2.new(0, 8, 0, HEADER_HEIGHT + GAP - 4),
			BackgroundColor3 = State.Theme.SurfaceLighter,
			BackgroundTransparency = 0.02,
			Visible = false,
			Parent = frame,
		})
		Round(listPanel, 8)
		Pad(listPanel, LIST_PAD, LIST_PAD, LIST_PAD, LIST_PAD)
		registerTheme(listPanel, "BackgroundColor3", "SurfaceLighter")
	
		local list = New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Parent = listPanel,
		})
		New("UIListLayout", { Padding = UDim.new(0, ITEM_GAP), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
	
		local api = {}
		local checks = {}
		local optLabelRef = {}
	
		for i, opt in ipairs(options) do
			local optBtn = New("TextButton", {
				Text = "",
				AutoButtonColor = false,
				BackgroundColor3 = State.Theme.Surface,
				BackgroundTransparency = 0,
				Size = UDim2.new(1, 0, 0, ITEM_HEIGHT),
				LayoutOrder = i,
				Parent = list,
			})
			Round(optBtn, 7)
			Pad(optBtn, 10, 0, 10, 0)
			registerTheme(optBtn, "BackgroundColor3", "Surface")
	
			local optLbl = New("TextLabel", {
				Text = opt,
				Font = Enum.Font.Gotham,
				TextSize = 13,
				TextColor3 = State.Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -24, 1, 0),
				Parent = optBtn,
			})
			registerTheme(optLbl, "TextColor3", "SubText")
			optLabelRef[opt] = optLbl
	
			local check = New("Frame", {
				Size = UDim2.new(0, 16, 0, 16),
				Position = UDim2.new(1, -16, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = selected[opt] and State.Accent or State.Theme.SurfaceLighter,
				Parent = optBtn,
			})
			Round(check, 5)
			checks[opt] = check
	
			if selected[opt] then
				registerAccent(check, "BackgroundColor3")
			else
				registerTheme(check, "BackgroundColor3", "SurfaceLighter")
			end
	
			optBtn.MouseEnter:Connect(function() Utility.Tween(optBtn, 0.15, { BackgroundColor3 = State.Theme.SurfaceLight }) end)
			optBtn.MouseLeave:Connect(function() Utility.Tween(optBtn, 0.15, { BackgroundColor3 = State.Theme.Surface }) end)
			optBtn.MouseButton1Click:Connect(function()
				selected[opt] = not selected[opt] or nil
				Utility.Tween(check, 0.15, { BackgroundColor3 = selected[opt] and State.Accent or State.Theme.SurfaceLighter })
				refreshCount()
				
				local list_ = {}
				for o in pairs(selected) do table.insert(list_, o) end
				if configId then
					ConfigManager.Set(configId, list_)
				end
				if callback then
					pcall(callback, list_)
				end
			end)
		end
	
		header.MouseButton1Click:Connect(function()
			open = not open
			frame.ZIndex = open and 10 or 1
			
			if open then listPanel.Visible = true end
			Utility.Tween(frame, 0.25, { Size = open and UDim2.new(1, 0, 0, openHeight) or UDim2.new(1, 0, 0, HEADER_HEIGHT) })
			Utility.Tween(divider, 0.25, { BackgroundTransparency = open and 0.4 or 1 })
			if not open then
				task.delay(0.25, function() if frame.Parent then listPanel.Visible = false end end)
			end
		end)
	
		function api:Get()
			local list_ = {}
			for o in pairs(selected) do table.insert(list_, o) end
			return list_
		end
	
		function api:Set(list_)
			selected = {}
			for _, o in ipairs(list_) do selected[o] = true end
			for opt, check in pairs(checks) do
				Utility.Tween(check, 0.15, { BackgroundColor3 = selected[opt] and State.Accent or State.Theme.SurfaceLighter })
			end
			refreshCount()
			if callback then pcall(callback, list_) end
		end
	
		ThemeManager.OnChange(function()
			for opt, check in pairs(checks) do
				if selected[opt] then
					Utility.Tween(check, 0.15, { BackgroundColor3 = State.Accent })
				else
					Utility.Tween(check, 0.15, { BackgroundColor3 = State.Theme.SurfaceLighter })
				end
			end
		end)
	
		if configId then
			ConfigManager.Registry[configId] = function(v)
				api:Set(v)
			end
		end
	
		-- Initialize
		refreshCount()
	
		return api
	end
	
	-- TEXTBOX
	function Components.Textbox(parent, placeholder, default, configId, callback)
		verifyParentage(parent)
		local currentText = default or ""
		if configId then
			currentText = ConfigManager.Get(configId, currentText)
		end
	
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(frame, 10)
		local strokeInst = Stroke(frame, State.Theme.Stroke, 1, 0.3)
		Pad(frame, 12, 0, 12, 0)
	
		registerTheme(frame, "BackgroundColor3", "Surface")
		registerTheme(strokeInst, "Color", "Stroke")
	
		local box = New("TextBox", {
			Text = currentText,
			PlaceholderText = placeholder,
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextColor3 = State.Theme.Text,
			PlaceholderColor3 = State.Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			Size = UDim2.new(1, 0, 1, 0),
			Parent = frame,
		})
		registerTheme(box, "TextColor3", "Text")
		registerTheme(box, "PlaceholderColor3", "SubText")
	
		box.Focused:Connect(function()
			Utility.Tween(strokeInst, 0.15, { Color = State.Accent, Transparency = 0 })
		end)
		box.FocusLost:Connect(function(enterPressed)
			Utility.Tween(strokeInst, 0.15, { Color = State.Theme.Stroke, Transparency = 0.3 })
			currentText = box.Text
			if configId then
				ConfigManager.Set(configId, currentText)
			end
			if callback then pcall(callback, box.Text, enterPressed) end
		end)
	
		local api = {}
		function api:Get() return box.Text end
		function api:Set(t)
			box.Text = t
			currentText = t
			if configId then
				ConfigManager.Set(configId, t)
			end
			if callback then pcall(callback, t, false) end
		end
	
		if configId then
			ConfigManager.Registry[configId] = function(v)
				api:Set(v)
			end
		end
	
		return api
	end
	
	-- INPUT (Textbox with a Title Label)
	function Components.Input(parent, text, placeholder, default, configId, callback)
		verifyParentage(parent)
		local currentText = default or ""
		if configId then
			currentText = ConfigManager.Get(configId, currentText)
		end
	
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(frame, 10)
		local strokeInst = Stroke(frame, State.Theme.Stroke, 1, 0.3)
		Pad(frame, 12, 0, 12, 0)
	
		registerTheme(frame, "BackgroundColor3", "Surface")
		registerTheme(strokeInst, "Color", "Stroke")
	
		local label = New("TextLabel", {
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = State.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(0.5, 0, 1, 0),
			Parent = frame,
		})
		registerTheme(label, "TextColor3", "Text")
	
		local inputFrame = New("Frame", {
			Size = UDim2.new(0, 120, 0, 24),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = State.Theme.SurfaceLighter,
			Parent = frame,
		})
		Round(inputFrame, 6)
		local inputStroke = Stroke(inputFrame, State.Theme.Stroke, 1, 0.2)
		Pad(inputFrame, 8, 0, 8, 0)
		registerTheme(inputFrame, "BackgroundColor3", "SurfaceLighter")
		registerTheme(inputStroke, "Color", "Stroke")
	
		local box = New("TextBox", {
			Text = currentText,
			PlaceholderText = placeholder,
			Font = Enum.Font.Gotham,
			TextSize = 12,
			TextColor3 = State.Theme.Text,
			PlaceholderColor3 = State.Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Right,
			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			Size = UDim2.new(1, 0, 1, 0),
			Parent = inputFrame,
		})
		registerTheme(box, "TextColor3", "Text")
		registerTheme(box, "PlaceholderColor3", "SubText")
	
		box.Focused:Connect(function()
			Utility.Tween(inputStroke, 0.15, { Color = State.Accent, Transparency = 0 })
		end)
		box.FocusLost:Connect(function(enterPressed)
			Utility.Tween(inputStroke, 0.15, { Color = State.Theme.Stroke, Transparency = 0.3 })
			currentText = box.Text
			if configId then
				ConfigManager.Set(configId, currentText)
			end
			if callback then pcall(callback, box.Text, enterPressed) end
		end)
	
		local api = {}
		function api:Get() return box.Text end
		function api:Set(t)
			box.Text = t
			currentText = t
			if configId then
				ConfigManager.Set(configId, t)
			end
			if callback then pcall(callback, t, false) end
		end
	
		if configId then
			ConfigManager.Registry[configId] = function(v)
				api:Set(v)
			end
		end
	
		return api
	end
	
	-- SEARCH BAR
	function Components.SearchBar(parent, placeholder, callback)
		verifyParentage(parent)
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(frame, 10)
		local strokeInst = Stroke(frame, State.Theme.Stroke, 1, 0.3)
		Pad(frame, 10, 0, 10, 0)
	
		registerTheme(frame, "BackgroundColor3", "Surface")
		registerTheme(strokeInst, "Color", "Stroke")
	
		local icon = New("TextLabel", {
			Text = "🔍",
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextColor3 = State.Theme.SubText,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 18, 1, 0),
			Parent = frame,
		})
		registerTheme(icon, "TextColor3", "SubText")
	
		local box = New("TextBox", {
			Text = "",
			PlaceholderText = placeholder or "Search...",
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextColor3 = State.Theme.Text,
			PlaceholderColor3 = State.Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			Size = UDim2.new(1, -24, 1, 0),
			Position = UDim2.new(0, 24, 0, 0),
			Parent = frame,
		})
		registerTheme(box, "TextColor3", "Text")
		registerTheme(box, "PlaceholderColor3", "SubText")
	
		box.Focused:Connect(function()
			Utility.Tween(strokeInst, 0.15, { Color = State.Accent, Transparency = 0 })
		end)
		box.FocusLost:Connect(function()
			Utility.Tween(strokeInst, 0.15, { Color = State.Theme.Stroke, Transparency = 0.3 })
		end)
		box:GetPropertyChangedSignal("Text"):Connect(function()
			if callback then pcall(callback, box.Text) end
		end)
	
		local api = {}
		function api:Get() return box.Text end
		function api:Set(t) box.Text = t end
		return api
	end
	
	-- COLOR PICKER
	function Components.ColorPicker(parent, text, default, configId, callback)
		verifyParentage(parent)
		local value = default or Color3.fromRGB(255, 255, 255)
		if configId then
			local saved = ConfigManager.Get(configId)
			if saved and type(saved) == "table" then
				value = Color3.new(saved[1], saved[2], saved[3])
			end
		end
		
		local open = false
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			ClipsDescendants = true,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(frame, 10)
		local strokeInst = Stroke(frame, State.Theme.Stroke, 1, 0.3)
		Pad(frame, 12, 0, 12, 0)
	
		registerTheme(frame, "BackgroundColor3", "Surface")
		registerTheme(strokeInst, "Color", "Stroke")
	
		local label = New("TextLabel", {
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = State.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -70, 0, 36),
			Parent = frame,
		})
		registerTheme(label, "TextColor3", "Text")
	
		local colorPreview = New("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(0, 24, 0, 24),
			Position = UDim2.new(1, -24, 0, 6),
			BackgroundColor3 = value,
			Parent = frame,
		})
		Round(colorPreview, 6)
		local previewStroke = Stroke(colorPreview, State.Theme.Stroke, 1, 0)
		registerTheme(previewStroke, "Color", "Stroke")
	
		-- Expanded RGB Sliders panel
		local pickerPanel = New("Frame", {
			Size = UDim2.new(1, 0, 0, 120),
			Position = UDim2.new(0, 0, 0, 36),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = frame,
		})
		local rVal, gVal, bVal = value.R * 255, value.G * 255, value.B * 255
	
		local function updateColor()
			local newColor = Color3.fromRGB(rVal, gVal, bVal)
			value = newColor
			colorPreview.BackgroundColor3 = newColor
			if configId then
				ConfigManager.Set(configId, {newColor.R, newColor.G, newColor.B})
			end
			if callback then pcall(callback, newColor) end
		end
	
		local function createMiniSlider(panel, name, val, maxVal, pos, setterFn)
			local mini = New("Frame", {
				Size = UDim2.new(1, 0, 0, 32),
				Position = pos,
				BackgroundTransparency = 1,
				Parent = panel,
			})
			local lblName = New("TextLabel", {
				Text = name,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = State.Theme.SubText,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 14, 1, 0),
				Parent = mini,
			})
			registerTheme(lblName, "TextColor3", "SubText")
	
			local bar = New("Frame", {
				Size = UDim2.new(1, -40, 0, 4),
				Position = UDim2.new(0, 20, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = State.Theme.SurfaceLighter,
				Parent = mini,
			})
			Round(bar, 999)
			registerTheme(bar, "BackgroundColor3", "SurfaceLighter")
	
			local fill = New("Frame", {
				Size = UDim2.new(val / maxVal, 0, 1, 0),
				BackgroundColor3 = State.Accent,
				Parent = bar,
			})
			Round(fill, 999)
			registerAccent(fill, "BackgroundColor3")
	
			local knob = New("Frame", {
				Size = UDim2.new(0, 10, 0, 10),
				Position = UDim2.new(val / maxVal, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1),
				Parent = bar,
			})
			Round(knob, 999)
			local knobStroke = Stroke(knob, State.Accent, 1.5)
			registerAccent(knobStroke, "Color")
	
			local numLabel = New("TextLabel", {
				Text = tostring(math.floor(val)),
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextColor3 = State.Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Right,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 20, 1, 0),
				Position = UDim2.new(1, -20, 0, 0),
				Parent = mini,
			})
			registerTheme(numLabel, "TextColor3", "SubText")
	
			local dragging = false
			local function updateVal(alpha)
				alpha = math.clamp(alpha, 0, 1)
				local rawVal = alpha * maxVal
				setterFn(rawVal)
				fill.Size = UDim2.new(alpha, 0, 1, 0)
				knob.Position = UDim2.new(alpha, 0, 0.5, 0)
				numLabel.Text = tostring(math.floor(rawVal))
				updateColor()
			end
	
			bar.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					local alpha = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
					updateVal(alpha)
				end
			end)
			UserInputService.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					local alpha = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
					updateVal(alpha)
				end
			end)
			UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end)
			
			local api_mini = {}
			function api_mini:Set(v)
				val = v
				fill.Size = UDim2.new(v / maxVal, 0, 1, 0)
				knob.Position = UDim2.new(v / maxVal, 0, 0.5, 0)
				numLabel.Text = tostring(math.floor(v))
			end
			return api_mini
		end
	
		local rSlider = createMiniSlider(pickerPanel, "R", rVal, 255, UDim2.new(0, 0, 0, 6), function(v) rVal = v end)
		local gSlider = createMiniSlider(pickerPanel, "G", gVal, 255, UDim2.new(0, 0, 0, 42), function(v) gVal = v end)
		local bSlider = createMiniSlider(pickerPanel, "B", bVal, 255, UDim2.new(0, 0, 0, 78), function(v) bVal = v end)
	
		colorPreview.MouseButton1Click:Connect(function()
			open = not open
			if open then pickerPanel.Visible = true end
			Utility.Tween(frame, 0.25, { Size = open and UDim2.new(1, 0, 0, 162) or UDim2.new(1, 0, 0, 36) })
			if not open then
				task.delay(0.25, function() if frame.Parent then pickerPanel.Visible = false end end)
			end
		end)
	
		local api = {}
		function api:Get() return value end
		function api:Set(col)
			if typeof(col) == "table" then
				col = Color3.new(col[1], col[2], col[3])
			end
			value = col
			colorPreview.BackgroundColor3 = col
			rVal, gVal, bVal = col.R * 255, col.G * 255, col.B * 255
			rSlider:Set(rVal)
			gSlider:Set(gVal)
			bSlider:Set(bVal)
			if callback then pcall(callback, col) end
		end
	
		if configId then
			ConfigManager.Registry[configId] = function(v)
				api:Set(v)
			end
		end
	
		-- Initialize
		api:Set(value)
	
		return api
	end
	
	-- KEYBIND PICKER
	function Components.Keybind(parent, text, default, configId, callback)
		verifyParentage(parent)
		local boundKey = default or Enum.KeyCode.RightControl
		if configId then
			local saved = ConfigManager.Get(configId)
			if saved then
				boundKey = Enum.KeyCode[saved] or boundKey
			end
		end
	
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(frame, 10)
		local strokeInst = Stroke(frame, State.Theme.Stroke, 1, 0.3)
		Pad(frame, 12, 0, 12, 0)
	
		registerTheme(frame, "BackgroundColor3", "Surface")
		registerTheme(strokeInst, "Color", "Stroke")
	
		local lbl = New("TextLabel", {
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = State.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -110, 1, 0),
			Parent = frame,
		})
		registerTheme(lbl, "TextColor3", "Text")
	
		local btn = New("TextButton", {
			Text = boundKey.Name,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = State.Accent,
			BackgroundColor3 = State.Theme.SurfaceLighter,
			Size = UDim2.new(0, 90, 0, 24),
			Position = UDim2.new(1, -90, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			AutoButtonColor = false,
			Parent = frame,
		})
		Round(btn, 6)
		local btnStroke = Stroke(btn, State.Theme.Stroke, 1, 0.2)
		registerTheme(btn, "BackgroundColor3", "SurfaceLighter")
		registerTheme(btnStroke, "Color", "Stroke")
		registerAccent(btn, "TextColor3")
		AttachRipple(btn)
	
		local listening = false
		local function startListening()
			if State.ListeningForKeybind then return end
			listening = true
			btn.Text = "..."
			btn.TextColor3 = State.Theme.SubText
			State.ListeningForKeybind = function(key)
				boundKey = key
				btn.Text = key.Name
				btn.TextColor3 = State.Accent
				listening = false
				if configId then
					ConfigManager.Set(configId, key.Name)
				end
				if callback then pcall(callback, key) end
			end
		end
	
		btn.MouseButton1Click:Connect(startListening)
	
		local api = {}
		function api:Get() return boundKey end
		function api:Set(key)
			if typeof(key) == "string" then
				key = Enum.KeyCode[key] or boundKey
			end
			boundKey = key
			btn.Text = key.Name
			if callback then pcall(callback, key) end
		end
	
		if configId then
			ConfigManager.Registry[configId] = function(v)
				api:Set(v)
			end
		end
	
		return api
	end
	
	-- PROGRESS BAR
	function Components.ProgressBar(parent, text, defaultPercent)
		verifyParentage(parent)
		local percent = defaultPercent or 0
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 40),
			BackgroundTransparency = 1,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		
		local label = New("TextLabel", {
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextColor3 = State.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -50, 0, 16),
			Parent = frame,
		})
		registerTheme(label, "TextColor3", "Text")
		
		local pctLabel = New("TextLabel", {
			Text = tostring(math.floor(percent)) .. "%",
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = State.Accent,
			TextXAlignment = Enum.TextXAlignment.Right,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 50, 0, 16),
			Position = UDim2.new(1, -50, 0, 0),
			Parent = frame,
		})
		registerAccent(pctLabel, "TextColor3")
	
		local bar = New("Frame", {
			Size = UDim2.new(1, 0, 0, 6),
			Position = UDim2.new(0, 0, 1, -10),
			BackgroundColor3 = State.Theme.SurfaceLighter,
			Parent = frame,
		})
		Round(bar, 999)
		registerTheme(bar, "BackgroundColor3", "SurfaceLighter")
	
		local fill = New("Frame", {
			Size = UDim2.new(percent / 100, 0, 1, 0),
			BackgroundColor3 = State.Accent,
			Parent = bar,
		})
		Round(fill, 999)
		registerAccent(fill, "BackgroundColor3")
	
		local api = {}
		function api:Set(pct)
			percent = math.clamp(pct, 0, 100)
			Utility.Tween(fill, 0.2, { Size = UDim2.new(percent / 100, 0, 1, 0) })
			pctLabel.Text = tostring(math.floor(percent)) .. "%"
		end
		function api:Get() return percent end
		return api
	end
	
	-- GROUP BOX
	function Components.GroupBox(parent, title)
		verifyParentage(parent)
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.35,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(frame, 12)
		local strokeInst, strokeGrad = GradientStroke(frame, Color3.fromRGB(80, 80, 95), Color3.fromRGB(35, 35, 40), 1.2, 0.2)
		Pad(frame, 10, 10, 10, 10)
	
		registerTheme(frame, "BackgroundColor3", "Surface")
	
		local layout = New("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = frame,
		})
	
		local header = New("Frame", {
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			LayoutOrder = 0,
			Parent = frame,
		})
		
		local titleLabel = New("TextLabel", {
			Text = title,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextColor3 = State.Accent,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Parent = header,
		})
		registerAccent(titleLabel, "TextColor3")
	
		return frame
	end
	
	-- CONTAINER
	function Components.Container(parent, height)
		verifyParentage(parent)
		local container = New("ScrollingFrame", {
			Size = UDim2.new(1, 0, 0, height or 120),
			BackgroundColor3 = State.Theme.SurfaceLighter,
			BackgroundTransparency = 0.5,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = State.Accent,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(container, 10)
		local strokeInst = Stroke(container, State.Theme.Stroke, 1, 0.3)
		Pad(container, 8, 8, 8, 8)
		registerTheme(container, "BackgroundColor3", "SurfaceLighter")
		registerTheme(strokeInst, "Color", "Stroke")
		registerAccent(container, "ScrollBarImageColor3")
	
		New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = container })
		return container
	end
	
	-- IMAGE BUTTON
	function Components.ImageButton(parent, imageId, callback)
		verifyParentage(parent)
		local btn = New("ImageButton", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = State.Theme.Surface,
			BackgroundTransparency = 0.02,
			Image = imageId,
			ImageColor3 = State.Theme.Text,
			ScaleType = Enum.ScaleType.Fit,
			AutoButtonColor = false,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		Round(btn, 10)
		local strokeInst = Stroke(btn, State.Theme.Stroke, 1, 0.3)
		Pad(btn, 8, 4, 8, 4)
		
		registerTheme(btn, "BackgroundColor3", "Surface")
		registerTheme(strokeInst, "Color", "Stroke")
		registerTheme(btn, "ImageColor3", "Text")
	
		AttachRipple(btn)
		btn.MouseEnter:Connect(function() Utility.Tween(btn, 0.15, { BackgroundColor3 = State.Theme.SurfaceLight }) end)
		btn.MouseLeave:Connect(function() Utility.Tween(btn, 0.15, { BackgroundColor3 = State.Theme.Surface }) end)
		btn.MouseButton1Click:Connect(function()
			Utility.Tween(btn, 0.08, { Size = UDim2.new(1, -6, 0, 33) })
			task.delay(0.08, function() Utility.Tween(btn, 0.12, { Size = UDim2.new(1, 0, 0, 36) }) end)
			if callback then pcall(callback) end
		end)
		return btn
	end
	
	-- BADGES
	function Components.Badge(parent, label, badgeText, badgeColor)
		verifyParentage(parent)
		local frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			LayoutOrder = nextOrder(),
			Parent = parent,
		})
		local lbl = New("TextLabel", {
			Text = label,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = State.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.new(0.7, 0, 1, 0),
			Parent = frame,
		})
		registerTheme(lbl, "TextColor3", "Text")
	
		local badge = New("Frame", {
			Size = UDim2.new(0, 0, 0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = badgeColor or State.Accent,
			Parent = frame,
		})
		Round(badge, 999)
		Pad(badge, 6, 2, 6, 2)
		if not badgeColor then
			registerAccent(badge, "BackgroundColor3")
		end
	
		New("TextLabel", {
			Text = badgeText,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextColor3 = Color3.new(1, 1, 1),
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Parent = badge,
		})
		return frame
	end
	
	return Components
	
end)()

-- =============================================================
-- MODULE: Movement
-- =============================================================
modules["Movement"] = (function()
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Players = game:GetService("Players")
	
	local State = import("State")
	local Utility = import("Utility")
	local Components = import("Components")
	local NotificationManager = import("Notification")
	
	local New = Utility.New
	local LocalPlayer = Players.LocalPlayer
	
	local Movement = {}
	local flyConn
	
	local function setFly(state)
		State.Fly = state
		local Character = LocalPlayer.Character
		if state then
			local root = Character and Character:FindFirstChild("HumanoidRootPart")
			if not root then return end
			local bv = root:FindFirstChild("EccoFlyVelocity") or New("BodyVelocity", { Name = "EccoFlyVelocity" })
			bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
			bv.Velocity = Vector3.new(0, 0, 0)
			bv.Parent = root
	
			local bg = root:FindFirstChild("EccoFlyGyro") or New("BodyGyro", { Name = "EccoFlyGyro" })
			bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
			bg.CFrame = root.CFrame
			bg.Parent = root
	
			if flyConn then flyConn:Disconnect() end
			flyConn = RunService.Heartbeat:Connect(function()
				local curRoot = Character and Character:FindFirstChild("HumanoidRootPart")
				if not curRoot or not State.Fly then
					if flyConn then flyConn:Disconnect() flyConn = nil end
					if bv then bv:Destroy() end
					if bg then bg:Destroy() end
					return
				end
				local cam = workspace.CurrentCamera
				local dir = Vector3.new(0, 0, 0)
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
				
				if dir.Magnitude > 0 then
					bv.Velocity = dir.Unit * State.WalkSpeed
				else
					bv.Velocity = Vector3.new(0, 0, 0)
				end
				bg.CFrame = cam.CFrame
			end)
		else
			if flyConn then flyConn:Disconnect() flyConn = nil end
			local root = Character and Character:FindFirstChild("HumanoidRootPart")
			if root then
				local bv = root:FindFirstChild("EccoFlyVelocity")
				if bv then bv:Destroy() end
				local bg = root:FindFirstChild("EccoFlyGyro")
				if bg then bg:Destroy() end
			end
		end
	end
	
	local function setupCharacter(char)
		local Humanoid = char:WaitForChild("Humanoid")
		if Humanoid then
			Humanoid.WalkSpeed = State.WalkSpeed
			Humanoid.JumpPower = State.JumpPower
			Humanoid.UseJumpPower = true
		end
		if State.Fly then
			setFly(true)
		end
	end
	
	-- Initialize character spawns and loops
	function Movement.Init(connectionsRegistry)
		local connAdded = LocalPlayer.CharacterAdded:Connect(function(char)
			setupCharacter(char)
		end)
		if LocalPlayer.Character then
			task.spawn(setupCharacter, LocalPlayer.Character)
		end
		
		-- Infinite Jump Hook
		local connJump = UserInputService.JumpRequest:Connect(function()
			local Character = LocalPlayer.Character
			local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
			if State.InfiniteJump and Humanoid then
				Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end)
		
		-- NoClip physics loop
		local connNoclip = RunService.Stepped:Connect(function()
			local Character = LocalPlayer.Character
			if State.NoClip and Character then
				for _, child in ipairs(Character:GetDescendants()) do
					if child:IsA("BasePart") and child.CanCollide then
						child.CanCollide = false
					end
				end
			end
		end)
		
		-- Sprint input hooks
		local connSprintBegan = UserInputService.InputBegan:Connect(function(input, processed)
			if processed then return end
			if input.KeyCode == Enum.KeyCode.LeftShift and State.SprintEnabled then
				local Character = LocalPlayer.Character
				local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
				if Humanoid then
					Humanoid.WalkSpeed = State.WalkSpeed + 20
				end
			end
		end)
		local connSprintEnded = UserInputService.InputEnded:Connect(function(input, processed)
			if input.KeyCode == Enum.KeyCode.LeftShift then
				local Character = LocalPlayer.Character
				local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
				if Humanoid then
					Humanoid.WalkSpeed = State.WalkSpeed
				end
			end
		end)
		
		if connectionsRegistry then
			table.insert(connectionsRegistry, connAdded)
			table.insert(connectionsRegistry, connJump)
			table.insert(connectionsRegistry, connNoclip)
			table.insert(connectionsRegistry, connSprintBegan)
			table.insert(connectionsRegistry, connSprintEnded)
		end
	end
	
	function Movement.BuildPage(win, page)
		-- Group 1: Physics Modifications
		local physicsGroup = Components.GroupBox(page, "Core Physics Modifications")
		
		local walkspeedSlider = Components.Slider(physicsGroup, "Walk Speed", 16, 150, 16, " studs/s", "move_walkspeed", function(val)
			State.WalkSpeed = val
			local Character = LocalPlayer.Character
			local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
			if Humanoid then
				Humanoid.WalkSpeed = val
			end
		end)
	
		local jumppowerSlider = Components.Slider(physicsGroup, "Jump Power", 50, 300, 50, " studs/s", "move_jumppower", function(val)
			State.JumpPower = val
			local Character = LocalPlayer.Character
			local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
			if Humanoid then
				Humanoid.JumpPower = val
				Humanoid.UseJumpPower = true
			end
		end)
	
		local gravitySlider = Components.Slider(physicsGroup, "Workspace Gravity", 0, 300, 196.2, " studs/s^2", "move_gravity", function(val)
			State.Gravity = val
			workspace.Gravity = val
		end)
	
		local fovSlider = Components.Slider(physicsGroup, "Field Of View (FOV)", 70, 120, 70, " deg", "move_fov", function(val)
			State.FOV = val
			workspace.CurrentCamera.FieldOfView = val
		end)
	
		-- Group 2: Special Exploits
		local exploitsGroup = Components.GroupBox(page, "Special Exploits & Actions")
	
		local sprintToggle = Components.Toggle(exploitsGroup, "Sprint (Shift)", false, "move_sprint", function(val)
			State.SprintEnabled = val
		end)
	
		local infJumpToggle = Components.Toggle(exploitsGroup, "Infinite Jump", false, "move_infjump", function(val)
			State.InfiniteJump = val
		end)
	
		local flyToggle = Components.Toggle(exploitsGroup, "Fly (W/A/S/D/Space/Ctrl)", false, "move_fly", function(val)
			setFly(val)
		end)
	
		local noclipToggle = Components.Toggle(exploitsGroup, "Noclip", false, "move_noclip", function(val)
			State.NoClip = val
		end)
	
		-- Group 3: Speed Presets & Resets
		local presetsGroup = Components.GroupBox(page, "Speed Presets & Resets")
	
		Components.Button(presetsGroup, "Walk Speed: Normal (16)", function()
			if walkspeedSlider then walkspeedSlider:Set(16) end
		end)
	
		Components.Button(presetsGroup, "Walk Speed: Fast (50)", function()
			if walkspeedSlider then walkspeedSlider:Set(50) end
		end)
	
		Components.Button(presetsGroup, "Walk Speed: Ultra (100)", function()
			if walkspeedSlider then walkspeedSlider:Set(100) end
		end)
	
		Components.Button(presetsGroup, "Reset All Movement Modifications", function()
			if walkspeedSlider then walkspeedSlider:Set(16) end
			if jumppowerSlider then jumppowerSlider:Set(50) end
			if gravitySlider then gravitySlider:Set(196.2) end
			if fovSlider then fovSlider:Set(70) end
			if sprintToggle then sprintToggle:Set(false) end
			if infJumpToggle then infJumpToggle:Set(false) end
			if flyToggle then flyToggle:Set(false) end
			if noclipToggle then noclipToggle:Set(false) end
			NotificationManager.Notification({
				Title = "Movement Reset",
				Content = "All physics and movement modifications reset.",
				Icon = "success",
				Duration = 3
			})
		end)
	end
	
	return Movement
	
end)()

-- =============================================================
-- MODULE: Tab
-- =============================================================
modules["Tab"] = (function()
	local HttpService = game:GetService("HttpService")
	
	local State = import("State")
	local Components = import("Components")
	local ThemeManager = import("ThemeManager")
	local ConfigManager = import("Config")
	local NotificationManager = import("Notification")
	local KeybindManager = import("Keybind")
	local Utility = import("Utility")
	
	local Tab = {}
	Tab.__index = Tab
	
	-- Check if tab is protected
	local function verifyUnprotected(self)
		if self.Protected then
			error("Cannot modify protected system tab '" .. tostring(self.Name) .. "'")
		end
	end
	
	function Tab:CreateSection(text)
		verifyUnprotected(self)
		return Components.Section(self.Page, text)
	end
	
	function Tab:CreateDivider()
		verifyUnprotected(self)
		return Components.Divider(self.Page)
	end
	
	function Tab:CreateLabel(options, sub)
		verifyUnprotected(self)
		return Components.Label(self.Page, options, sub)
	end
	
	function Tab:CreateParagraph(options, body)
		verifyUnprotected(self)
		local title, text
		if type(options) == "table" then
			title = options.Title
			text = options.Text or options.Content
		else
			title = options
			text = body
		end
		return Components.Paragraph(self.Page, title, text)
	end
	
	function Tab:CreateButton(options, callback)
		verifyUnprotected(self)
		local name, desc, cb
		if type(options) == "table" then
			name = options.Name or "Button"
			desc = options.Description
			cb = options.Callback or callback
		else
			name = options or "Button"
			cb = callback
		end
		return Components.Button(self.Page, name, cb)
	end
	
	function Tab:CreateToggle(options, flag)
		verifyUnprotected(self)
		local name, default, cb, configId
		if type(options) == "table" then
			name = options.Name or "Toggle"
			default = options.CurrentValue or false
			cb = options.Callback
			configId = options.Flag or flag
		else
			name = options or "Toggle"
			default = false
			configId = flag
		end
		return Components.Toggle(self.Page, name, default, configId, cb)
	end
	
	function Tab:CreateSlider(options, flag)
		verifyUnprotected(self)
		local name, min, max, default, cb, configId, suffix, increment
		if type(options) == "table" then
			name = options.Name or "Slider"
			local range = options.Range or {0, 100}
			min = range[1] or 0
			max = range[2] or 100
			default = options.CurrentValue or min
			cb = options.Callback
			configId = options.Flag or flag
			suffix = options.Suffix or ""
			increment = options.Increment
		else
			name = options or "Slider"
			min, max, default = 0, 100, 50
			configId = flag
			suffix = ""
		end
		return Components.Slider(self.Page, name, min, max, default, suffix, configId, cb, increment)
	end
	
	function Tab:CreateColorPicker(options, flag)
		verifyUnprotected(self)
		local name, default, cb, configId
		if type(options) == "table" then
			name = options.Name or "Color Picker"
			default = options.Color or Color3.fromRGB(255, 255, 255)
			cb = options.Callback
			configId = options.Flag or flag
		else
			name = options or "Color Picker"
			default = Color3.fromRGB(255, 255, 255)
			configId = flag
		end
		return Components.ColorPicker(self.Page, name, default, configId, cb)
	end
	
	function Tab:CreateInput(options, flag)
		verifyUnprotected(self)
		local name, placeholder, default, cb, configId
		if type(options) == "table" then
			name = options.Name or "Input"
			placeholder = options.PlaceholderText or "Enter text..."
			default = options.CurrentValue or ""
			cb = options.Callback
			configId = options.Flag or flag
		else
			name = "Input"
			placeholder = options or "Enter text..."
			default = ""
			configId = flag
		end
		return Components.Input(self.Page, name, placeholder, default, configId, cb)
	end
	
	function Tab:CreateDropdown(options, flag)
		verifyUnprotected(self)
		if type(options) == "table" then
			if options.MultipleOptions then
				local defaults = options.CurrentOption or {}
				return Components.MultiDropdown(self.Page, options.Name, options.Options, defaults, options.Flag or flag, options.Callback)
			else
				local default = type(options.CurrentOption) == "table" and options.CurrentOption[1] or options.CurrentOption
				local cb = options.Callback
				local wrappedCallback = function(val)
					if cb then
						pcall(cb, {val})
					end
				end
				return Components.Dropdown(self.Page, options.Name, options.Options, default, options.Flag or flag, wrappedCallback)
			end
		else
			return Components.Dropdown(self.Page, options, {}, nil, flag, nil)
		end
	end
	
	function Tab:CreateBind(options, flag)
		verifyUnprotected(self)
		local name, default, cb, configId, onChanged
		if type(options) == "table" then
			name = options.Name or "Keybind"
			local bindVal = options.CurrentBind or Enum.KeyCode.RightControl
			if type(bindVal) == "string" then
				bindVal = Enum.KeyCode[bindVal] or Enum.KeyCode.RightControl
			end
			default = bindVal
			cb = options.Callback
			onChanged = options.OnChangedCallback
			configId = options.Flag or flag
		else
			name = options or "Keybind"
			default = Enum.KeyCode.RightControl
			configId = flag
		end
		
		local currentKey = default
		local bindName = "Bind_" .. name .. "_" .. HttpService:GenerateGUID(false)
		
		local function trigger()
			if cb then
				pcall(cb, true)
			end
		end
		
		KeybindManager.Register(bindName, currentKey, trigger)
		
		local wrappedCallback = function(newKey)
			currentKey = newKey
			KeybindManager.Set(bindName, newKey)
			if onChanged then
				pcall(onChanged, newKey)
			end
		end
		
		return Components.Keybind(self.Page, name, default, configId, wrappedCallback)
	end
	
	function Tab:CreateProgressBar(text, defaultPercent)
		verifyUnprotected(self)
		return Components.ProgressBar(self.Page, text, defaultPercent)
	end
	
	function Tab:CreateGroupBox(title)
		verifyUnprotected(self)
		local box = Components.GroupBox(self.Page, title)
		local subTab = setmetatable({
			Page = box,
			Window = self.Window,
			Name = self.Name .. "_" .. title,
			Protected = false,
		}, Tab)
		return subTab
	end
	
	function Tab:CreateContainer(height)
		verifyUnprotected(self)
		local container = Components.Container(self.Page, height)
		local subTab = setmetatable({
			Page = container,
			Window = self.Window,
			Name = self.Name .. "_Container",
			Protected = false,
		}, Tab)
		return subTab
	end
	
	function Tab:CreateBadge(label, badgeText, badgeColor)
		verifyUnprotected(self)
		return Components.Badge(self.Page, label, badgeText, badgeColor)
	end
	
	function Tab:CreateImageButton(imageId, callback)
		verifyUnprotected(self)
		return Components.ImageButton(self.Page, imageId, callback)
	end
	
	function Tab:BuildThemeSection()
		verifyUnprotected(self)
		
		Components.Section(self.Page, "Theme Configuration")
		
		Components.Dropdown(self.Page, "Interface Theme", {"Dark", "Light"}, State.ThemeName, nil, function(val)
			ThemeManager.SetTheme(val)
		end)
		
		Components.ColorPicker(self.Page, "Theme Accent Color", State.Accent, nil, function(col)
			ThemeManager.SetAccent(col)
		end)
		
		Components.Toggle(self.Page, "Enable Interface Animations", State.AnimationsEnabled, nil, function(val)
			State.AnimationsEnabled = val
		end)
		
		Components.Toggle(self.Page, "Use Environmental Background Blur", State.BlurEnabled, nil, function(val)
			State.BlurEnabled = val
			Utility.UpdateBlurState()
		end)
	end
	
	function Tab:BuildConfigSection()
		verifyUnprotected(self)
		
		Components.Section(self.Page, "Configuration Profiles")
		
		Components.Button(self.Page, "Save Profile Config", function()
			ConfigManager.Save("default")
		end)
		
		Components.Button(self.Page, "Load Profile Config", function()
			ConfigManager.Load("default")
		end)
		
		Components.Button(self.Page, "Reset Config to Defaults", function()
			ConfigManager.Reset()
			ThemeManager.SetTheme("Dark")
			ThemeManager.SetAccent(Color3.fromRGB(79, 140, 255))
			State.AnimationsEnabled = true
			State.BlurEnabled = true
			Utility.UpdateBlurState()
			NotificationManager.Notification({
				Title = "Config",
				Content = "Config reset to factory defaults.",
				Icon = "info",
				Duration = 3
			})
		end)
	end
	
	return Tab
	
end)()

-- =============================================================
-- MODULE: Window
-- =============================================================
modules["Window"] = (function()
	local Players = game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")
	local HttpService = game:GetService("HttpService")
	
	local State = import("State")
	local Utility = import("Utility")
	local ThemeManager = import("ThemeManager")
	local ConfigManager = import("Config")
	local Components = import("Components")
	local NotificationManager = import("Notification")
	local KeybindManager = import("Keybind")
	
	local New = Utility.New
	local Round = Utility.Round
	local Stroke = Utility.Stroke
	local GradientStroke = Utility.GradientStroke
	local Pad = Utility.Pad
	local AttachRipple = Utility.AttachRipple
	local AttachShadow = Utility.AttachShadow
	local AttachTooltip = Utility.AttachShadow -- Wait, we had Tooltip.Attach, let's import Tooltip
	local Tooltip = import("Tooltip")
	local AttachTooltip = Tooltip.Attach
	
	local registerTheme = ThemeManager.RegisterTheme
	local registerAccent = ThemeManager.RegisterAccent
	
	local Window = {}
	Window.__index = Window
	
	-- Helper: Check if file system is available
	local function fsAvailable()
		return typeof(writefile) == "function" and typeof(readfile) == "function"
	end
	
	-- Helper: Create protected tab proxy
	local function createProtectedTabProxy(tabObj)
		local proxy = newproxy(true)
		local mt = getmetatable(proxy)
		mt.__index = function(self, key)
			-- Disallow modifying functions, return a function that errors if it tries to add elements
			if key == "CreateButton" or key == "CreateToggle" or key == "CreateSlider" or 
			   key == "CreateColorPicker" or key == "CreateInput" or key == "CreateDropdown" or 
			   key == "CreateBind" or key == "CreateSection" or key == "CreateDivider" or 
			   key == "CreateProgressBar" or key == "CreateGroupBox" or key == "CreateContainer" or 
			   key == "CreateBadge" or key == "CreateImageButton" or key == "BuildThemeSection" or 
			   key == "BuildConfigSection" then
				return function()
					error("Cannot modify protected system tab '" .. tostring(tabObj.Name) .. "'")
				end
			end
			if key == "Page" or key == "Window" then
				return nil
			end
			return tabObj[key]
		end
		mt.__newindex = function(self, key, value)
			error("Cannot modify properties of protected system tab '" .. tostring(tabObj.Name) .. "'")
		end
		mt.__tostring = function()
			return "ProtectedTab(" .. tostring(tabObj.Name) .. ")"
		end
		mt.__metatable = "The metatable is locked"
		return proxy
	end
	
	-- Helper: Create public window proxy
	local function createPublicWindowProxy(winObj)
		local proxy = newproxy(true)
		local mt = getmetatable(proxy)
		
		local allowedMethods = {
			CreateTab = function(self, ...) return winObj:CreateTab(...) end,
			CreateHomeTab = function(self, ...) return winObj:CreateHomeTab(...) end,
			Confirm = function(self, ...) return winObj:Confirm(...) end,
		}
		
		mt.__index = function(self, key)
			if allowedMethods[key] then
				return allowedMethods[key]
			elseif key == "Tabs" then
				return winObj.Tabs
			elseif key == "Title" then
				return winObj.Title
			elseif key == "DiscordInvite" then
				return winObj.DiscordInvite
			elseif key == "SupportedExecutors" then
				return winObj.SupportedExecutors
			end
			return nil
		end
		
		mt.__newindex = function(self, key, value)
			error("Cannot modify fields of the Window object.")
		end
		
		mt.__tostring = function()
			return "Window(" .. tostring(winObj.Title) .. ")"
		end
		
		mt.__metatable = "The metatable is locked"
		return proxy
	end
	
	function Window:CreateTab(options, icon)
		local Tab = import("Tab")
		local name
		local iconStr = icon
		if type(options) == "table" then
			name = options.Name
			iconStr = options.Icon or iconStr
		else
			name = options
		end
	
		if type(name) ~= "string" or name == "" then
			error("Tab name must be a non-empty string.")
		end
	
		local lowerName = name:lower()
		if lowerName == "home" or lowerName == "movement" or lowerName == "settings" then
			error("Tab name '" .. name .. "' is reserved by Ecco UI.")
		end
	
		local tabBtn, indicator, iconLbl = self._createTabButton({ Name = name, Icon = iconStr or "📄" })
		local tabCount = 0
		for _ in pairs(self._tabButtons) do tabCount += 1 end
		tabBtn.LayoutOrder = tabCount + 1
		self._tabButtons[name] = tabBtn
		
		local page = self._createPage(name, false)
		self._pages[name] = page
		
		tabBtn.MouseButton1Click:Connect(function()
			self._selectTab(name)
		end)
		
		local tabApi = setmetatable({
			Page = page,
			Window = self,
			Name = name,
			Protected = false,
		}, Tab)
		
		-- Developers get the raw tab API for custom tabs
		return tabApi
	end
	
	function Window:CreateHomeTab(options)
		if type(options) == "table" then
			if options.DiscordInvite then
				self.DiscordInvite = options.DiscordInvite
			end
			if options.SupportedExecutors then
				self.SupportedExecutors = options.SupportedExecutors
			end
		end
		State.InitializingSystemUI = true
		self:_buildHomeShowcase()
		State.InitializingSystemUI = false
		return self.Tabs.Home
	end
	
	function Window:Confirm(title, text, confirmCallback, cancelCallback)
		if self._modalShow then
			self._modalShow(title, text, confirmCallback, cancelCallback)
		end
	end
	
	function Window:CreateWindow(options)
		options = options or {}
		local win = setmetatable({}, Window)
		
		win.Title = options.Name or "Ecco UI"
		win.Tabs = {}
		win._tabButtons = {}
		win._pages = {}
		win.DiscordInvite = options.DiscordInvite or "discord.gg/hiddenrbx"
		win.SupportedExecutors = options.SupportedExecutors or { "Volt", "Wave", "Delta" }
	
		-- Setup Config settings
		local configFolder = "EccoUI"
		if options.ConfigSettings and options.ConfigSettings.ConfigFolder then
			configFolder = options.ConfigSettings.ConfigFolder
			if options.ConfigSettings.RootFolder then
				configFolder = options.ConfigSettings.RootFolder .. "/" .. configFolder
			end
		end
		ConfigManager.Folder = configFolder
	
		local function showKeySystem(keySettings, onPassed)
			local keys = keySettings.Key or {}
			local note = keySettings.Note or ""
			local title = keySettings.Title or "Key Verification"
			local subtitle = keySettings.Subtitle or "Please enter your key"
			
			-- Check if key is already saved on disk
			if keySettings.SaveKey and fsAvailable() then
				ConfigManager.EnsureFolder()
				local path = ConfigManager.Folder .. "/key.json"
				if typeof(isfile) == "function" and isfile(path) then
					local ok, content = pcall(readfile, path)
					if ok then
						for _, k in ipairs(keys) do
							if content == k then
								onPassed()
								return
							end
						end
					end
				end
			end
	
			-- Construct Key UI
			local keyOverlay = New("Frame", {
				Name = "KeySystemOverlay",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = State.Theme.Background,
				BackgroundTransparency = 0.05,
				ZIndex = 20000,
				Parent = State.ScreenGui,
			})
			Round(keyOverlay, 0)
			AttachShadow(keyOverlay)
	
			local keyBox = New("Frame", {
				Size = UDim2.new(0, 340, 0, 240),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = State.Theme.Surface,
				Parent = keyOverlay,
			})
			Round(keyBox, 16)
			local keyStroke = Stroke(keyBox, State.Theme.Stroke, 1.2, 0.2)
			Pad(keyBox, 16, 16, 16, 16)
			registerTheme(keyBox, "BackgroundColor3", "Surface")
			registerTheme(keyStroke, "Color", "Stroke")
	
			local lblTitle = New("TextLabel", {
				Text = title,
				Font = Enum.Font.GothamBold,
				TextSize = 16,
				TextColor3 = State.Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 24),
				Parent = keyBox,
			})
			registerTheme(lblTitle, "TextColor3", "Text")
	
			local lblSubtitle = New("TextLabel", {
				Text = subtitle,
				Font = Enum.Font.Gotham,
				TextSize = 12,
				TextColor3 = State.Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 0, 24),
				Size = UDim2.new(1, 0, 0, 18),
				Parent = keyBox,
			})
			registerTheme(lblSubtitle, "TextColor3", "SubText")
	
			local lblNote = New("TextLabel", {
				Text = note,
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextColor3 = State.Theme.SubText,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 0, 46),
				Size = UDim2.new(1, 0, 0, 48),
				Parent = keyBox,
			})
			registerTheme(lblNote, "TextColor3", "SubText")
	
			local inputFrame = New("Frame", {
				Size = UDim2.new(1, 0, 0, 36),
				Position = UDim2.new(0, 0, 0, 100),
				BackgroundColor3 = State.Theme.SurfaceLighter,
				Parent = keyBox,
			})
			Round(inputFrame, 10)
			local inputStroke = Stroke(inputFrame, State.Theme.Stroke, 1, 0.3)
			Pad(inputFrame, 12, 0, 12, 0)
			registerTheme(inputFrame, "BackgroundColor3", "SurfaceLighter")
			registerTheme(inputStroke, "Color", "Stroke")
	
			local keyInput = New("TextBox", {
				Text = "",
				PlaceholderText = "Enter key here...",
				Font = Enum.Font.Gotham,
				TextSize = 13,
				TextColor3 = State.Theme.Text,
				PlaceholderColor3 = State.Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 1,
				ClearTextOnFocus = false,
				Size = UDim2.new(1, 0, 1, 0),
				Parent = inputFrame,
			})
			registerTheme(keyInput, "TextColor3", "Text")
			registerTheme(keyInput, "PlaceholderColor3", "SubText")
	
			local btnSubmit = New("TextButton", {
				Text = "Verify Key",
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextColor3 = Color3.new(1, 1, 1),
				BackgroundColor3 = State.Accent,
				Size = UDim2.new(0.5, -6, 0, 36),
				Position = UDim2.new(0.5, 6, 0, 156),
				AutoButtonColor = false,
				Parent = keyBox,
			})
			Round(btnSubmit, 10)
			registerAccent(btnSubmit, "BackgroundColor3")
			AttachRipple(btnSubmit)
	
			local btnGet = New("TextButton", {
				Text = "Get Key / Discord",
				Font = Enum.Font.GothamMedium,
				TextSize = 13,
				TextColor3 = State.Theme.Text,
				BackgroundColor3 = State.Theme.SurfaceLighter,
				Size = UDim2.new(0.5, -6, 0, 36),
				Position = UDim2.new(0, 0, 0, 156),
				AutoButtonColor = false,
				Parent = keyBox,
			})
			Round(btnGet, 10)
			registerTheme(btnGet, "BackgroundColor3", "SurfaceLighter")
			registerTheme(btnGet, "TextColor3", "Text")
			AttachRipple(btnGet)
	
			keyInput.Focused:Connect(function()
				Utility.Tween(inputStroke, 0.15, { Color = State.Accent, Transparency = 0 })
			end)
			keyInput.FocusLost:Connect(function()
				Utility.Tween(inputStroke, 0.15, { Color = State.Theme.Stroke, Transparency = 0.3 })
			end)
	
			btnSubmit.MouseButton1Click:Connect(function()
				local inputVal = keyInput.Text
				local isCorrect = false
				for _, k in ipairs(keys) do
					if inputVal == k then
						isCorrect = true
						break
					end
				end
				if isCorrect then
					if keySettings.SaveKey and fsAvailable() then
						pcall(writefile, ConfigManager.Folder .. "/key.json", inputVal)
					end
					NotificationManager.Notify("Verification Successful", "Access granted. Loading user interface...", 4, "Success")
					Utility.Tween(keyOverlay, 0.3, { BackgroundTransparency = 1 })
					local descendants = keyOverlay:GetDescendants()
					for _, d in ipairs(descendants) do
						if d:IsA("TextLabel") or d:IsA("TextBox") or d:IsA("TextButton") then
							Utility.Tween(d, 0.3, { TextTransparency = 1 })
						elseif d:IsA("Frame") or d:IsA("ImageLabel") then
							Utility.Tween(d, 0.3, { BackgroundTransparency = 1, ImageTransparency = 1 })
						end
					end
					task.delay(0.3, function()
						keyOverlay:Destroy()
						onPassed()
					end)
				else
					Utility.Tween(inputStroke, 0.15, { Color = State.Theme.Error, Transparency = 0 })
					keyInput.Text = ""
					keyInput.PlaceholderText = "Invalid key! Try again."
					task.delay(1.5, function()
						if keyInput then
							keyInput.PlaceholderText = "Enter key here..."
							Utility.Tween(inputStroke, 0.15, { Color = State.Theme.Stroke, Transparency = 0.3 })
						end
					end)
				end
			end)
	
			btnGet.MouseButton1Click:Connect(function()
				if keySettings.SecondAction and keySettings.SecondAction.Enabled then
					local link = keySettings.SecondAction.Parameter or ""
					if keySettings.SecondAction.Type == "Link" and link ~= "" then
						if Utility.setClipboardText(link) then
							NotificationManager.Notify("Link Copied", "Get-key URL copied to clipboard.", 3, "Success")
						else
							NotificationManager.Notify("Clipboard Error", "Could not copy link to clipboard.", 3, "Error")
						end
					end
				else
					NotificationManager.Notify("Info", "No key link configured.", 3, "Info")
				end
			end)
		end
	
		local function startUI()
			-- Setup Loading Screen
			if options.LoadingEnabled then
				local loading = New("Frame", {
					Name = "LoadingScreen",
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundColor3 = State.Theme.Background,
					BackgroundTransparency = 0.05,
					ZIndex = 10000,
					Parent = State.ScreenGui,
				})
				Round(loading, 0)
				
				local loaderBar = New("Frame", {
					Size = UDim2.new(0, 200, 0, 4),
					Position = UDim2.new(0.5, 0, 0.5, 30),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = State.Theme.SurfaceLight,
					Parent = loading,
				})
				Round(loaderBar, 2)
				local loaderFill = New("Frame", {
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundColor3 = State.Accent,
					Parent = loaderBar,
				})
				Round(loaderFill, 2)
				
				local lblLoadingTitle = New("TextLabel", {
					Text = options.LoadingTitle or "Ecco System",
					Font = Enum.Font.GothamBold,
					TextSize = 22,
					TextColor3 = State.Theme.Text,
					Position = UDim2.new(0.5, 0, 0.5, -20),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Parent = loading,
				})
				
				local lblLoadingSub = New("TextLabel", {
					Text = options.LoadingSubtitle or "Initializing interface components...",
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextColor3 = State.Theme.SubText,
					Position = UDim2.new(0.5, 0, 0.5, 5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Parent = loading,
				})
	
				Utility.Tween(loaderFill, 1.4, { Size = UDim2.new(1, 0, 1, 0) }, Enum.EasingStyle.Sine)
				task.wait(1.5)
				
				Utility.Tween(loading, 0.35, { BackgroundTransparency = 1 })
				Utility.Tween(lblLoadingTitle, 0.35, { TextTransparency = 1 })
				Utility.Tween(lblLoadingSub, 0.35, { TextTransparency = 1 })
				Utility.Tween(loaderBar, 0.35, { BackgroundTransparency = 1 })
				Utility.Tween(loaderFill, 0.35, { BackgroundTransparency = 1 })
				task.delay(0.35, function() loading:Destroy() end)
			end
	
			-- 1. Main visual container
			local BASE_WIDTH, BASE_HEIGHT = 560, 360
			local DOCK_HEIGHT = 56
	
			local MainHolder = New("Frame", {
				Name = "MainHolder",
				BackgroundTransparency = 1,
				Size = UDim2.new(0, BASE_WIDTH, 0, BASE_HEIGHT + DOCK_HEIGHT + 14),
				Position = UDim2.new(0.5, 0, 1, -20),
				AnchorPoint = Vector2.new(0.5, 1),
				Parent = State.ScreenGui,
			})
	
			local ContentWindow = New("Frame", {
				Name = "ContentWindow",
				Size = UDim2.new(1, 0, 0, BASE_HEIGHT),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundColor3 = Color3.fromRGB(15, 15, 20),
				BackgroundTransparency = 0.25,
				ClipsDescendants = true,
				Parent = MainHolder,
			})
			Round(ContentWindow, 16)
			local contentStroke, contentStrokeGrad = GradientStroke(ContentWindow, Color3.fromRGB(120, 130, 160), Color3.fromRGB(35, 40, 50), 1.2, 0.2)
			AttachShadow(ContentWindow, nil, UDim2.new(1, 80, 1, 80))
	
			registerTheme(ContentWindow, "BackgroundColor3", "Background")
	
			local AcrylicGradient = New("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
				}),
				Rotation = 45,
				Parent = ContentWindow,
			})
	
			local TitleBar = New("Frame", {
				Name = "TitleBar",
				Size = UDim2.new(1, 0, 0, 32),
				BackgroundTransparency = 1,
				Parent = ContentWindow,
			})
			Pad(TitleBar, 14, 0, 14, 0)
	
			local TitleLabel = New("TextLabel", {
				Text = win.Title,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextColor3 = State.Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Size = UDim2.new(0.5, 0, 1, 0),
				Parent = TitleBar,
			})
			registerTheme(TitleLabel, "TextColor3", "Text")
	
			local ControlButtons = New("Frame", {
				Size = UDim2.new(0.5, 0, 1, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				BackgroundTransparency = 1,
				Parent = TitleBar,
			})
			local controlLayout = New("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 12),
				Parent = ControlButtons,
			})
	
			local MinimizeBtn = New("TextButton", {
				Text = "—",
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextColor3 = State.Theme.SubText,
				Size = UDim2.new(0, 24, 0, 24),
				BackgroundTransparency = 1,
				Parent = ControlButtons,
			})
			registerTheme(MinimizeBtn, "TextColor3", "SubText")
			AttachTooltip(MinimizeBtn, "Minimize Window")
	
			local PageHolder = New("Frame", {
				Name = "PageHolder",
				Size = UDim2.new(1, 0, 1, -32),
				Position = UDim2.new(0, 0, 0, 32),
				BackgroundTransparency = 1,
				Parent = ContentWindow,
			})
	
			-- 2. Bottom Dock taskbar
			local Dock = New("Frame", {
				Name = "Dock",
				Size = UDim2.new(0, 240, 0, DOCK_HEIGHT),
				Position = UDim2.new(0.5, 0, 1, 0),
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = State.Theme.Surface,
				BackgroundTransparency = 0.05,
				ZIndex = 5,
				Parent = MainHolder,
			})
			Round(Dock, 999)
			local dockStroke, dockStrokeGrad = GradientStroke(Dock, Color3.fromRGB(100, 110, 130), Color3.fromRGB(35, 35, 45), 1.2, 0.2)
			AttachShadow(Dock, nil, UDim2.new(1, 40, 1, 40))
			local ButtonHolder = New("Frame", {
				Name = "ButtonHolder",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 6,
				Parent = Dock,
			})
			Pad(ButtonHolder, 8, 4, 8, 4)
	
			local DockTooltip = New("Frame", {
				Name = "DockTooltip",
				BackgroundColor3 = State.Theme.SurfaceLighter,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 0, 0, 24),
				AutomaticSize = Enum.AutomaticSize.X,
				Position = UDim2.new(0.5, 0, 1, -(DOCK_HEIGHT + 18)),
				AnchorPoint = Vector2.new(0.5, 1),
				Visible = false,
				ZIndex = 20,
				Parent = MainHolder,
			})
			Round(DockTooltip, 8)
			local dtStroke = Stroke(DockTooltip, State.Theme.Stroke, 1, 1)
			registerTheme(DockTooltip, "BackgroundColor3", "SurfaceLighter")
			registerTheme(dtStroke, "Color", "Stroke")
			Pad(DockTooltip, 10, 0, 10, 0)
	
			local DockTooltipLabel = New("TextLabel", {
				Name = "Label",
				Text = "",
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextColor3 = State.Theme.Text,
				TextTransparency = 1,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Parent = DockTooltip,
			})
			registerTheme(DockTooltipLabel, "TextColor3", "Text")
	
			registerTheme(Dock, "BackgroundColor3", "Surface")
			registerTheme(dockStroke, "Color", "Stroke")
	
			local dockLayout = New("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = ButtonHolder,
			})
	
			-- Setup Draggable Clamped Taskbar
			do
				local dragging = false
				local dragStart, startPos
				Dock.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						dragging = true
						dragStart = input.Position
						startPos = MainHolder.Position
						local conn
						conn = input.Changed:Connect(function()
							if input.UserInputState == Enum.UserInputState.End then
								dragging = false
								conn:Disconnect()
							end
						end)
					end
				end)
				UserInputService.InputChanged:Connect(function(input)
					if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
						local delta = input.Position - dragStart
						local viewport = workspace.CurrentCamera.ViewportSize
						local size = MainHolder.AbsoluteSize
						
						local targetX = startPos.X.Offset + delta.X
						local targetY = startPos.Y.Offset + delta.Y
						
						local clampX = math.clamp(targetX, -viewport.X/2 + size.X/2, viewport.X/2 - size.X/2)
						local clampY = math.clamp(targetY, -viewport.Y + size.Y, -20)
						
						MainHolder.Position = UDim2.new(0.5, clampX, 1, clampY)
					end
				end)
			end
	
			-- Tab selection helpers
			local TabButtonsByName = {}
			local PagesByName = {}
	
			local function SelectTab(name)
				local ok, err = pcall(function()
					if State.ActiveTab == name and not State.Minimized then return end
					State.ActiveTab = name
					
					for tName, btn in pairs(TabButtonsByName) do
						local isSelected = (tName == name)
						local indicator = btn:FindFirstChild("Indicator")
						local ic = btn:FindFirstChild("Icon")
	
						if isSelected then
							Utility.Tween(btn, 0.25, { BackgroundTransparency = 0.9, BackgroundColor3 = Color3.new(1, 1, 1) })
							if indicator then
								Utility.Tween(indicator, 0.25, { Size = UDim2.new(0, 18, 0, 3), BackgroundTransparency = 0 })
							end
							if ic then Utility.Tween(ic, 0.25, { TextColor3 = State.Accent }) end
						else
							Utility.Tween(btn, 0.25, { BackgroundTransparency = 1, BackgroundColor3 = State.Theme.SurfaceLight })
							if indicator then
								Utility.Tween(indicator, 0.25, { Size = UDim2.new(0, 0, 0, 3), BackgroundTransparency = 1 })
							end
							if ic then Utility.Tween(ic, 0.25, { TextColor3 = State.Theme.SubText }) end
						end
					end
	
					-- Slide/fade page views
					for pName, page in pairs(PagesByName) do
						local isSelected = (pName == name)
						local pageGroup = page.Parent -- CanvasGroup
						if isSelected then
							pageGroup.Visible = true
							pageGroup.Position = UDim2.new(0, 0, 0, 15)
							pageGroup.GroupTransparency = 1
							Utility.Tween(pageGroup, 0.3, { Position = UDim2.new(0, 0, 0, 0), GroupTransparency = 0 })
						else
							if pageGroup.Visible then
								Utility.Tween(pageGroup, 0.2, { Position = UDim2.new(0, 0, 0, -15), GroupTransparency = 1 })
								task.delay(0.2, function()
									if State.ActiveTab ~= pName then
										pageGroup.Visible = false
									end
								end)
							end
						end
					end
				end)
				if not ok then
					pcall(writefile, "select_error.txt", "SelectTab error: " .. tostring(err))
				end
			end
	
			local function createTabButton(def)
				local btn = New("TextButton", {
					Name = def.Name,
					Text = "",
					AutoButtonColor = false,
					Size = UDim2.new(0, 48, 0, 48),
					BackgroundColor3 = State.Theme.SurfaceLight,
					BackgroundTransparency = 1,
					Parent = ButtonHolder,
				})
				Round(btn, 999)
				AttachRipple(btn, Color3.new(1, 1, 1))
	
				local indicator = New("Frame", {
					Name = "Indicator",
					Size = UDim2.new(0, 0, 0, 3),
					Position = UDim2.new(0.5, 0, 1, -2),
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundColor3 = State.Accent,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Parent = btn,
				})
				Round(indicator, 999)
				registerAccent(indicator, "BackgroundColor3")
	
				local iconLbl = New("TextLabel", {
					Name = "Icon",
					Text = def.Icon,
					Font = Enum.Font.Gotham,
					TextSize = 22,
					TextColor3 = State.Theme.SubText,
					Size = UDim2.new(1, 0, 1, 0),
					Position = UDim2.new(0, 0, 0, 0),
					BackgroundTransparency = 1,
					Parent = btn,
				})
				registerTheme(iconLbl, "TextColor3", "SubText")
	
				-- Floating tooltip slide animation
				btn.MouseEnter:Connect(function()
					DockTooltipLabel.Text = def.Name
					DockTooltip.Visible = true
					local xOffset = (btn.AbsolutePosition.X - MainHolder.AbsolutePosition.X) + (btn.AbsoluteSize.X / 2)
					DockTooltip.Position = UDim2.new(0, xOffset, 1, -(DOCK_HEIGHT + 10))
					
					Utility.Tween(DockTooltip, 0.2, { Position = UDim2.new(0, xOffset, 1, -(DOCK_HEIGHT + 16)), BackgroundTransparency = 0.15 })
					Utility.Tween(dtStroke, 0.2, { Transparency = 0.3 })
					Utility.Tween(DockTooltipLabel, 0.2, { TextTransparency = 0 })
				end)
	
				btn.MouseLeave:Connect(function()
					Utility.Tween(DockTooltip, 0.15, { BackgroundTransparency = 1 })
					Utility.Tween(dtStroke, 0.15, { Transparency = 1 })
					Utility.Tween(DockTooltipLabel, 0.15, { TextTransparency = 1 })
					task.delay(0.15, function()
						if DockTooltip.BackgroundTransparency == 1 then
							DockTooltip.Visible = false
						end
					end)
				end)
	
				ThemeManager.OnChange(function()
					if State.ActiveTab == def.Name then
						btn.BackgroundColor3 = Color3.new(1, 1, 1)
						btn.BackgroundTransparency = 0.9
						if iconLbl then iconLbl.TextColor3 = State.Accent end
					end
				end)
	
				AttachTooltip(btn, def.Name)
	
				task.defer(function()
					local num = 0
					for _ in pairs(TabButtonsByName) do num += 1 end
					local newDockWidth = (num * 48) + ((num - 1) * 8) + 16
					Utility.Tween(Dock, 0.25, { Size = UDim2.new(0, newDockWidth, 0, DOCK_HEIGHT) })
				end)
	
				return btn, indicator, iconLbl
			end
	
			local function createPage(name, visible)
				local cg = New("CanvasGroup", {
					Name = name .. "Page",
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Visible = visible,
					Parent = PageHolder,
				})
				
				local pageScroll = New("ScrollingFrame", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					ScrollBarThickness = 4,
					ScrollBarImageColor3 = State.Accent,
					ScrollBarImageTransparency = 0.4,
					CanvasSize = UDim2.new(0, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					Parent = cg,
				})
				Pad(pageScroll, 16, 12, 16, 14)
				registerAccent(pageScroll, "ScrollBarImageColor3")
	
				local list = New("UIListLayout", {
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
					Parent = pageScroll,
				})
				
				pageScroll.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						pageScroll.ScrollingEnabled = true
					end
				end)
	
				return pageScroll
			end
	
			-- 3. Confirmation Dialog Modals
			local ConfirmationModal = {}
			do
				local modalOverlay = New("Frame", {
					Name = "ModalOverlay",
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = 1,
					Visible = false,
					ZIndex = 100,
					Parent = ContentWindow,
				})
				Round(modalOverlay, 16)
	
				local modalBox = New("Frame", {
					Size = UDim2.new(0, 280, 0, 150),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = State.Theme.Surface,
					Parent = modalOverlay,
				})
				Round(modalBox, 14)
				local modalStroke = Stroke(modalBox, State.Theme.Stroke, 1, 0.2)
				Pad(modalBox, 16, 14, 16, 14)
				registerTheme(modalBox, "BackgroundColor3", "Surface")
				registerTheme(modalStroke, "Color", "Stroke")
	
				local lblModalTitle = New("TextLabel", {
					Text = "Confirmation Required",
					Font = Enum.Font.GothamBold,
					TextSize = 14,
					TextColor3 = State.Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 20),
					Parent = modalBox,
				})
				registerTheme(lblModalTitle, "TextColor3", "Text")
	
				local lblModalText = New("TextLabel", {
					Text = "Placeholder body text.",
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextColor3 = State.Theme.SubText,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 60),
					Position = UDim2.new(0, 0, 0, 24),
					Parent = modalBox,
				})
				registerTheme(lblModalText, "TextColor3", "SubText")
	
				local btnConfirm = New("TextButton", {
					Text = "Confirm",
					Font = Enum.Font.GothamBold,
					TextSize = 12,
					TextColor3 = Color3.new(1, 1, 1),
					BackgroundColor3 = State.Accent,
					Size = UDim2.new(0, 110, 0, 28),
					Position = UDim2.new(1, -110, 1, -28),
					AutoButtonColor = false,
					Parent = modalBox,
				})
				Round(btnConfirm, 8)
				registerAccent(btnConfirm, "BackgroundColor3")
				AttachRipple(btnConfirm)
	
				local btnCancel = New("TextButton", {
					Text = "Cancel",
					Font = Enum.Font.GothamMedium,
					TextSize = 12,
					TextColor3 = State.Theme.Text,
					BackgroundColor3 = State.Theme.SurfaceLighter,
					Size = UDim2.new(0, 110, 0, 28),
					Position = UDim2.new(0, 0, 1, -28),
					AutoButtonColor = false,
					Parent = modalBox,
				})
				Round(btnCancel, 8)
				registerTheme(btnCancel, "BackgroundColor3", "SurfaceLighter")
				registerTheme(btnCancel, "TextColor3", "Text")
				AttachRipple(btnCancel)
	
				local currentConfirm, currentCancel
	
				function ConfirmationModal.Show(title, text, onConfirm, onCancel)
					lblModalTitle.Text = title
					lblModalText.Text = text
					currentConfirm = onConfirm
					currentCancel = onCancel
	
					modalOverlay.Visible = true
					
					local scale = modalBox:FindFirstChild("Scale") or New("UIScale", { Name = "Scale", Scale = 0.85, Parent = modalBox })
					scale.Scale = 0.85
	
					Utility.Tween(modalOverlay, 0.2, { BackgroundTransparency = 0.5 })
					Utility.Tween(scale, 0.25, { Scale = 1 })
				end
	
				local function hideModal()
					local scale = modalBox:FindFirstChild("Scale")
					Utility.Tween(modalOverlay, 0.2, { BackgroundTransparency = 1 })
					if scale then Utility.Tween(scale, 0.2, { Scale = 0.85 }) end
					task.delay(0.2, function()
						modalOverlay.Visible = false
					end)
				end
	
				btnConfirm.MouseButton1Click:Connect(function()
					hideModal()
					if currentConfirm then pcall(currentConfirm) end
				end)
				btnCancel.MouseButton1Click:Connect(function()
					hideModal()
					if currentCancel then pcall(currentCancel) end
				end)
	
				win._modalShow = ConfirmationModal.Show
			end
	
			local lastVisiblePos = MainHolder.Position
			local function setMinimized(state)
				State.Minimized = state
				if state then
					Utility.Tween(ContentWindow, 0.3, { Size = UDim2.new(1, 0, 0, 0), Position = UDim2.new(0, 0, BASE_HEIGHT + DOCK_HEIGHT + 14, 0), BackgroundTransparency = 1 })
					Utility.Tween(MinimizeBtn, 0.2, { Rotation = 180 })
					MinimizeBtn.Text = "＋"
					AttachTooltip(MinimizeBtn, "Maximize Window")
				else
					Utility.Tween(ContentWindow, 0.3, { Size = UDim2.new(1, 0, 0, BASE_HEIGHT), Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0.02 })
					Utility.Tween(MinimizeBtn, 0.2, { Rotation = 0 })
					MinimizeBtn.Text = "—"
					AttachTooltip(MinimizeBtn, "Minimize Window")
				end
				Utility.UpdateBlurState()
			end
	
			MinimizeBtn.MouseButton1Click:Connect(function()
				setMinimized(not State.Minimized)
			end)
	
			local function ToggleUI()
				State.Visible = not State.Visible
				if State.Visible then
					MainHolder.Visible = true
					Utility.Tween(MainHolder, 0.35, { Position = lastVisiblePos or UDim2.new(0.5, 0, 1, -20) })
				else
					lastVisiblePos = MainHolder.Position
					local viewport = workspace.CurrentCamera.ViewportSize
					Utility.Tween(MainHolder, 0.35, { Position = UDim2.new(0.5, lastVisiblePos.X.Offset, 1, 100) })
					task.delay(0.35, function()
						if not State.Visible then
							MainHolder.Visible = false
						end
					end)
				end
				Utility.UpdateBlurState()
			end
	
			KeybindManager.Register("ToggleUI", State.HideKey, ToggleUI)
	
			win._createTabButton = createTabButton
			win._createPage = createPage
			win._selectTab = SelectTab
			win._tabButtons = TabButtonsByName
			win._pages = PagesByName
	
			local HomePage     = createPage("Home", true)
			local MovementPage = createPage("Movement", false)
			local SettingsPage = createPage("Settings", false)
	
			local homeBtn = createTabButton({ Name = "Home", Icon = "🏠" })
			local moveBtn = createTabButton({ Name = "Movement", Icon = "🏃" })
			local settBtn = createTabButton({ Name = "Settings", Icon = "⚙" })
	
			TabButtonsByName["Home"] = homeBtn
			TabButtonsByName["Movement"] = moveBtn
			TabButtonsByName["Settings"] = settBtn
	
			PagesByName["Home"] = HomePage
			PagesByName["Movement"] = MovementPage
			PagesByName["Settings"] = SettingsPage
	
			homeBtn.MouseButton1Click:Connect(function() SelectTab("Home") end)
			moveBtn.MouseButton1Click:Connect(function() SelectTab("Movement") end)
			settBtn.MouseButton1Click:Connect(function() SelectTab("Settings") end)
	
			-- Setup system tab instances (marked Protected = true)
			local Tab = import("Tab")
			local homeTabObj = setmetatable({ Page = HomePage, Window = win, Name = "Home", Protected = true }, Tab)
			local moveTabObj = setmetatable({ Page = MovementPage, Window = win, Name = "Movement", Protected = true }, Tab)
			local settTabObj = setmetatable({ Page = SettingsPage, Window = win, Name = "Settings", Protected = true }, Tab)
	
			-- Store the underlying protected page ScrollingFrame elements in State so Components.lua layout guard can inspect them
			State.ProtectedPages = {
				[HomePage] = true,
				[MovementPage] = true,
				[SettingsPage] = true,
			}
	
			-- Setup system tabs proxies (to expose to developers in Read-Only form)
			local rawTabs = {
				Home = createProtectedTabProxy(homeTabObj),
				Movement = createProtectedTabProxy(moveTabObj),
				Settings = createProtectedTabProxy(settTabObj),
			}
	
			local tabsProxy = newproxy(true)
			local tabsMT = getmetatable(tabsProxy)
			tabsMT.__index = rawTabs
			tabsMT.__newindex = function(self, key, value)
				error("Cannot modify tabs collection directly. Use Window:CreateTab() instead.")
			end
			tabsMT.__tostring = function() return "TabsCollection" end
			tabsMT.__metatable = "The metatable is locked"
			win.Tabs = tabsProxy
	
			-- Populate the protected system interfaces
			win._buildHomeShowcase = function()
				local page = HomePage
				-- Clear page defaults
				for _, child in ipairs(page:GetChildren()) do
					if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
						child:Destroy()
					end
				end
				Components.Section(page, "Ecco UI Component Showcase")
				Components.Paragraph(page, "Reusable Roblox UI Suite", "Welcome to the showcase! Below you can find clean, theme-reactive demonstrations of every component supported by the library. This page is protected and read-only to developers.")
	
				local inputsGroup = Components.GroupBox(page, "Basic Inputs & Toggles")
				local btnShowcase = Components.Button(inputsGroup, "Ripple Button Showcase", function()
					NotificationManager.Notification({
						Title = "Action Executed",
						Content = "Ecco ripple click and custom tween transitions are working!",
						Icon = "check",
						Duration = 3
					})
				end)
				Tooltip.Attach(btnShowcase, "Click to trigger a test notification.")
	
				local toggleShowcase = Components.Toggle(inputsGroup, "Toggle Switch Showcase", false, nil, function(val)
					NotificationManager.Notification({
						Title = "Toggle Update",
						Content = "Toggle state updated to: " .. tostring(val),
						Icon = "info",
						Duration = 2
					})
				end)
	
				local progressShowcase
				local sliderShowcase = Components.Slider(inputsGroup, "Slider Showcase", 0, 100, 50, "%", nil, function(val)
					if progressShowcase then
						progressShowcase:Set(val)
					end
				end)
	
				local advancedGroup = Components.GroupBox(page, "Dropdowns, Textboxes, and Binds")
				Components.Input(advancedGroup, "Input Showcase", "Type here...", "Default Input", nil, function(txt)
					NotificationManager.Notification({
						Title = "Input Submitted",
						Content = "Input text: " .. txt,
						Icon = "info"
					})
				end)
	
				Components.Dropdown(advancedGroup, "Single Dropdown Showcase", {"Option A", "Option B", "Option C"}, "Option A", nil, function(sel)
					NotificationManager.Notification({
						Title = "Dropdown Update",
						Content = "Dropdown selection: " .. tostring(sel),
						Icon = "info"
					})
				end)
	
				Components.MultiDropdown(advancedGroup, "Multi Select Dropdown", {"Apple", "Banana", "Orange"}, {"Apple"}, nil, function(list)
					local selText = table.concat(list, ", ")
					NotificationManager.Notification({
						Title = "Multi Dropdown",
						Content = "Selected: " .. (selText == "" and "None" or selText),
						Icon = "info"
					})
				end)
	
				Components.ColorPicker(advancedGroup, "Color Picker Showcase", State.Accent, nil, function(col)
					NotificationManager.Notification({
						Title = "Color Changed",
						Content = "Accent color preview updated.",
						Icon = "palette"
					})
				end)
	
				Components.Keybind(advancedGroup, "Keybind Picker Showcase", Enum.KeyCode.F, nil, function(key)
					NotificationManager.Notification({
						Title = "Keybind Changed",
						Content = "Keybind updated to: " .. key.Name,
						Icon = "info"
					})
				end)
	
				local structuresGroup = Components.GroupBox(page, "Indicators and Layouts")
				Components.Divider(structuresGroup)
				Components.Label(structuresGroup, "Default Label Structure", "A sub-label styling detail below.")
				Components.Label(structuresGroup, "Info Label Structure", nil, 2)
				Components.Label(structuresGroup, "Warning Label Structure", nil, 3)
	
				Components.Badge(structuresGroup, "Ecco UI System Status", "Online", State.Theme.Success)
				
				local scrollCont = Components.Container(structuresGroup, 90)
				for i = 1, 4 do
					Components.Label(scrollCont, "Nested scrolling row #" .. i, "Contained in scroll container.")
				end
	
				local feedbackGroup = Components.GroupBox(page, "Utility & Confirmation Modals")
				progressShowcase = Components.ProgressBar(feedbackGroup, "Progress Bar Showcase", 50)
				
				local btnConfirm = Components.Button(feedbackGroup, "Trigger Confirmation Dialog", function()
					win:Confirm("Acknowledge Action", "Do you want to confirm this showcase execution?", function()
						NotificationManager.Notification({
							Title = "Confirmed",
							Content = "Showcase execution confirmed!",
							Icon = "check"
						})
					end, function()
						NotificationManager.Notification({
							Title = "Cancelled",
							Content = "Showcase execution cancelled.",
							Icon = "warning"
						})
					end)
				end)
	
				local imageBtn = Components.ImageButton(feedbackGroup, "rbxassetid://6031230198", function()
					NotificationManager.Notification({
						Title = "Image Clicked",
						Content = "Image Button pressed!",
						Icon = "check"
					})
				end)
				Tooltip.Attach(imageBtn, "Visual image-based action trigger.")
	
				local searchItems = {}
				local searchGroup = Components.GroupBox(page, "Dynamic Search Filtering")
				local searchBar = Components.SearchBar(searchGroup, "Filter items...", function(query)
					local q = query:lower()
					for text, cell in pairs(searchItems) do
						if q == "" or string.find(text:lower(), q) then
							cell.Visible = true
						else
							cell.Visible = false
						end
					end
				end)
				for _, name in ipairs({"Luna UI Library", "Ecco UI Library", "Synapse X", "Volt Executor", "Roblox Studio"}) do
					local cell = Components.Label(searchGroup, name, "Search filter target row.")
					searchItems[name] = cell
				end
			end
	
			win._buildMovementPage = function()
				local Movement = import("Movement")
				Movement.BuildPage(win, MovementPage)
			end
	
			win._buildSettingsPage = function()
				local page = SettingsPage
	
				Components.Section(page, "Aesthetics & Interface scaling")
	
				Components.Dropdown(page, "Interface Color Theme", {"Dark", "Light"}, "Dark", "setting_theme", function(val)
					ThemeManager.SetTheme(val)
				end)
	
				Components.ColorPicker(page, "Accent Customization", State.Accent, "setting_accent", function(col)
					ThemeManager.SetAccent(col)
				end)
	
				Components.Slider(page, "Application Scaling Factor", 0.5, 1.8, 1.0, "x", "setting_scale", function(val)
					local rootScaleObj = State.ScreenGui:FindFirstChildOfClass("UIScale")
					if rootScaleObj then
						rootScaleObj.Scale = val
					end
				end)
	
				Components.Toggle(page, "Enable Interface Tweens", true, "setting_anims", function(val)
					State.AnimationsEnabled = val
				end)
	
				Components.Toggle(page, "3D Environmental Background Blur", true, "setting_blur", function(val)
					State.BlurEnabled = val
					Utility.UpdateBlurState()
				end)
	
				Components.Divider(page)
				Components.Section(page, "Configuration & Data Storage")
	
				Components.Keybind(page, "Hide Interface Hotkey", State.HideKey, "setting_hidekey", function(key)
					State.HideKey = key
					KeybindManager.Set("ToggleUI", key)
				end)
	
				Components.Button(page, "Save Live Configuration Profile", function()
					ConfigManager.Save("default")
				end)
	
				Components.Button(page, "Load Active Configuration Profile", function()
					ConfigManager.Load("default")
				end)
	
				Components.Button(page, "Reset Settings to Factory Default", function()
					ConfigManager.Reset()
					ThemeManager.SetTheme("Dark")
					ThemeManager.SetAccent(Color3.fromRGB(79, 140, 255))
					local rootScaleObj = State.ScreenGui:FindFirstChildOfClass("UIScale")
					if rootScaleObj then rootScaleObj.Scale = 1 end
					State.AnimationsEnabled = true
					State.BlurEnabled = true
					Utility.UpdateBlurState()
					NotificationManager.Notification({
						Title = "Settings Cleared",
						Content = "Active profile data and settings cleared.",
						Icon = "info",
						Duration = 3
					})
				end)
	
				Components.Divider(page)
				Components.Section(page, "Credits & Product Version")
				Components.Paragraph(page, "Official Credits", "Ecco UI is a high-fidelity glassmorphic Roblox user interface suite library designed for premium experience integrations.")
				Components.Label(page, "Ecco Version Display", "1.1.0 Stable Release Build")
			end
	
			-- Populate the protected system interfaces
			win:_buildHomeShowcase()
			win:_buildMovementPage()
			win:_buildSettingsPage()
	
			-- Turn off initial populate flag, sealing pages from further UI additions
			State.InitializingSystemUI = false
	
			SelectTab("Home")
			Utility.UpdateBlurState()
		end
	
		-- Key system check
		if options.KeySystem and options.KeySettings then
			task.spawn(function()
				local hasPassed = false
				local function onPassed()
					if hasPassed then return end
					hasPassed = true
					startUI()
				end
				showKeySystem(options.KeySettings, onPassed)
			end)
		else
			startUI()
		end
	
		-- Return proxy wrapper to enforce read-only variables on public API
		return createPublicWindowProxy(win)
	end
	
	return Window
	
end)()

-- =============================================================
-- MODULE: init
-- =============================================================
modules["init"] = (function()
	local Players = game:GetService("Players")
	local Lighting = game:GetService("Lighting")
	
	local LocalPlayer = Players.LocalPlayer
	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
	
	-- Nuke any previous instance so re-executing doesn't stack GUIs
	local previous = PlayerGui:FindFirstChild("EccoUI")
	if previous then
		local cleanup = previous:FindFirstChild("Cleanup")
		if cleanup and cleanup:IsA("BindableEvent") then
			cleanup:Fire()
		end
		previous:Destroy()
	end
	
	return function(baseUrl)
		-- Root Ecco UI library table
		local Ecco = {}
		Ecco.Version = "1.1.0"
		Ecco._connections = {}
	
		-- Setup ScreenGui
		local ScreenGui = Instance.new("ScreenGui")
		ScreenGui.Name = "EccoUI"
		ScreenGui.ResetOnSpawn = false
		ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		ScreenGui.DisplayOrder = 100
		ScreenGui.IgnoreGuiInset = true
		ScreenGui.Parent = PlayerGui
	
		local RootScale = Instance.new("UIScale")
		RootScale.Scale = 1
		RootScale.Parent = ScreenGui
	
		-- Cleanup bindable event
		local cleanupEvent = Instance.new("BindableEvent")
		cleanupEvent.Name = "Cleanup"
		cleanupEvent.Parent = ScreenGui
	
		-- Define custom module importer
		local cache = {}
		local function import(path)
			if cache[path] then
				return cache[path]
			end
			if _G.EccoModules and _G.EccoModules[path] then
				cache[path] = _G.EccoModules[path]
				return cache[path]
			end
			local code
			if baseUrl then
				local url = baseUrl .. "src/" .. path .. ".lua"
				local ok, res = pcall(game.HttpGet, game, url)
				if not ok then
					error("Failed to download module " .. path .. " from " .. url .. ": " .. tostring(res))
				end
				code = res
			else
				error("No base URL provided for Ecco UI modular loader.")
			end
			
			local fn, err = loadstring(code, "@src/" .. path .. ".lua")
			if not fn then
				error("Failed to parse module " .. path .. ": " .. tostring(err))
			end
			
			-- Set shared module sandbox environment
			local env = setmetatable({
				import = import,
				baseUrl = baseUrl,
			}, { __index = getfenv(0) })
			setfenv(fn, env)
			
			local ok, result = pcall(fn)
			if not ok then
				error("Failed to execute module " .. path .. ": " .. tostring(result))
			end
			
			cache[path] = result
			return result
		end
	
		-- Initialize shared references
		local State = import("State")
		State.ScreenGui = ScreenGui
	
		-- Register cleanup event connections
		cleanupEvent.Event:Connect(function()
			for _, conn in ipairs(Ecco._connections) do
				if conn and typeof(conn) == "RBXScriptConnection" and conn.Connected then
					conn:Disconnect()
				end
			end
			Ecco._connections = {}
			
			-- Remove Lighting Blur if exists
			local blur = Lighting:FindFirstChild("EccoUIBlur")
			if blur then blur:Destroy() end
		end)
	
		-- Load core input, movement, and window modules
		local Keybind = import("Keybind")
		local Movement = import("Movement")
		local Window = import("Window")
		local NotificationManager = import("Notification")
	
		-- Start global background loops
		Keybind.Init(Ecco._connections)
		Movement.Init(Ecco._connections)
	
		-- Mount public methods to root table
		function Ecco:CreateWindow(options)
			return Window:CreateWindow(options)
		end
	
		function Ecco:Notification(options)
			NotificationManager.Notification(options)
		end
	
		-- Welcome notification
		Ecco:Notification({
			Title = "Ecco UI Library",
			Content = "Premium interface suite loaded. Press RightControl to hide.",
			Icon = "success",
			Duration = 5
		})
	
		-- Create public read-only proxy of the root table
		local EccoProxy = newproxy(true)
		local EccoMT = getmetatable(EccoProxy)
		local allowedEcco = {
			CreateWindow = function(self, ...) return Ecco:CreateWindow(...) end,
			Notification = function(self, ...) return Ecco:Notification(...) end,
			Version = Ecco.Version,
		}
		EccoMT.__index = allowedEcco
		EccoMT.__newindex = function(self, key, value)
			error("Cannot modify Ecco library methods.")
		end
		EccoMT.__tostring = function()
			return "EccoUI"
		end
		EccoMT.__metatable = "The metatable is locked"
	
		return EccoProxy
	end
	
end)()

-- =============================================================
-- BUNDLE INITIALIZER
-- =============================================================
local Ecco = modules["init"](nil)
return Ecco

-- ==============================================================
--             ECCO UI - Public Bootstrap Loader
-- ==============================================================
local repo = "eritcgx-cmyk/ecco-ui"
local branch = "main"
local baseUrl = "https://raw.githubusercontent.com/" .. repo .. "/" .. branch .. "/"

local Ecco = loadstring(game:HttpGet(baseUrl .. "ecco_dock_ui_obf.lua"))()
return Ecco


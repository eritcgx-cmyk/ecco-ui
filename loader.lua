-- ==============================================================
--             ECCO UI - Loadstring Bootstrap Loader
-- ==============================================================
local repo = "YOUR_USERNAME/ecco-ui" -- Replace with your actual GitHub username/repo
local branch = "main"
local baseUrl = "https://raw.githubusercontent.com/" .. repo .. "/" .. branch .. "/"

local Ecco = loadstring(game:HttpGet(baseUrl .. "src/init.lua"))()(baseUrl)
return Ecco

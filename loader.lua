--!strict
-- Fairwell.UI public test loader.
-- Requires a Roblox environment that permits loadstring and HTTP requests.
-- Publish the repository before using this loader through raw.githubusercontent.com.

local BASE = "https://raw.githubusercontent.com/reepyissomeone/Ui-library/main/"
local VERSION = "groups-toggle-cyan-2"

local function fetchModule(path)
    local source = game:HttpGet(BASE .. path .. "?v=" .. VERSION)
    local chunk, compileError = loadstring(source, "@Fairwell.UI/" .. path)
    assert(chunk, compileError)
    return chunk()
end

local Fairwell = fetchModule("src/Fairwell.lua")
local createRobloxRenderer = fetchModule("src/renderers/Roblox.lua")

local Players = game:GetService("Players")
local player = Players.LocalPlayer
assert(player, "Fairwell.UI must be started from a client context")

local playerGui = player:WaitForChild("PlayerGui")
local renderer = createRobloxRenderer(playerGui)

local window = Fairwell:CreateWindow({
    Name = "Fairwell.UI Test",
    Renderer = renderer,
})

local main = window:CreateGroup({ Name = "Main" })
local visual = window:CreateGroup({ Name = "Visual" })
local settings = window:CreateGroup({ Name = "Settings" })

main:CreateButton({
    Name = "Test button",
    Callback = function()
        print("[Fairwell.UI] Button works")
    end,
})

main:CreateToggle({
    Name = "Test toggle",
    Default = true,
    Callback = function(value)
        print("[Fairwell.UI] Toggle:", value)
    end,
})

visual:CreateSlider({
    Name = "Test slider",
    Min = 0,
    Max = 100,
    Step = 5,
    Default = 50,
    Callback = function(value)
        print("[Fairwell.UI] Slider:", value)
    end,
})

settings:CreateDropdown({
    Name = "Test dropdown",
    Options = { "Low", "Medium", "High" },
    Default = "Medium",
    Callback = function(value)
        print("[Fairwell.UI] Dropdown:", value)
    end,
})

print("[Fairwell.UI] Test interface loaded")
return window

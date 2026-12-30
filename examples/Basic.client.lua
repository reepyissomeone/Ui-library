--!strict
-- Place this LocalScript in StarterPlayerScripts.
-- Adjust the require paths to match your Rojo/project layout.

local Players = game:GetService("Players")
local Fairwell = require(game.ReplicatedStorage.Fairwell.src.Fairwell)
local createRobloxRenderer = require(game.ReplicatedStorage.Fairwell.src.renderers.Roblox)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local renderer = createRobloxRenderer(playerGui)

local window = Fairwell:CreateWindow({
    Name = "Fairwell",
    Renderer = renderer,
})

local main = window:CreateGroup({ Name = "Main" })
local visual = window:CreateGroup({ Name = "Visual" })
local settings = window:CreateGroup({ Name = "Settings" })

main:CreateButton({
    Name = "Print greeting",
    Callback = function()
        print("Hello from Fairwell.UI")
    end,
})

main:CreateToggle({
    Name = "Enabled",
    Default = true,
    Callback = function(enabled)
        print("Enabled:", enabled)
    end,
})

visual:CreateSlider({
    Name = "Brightness",
    Min = 0,
    Max = 100,
    Step = 5,
    Default = 50,
    Callback = function(value)
        print("Brightness:", value)
    end,
})

settings:CreateDropdown({
    Name = "Quality",
    Options = { "Low", "Medium", "High" },
    Default = "Medium",
    Callback = function(value)
        print("Quality:", value)
    end,
})

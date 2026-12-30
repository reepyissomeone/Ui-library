--!strict
-- Run in a Luau environment with the src folder available as script.Parent.Parent.src.
local Fairwell = require(game:GetService("ReplicatedStorage").Fairwell.Fairwell)

local calls = {}
local renderer = {}
for _, methodName in ipairs({
    "CreateWindow", "CreateGroup", "SelectGroup", "CreateElement",
    "UpdateElement", "DestroyElement", "DestroyWindow",
}) do
    renderer[methodName] = function(_, ...)
        table.insert(calls, methodName)
    end
end

local window = Fairwell:CreateWindow({ Name = "Test", Renderer = renderer })
local main = window:CreateGroup({ Name = "Main" })
local visual = window:CreateGroup({ Name = "Visual" })
assert(window.SelectedGroup == main)
window:SelectGroup("Visual")
assert(window.SelectedGroup == visual and visual.IsSelected and not main.IsSelected)

local changed = nil
local toggle = main:CreateToggle({
    Name = "Enabled",
    Callback = function(value) changed = value end,
})
toggle:SetValue(true)
assert(toggle.Value == true and changed == true)

local slider = visual:CreateSlider({
    Name = "Scale",
    Min = 0,
    Max = 10,
    Step = 2,
    Default = 3,
})
assert(slider.Value == 4, "slider default should snap to its step")
slider:SetValue(7)
assert(slider.Value == 8, "slider updates should snap to their step")

local dropdown = visual:CreateDropdown({
    Name = "Mode",
    Options = { "A", "B" },
})
assert(dropdown.Value == "A", "dropdown should default to its first option")
dropdown:SetValue("B")
assert(dropdown.Value == "B")

local buttonCalls = 0
local button = main:CreateButton({
    Name = "Run",
    Callback = function() buttonCalls += 1 end,
})
button:Activate()
assert(buttonCalls == 1)

local duplicateOk = pcall(function()
    window:CreateGroup({ Name = "Main" })
end)
assert(not duplicateOk, "duplicate group names should be rejected")

window:Destroy()
assert(window.IsDestroyed)
print("Fairwell.UI core contract tests passed")

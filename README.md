# Fairwell.UI

A reusable, adapter-driven UI library for Fairwell projects.

## Design

Fairwell.UI uses a persistent left sidebar for group navigation and a right-side workspace. Selecting a group replaces the workspace contents without rebuilding the sidebar.

- Dark navy surfaces with a bright cyan frame.
- White typography and thin dividers.
- Square geometry by default.
- Explicit platform adapters so the UI model is separate from Roblox or ScriptBench rendering.

## Current status

The first implementation includes the public core API, window/group lifecycle, default dark theme, renderer contract, and an initial Roblox renderer. The Roblox renderer builds the sidebar/workspace shell, switches the workspace when a group is selected, and includes a control to hide/show the group sidebar plus a close button.

The ScriptBench renderer, richer controls (interactive sliders/dropdowns), and runtime verification are still outstanding.

## Intended API

```lua
local Fairwell = require(path.to.Fairwell)

local createRobloxRenderer = require(path.to.renderers.Roblox)
local renderer = createRobloxRenderer(game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"))

local window = Fairwell:CreateWindow({
    Name = "Fairwell",
    Theme = "Dark",
    Renderer = renderer,
})

local main = window:CreateGroup({
    Name = "Main",
})

main:CreateButton({
    Name = "Example",
    Callback = function()
        print("Hello from Fairwell.UI")
    end,
})
```

## Project layout

- `src/Fairwell.lua` — public entry point.
- `src/core/` — window and group model.
- `src/themes/` — theme tokens.
- `src/renderers/` — renderer interface and platform adapters.
- `tests/` — lightweight Luau contract tests.

## Renderer contract

A renderer receives model lifecycle calls (window creation, group creation/selection, and element creation). It owns platform-specific instances and input handling; the core library owns group state and API validation.

# Fairwell.UI

A reusable, adapter-driven UI library for Fairwell projects.

## Design

Fairwell.UI uses a persistent left sidebar for group navigation and a right-side workspace. Selecting a group replaces the workspace contents without rebuilding the sidebar.

- Dark navy surfaces with a bright cyan frame.
- White typography and thin dividers.
- Square geometry by default.
- Explicit platform adapters so the UI model is separate from Roblox or ScriptBench rendering.

## Current status

The current implementation includes the public core API, window/group lifecycle, default dark theme, renderer contract, and an initial Roblox renderer. The Roblox renderer builds the sidebar/workspace shell, switches the workspace when a group is selected, and includes a control to hide/show the group sidebar plus a close button. Buttons and toggles are interactive; sliders support pointer/touch dragging and optional steps; dropdowns cycle through their configured options.

The ScriptBench renderer and runtime verification are still outstanding. The Roblox renderer is an initial implementation and has not yet been validated in a live Roblox client.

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

- `src/Fairwell.lua` — public entry point and UI model.
- `src/themes/` — theme tokens.
- `src/renderers/` — renderer interface and Roblox adapter.
- `examples/Basic.client.lua` — example Roblox LocalScript.
- `tests/CoreTests.lua` and `tests/RunTests.server.lua` — core API contract checks and a Roblox server runner.
- `default.project.json` — Rojo project mapping.

## Roblox setup

Build the project with Rojo using `default.project.json`, then require `ReplicatedStorage.Fairwell.Fairwell` and `ReplicatedStorage.Fairwell.renderers.Roblox`. See the example for a complete starter setup.

The contract tests are mapped into `ServerScriptService.FairwellTests` by the Rojo project and run automatically when the test runner server Script is started. They have not yet been executed in a live Roblox session or CI.

## Renderer contract

A renderer receives model lifecycle calls (window creation, group creation/selection, and element creation). It owns platform-specific instances and input handling; the core library owns group state and API validation.

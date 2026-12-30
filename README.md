# Fairwell.UI

A reusable, adapter-driven UI library for Fairwell projects.

## Design

Fairwell.UI uses a persistent left sidebar for group navigation and a right-side workspace. Selecting a group replaces the workspace contents without rebuilding the sidebar.

- Dark navy surfaces with a bright cyan frame.
- White typography and thin dividers.
- Square geometry by default.
- Explicit platform adapters so the UI model is separate from Roblox or ScriptBench rendering.

## Current status

The repository is being bootstrapped. The first implementation establishes the public API, window/group lifecycle, theme tokens, and renderer contract. A concrete Roblox adapter and ScriptBench integration can be added against the same contract.

## Intended API

```lua
local Fairwell = require(path.to.Fairwell)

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

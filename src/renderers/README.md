# Renderer adapter contract

A renderer is a Lua table passed as `Renderer` to `Fairwell:CreateWindow`. The core calls these methods when present:

| Method | Arguments | Purpose |
| --- | --- | --- |
| `CreateWindow(config, window)` | theme/name config, model | Create the outer frame and sidebar/workspace shell. |
| `CreateGroup(group)` | group model | Add a group entry to the persistent sidebar. |
| `SelectGroup(group)` | selected group model | Update sidebar selection and replace the right workspace contents. |
| `CreateElement(element)` | element model | Render an element in its group's workspace. |
| `UpdateElement(element)` | element model | Reflect a changed value in the rendered control. |
| `DestroyElement(element)` | element model | Remove the rendered control. |
| `DestroyWindow(window)` | window model | Release platform instances and connections. |

All methods are optional at the core level, which makes small test adapters easy to write. A production adapter should implement the full lifecycle.

## Layout expectations

- Keep the group navigation visible while changing the selected group.
- Selecting a group replaces the contents of the right-side workspace.
- Render the selected group's elements in insertion order.
- Use the theme passed to `CreateWindow`.
- Prefer square corners and thin dividers unless a caller overrides the theme.

The adapter owns platform-specific UI objects, input events, and cleanup. The core owns group selection, element values, validation, and callback invocation.

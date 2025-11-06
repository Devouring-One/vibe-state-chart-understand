## Quick orientation

This Godot 4.x project implements a state-chart system as a Godot Editor plugin under
`addons/godot_state_charts/`. The runtime state machine lives as GDScript `Node` subclasses
(`StateChart`, `StateChartState`, `Transition`, `AtomicState`, `CompoundState`, etc.).

Use these files as primary sources of truth when making changes or generating code:

- `addons/godot_state_charts/state_chart.gd` — entrypoint for runtime behavior (send_event, expression properties, lifecycle, queuing, freeze/thaw).
- `addons/godot_state_charts/state_chart_serializer.gd` — serialization/deserialization rules and compatibility checks.
- `addons/godot_state_charts/godot_state_charts.gd` — EditorPlugin wiring and sidebar/debugger integration.
- `addons/godot_state_charts/transition.gd` and `*state.gd` files — transition and state implementations and conventions.

## Big-picture design notes for an AI contributor

- Architecture: The plugin provides editor UI + runtime state machine nodes. The runtime StateChart node expects exactly one child (the root state) and orchestrates event queuing, transition transactions, and expression properties.
- Transactional transitions: transitions are queued and processed as transactions (see `_run_queued_transitions`). Avoid generating code that performs state changes outside these queues.
- Debug/build-time behavior: some checks and stricter warnings are gated by `OS.is_debug_build()` and `Engine.is_editor_hint()` — generate debug-only checks accordingly.
- Serialization: `StateChartSerializer` controls compatibility; follow its shape when adding persisted fields.

## Project-specific conventions and patterns

- Nodes use `class_name` (e.g. `class_name StateChart`) so tools can reference types directly.
- Editor-facing scripts use `@tool` and `@icon(...)` annotations. Keep editor logic separate from runtime code when possible.
- Defensive runtime checks: many methods call `is_node_ready()` and `is_instance_valid(...)` before operating — follow this pattern when adding new Node API.
- Deferred calls are used where API is expected to be invoked during `_ready` (examples in `state_chart.gd` comments). Prefer `.call_deferred(...)` for user-facing convenience wrappers.

## Concrete examples (copyable snippets)

- Send an event from game code safely (deferred if called in _ready):

  state_chart.send_event.call_deferred("my_event")

- Set an expression property safely:

  state_chart.set_expression_property.call_deferred("foo", 42)

- Typical validation the project expects (do not bypass):

  if state_chart.get_child_count() != 1:
      push_error("StateChart must have exactly one child")

## Editor/plugin notes (how to run/debug)

- The plugin is enabled in `project.godot` via `res://addons/godot_state_charts/plugin.cfg`. Open the project in Godot 4.5+ to load the editor plugin and sidebar/debugger.
- Editor-only helpers live under `addons/godot_state_charts/utilities/` (e.g. `editor_debugger*`) — modify those when changing the in-editor debugger.

## C# interop

- A `csharp/` folder contains C# versions of the core types (if you need to modify or interoperate with C# code, inspect those files). Prefer matching public API shapes when adding cross-language features.

## Testing & safety checks an AI should respect

- Respect queued transitions and the `_locked_down` reentrance lock — do not assume synchronous state changes.
- When adding serialized fields, update `SerializedStateChart`/`SerializedStateChartState` (search `SerializedStateChart` in the addon) and update compatibility checks in `StateChartSerializer`.

## Files worth reading before making changes

- `addons/godot_state_charts/state_chart.gd`
- `addons/godot_state_charts/state_chart_serializer.gd`
- `addons/godot_state_charts/godot_state_charts.gd`
- `addons/godot_state_charts/transition.gd`
- `addons/godot_state_charts/atomic_state.gd`, `compound_state.gd`, `parallel_state.gd`, `history_state.gd`

## If you need clarification

- Ask for the intended runtime behaviour before changing transition or serialization logic. Key behaviors (transactional transitions, freeze/thaw semantics, and editor-only debugger hooks) are subtle and easy to break.

---
If anything above is unclear or you want more examples (e.g., a small test harness showing state enter/transition ordering), tell me which area to expand and I'll iterate.

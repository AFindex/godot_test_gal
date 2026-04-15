## Context

The project starts as an empty Godot 4.6 application with no narrative runtime, content model, or reusable UI shell. The first implementation needs to create a framework that is small enough to ship in an empty project, but structured enough to support future branching stories, save data, presentation cues, and content iteration without rewriting core systems.

The workspace notes a local `godot_standard` command for running the project during implementation. In this shell session that command is not currently registered, so the design keeps validation steps command-agnostic and treats `godot_standard` as the preferred local wrapper when available.

## Goals / Non-Goals

**Goals:**

- Establish a Godot-native GAL game architecture with a clear separation between story state, scene presentation, and player UI.
- Define a scriptable scenario format that supports dialogue, choices, jumps, lightweight variables, and common presentation commands.
- Support common visual novel effects without hard-coding them into each scene.
- Make the framework easy to extend with real assets, more commands, and project-specific story content later.

**Non-Goals:**

- Recreate every feature from mature VN engines such as voice lip sync, localization pipelines, gallery systems, or scripting IDE tooling in the first pass.
- Solve asset production, final visual design, or full content authoring workflows beyond a starter convention.
- Persist arbitrary scene snapshots or support multiplayer / networked state.

## Decisions

### Decision: Use a single GAL root scene with dedicated runtime controllers

The implementation should introduce one main gameplay scene that owns three focused controllers: a scenario runner, a presentation director, and a UI controller. Shared session state such as variables, read history, preferences, and save metadata should live in a lightweight autoload or singleton service.

This keeps the entry point simple for an empty project while avoiding a monolithic script that mixes dialogue parsing, UI state, and scene effects. The main alternative was to place all behavior in a single scene script, which would be faster to start but harder to maintain once branching, saves, and effects expand.

### Decision: Use a text-based scenario data format with command dictionaries

Scenario content should be authored as plain data files under a dedicated content folder, using a stable command schema such as `say`, `choice`, `jump`, `set`, `if`, `bg`, `sprite`, `music`, and `effect`. The runtime will load these files into in-memory command objects and step through them sequentially.

This approach is easy to diff, easy to generate, and practical for an empty project without building custom editor tooling first. A Godot `Resource`-only format was considered, but it adds more setup friction and makes bulk script authoring less convenient for the first framework pass.

### Decision: Route scene changes through a presentation director queue

Visual staging commands should not directly mutate UI nodes from the scenario runner. Instead, the runner emits structured requests to a presentation director that applies changes, plays animations, and reports completion before the script continues when blocking behavior is required.

This creates one place to coordinate fades, sprite swaps, emphasis, screen shake, flash overlays, and audio cues. The alternative, direct node calls from the runtime, would reduce indirection but would quickly entangle story progression with scene-specific animation details.

### Decision: Compose common effects from Tween and AnimationPlayer primitives

The framework should implement reusable effects with a mix of Tween-based property changes and small `AnimationPlayer` clips for overlays or timing-heavy sequences. Layered `CanvasLayer` or `Control` nodes should separate background, portrait, transient FX, and text UI.

Using both tools keeps simple transitions lightweight while still allowing authored clips for shake, flash, and coordinated entrances. An `AnimationPlayer`-only approach would make all effects harder to parameterize; a Tween-only approach would make reusable overlay sequences less ergonomic.

### Decision: Save semantic story state instead of scene snapshots

Save data should capture the active scenario ID, current command pointer, resolved variables, backlog entries, and player preferences required to reconstruct the in-game screen. Save files should be stored in `user://` with a version field to support later schema changes.

This is much safer and smaller than serializing live scene trees. The alternative, full node snapshotting, would be fragile in a project that is still evolving structurally.

## Risks / Trade-offs

- [Command schema grows too fast] -> Start with a constrained command set and a sample scenario that demonstrates the intended authoring pattern.
- [Effect timing conflicts create hard-to-debug stalls] -> Require the presentation director to emit explicit completion signals for any blocking effect.
- [Save compatibility breaks after framework iteration] -> Add a save schema version and centralize snapshot serialization in one service.
- [UI and content become tightly coupled to a placeholder theme] -> Keep styling isolated in theme/resources so content logic remains reusable.
- [Local run command differs across environments] -> Document `godot_standard` as the preferred command but keep fallback validation possible through the Godot editor and project settings.

## Migration Plan

1. Create the new runtime folders, root gameplay scene, and foundational scripts for session state, scenario playback, presentation, and UI.
2. Update the project's main scene to boot into the GAL framework shell.
3. Add starter scenario data and placeholder resources that exercise dialogue, choices, save/load flow, and effect commands.
4. Validate the framework by running the project with `godot_standard` when available, or by using the Godot editor run flow otherwise.

Rollback is straightforward because the project is currently empty: restore the prior main scene configuration and remove the newly introduced framework files.

## Open Questions

- Should the first implementation expose scenario content only as raw data files, or also provide helper editor tools for authors?
- Should the first save/load UI ship with fully navigable slot thumbnails, or use a simpler text-list presentation?
- How much of the initial effect catalog should be parameterized versus hard-coded as named presets?

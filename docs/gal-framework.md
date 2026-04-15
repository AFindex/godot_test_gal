# GAL Framework Notes

This project boots into `res://scenes/gal/gal_root.tscn`, which acts as the reusable shell for narrative scenes.

## Folder layout

- `res://scenes/gal/`: Main playable GAL framework scene.
- `res://scripts/autoload/`: Shared session state such as variables, backlog, and preferences.
- `res://scripts/gal/`: Runtime, save manager, presentation logic, and UI orchestration.
- `res://data/gal/scenarios/`: JSON scenario files with labels and command arrays.
- `res://data/gal/manifests/`: Asset lookup tables for portraits, backgrounds, and later audio hooks.
- `res://assets/backgrounds/` and `res://assets/portraits/`: Placeholder art that can be swapped for production assets.

## Scenario schema

Each scenario JSON file contains:

- `id`: Stable identifier for saves and branching context.
- `start`: Entry label.
- `labels`: Dictionary of label names to command arrays.

Supported command types in the starter framework:

- `say`: Show dialogue. Fields: `speaker`, `speaker_slot`, `text`
- `choice`: Pause for player selection. Fields: `choices[]` with `text` and `target`
- `jump`: Jump to another label. Fields: `target`
- `set`: Update story state. Fields: `variable`, `value`, `operation`
- `if`: Branch by variable. Fields: `variable`, `equals` / `not_equals` / `truthy`, `target`, `else_target`
- `bg`: Change background. Fields: `asset`, `transition`, `blocking`
- `sprite`: Show or replace a portrait. Fields: `slot`, `asset`, `transition`, `action`, `blocking`
- `effect`: Run presentation cues. Fields: `name`, `duration`, `blocking`
- `music`: Hook for later audio playback. Fields: `asset`, `action`

## Runtime conventions

- `GalSession` stores player-facing state: variables, backlog, text speed, auto mode, and skip mode.
- `ScenarioRunner` is the only node that advances scenario commands.
- `PresentationDirector` owns stage visuals and effect sequencing.
- `UiController` owns buttons, backlog, choice UI, and slot selection surfaces.
- Saves store semantic state rather than scene snapshots, so future changes should keep save keys stable where possible.

## Extending the framework

1. Add new art to `res://assets/...`.
2. Register it in `res://data/gal/manifests/assets.json`.
3. Reference the registered asset key from scenario commands.
4. If a new command type is needed, extend `scenario_loader.gd`, `scenario_runner.gd`, and either `presentation_director.gd` or `ui_controller.gd`.

## Running

- Preferred project wrapper in this workspace: `godot_standard`
- Fallback command available in the current shell: `godot.cmd --path .`

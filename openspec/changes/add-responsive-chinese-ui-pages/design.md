## Context

The current project already has a working GAL runtime in `gal_root.tscn` with a dialogue HUD, choice panel, backlog, a combined system modal, and save-slot persistence. That foundation is enough to play a sample scenario, but the front-end experience is still prototype-grade: visible copy is English, layout is driven by large fixed offsets, and players enter directly into the story scene instead of a navigable shell.

This change needs to improve presentation without destabilizing the existing scenario runner, save manager, and session state model. The implementation should stay Godot-native, reuse the current runtime as the backend, and favor incremental scene/script changes over a full rewrite.

## Goals / Non-Goals

**Goals:**

- Introduce a page-based front-end flow with a startup page, save/load page, and settings page that wraps the existing story runtime.
- Make the in-game HUD and front-end pages adapt cleanly to viewport changes so controls, dialogue, and panels remain readable and reachable.
- Present the shipped demo in Chinese, including visible UI labels, notifications, hints, save-slot labels, and starter scenario text.
- Preserve current save/load behavior and runtime progress when the player moves between front-end pages and the active story view.
- Persist player-facing settings that are edited from the new settings page so the startup flow and gameplay use the same preference state.

**Non-Goals:**

- Building a full multilingual localization pipeline with language switching, translation resources, or editor tooling.
- Redesigning the underlying scenario command schema, presentation effect pipeline, or save snapshot format beyond what the new pages require.
- Supporting mobile-specific layouts, controller navigation, or a final art-complete menu style in this change.

## Decisions

### Decision: Wrap the existing runtime in a root UI state machine instead of scene-swapping between standalone menus

The project should keep one primary root scene and add a lightweight page/state controller that switches between `start`, `story`, `save_load`, and `settings` surfaces. The story runtime remains mounted so the current scenario, backlog, and presentation state are not lost when the player opens front-end pages.

This is safer than swapping between separate scenes for every page because the current runtime already owns live presentation nodes, save metadata, and input wiring. Scene-swapping would require more serialization and restore logic just to keep the user on the same line after visiting settings or save/load.

### Decision: Replace fixed-offset menu composition with container-driven responsive layout and bounded content widths

The current HUD uses anchored controls plus fixed pixel offsets for top bars and modal panels. The implementation should move menu pages and large panels toward `MarginContainer`, `VBoxContainer`, `HBoxContainer`, `ScrollContainer`, and shared max-width constraints so layouts resize with the viewport instead of assuming a single desktop resolution.

For the story HUD, the dialogue panel and top controls should keep anchored placement, but their offsets and minimum sizes should be computed from viewport breakpoints or theme constants rather than remaining hard-coded. The alternative, adding more one-off anchor tweaks, would patch individual screens but leave the project fragile whenever the window size changes again.

### Decision: Centralize visible Chinese demo copy in one UI-facing content layer

The implementation should convert visible demo-facing text to Chinese through a centralized content layer, such as a shared dictionary/constants module for UI labels and notifications plus localized starter scenario data. This keeps translation decisions explicit and avoids scattering string literals through multiple scripts and scene files.

Using Godot `TranslationServer` resources was considered, but it adds more infrastructure than this single-language demo currently needs. A lightweight centralized copy layer keeps the change focused while leaving room for a fuller localization system later.

### Decision: Reuse the existing save-slot backend but present it through a dedicated save/load page with context-aware modes

The existing `SaveManager` and slot metadata are already sufficient for the first page flow. The new save/load page should consume that backend and support two contexts:

- startup context: allow continue/load behavior before gameplay begins
- in-game context: allow both save and load behavior without destroying the current session

This avoids rewriting persistence while still giving the user a clearer archive page. Keeping only the old modal was rejected because it would not satisfy the requirement for a page-level flow or a startup shell.

### Decision: Persist settings outside save slots so startup and in-game pages share the same preference source

Settings such as text speed and auto/skip defaults should be stored independently from story save slots, most likely in a small `user://` preferences file managed by `GalSession` or a dedicated helper. The startup page, settings page, and story HUD should all read from that same source.

Embedding settings only inside story saves would make the startup settings page inconsistent and would force the user to load a save just to restore their preferred reading configuration.

## Risks / Trade-offs

- [Responsive tweaks touch many UI nodes] -> Introduce shared layout constants and update page containers systematically instead of layering ad hoc offsets.
- [Keeping the story runtime mounted could leave hidden pages reacting to input] -> Gate input handling on the active root page/state and disable inactive page controls.
- [Chinese copy may overflow controls that fit English text] -> Treat localization and responsive layout as one change, and use wrapping plus bounded widths for buttons, hints, and slot labels.
- [Persisted settings can drift from current in-memory session state] -> Route all preference edits through one session API that updates memory first and writes the preferences file immediately after.
- [A startup continue flow can fail when no save exists] -> Make continue/load entry points state-aware and explicitly disabled or explanatory when no slot data is available.

## Migration Plan

1. Add the root-level page state flow and front-end containers for startup, save/load, and settings while keeping the existing story HUD functional.
2. Refactor the story HUD and newly added pages toward responsive containers and shared sizing rules, then verify layout behavior across several window sizes.
3. Centralize visible copy and translate starter demo strings plus save-slot labels and notifications into Chinese.
4. Add settings persistence, wire the new pages into the current save manager and session APIs, and validate transitions between startup, story, save/load, and settings.
5. Run the project, confirm the page flow works end to end, and verify that saves, settings, and the active story session survive expected navigation paths.

Rollback remains straightforward because the change is confined to UI flow and preference handling: restore the direct-to-story boot flow, remove the new pages, and keep the current runtime/save scripts.

## Open Questions

- Should the startup page expose a separate “load archive” action and a “continue” shortcut, or is one of them enough for the first pass?
- Does the settings page need any options beyond text speed and auto/skip defaults in this initial Chinese demo version?
- Should the save/load page stay as a single mode-switching page, or should save and load become separate tabs if slot metadata grows later?

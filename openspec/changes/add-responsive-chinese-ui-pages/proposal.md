## Why

The current GAL prototype is playable, but it still behaves like a desktop-only debug shell: key UI text is in English, the layout relies on fixed offsets, and save/settings actions are buried inside an in-scene modal instead of clear front-end pages. Defining a focused UI polish change now will make the demo presentable in Chinese, more resilient across window sizes, and easier to extend into a real player-facing flow.

## What Changes

- Add a responsive layout layer for the main GAL UI so dialogue, top controls, modal panels, and future front-end pages scale cleanly across common desktop aspect ratios.
- Replace the current English demo strings with Chinese presentation for visible UI copy and starter scenario content used in the shipped demo flow.
- Add a basic startup page that acts as the first screen before entering the scenario and routes the player into continue, new game, save/load, and settings actions.
- Add dedicated save/load and settings pages that are visually consistent with the in-game shell, instead of relying only on the current combined system modal.
- Adjust the boot flow and navigation state so players can move between startup, in-game, save/load, and settings surfaces without losing the active scenario session unexpectedly.

## Capabilities

### New Capabilities
- `adaptive-ui-layout`: Responsive layout rules for the GAL shell and menu surfaces, including scalable spacing, readable text regions, and viewport-safe panel sizing.
- `localized-demo-presentation`: Chinese-facing demo copy for visible UI labels, notifications, hints, and starter scenario text used during presentation.
- `frontend-navigation-pages`: A startup page plus dedicated save/load and settings pages, with navigation rules that integrate with the existing runtime and save system.

### Modified Capabilities

None.

## Impact

- Affects the main boot scene, the existing `gal_root.tscn` HUD hierarchy, and the scripts that coordinate UI state, save/load presentation, and session bootstrapping.
- Introduces new scene(s) or UI containers for startup, save/load, and settings navigation, plus localized text content and layout rules.
- Changes player-facing flow expectations for entering the game, managing saves, and editing preferences, while preserving the current scenario runtime and persistence model as the backend.

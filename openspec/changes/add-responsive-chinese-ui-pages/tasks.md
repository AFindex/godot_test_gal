## 1. Root Flow And Page Shell

- [x] 1.1 Add a root UI/page state flow that opens on a startup page instead of entering the story immediately
- [x] 1.2 Create startup, save/load, and settings page containers or scenes that can be shown without unmounting the story runtime
- [x] 1.3 Wire page navigation actions for new game, continue, save/load, settings, back, and in-game return paths
- [x] 1.4 Make continue and load entry points react correctly to whether save-slot data exists

## 2. Responsive Layout Upgrade

- [x] 2.1 Refactor the existing story HUD away from large fixed offsets toward container-based spacing and viewport-aware sizing
- [x] 2.2 Add bounded-width and overflow handling for dialogue, top controls, and page content so narrow windows stay usable
- [x] 2.3 Update startup, save/load, and settings pages to remain fully reachable in short or narrow viewports, including scroll handling where needed
- [x] 2.4 Validate supported desktop window sizes and adjust theme/layout constants so no primary action renders off-screen

## 3. Chinese Demo Presentation

- [x] 3.1 Centralize visible UI copy for buttons, hints, notifications, page titles, and slot labels into a Chinese-facing content layer
- [x] 3.2 Translate the starter scenario dialogue, narrator lines, and choice text to Chinese while preserving current branching behavior
- [x] 3.3 Update backlog, save/load labels, and startup/status messaging so the end-to-end demo no longer falls back to English

## 4. Save/Load And Settings Integration

- [x] 4.1 Adapt the existing save manager and UI controller so the dedicated save/load page supports startup load flow and in-game save/load flow
- [x] 4.2 Add shared settings persistence outside save slots so reader preferences are available before and during gameplay
- [x] 4.3 Connect the settings page to supported reader preferences and apply changes immediately to the active session when appropriate
- [x] 4.4 Ensure returning from save/load or settings preserves the current story state unless the player explicitly loads another slot or starts a new game

## 5. Demo Validation

- [x] 5.1 Verify startup -> new game -> settings -> return -> gameplay navigation works without losing the active session unexpectedly
- [x] 5.2 Verify startup continue/load behavior with empty slots and populated slots, including Chinese labels and notifications
- [x] 5.3 Verify responsive behavior and Chinese text presentation across multiple desktop window sizes using the Godot run flow available in this workspace

# frontend-navigation-pages Specification

## Purpose
TBD - created by archiving change add-responsive-chinese-ui-pages. Update Purpose after archive.
## Requirements
### Requirement: The game must open on a startup page before entering the story
The application SHALL present a startup page as the first interactive screen and allow the player to start a new game, continue from recent progress when available, open the save/load page, and open the settings page.

#### Scenario: First launch with no save data
- **WHEN** the player launches the game and no save slots contain data
- **THEN** the startup page is shown first, the new game action is available, and the continue action is visibly disabled or explained as unavailable

#### Scenario: Launch with existing save data
- **WHEN** the player launches the game and at least one save slot contains valid data
- **THEN** the startup page offers a continue path that resumes the most recent or last-used playable save

### Requirement: The save/load page must work from both startup and in-game contexts
The interface SHALL provide a dedicated save/load page that can be opened before gameplay for loading progress and during gameplay for both saving and loading the active session.

#### Scenario: Opening save/load from startup
- **WHEN** the player opens the save/load page from the startup page
- **THEN** the page presents existing slot data in load-oriented mode and does not require the story HUD to already be active

#### Scenario: Opening save/load during gameplay
- **WHEN** the player opens the save/load page while a story session is active
- **THEN** the page allows the player to switch between save and load actions without discarding the current runtime state unless a load is explicitly confirmed

### Requirement: The settings page must update shared reader preferences
The interface SHALL provide a settings page where the player can edit the demo's reader preferences, and those preferences SHALL apply to both startup and in-game flows through one shared settings source.

#### Scenario: Changing settings from startup
- **WHEN** the player changes a supported preference from the settings page before starting the story
- **THEN** the updated preference is stored and later used when the story HUD becomes active

#### Scenario: Returning to settings during gameplay
- **WHEN** the player opens settings while a story session is already active and confirms a change
- **THEN** the new preference takes effect in the current session without resetting story progress

### Requirement: Page navigation must preserve or intentionally replace the active session
Navigation between startup, story, save/load, and settings surfaces SHALL preserve the active story session unless the player explicitly starts a new game or loads a different save.

#### Scenario: Leaving gameplay for a front-end page
- **WHEN** the player opens the save/load page or settings page from gameplay and then returns without loading another slot
- **THEN** the story resumes at the same scenario position, backlog state, and current presentation context

#### Scenario: Starting a new game from startup
- **WHEN** the player chooses new game from the startup page after a previous session existed
- **THEN** the system intentionally resets story runtime state and starts the configured opening scenario from the beginning


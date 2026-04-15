# adaptive-ui-layout Specification

## Purpose
TBD - created by archiving change add-responsive-chinese-ui-pages. Update Purpose after archive.
## Requirements
### Requirement: The GAL interface must remain readable across supported viewport sizes
The interface SHALL keep core story HUD elements readable and on-screen when the game window changes size across supported desktop aspect ratios.

#### Scenario: Resizing the active story view
- **WHEN** the player resizes the game window while the story HUD is visible
- **THEN** the dialogue panel, top action controls, and notification region remain fully inside the viewport without overlapping critical text beyond usability

#### Scenario: Narrower layout preserves dialogue readability
- **WHEN** the viewport becomes substantially narrower than the reference desktop layout
- **THEN** the dialogue text region and speaker label continue to wrap or reflow without clipping off-screen and the player can still access advance, backlog, and menu actions

### Requirement: Menu pages and modal surfaces must fit within the current viewport
Startup, save/load, settings, and any blocking modal surfaces SHALL size themselves to the active viewport so players can reach all primary actions without content rendering outside the visible frame.

#### Scenario: Startup page in a short viewport
- **WHEN** the startup page is shown in a reduced-height window
- **THEN** its title, primary actions, and navigation controls remain visible or become scrollable within the viewport instead of being cut off

#### Scenario: Save or settings content exceeds available space
- **WHEN** the save/load page or settings page contains more vertical content than the current viewport can display at once
- **THEN** the interface provides an internal scrolling or compact layout path that preserves access to every required control


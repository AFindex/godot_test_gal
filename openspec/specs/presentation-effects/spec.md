# presentation-effects Specification

## Purpose
TBD - created by archiving change build-gal-framework. Update Purpose after archive.
## Requirements
### Requirement: Dialogue text must support progressive reveal
The framework SHALL support a typewriter-style text reveal that can be completed instantly by player input.

#### Scenario: Revealing text over time
- **WHEN** a new dialogue line is displayed with standard reveal behavior
- **THEN** the interface reveals the line progressively instead of drawing all characters at once

#### Scenario: Completing the reveal early
- **WHEN** the player advances while the current line is still revealing
- **THEN** the framework immediately completes the current line before allowing progression to the next command

### Requirement: Background and character visuals must support staged transitions
The framework SHALL support reusable transition effects for entering, exiting, and swapping backgrounds or character portraits.

#### Scenario: Changing the background
- **WHEN** a scenario command requests a background change with a supported transition
- **THEN** the presentation layer replaces the background using the requested transition before continuing blocking playback

#### Scenario: Entering a character portrait
- **WHEN** a scenario command requests a portrait to appear in a screen slot
- **THEN** the presentation layer places the portrait in the requested slot with the configured entrance effect

### Requirement: Speaking focus must be visually emphasized
The framework SHALL support focus effects that highlight the active speaker and de-emphasize inactive portraits during dialogue.

#### Scenario: Active speaker changes
- **WHEN** the current dialogue speaker changes from one on-screen character to another
- **THEN** the newly active portrait becomes visually emphasized while inactive portraits shift to their non-speaking state

### Requirement: Screen cues must be sequenceable with narrative playback
The framework SHALL support common scene-wide cues such as fade, flash, and shake, and SHALL allow the runtime to wait for blocking cues to finish.

#### Scenario: Playing a blocking fade
- **WHEN** a scenario command triggers a blocking fade transition
- **THEN** the runtime waits until the fade completes before executing the next blocking command

#### Scenario: Triggering a shake cue
- **WHEN** a scenario command triggers a screen shake or flash cue
- **THEN** the presentation layer plays the requested cue without breaking the current dialogue session


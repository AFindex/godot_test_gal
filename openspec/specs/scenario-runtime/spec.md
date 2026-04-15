# scenario-runtime Specification

## Purpose
TBD - created by archiving change build-gal-framework. Update Purpose after archive.
## Requirements
### Requirement: Scenario scripts must drive dialogue progression
The framework SHALL load a scenario data file, resolve its entry point, and advance through executable commands in a deterministic order.

#### Scenario: Starting a scenario
- **WHEN** the game starts a valid scenario from its configured entry point
- **THEN** the runtime loads the scenario data and begins executing the first playable command without requiring scene-specific code

#### Scenario: Advancing dialogue
- **WHEN** the current command is a dialogue line and the player advances after the line is fully revealed
- **THEN** the runtime moves to the next command in sequence and updates the active presentation state

### Requirement: Scenario scripts must support branching flow
The framework SHALL support branching commands including explicit jumps, labeled destinations, and player choices that redirect execution.

#### Scenario: Executing a jump command
- **WHEN** the runtime encounters a jump command targeting an existing label
- **THEN** execution continues from the referenced label instead of the next sequential command

#### Scenario: Resolving a player choice
- **WHEN** the player selects one option from a presented choice set
- **THEN** the runtime records the selected branch and continues from the option's target destination

### Requirement: Scenario scripts must maintain lightweight story state
The framework SHALL store script variables and expose them to conditional branching during the same play session.

#### Scenario: Updating a variable
- **WHEN** the runtime executes a command that sets or mutates a script variable
- **THEN** subsequent commands can read the updated value during condition checks and content evaluation

#### Scenario: Conditional branch
- **WHEN** a conditional command evaluates a previously stored variable
- **THEN** the runtime follows the matching branch outcome defined by the scenario data

### Requirement: Runtime state must be serializable for saves
The framework SHALL provide a save snapshot that can restore scenario progression, story variables, and player-visible continuation context.

#### Scenario: Creating a save snapshot
- **WHEN** the player saves during an active scenario
- **THEN** the system stores the current scenario identifier, command position, relevant variables, and continuation metadata in persistent save data

#### Scenario: Loading a save snapshot
- **WHEN** the player loads a previously created save
- **THEN** the runtime restores the saved progression state and resumes from the same narrative point


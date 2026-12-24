## ADDED Requirements

### Requirement: ClaudeCodeTheme provides unified design token colors
A `ClaudeCodeTheme` enum (no cases, pure namespace) SHALL be defined in `Shared/ClaudeCodeTheme.swift` and SHALL expose static computed `Color` properties that resolve to dark or light mode values based on the current appearance mode. The dark mode palette SHALL be the default and SHALL match the official Claude Code Dark theme from `palette.ts`:

**Dark Mode Tokens:**
- `background`: #19191C (RGB 0.098/0.098/0.110)
- `surface`: #222226 (RGB 0.133/0.133/0.149)
- `card`: #2C2C32 (RGB 0.173/0.173/0.196)
- `accent`: #8E64F5 (RGB 0.557/0.392/0.961)
- `accentLight`: #A98BFA (RGB 0.663/0.545/0.980)
- `accentMuted`: accent at 15% opacity
- `textPrimary`: #EEEEF3 (RGB 0.933/0.933/0.953)
- `textSecondary`: #A0A0AB (RGB 0.627/0.627/0.671)
- `textTertiary`: #80808B (RGB 0.502/0.502/0.545)
- `border`: #3E3E46 (RGB 0.243/0.243/0.275)
- `progressTrack`: #3E3E46 (RGB 0.243/0.243/0.275)
- `success`: #4CC28D (RGB 0.298/0.761/0.553)
- `warning`: #F9BB3B (RGB 0.976/0.733/0.231)
- `error`: #EF5363 (RGB 0.937/0.325/0.388)
- `info`: #4D99E0 (RGB 0.302/0.600/0.878)
- `highlight`: #40C4D0 (RGB 0.251/0.769/0.816)
- `destructive`: #EF5363 (alias of error)
- `ringTrack`: white at 15% opacity
- `ringTrackInner`: white at 10% opacity

**Light Mode Tokens:**
- `background`: #F8F8FA
- `surface`: #F0F0F4
- `card`: #E8E8EE
- `accent`: #6D3FE0
- `accentLight`: #7C4DED
- `accentMuted`: accent at 15% opacity
- `textPrimary`: #19191E
- `textSecondary`: #61616C
- `textTertiary`: #767682
- `border`: #D5D5DD
- `progressTrack`: #D5D5DD
- `success`: #1B8558
- `warning`: #946600
- `error`: #C42A3E
- `info`: #1E6FC4
- `highlight`: #0A8594
- `destructive`: #C42A3E
- `ringTrack`: black at 10% opacity
- `ringTrackInner`: black at 8% opacity

#### Scenario: Dark mode colors match hex values
- **WHEN** appearance mode is `.dark` and a view references `ClaudeCodeTheme.accent`
- **THEN** the rendered color matches #8E64F5 (electric violet)

#### Scenario: Light mode colors match hex values
- **WHEN** appearance mode is `.light` and a view references `ClaudeCodeTheme.accent`
- **THEN** the rendered color matches #6D3FE0 (deep violet)

#### Scenario: Enum cannot be instantiated
- **WHEN** code attempts to create a `ClaudeCodeTheme` instance
- **THEN** compilation fails (no cases, no init)

### Requirement: ClaudeCodeTheme is available to all platform targets
`Shared/ClaudeCodeTheme.swift` SHALL be placed in the `Shared/` directory and SHALL be available to macOS, iOS, watchOS, and watchOS Extension targets via `PBXFileSystemSynchronizedRootGroup`.

#### Scenario: Theme available on all platforms
- **WHEN** any target (macOS, iOS, watchOS, watchOS Extension) is compiled
- **THEN** `ClaudeCodeTheme` is included in the build and all tokens are accessible

### Requirement: Appearance mode resolves color variants
`ClaudeCodeTheme` SHALL resolve colors based on the current appearance mode:
- On macOS: read `MacSettingsStore.shared.appearanceMode` (`.dark`, `.light`, or `.system`)
- On watchOS/iOS: always resolve to dark mode
- When mode is `.system` on macOS: use `NSApp.effectiveAppearance` to determine dark vs light

#### Scenario: macOS dark mode (default)
- **WHEN** `MacSettingsStore.shared.appearanceMode` is `.dark`
- **THEN** all tokens resolve to their dark mode values

#### Scenario: macOS light mode
- **WHEN** `MacSettingsStore.shared.appearanceMode` is `.light`
- **THEN** all tokens resolve to their light mode values

#### Scenario: macOS system mode follows system appearance
- **WHEN** `MacSettingsStore.shared.appearanceMode` is `.system` and macOS is set to dark mode
- **THEN** all tokens resolve to their dark mode values

#### Scenario: watchOS always dark
- **WHEN** the watchOS target renders a view referencing `ClaudeCodeTheme.background`
- **THEN** the color resolves to #19191C regardless of any setting

### Requirement: AccentColor.colorset populated with electric violet
All 4 target `AccentColor.colorset` files SHALL be populated with #7C4DED for both light and dark appearance variants.

#### Scenario: System controls use violet accent
- **WHEN** a native SwiftUI control (e.g., `Toggle`, `Button`) renders with the default accent color
- **THEN** the control tint matches #7C4DED

### Requirement: AppearanceMode enum for preference storage
An `AppearanceMode` enum SHALL be defined with cases `.dark`, `.light`, `.system`. It SHALL conform to `String`, `CaseIterable`, and `Codable`. The default value SHALL be `.dark`.

#### Scenario: Default appearance mode
- **WHEN** the app launches for the first time with no stored preference
- **THEN** appearance mode resolves to `.dark`

#### Scenario: Enum is persistable
- **WHEN** an `AppearanceMode` value is stored via `UserDefaults`
- **THEN** it can be restored correctly after app relaunch

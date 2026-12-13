# Changelog

All notable changes to Cariin Agents are documented here.
Format follows Keep a Changelog.

## [0.4.2] - 2026-12-13

### Changed
- Skill documents the GUI Settings Agent section (Vault,
  Record, Monitor, Agent Cursor toggle) matching the CLI,
  the cursor toggle fallback, and that trusted agent clicks
  never move the user's real pointer.

## [0.4.1] - 2026-12-13

### Changed
- Skill and README document the agent cursor as off by default,
  shown only with `--cursor` or `CARIIN_AGENT_CURSOR=1`.

## [0.4.0] - 2026-12-13

### Added
- Skill and README document the agent cursor, `record`, PDF
  reading, `vault`, `monitor`, `--compact`, the separate Agent
  tab (`open --agent`), and download hash plus virus scan.

## [0.3.1] - 2026-12-13

### Changed
- README version badges updated to cariin-cli v0.4.0 and
  cariin-linux v0.2.1.

## [0.3.0] - 2026-12-13

### Added
- Skill and README document `watch`: play a video in the GUI, look at
  PNG frames one by one, read the timestamped caption transcript,
  with the headless and no-caption limits stated plainly.

## [0.2.0] - 2026-12-13

### Added
- Skill and README document `eval <js>` and `screenshot [path]`, both
  GUI only, with the headless limits stated plainly.

## [0.1.4] - 2026-12-13

### Fixed
- Skill states GUI click returns the destination URL and title after
  loading, so no extra wait is needed before reading the page.

## [0.1.3] - 2026-12-13

### Fixed
- Skill and README explain @e window controls versus @p page content refs.

## [0.1.2] - 2026-12-13

### Added

- Platform status note at the top of the README: the GUI is Linux only
  today, Windows has no GUI yet and is still waiting, and agents with a
  Linux sandbox can use headless mode now from inside the sandbox.

## [0.1.1] - 2026-12-13

### Changed

- Install root moved to `~/.dgxo/cariin`: binaries in
  `~/.dgxo/cariin/bin`, skill in `~/.dgxo/cariin/skills`, assets,
  examples, and docs alongside. The installer creates `~/.dgxo` when it
  does not exist, never installs into `~/.local/bin`, and prints the
  `PATH` line instead of editing shell config.
- README, skill, examples, MCP config, `AGENTS.md`, and `llms.txt` updated
  to the new location.

## [0.1.0] - 2026-12-13

### Added

- README with GUI and headless mode comparison, install, quick start, and
  the full command table.
- Agent skill at `skills/cariin-agents/SKILL.md`.
- `install.sh` downloading the latest cariin-cli and cariin-linux release
  binaries into `~/.local/bin`, with `GH_TOKEN` support for private
  repositories.
- Runnable examples for headless reading, search, forms, and GUI mode.
- MCP client configuration example, `AGENTS.md`, and `llms.txt`.
- Cariin Agents logo.

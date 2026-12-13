# AGENTS.md

Instructions for agents working with Cariin Agents.

- Binaries live in `~/.dgxo/cariin/bin`; add that directory to `PATH`
  or call the full path.
- Default to headless: `cariin-cli --headless <command>`.
- Use GUI mode only when a human should watch, a login is required, or the
  page needs JavaScript rendering. Start `cariin-linux`, then run
  `cariin-cli` without `--headless`.
- Act on `@ref` numbers from the latest `page` or `snapshot` output.
  Re-snapshot after every navigation.
- Prefer `snapshot -i` to keep output small, and `--max-output` when
  piping page text into a model.
- Isolate parallel tasks with `--session <name>`.
- Verify results with `assert` instead of eyeballing output.
- Always end a headless task with `cariin-cli --headless kill`.
- Full skill instructions: `skills/cariin-agents/SKILL.md`.

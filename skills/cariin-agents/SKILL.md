---
name: cariin-agents
description: Browse the web with cariin-cli, headless by default (about 16 MB RAM, no window) or driving a visible Cariin window when a human should watch. Use for opening pages, reading articles, searching, following links by ref, filling and submitting forms, downloading files, and checking page content with assertions.
---

# Cariin Agents

One CLI, two modes. Pick the mode per task, then use the same commands.

Binaries live in `~/.dgxo/cariin/bin` (`cariin-cli` and `cariin-linux`),
with this skill at `~/.dgxo/cariin/skills/cariin-agents/SKILL.md`. The
commands below assume `~/.dgxo/cariin/bin` is on `PATH`; otherwise call
the full path, for example `~/.dgxo/cariin/bin/cariin-cli --headless open <url>`.

## Pick a mode

- **Headless (default):** `cariin-cli --headless <command>`. No window, no
  daemon, about 16 MB of RAM. Use for reading, searching, scraping, form
  submission on static pages, and anything in CI or on a server.
- **GUI:** start `cariin-linux`, then run `cariin-cli <command>` without
  the flag. Actions happen in a real window a human can watch. Use for
  login flows, pages that need JavaScript rendering, and visual checks.

If a headless page comes back empty or clearly script-rendered, switch to
GUI mode instead of retrying headless.

## Core workflow

1. Open: `cariin-cli --headless open <url>`
2. Look: `cariin-cli --headless page` or `snapshot -i` for interactive
   elements only, `snapshot -c` for a compact view.
3. Act on refs: every element is numbered, for example `@p7`.
   `cariin-cli --headless click @p7`
4. Read: `text` for plain text, `read <url>` or `readable` for article
   extraction, `markdown` for clean markdown, `outline` for headings.
5. Clean up: `cariin-cli --headless kill` ends the session. Always kill
   when the task is done.

Refs are only valid for the page they came from. After any navigation,
take a fresh `page` or `snapshot` before clicking.

## Search

```sh
cariin-cli --headless search <query>
cariin-cli --headless click @p8
```

Search results are refs like any other page.

## Forms

```sh
cariin-cli --headless open <url>
cariin-cli --headless snapshot -i
cariin-cli --headless fill @p4 "value"
cariin-cli --headless submit
```

Cookies persist in the session. Use `--session <name>` to isolate logins,
and `state save <file>` / `state load <file>` to reuse a logged-in state.

## Inspect and extract

- `links`, `images`, `meta` for page structure
- `find <text>` to locate content, `get text @ref` for one element
- `table --csv` or `table --json` for tabular data
- `feed <url>` and `sitemap <domain>` for discovery
- `save`, `save-text`, `download <url>`, `headers <url>` for files

## Verify

- `assert text <expected>` and `assert url <part>` fail loudly when wrong.
- `wait --text <text> --timeout <seconds>` waits for content.
- `batch "open <url>" "snapshot -i" "assert text <expected>"` runs a
  sequence and stops at the first failure.
- `doctor` checks the install, `timing <url>` breaks down load time.

## Guardrails

- `--allowed-domains <domain>` keeps navigation inside a boundary.
- `--max-output <bytes>` caps output before it reaches the model.
- `--json` when another program consumes the output.
- `--proxy`, `--retry`, and `--ua` for network conditions.

## Rules

- Act on `@ref` numbers from the latest snapshot, never guessed selectors.
- Prefer headless; escalate to GUI only for JavaScript pages, login, or
  when a human asked to watch.
- One session per task; name it with `--session` when tasks run in
  parallel.
- Always finish with `kill` so no session is left behind.

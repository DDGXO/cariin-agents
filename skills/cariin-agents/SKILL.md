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

## Two kinds of refs in GUI mode

GUI mode has two separate ref spaces. Do not mix them up:

- `@e1`, `@e2`, ... are **window controls**: tabs, essentials, and the
  browser buttons (Shield, Star, Note, Ask, Split, sidebar, Browse,
  Work). `snapshot` and `snapshot -i` in GUI mode list these. Clicking
  an `@e` ref acts on the Cariin window itself, never on page content.
- `@p1`, `@p2`, ... are **page content**: headings, text, links,
  buttons, inputs, and images inside the web page. `page`, `links`,
  and `images` list these, with the same numbering in every command,
  so a ref from `links` clicks the same element in `click @pN`.

Rule of thumb: reading or acting on the web page means `@p` refs from
`page`/`links`; switching tabs or pressing browser buttons means `@e`
refs from `snapshot`. In headless mode there is no window, so only
`@p` refs exist. After any navigation, take a fresh `page` before
clicking, in either mode.

GUI `open` and `click` wait until the destination page has loaded
before returning its URL and title, so `page` right after a click
already shows the destination and needs no extra wait. GUI read
commands (`text`, `links`, `images`, `meta`,
`find`, `get`, `stats`, `outline`, `read`, `markdown`, `readable`)
always read the page in the window, never an old headless session.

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

## JavaScript and screenshots (GUI only)

```sh
cariin-cli eval "document.title"
cariin-cli screenshot page.png
```

`eval <js>` runs JavaScript in the active GUI page and prints the result
as JSON, for example `{"ok":true,"result":"Example Domain"}`.
`screenshot [path]` saves a PNG of the visible GUI page (default
`screenshot.png`) and prints the path, width, height, and byte size.

Both need the GUI window: headless mode has no JavaScript engine and no
rendered page, so `eval` and `screenshot` fail there with an explicit
error instead of pretending to work. Start `cariin-linux`, open the page
without `--headless`, then run them.

## Watch a video (GUI)

```sh
cariin-cli watch https://example.com/video-page --frames 8 --interval 3 --out watch-frames
cariin-cli watch --frames 6 --interval 2
```

`watch` is how an agent watches a video: it opens the page in the GUI
window (or uses the active page when no URL is given), plays the video,
and saves PNG frames at the interval into the out folder. Look at the
frames one by one, in order, to follow what happens on screen. It also
pulls the caption track and writes a timestamped `transcript.txt` in
the same folder; read that for what is said. The reply is JSON with the
frame paths, URL, title, duration, transcript path, and a
`transcript_status` line.

When the page has no caption track, `watch` tries subtitles or audio
through `yt-dlp` and `ffmpeg` when they are installed, and transcribes
locally only when a whisper.cpp binary and `WHISPER_MODEL` are present.
Otherwise it saves the audio when it can and says plainly that no
transcript is available. It never invents one.

Limits: `watch` needs the GUI window, because headless mode cannot play
or render video. The one headless exception is a direct media URL
(`.mp4`, `.webm`, and similar) with `ffmpeg` installed, where frames
are extracted from the file itself. Frames are still images at an
interval, not motion, so fast action between frames can be missed;
shorten `--interval` and raise `--frames` when detail matters.

## Agent extras

```sh
cariin-cli open --agent https://example.com
cariin-cli record --seconds 5 --interval 1 --out session.mp4
cariin-cli --headless read https://example.com/paper.pdf
cariin-cli vault set example alice
cariin-cli vault list
cariin-cli vault fill example
cariin-cli --headless monitor https://example.com --interval 30 --count 10
cariin-cli --headless --compact read https://example.com
cariin-cli --headless download https://example.com/file.zip
```

- Trusted clicks: GUI `click @pN` sends a real native mouse
  event by default (`event.isTrusted === true`), so strict
  players accept it (ad Skip buttons). Output reports
  `trusted` and `via`; `--no-trusted` forces a DOM click.
- Agent cursor: off by default, so GUI agent clicks fire
  immediately with no glide delay. Pass `--cursor` (global, or
  `click --cursor @pN`) or set `CARIIN_AGENT_CURSOR=1` to show
  the amber Agent cursor gliding to the target before the click
  fires, so a human can follow along. `--no-cursor` forces it
  off. It never takes the user's own clicks, and trusted agent
  clicks never move the user's real pointer; the mouse event
  exists only inside the webview. Without any flag, the GUI
  Settings Agent Cursor toggle decides.
- Agent tab: `open --agent <url>` opens a separate tab labeled
  Agent beside the user's tab. Agent page, click, eval, and
  screenshot act on that tab; the user's tab stays untouched.
- `record` captures GUI frames and combines them into a video or
  gif with ffmpeg when present; without ffmpeg it leaves the frame
  folder and says so. GUI only.
- `read` handles PDF and local files: pdftotext when present, else
  a plain fallback extractor whose limits are stated in the reply.
- `vault` keeps logins in `~/.dgxo/cariin` and `vault fill` fills
  the login form without printing the password. The vault is local
  encryption tied to a key file in the same folder; protect that
  folder like the passwords themselves.
- `monitor` checks a page periodically and reports whether it
  changed, with a brief added/removed diff.
- GUI Settings has an Agent section matching these commands:
  Vault add/remove (passwords never shown), Record, Monitor,
  and the Agent Cursor toggle, all on the same
  `~/.dgxo/cariin` data.
- `--compact` dedupes repeated lines and drops boilerplate on
  read/page/text, to save tokens.
- `download` prints the file sha256 and size, and scans with
  clamav when present, saying plainly when it is not installed.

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

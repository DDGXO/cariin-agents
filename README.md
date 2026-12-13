<div align="center">

<img src="assets/logo.png" alt="Cariin Agents" width="160" />

# Cariin Agents

**One CLI for agents. Two ways to browse: watch it live, or run it featherlight.**

[![cariin-cli](https://img.shields.io/badge/cariin--cli-v0.5.0-0B0A0F)](#install)
[![cariin-linux](https://img.shields.io/badge/cariin--linux-v0.3.0-0B0A0F)](#install)
[![license](https://img.shields.io/badge/license-MIT-0B0A0F)](LICENSE)

[Install](#install) · [Quick start](#quick-start) · [Commands](#commands) · [Skills](#skills)

</div>

> [!IMPORTANT]
> **Windows does not have a GUI yet, so Windows is still waiting.**
>
> The GUI browser, `cariin-linux`, currently runs on Linux only. There is
> no Windows GUI release at this time, and Windows users who want the
> watch-it-live experience need to wait for the Windows release.
>
> Headless mode is ready today on Linux, including inside a Linux sandbox.
> If your agent runs on Windows but has access to a Linux sandbox, it can
> use headless mode right now from inside that sandbox: install Cariin
> Agents there and run `cariin-cli --headless` as documented below, no
> display or virtual screen required. Agents and users on Windows without
> a Linux sandbox should wait for the Windows release.

> [!NOTE]
> Cariin Agents is not a browser engine. It is the agent layer on top of
> Cariin: a small CLI that lets an agent drive a real browser window when a
> human wants to watch, or browse headless when nobody needs to see it.


> Refs in GUI mode come in two kinds: `@e` refs are window controls
> (tabs and browser buttons, listed by `snapshot`), `@p` refs are page
> content (listed by `page` and `links`, same numbering everywhere).
> Headless mode only has `@p` refs.

## Two modes, one CLI

| | GUI mode | Headless mode |
|---|---|---|
| What runs | `cariin-linux` window + `cariin-cli` | `cariin-cli --headless` only |
| Human sees it | Yes, live | No window at all |
| Memory | About 480 MB total | About 16 MB |
| JavaScript pages | Full rendering | Static fetch and parse |
| Best for | Login flows, visual checks, demos | Reading, searching, scraping, CI |

The agent picks per task. Same commands, same `@ref` snapshots, same output
shape in both modes.

## Why

Most agent browsing stacks ship a full browser and pay for it on every run:
hundreds of megabytes of RAM, a large download, a daemon that never sleeps.
Cariin Agents splits the job:

- **Headless is the default.** Fetch, parse, snapshot, click through links,
  fill forms, read articles. About 16 MB of RAM, a binary under 1 MB, no
  daemon, no display server, no virtual screen.
- **GUI is one flag away.** When a person should see what the agent is
  doing, the same CLI talks to a running Cariin window over a local socket
  and every action happens on screen.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/DDGXO/cariin-agents/main/install.sh | bash
```

Everything installs into one place, `~/.dgxo/cariin`, nothing scattered
across your home directory. The installer creates `~/.dgxo` first when it
does not exist yet, downloads the latest `cariin-cli` and `cariin-linux`
release binaries, copies the skill, assets, examples, and docs, then runs
`cariin-cli doctor` to verify. If the release repositories are private in
your environment, export `GH_TOKEN` first and the installer will use it.

```text
~/.dgxo/cariin/
  bin/cariin-cli
  bin/cariin-linux
  skills/cariin-agents/SKILL.md
  assets/logo.png
  examples/
  README.md  AGENTS.md  llms.txt  mcp.json  LICENSE  CHANGELOG.md
```

The installer never edits your shell config. To run the binaries by name,
add the bin directory to your `PATH` yourself:

```sh
export PATH="$HOME/.dgxo/cariin/bin:$PATH"
```

Manual install:

```sh
# from the release pages of DDGXO/cariin-cli and DDGXO/cariin-linux
mkdir -p ~/.dgxo/cariin/bin
install -m 755 cariin-cli-linux-x86_64 ~/.dgxo/cariin/bin/cariin-cli
install -m 755 cariin-linux-x86_64 ~/.dgxo/cariin/bin/cariin-linux
~/.dgxo/cariin/bin/cariin-cli doctor
```

## Quick start

Headless, nothing to watch:

```sh
cariin-cli --headless open https://example.com
cariin-cli --headless page
cariin-cli --headless click @p7
cariin-cli --headless read https://example.com
cariin-cli --headless kill
```

GUI, human watching: start `cariin-linux`, then drop the flag.

```sh
cariin-linux &
cariin-cli open https://example.com
cariin-cli snapshot -i
cariin-cli click @p3
```

Search and follow a result:

```sh
cariin-cli --headless search rust programming
cariin-cli --headless click @p8
cariin-cli --headless text
```

## Commands

| Area | Commands |
|---|---|
| Navigate | `open`, `click @ref`, `back`, `forward`, `reload`, `history`, `search` |
| Read | `page`, `snapshot -i`, `snapshot -c`, `text`, `read`, `markdown`, `readable`, `outline` |
| Inspect | `links`, `images`, `meta`, `find`, `get`, `table --csv`, `table --json`, `feed`, `sitemap` |
| Forms | `fill`, `submit`, `cookies`, `bookmark` |
| GUI only | `eval <js>`, `screenshot [path]`, `watch [url]` |
| Files | `save`, `save-text`, `download`, `headers` |
| Sessions | `--session <name>`, `state save`, `state load`, `kill` |
| Checks | `assert`, `wait`, `timing`, `doctor`, `batch` |
| Options | `--json`, `--ua`, `--proxy`, `--retry`, `--allowed-domains`, `--max-output` |

`eval <js>` runs JavaScript in the active GUI page and prints the JSON
result, and `screenshot [path]` saves a PNG of the visible GUI page.
Both are GUI only: headless mode has no JavaScript engine and no rendered
page, so they fail there with an explicit error.

`watch [url] [--frames N] [--interval secs] [--out folder]` is how an
agent watches a video: it plays the video in the GUI window, saves PNG
frames at the interval for the agent to look at one by one, and writes
the caption track as a timestamped `transcript.txt` to read for what is
said. No URL watches the active page. Without a caption track it falls
back to `yt-dlp`/`ffmpeg` audio and local whisper.cpp transcription
when available, and otherwise reports plainly that no transcript is
available. Headless `watch` only works for a direct media URL with
`ffmpeg` installed.

Every page prints numbered refs like `@p7`. Agents act on refs, never on
guessed selectors. `kill` ends the headless session from the CLI itself, so
an agent can always clean up after itself.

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

- Agent cursor: off by default, so GUI agent clicks fire
  immediately with no glide delay. Pass `--cursor` (global, or
  `click --cursor @pN`) or set `CARIIN_AGENT_CURSOR=1` to show
  the amber Agent cursor gliding to the target before the click
  fires, so a human can follow along. `--no-cursor` forces it
  off. It never takes the user's own clicks.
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
- `--compact` dedupes repeated lines and drops boilerplate on
  read/page/text, to save tokens.
- `download` prints the file sha256 and size, and scans with
  clamav when present, saying plainly when it is not installed.

## Skills

Agent skill instructions live in
[`skills/cariin-agents/SKILL.md`](skills/cariin-agents/SKILL.md): when to
pick GUI or headless, the snapshot and ref workflow, form handling, session
hygiene, and cleanup. Point your agent framework at that folder, or copy the
file into your own skills directory.

Examples are in [`examples/`](examples/), and an MCP client configuration
example is in [`mcp.json`](mcp.json).

## Assets and Trademark

The Cariin Agents name and logo are DGXO brand assets and are not covered by
the MIT license below.

## License

MIT. See [LICENSE](LICENSE).

<div align="center">

**Cariin Agents** by DGXO

</div>

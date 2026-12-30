---
title: "ffmpeg-skill 5.6: a free Claude Code / Codex video-editing skill with 41 FFmpeg tools and no API key (install and MCP setup, December 2026)"
pubDatetime: 2026-12-30T16:20:00Z
modDatetime: 2026-12-30T16:20:00Z
description: "kajisho5/ffmpeg-skill 5.6.0 shipped December 29, 2026: 19 video-production skills merged into one local Rust + FFmpeg program for Claude Code, Codex, Cursor, Gemini CLI, OpenCode and other agents. 41 tools, MIT license, no cloud and no API key; install with npx ffmpeg-skill setup or run it as an MCP server. Requirements, commands, limits, and the one bill that is not free."
tags: [ffmpeg, claude-code, codex, agent-skill, mcp, video-editing]
draft: false
ogImage: "../../../assets/images/blog/ffmpeg-skill-5-6-agent-skill-cover.png"
---

![GitHub repository page for kajisho5/ffmpeg-skill showing 19.3k stars and the About description](../../../assets/images/blog/ffmpeg-skill-5-6-agent-skill-cover.png)

*The `kajisho5/ffmpeg-skill` repository on GitHub, captured 2026-12-31: 19.3k stars, 1.5k forks, MIT license, latest commit on the 5.6.6 branch.*

If your coding agent can edit video with FFmpeg but keeps guessing at filter syntax, **ffmpeg-skill** is the shortcut: an Agent Skill that teaches Claude Code, Codex, Cursor, Gemini CLI, GitHub Copilot, OpenCode and Muse Code one fixed workflow (probe → edit losslessly where possible → check → verify) and ships the tools behind it. Version **5.6.0** went out on **December 29, 2026**; the repo has **19,289 stars** and **1,509 forks** as of December 31, and npm shows **5.6.6** as the current release.

## What ffmpeg-skill actually is

It is three things in one MIT-licensed package (`kajisho5/ffmpeg-skill`, first created September 3, 2026):

- **A skill file** (`SKILL.md`) placed where agents already look for skills.
- **One local binary** in Rust that wraps FFmpeg — version 5.0 put one program in place of 41 scripts.
- **An MCP server** (`npx ffmpeg-skill mcp`) for apps that have no shell, with four tools (`edit`, `make_short`, `look`, `tool`) and an advertised list under 1,000 tokens.

Nothing is uploaded and no API key is involved: it runs FFmpeg on your machine, checks the file it wrote, and needs only **FFmpeg 6.1 or newer** — no Python, no GPU, no network after setup.

## What's new in 5.6

The 5.6.0 release folds **19 separate video-production skills into the one program** (the repo grew to 374 tags and over 1,200 commits in under four months, so this line moves fast). Concretely:

- **Takes workflow in Rust.** The multi-take editing flow from `browser-use/video-use` is now a local command group, `video-editing/takes`, with steps `prepare`, `listen`, `pack`, `timeline`, `grades`, `plan`, `export` and `render` — pick the opening from one take and the answer from another, then check every join in the finished video.
- **41 tools under one contract.** Everything is described by a machine-readable contract: run `ffmpeg-skill contract --json` to see what this build can do.
- **Operations from the 19 skills** include camera colour matching, audio reference matching, subtitle layout, OTIO/EDL exchange, delivery checks, loudness (EBU R128, two-pass), multicam, dubbing and Remotion/HyperFrames integration. External models and renderers stay optional.
- **Point release 5.6.6** (npm latest on December 31) updates verification metadata and timecodes and separates npm binaries.

## Install and setup

![ffmpeg-skill project homepage with the headline Say what should change and before/after examples](../../../assets/images/blog/ffmpeg-skill-5-6-agent-skill-2.png)

*The project homepage (kajisho5.github.io/ffmpeg-skill), captured 2026-12-31: one instruction in, a finished clip out — "left of the green line is what you have, right of it is what you get."*

```bash
# 1. install the skill (Claude Code by default)
npx ffmpeg-skill setup

# pick a target, or all of them
npx ffmpeg-skill --cursor
npx ffmpeg-skill --codex
npx ffmpeg-skill --all
npx ffmpeg-skill --project       # this project only: ./.claude/skills/ffmpeg-skill
npx ffmpeg-skill --uninstall

# 2. check the machine: ffmpeg, ffprobe and every component the tools need
npx ffmpeg-skill doctor

# 3. optional: let it caption and remove "ums" without Python (250 MB Whisper small)
npx ffmpeg-skill setup speech
```

As a Claude Code plugin (no Node needed, updates with `claude plugin update`):

```bash
claude plugin install kajisho5/ffmpeg-skill
```

As an MCP server for an app without a shell:

```json
{"mcpServers": {"ffmpeg-skill": {
  "command": "npx", "args": ["-y", "ffmpeg-skill", "mcp"],
  "env": {"FFMPEG_SKILL_ROOTS": "/Users/me/Movies"}}}}
```

`FFMPEG_SKILL_ROOTS` limits which folders it may read and write (colon-separated on Unix, semicolon on Windows); leave it out to allow everything. Then just describe the edit: "cut the pauses, make it vertical, add captions" turns into one call like `ffmpeg-skill make short talk.mp4 --title "Say what should change"`.

## What the 41 tools cover

| Group | Tools |
|---|---|
| Inspect | `probe`, `look` (contact sheet from a video), `scenes`, `cropdetect`, `verify` |
| Cut and assemble | `cut`, `join`, `silence`, `broll`, `insert`, `freeze`, `loop`, and project-file `render` |
| Shape | `fit`, `crop`, `pad`, `speedramp`, `reverse`, `stabilize`, `straighten`, `sphere` |
| Text and graphics | `caption`, `graphics` (titles, lower thirds, countdowns), `overlay`, `grid`, `waveform` |
| Sound | `audio`, `loudness`, `sync`, `multicam` |
| Colour and clean-up | `color` (LUTs, HDR→SDR), `denoise`, `deinterlace`, `redact` |
| Deliver | `export`, `check`, `report`, `batch`, `proxy`, `metadata`, `sequence`, `background` |

The README's own example commands map to those groups: captions from SRT/ASS/speech burned in or as a track, loudness normalised in two EBU R128 passes, footage conformed to a platform's length and aspect limits.

## The catch: free is the tool, not the bill

The skill costs nothing and never calls a paid API, but **an agent still has to decide the edits and call the tools**, and that agent is where the tokens go. That cost scales with the model behind Claude Code, Codex or Cursor — not with the number of clips.

If you run Claude Code on a metered key instead of a subscription, a gateway keeps the same models reachable from one key: [Poixe AI](https://poixe.com/pricing) lists **188 model IDs** (checked 2026-12-31) at **8.0折** — 20% off list — with a **$5** minimum top-up. For example `claude-opus-5-6` is $4 / $0.20 / $20 per million input / cached / output at list, so $3.20 / $0.16 / $16.00 on Poixe; `deepseek-v4-flash` is there too, for planning passes that do not need a frontier model. Point Claude Code at it with `ANTHROPIC_BASE_URL=https://api.poixe.com` (Anthropic Messages, no `/v1`) and your key from the Poixe console. The ffmpeg-skill itself stays a local, offline tool either way.

Three practical notes before you install:

1. **FFmpeg 6.1+ is the hard requirement.** Older builds fail in `doctor`. Some Homebrew bottles lack `libass`/`libfreetype`/`libzimg`; `npx ffmpeg-skill doctor` reports exactly which filters are missing.
2. **Speech features need a listener.** Captions from audio, filler-word removal and diarisation need the optional speech model (250 MB) or your own whisper.cpp/faster-whisper/Parakeet setup. Everything else works without it.
3. **It runs on your CPU.** A Rust binary plus FFmpeg is fast for cuts and proxies, but 4K renders and two-pass loudness are still local encoding jobs. Test on a short clip first.

**Bottom line:** ffmpeg-skill 5.6 is the most practical "make the agent edit video" package out right now — MIT, local, no API key, 41 tools, and an MCP mode for clients without a shell. Budget for the model behind your agent, not for the video tool.

## Sources

- GitHub, `kajisho5/ffmpeg-skill` (stars, forks, license, latest commits; API read 2026-12-31): https://github.com/kajisho5/ffmpeg-skill
- ffmpeg-skill 5.6.0 README and `docs/changes-5.6.md`: https://github.com/kajisho5/ffmpeg-skill/blob/v5.6.0/README.md
- npm, `ffmpeg-skill` (5.6.0 published 2026-12-29, latest 5.6.6, 39,272 downloads in the week to 2026-12-29): https://www.npmjs.com/package/ffmpeg-skill
- Author announcement, ffmpeg-skill 5.6.0 (2026-12-29): https://x.com/kebura_P/status/2137933338707124707
- Project site: https://kajisho5.github.io/ffmpeg-skill/
- Poixe AI pricing and `/v1/models` (188 model IDs, 8.0折, $5 minimum, 2026-12-31): https://poixe.com/pricing

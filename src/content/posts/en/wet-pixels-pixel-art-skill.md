---
title: "Wet Pixels: a 10.7 KB Claude Code skill that draws pixel art with 3D lighting, 2.1k stars in 9 hours (December 2026)"
pubDatetime: 2026-12-31T02:20:00Z
modDatetime: 2026-12-31T02:20:00Z
description: "DeadInternetStudios published wet-pixels on December 30, 2026: an agent skill plus a Python toolkit (Python 3.10+, Pillow 10+) that imports pixel art packs, exports sprite sheets with frame data, and lights 2D pixels on 3D surfaces in Godot 4.8. 2,110 GitHub stars in under nine hours, MIT, v0.2.0-alpha.1 — how to install it, what the commands do, and what it costs in tokens."
tags: [agent-skill, pixel-art, godot, open-source, claude-code]
draft: false
ogImage: "../../../assets/images/blog/wet-pixels-pixel-art-skill-cover.png"
---

![A pixel-art calico cat outside a neon laundromat in the rain, from the Wet Pixels demo Spin Cycle](../../../assets/images/blog/wet-pixels-pixel-art-skill-cover.png)

On December 30 at 17:21 UTC, a GitHub account called DeadInternetStudios pushed its first commit for `wet-pixels`. Nine hours later, at the time of writing, the repository had 2,110 stars and 194 forks, with 2 commits and no open issues. The author signs the README "numbers", and the pitch is narrow on purpose: **pixel art, solved, with dynamic lighting**.

It is two things at once — an AI agent skill and a Python toolkit. The skill is the hook: you install it into a project, type `/pixel` in Claude Code or `$pixel` in Codex, and the agent drives the bundled program to import art, check animation timing, fix a pixel across every frame, and export a sprite sheet another engine can read.

## What is actually in the repo

- `skills/pixel/SKILL.md` — the agent skill file, 10,773 bytes (about 2.7k tokens)
- a Python package that installs as `wet-pixels` and exposes `pixel` on the command line
- `tools/install_skill.py` — copies the skill into a game project
- `docs/` — install, program, game, corrections, light, weather, depth, alpha notes
- `launch/` — demo stills and videos (Moon Gate, Light at three sizes, Spin Cycle, Bigger Fish)

Licence: MIT (artwork and third-party credits sit in `NOTICE.md`). Current release: `v0.2.0-alpha.1`.

![GitHub repository page for DeadInternetStudios/wet-pixels showing 2.1k stars, MIT licence and the agent-skills topics](../../../assets/images/blog/wet-pixels-pixel-art-skill-2.png)

## Install, in two clicks or one command

The recommended route is to point your agent at the README and let it run the installer:

```sh
python tools/install_skill.py --project ../MyGame --agent claude --dry-run
python tools/install_skill.py --project ../MyGame --agent claude
```

Claude Code loads `/pixel` from `.claude/skills/pixel`; Codex loads `$pixel` from `.agents/skills/pixel` (the default target). The alternative is the `pixel.zip` release archive, extracted into `.claude/skills/` or `.agents/skills/` by hand. The installer says it leaves existing skills untouched and never edits your shell profile.

The program itself only needs Python 3.10+ and Pillow 10+:

```sh
python3 -m venv .venv && . .venv/bin/activate
python -m pip install .
pixel doctor
```

The author recommends running the skill on Astra 6.3, Opus 5.6 or Sonnet 5.6 — the model isn't doing the drawing, it is orchestrating the toolkit's commands, so a model that reads tool output carefully matters more than raw size.

## What the commands do

With the sample ghost sprite that ships inside the skill, an export takes three commands:

```sh
pixel import skills/pixel/scripts/wet_pixels/screen/ghost.png --clip ghost -o build/ghost
pixel proof build/ghost --scale 3 -o build/proof.png
pixel export build/ghost --no-godot -o build/sheets
```

`build/sheets` ends up with `ghost.png` and an `actor.json` that records where each frame starts, how long it lasts, and the pivot. Editable layers stay in `build/ghost`. There is also `pixel catalog pack.zip` for inspecting a pack, `pixel plan` for reading Aseprite timing (or an exported JSON) and cell size, and `pixel stage` for laying out a scene without the engine. `pixel import` accepts a PNG sheet, a ZIP or an Aseprite export.

One line in `SKILL.md` is worth quoting, because it is unusual for anything with "AI" in the title: "No image or video generation models at any stage." Nothing here generates art from a prompt; the toolkit edits and animates what you already have, or the bundled samples.

## The Godot part: 2D pixels on 3D surfaces

The feature that got people clicking is the renderer. In Godot 4.8 stable, sprites exported by Wet Pixels act as smart objects on flat cutouts in a 3D scene, so the engine can light them with normal maps, cast and receive shadows, show reflections, and change weather and time of day. The README's studio demo *Moon Gate* is a 32-second clip that turns the camera sideways mid-fight to show the flat scenery, the unlit paint and the normal map; *Light at three sizes* draws the same mechanic at 16, 32 and 64 pixels under moving blue and amber lamps.

The live editor uses keys you can remember: **D** for noon, **N** for midnight, **S** for snow, **C** to clear the weather, and in the standalone viewer **R** for rain, which makes wet ground pick up the lamps' reflections. The Stage API exposes the same controls to GDScript.

## What it costs to run on an API key

The skill is a text file, so the token cost is small and predictable: 10,773 bytes is roughly 2,700 input tokens the first time a session loads it. At Poixe's 8.0 折 Anthropic prices that is about **$0.004** on Claude Sonnet 5.6 ($1.60 per million input tokens) and about **$0.009** on Claude Opus 5.6 ($3.20 per million). After that, every `pixel` command the agent runs, and the output it reads back, is ordinary token billing — a proof image or a `--help` dump added to context is usually bigger than the skill itself.

Poixe's Anthropic-format base URL is `https://api.poixe.com` (no `/v1`); the same key works in Claude Code (`ANTHROPIC_BASE_URL`) and Codex (`base_url` in `config.toml`). `/v1/models` listed 188 model IDs on December 31, and top-ups start at $5.

## Caveats before you install

- **It is an alpha.** `0.2.0-alpha.1`, and the docs ship an alpha notes page for renderer limits and "experimental features". The lighting and weather path needs Godot 4.8 stable and a graphics device; sprite import and export run without Godot.
- **The repo is hours old.** Two commits and zero open issues on day one means nobody has reported anything yet, not that it is stable.
- **The skill is read-only by design.** `SKILL.md` tells the agent to work from your project and keep the skill directory untouched; if you customise a copy, the installer will not overwrite it, but you are on your own for updates.
- **Not a replacement for an artist.** It fixes consistency problems — mixed pixel sizes, sliding feet, flickering outlines, static shadows — in art you provide. It does not draw a character from nothing.

For a tool that is nine hours old, the docs are unusually thorough: install paths for macOS, Linux and Windows, a `pixel doctor` health check, a security page listing which files the program touches, and a verification guide. If you already run coding agents on an API key, the total experiment cost is a few cents.

## Sources

- Repository, README, SKILL.md, docs/install.md: https://github.com/DeadInternetStudios/wet-pixels (release: https://github.com/DeadInternetStudios/wet-pixels/releases/tag/v0.2.0-alpha.1)
- GitHub REST API repo metadata (stars, forks, created_at, licence), 2026-12-31: https://api.github.com/repos/DeadInternetStudios/wet-pixels
- Poixe pricing feed, 2026-12-31: https://backend.poixe.com/api/tool/price_v2 ; https://poixe.com/pricing
- Poixe Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code

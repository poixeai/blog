---
title: "Krea MCP rents Claude Opus 5.6 a cloud GPU with Blender already installed: 8 tiers from $1.97 an hour (December 2026)"
pubDatetime: 2026-12-26T04:25:00Z
modDatetime: 2026-12-26T04:25:00Z
description: "On December 24, 2026 Krea added rentable cloud GPUs to its hosted MCP server at api.krea.ai/mcp, so Claude Opus 5.6 or ChatGPT can boot a machine with Blender, render in Cycles, look at the draft and fix it. Eight NVIDIA tiers from $1.97 to $9.19 an hour, billed by the second with a one-minute minimum, plus how it compares with Higgsfield GPU Harness."
tags: [krea, mcp, cloud-gpu, blender]
draft: false
ogImage: "../../../assets/images/blog/krea-mcp-cloud-gpu-blender-cover.webp"
---

![A night tram at a wet cobblestone stop, rendered in Blender Cycles on an NVIDIA A10 from a single prompt through Krea MCP](../../../assets/images/blog/krea-mcp-cloud-gpu-blender-cover.webp)

*"Night tram", one of Krea's published Krea MCP presets. Krea says every image on the GPU page was rendered in Blender on an NVIDIA A10. Image: [krea.ai/features/gpus](https://www.krea.ai/features/gpus).*

Ask a frontier model for a Blender scene and it will write a perfectly good Python script. Then it stops, because it has no Blender and no GPU. On **December 24, 2026**, Krea closed that gap: its hosted MCP server at `api.krea.ai/mcp` gained rentable cloud GPUs, so an agent can pick a machine, start it, run shell commands on it, render, pause it and stop paying.

## What the agent gets

Krea calls it "give your agent its own cloud GPU". Connect the server once and the agent gains tools to list machine types and rates, create a machine, run Bash in a `/workspace` folder, pause, resume and delete it. The machines arrive loaded: Blender with Cycles, Unreal Engine 5.9 (a Krea-maintained fork), ArtCraft, FFmpeg and a PyTorch/diffusers Python stack. An interactive render loop looks like: write the scene as a Blender script → render a small draft → look at it → name the worst problem → fix it → repeat. Renders can also be exported as `.glb` for Unity, Unreal, Godot or three.js.

The MCP server itself is not new — Krea has hosted `api.krea.ai/mcp` for image, video, 3D and audio generation (Krea 3, Veo 3.1 and so on). The GPU tools are the new part.

## Eight GPUs, billed by the second

| GPU | VRAM | vCPU / RAM | Price from |
|---|---|---|---|
| NVIDIA T4 | 16 GiB | 4 / 16 GiB | $1.97/hour |
| NVIDIA L4 | 24 GiB | 4 / 16 GiB | $2.24/hour |
| NVIDIA A10 | 24 GiB | 4 / 16 GiB | $2.56/hour |
| NVIDIA L40S | 48 GiB | 8 / 32 GiB | $5.14/hour |
| NVIDIA A100 40GB | 40 GiB | 8 / 32 GiB | $5.40/hour |
| NVIDIA A100 80GB | 80 GiB | 8 / 64 GiB | $7.08/hour |
| NVIDIA RTX PRO 6000 | 96 GiB | 8 / 64 GiB | $8.00/hour |
| NVIDIA H100 | 80 GiB | 8 / 64 GiB | $9.19/hour |

Four rules sit under that table, straight from Krea's FAQ:

- **Billed by the second while the machine runs, one-minute minimum per start.** A paused machine costs nothing, and machines pause themselves when idle.
- **Charged in compute units from your workspace.** The dollar figures are "from" prices; the exact rate depends on your Krea plan.
- **You set the spend cap before it boots.** Krea's own sample prompt tells the agent to quote the hourly price in compute units and wait for approval before starting.
- **One render is cheap.** Krea's page claims 27 seconds on an A10 and "one dollar pays for about 50 renders" — around two cents a render for a scene at the level of the tram above.

![A 3D city street scene rendered for Krea's GPU page, with several coloured cursor pointers overlaid](../../../assets/images/blog/krea-mcp-cloud-gpu-blender-2.webp)

*A city street scene from the same Krea GPU page; the coloured pointers are the page's own multi-agent demo overlay. Image: [krea.ai/features/gpus](https://www.krea.ai/features/gpus).*

## Connecting it

Krea's docs list the server as Streamable HTTP at `https://api.krea.ai/mcp`, with OAuth or a Bearer API token. For Claude Code it is one line:

```bash
claude mcp add --transport http krea-ai https://api.krea.ai/mcp
```

Codex users add a Streamable HTTP server in Settings → MCP servers; Cursor users drop `"krea-ai": { "url": "https://api.krea.ai/mcp" }` into `mcp.json`. OAuth consent includes a workspace picker — that choice decides which workspace's compute units get billed, so a studio account is not accidentally charged to your personal one. No API key is required for OAuth; API-token sessions bill to the workspace's separate API balance, while agent tools still draw on compute units.

Worth knowing if you run Claude Code on a relay key rather than an Anthropic subscription: the connector is independent of the model provider. A Claude Code install pointed at Poixe AI's `claude-opus-5-6` ($3.20 / $16 per million tokens at the 20% platform discount) can add the same Krea MCP server and drive the GPU.

## Krea vs Higgsfield GPU Harness

Krea is not first. Higgsfield shipped GPU Harness on **November 23, 2026** — a Claude/ChatGPT connector at `mcp.higgsfield.ai/mcp` that rents machines with the `/gpu` command. The two price differently:

| | Krea MCP | Higgsfield GPU Harness |
|---|---|---|
| Tiers | 8 (T4 → H100) | 6 (L40S → B300), up to 8 GPUs per machine |
| Entry price | $1.97/hour (T4 16 GiB) | 71 credits/hour ≈ $3.49 (L40S 48 GiB) |
| Top price | $9.19/hour (H100 80 GiB) | 197 credits/hour ≈ $9.69 (B300 288 GiB) |
| Billing | Per second, 1-minute minimum | Per second, no minimum |
| Idle behaviour | Auto-pauses; paused costs nothing | Stops after 10 minutes idle by default |
| Preinstalled | Blender, Unreal Engine 5.9, ArtCraft | Blender Studio, ArtCraft, Desktop (UE/Houdini/Nuke/Resolve), Compute |
| Entry point | `api.krea.ai/mcp` + presets | `mcp.higgsfield.ai/mcp` + 13 slash-command presets |

Krea wins on the cheap end (a 16 GiB T4 below $2/hour) and on small renders; Higgsfield wins on memory (288 GiB B300, multi-GPU machines) and has no minimum charge, which suits short jobs that finish in under a minute.

## The catch nobody mentions

The GPU is not the expensive part of this workflow. Every draft render the agent inspects is a vision call, and every iteration is a full tool round trip — the same twenty-round "look at the draft, fix the worst problem" loop Krea recommends in its own presets. A two-cent render can easily sit behind a fifty-cent conversation. The spend cap covers the GPU, not the tokens; if you run Claude Code on metered API pricing, that is where the bill lands.

Also read the licence line: Krea's Unreal Engine 5.9 is an independent fork, and exporting anything containing Unreal code or content is subject to Epic's EULA royalty terms. Blender, FFmpeg and PyTorch are unrestricted. If you only need a quick 3D model, Krea's existing `generate_3d` tool does not boot a GPU at all.

## Sources

- [Krea — Render 3D worlds with Claude Opus 5.6 (GPU page, prices and FAQ)](https://www.krea.ai/features/gpus) — read December 26, 2026
- [Krea docs — Model Context Protocol (MCP) server](https://www.krea.ai/docs/developers/mcp) — server URL, auth, Claude Code / Codex / Cursor setup, tool list
- [Higgsfield — GPU Harness: Cloud GPUs, Supported Apps and Pricing](https://higgsfield.ai/blog/higgsfield-gpu-harness) — published November 23, 2026, prices checked November 24, 2026
- [Server News Hub — Krea MCP Gives Claude and ChatGPT a Cloud GPU With Blender Installed](https://servernewshub.com/krea-mcp-cloud-gpu-blender-december-2026) — December 25, 2026 coverage of the December 24 launch
- [Poixe AI — Claude Opus 5.6 pricing and IDs](https://poixe.com/pricing)

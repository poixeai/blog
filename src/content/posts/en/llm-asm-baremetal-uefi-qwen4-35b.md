---
title: "llm.asm runs Qwen4-35B-A3B at 149 tok/s on one RTX 3090 with no Linux and no CUDA (December 2026)"
pubDatetime: 2026-12-26T00:10:00Z
modDatetime: 2026-12-26T00:10:00Z
description: "A GitHub project boots straight from UEFI into Ring 0 and runs a 35B MoE model on a single RTX 3090 — no Linux kernel, no CUDA, no NVIDIA driver. The measured numbers, the RAM you need to build the image, the licence that bans Anthropic, and the caveats."
tags: [local-llm, qwen, bare-metal, gpu, open-source]
draft: false
ogImage: "../../../assets/images/blog/llm-asm-baremetal-cover.png"
---

![llm.asm running Qwen4-35B-A3B in a 1280x800 UEFI framebuffer with the nvtop GPU HUD at 149.0 tok/s](../../../assets/images/blog/llm-asm-baremetal-cover.png)

*llm.asm's own capture of its Ring-0 UI: chat on the left, `nvtop`-style GPU HUD on the right, 22,398 of 24,576 MiB VRAM, 149.0 tok/s. Source: [github.com/alesha-pro/llm.asm](https://github.com/alesha-pro/llm.asm).*

Most local-model setups stack Python, PyTorch, a CUDA runtime and a kernel driver before the first token. **llm.asm** removes all of it: the project boots from UEFI straight into x86-64 Ring 0, brings up an RTX 3090 with its own page tables and firmware handshakes, and runs **Qwen4-35B-A3B** from a 1280×800 framebuffer with no Linux, no `nvidia.ko`, no CUDA and no `libc`.

The repo is `alesha-pro/llm.asm`, by Alexey Fateev. GitHub's API on **2026-12-26** reported **9,547 stars**, 1,414 forks and 74 open issues; the repository was created on 2026-11-25 and last pushed on 2026-12-25. XERJ wrote it up on 24 December, when it had 9,482 stars.

## What actually boots

- **Loader:** a pure NASM UEFI Ring-0 bootloader (`loader.asm`) that sets up private page tables, PCIe BAR0, VBIOS `FWSEC-FRTS`, SEC2, the R610 GSP-RM firmware, Ampere `GMMU v2`, and `0xC7C0` compute / `0xC7B5` DMA channels by hand.
- **Kernels:** **26,641** hand-assembled 128-bit SM86 SASS instruction slots, which the repo says audit at **0 scheduler violations** — DP4A quantised GEMV, HMMA/IMMA Tensor Core prefill, split-K attention, Gated DeltaNet recurrence and MoE routing.
- **Model:** `Qwen4-35B-A3B` at `UD-IQ4_XS` plus an **11 GiB PLE n-gram table** streamed through `EFI_BLOCK_IO_PROTOCOL`, an MTP head (`blk.40`) and a **65,536-token FP16 KV cache** — all inside **22,398 / 24,576 MiB** of VRAM.

## The numbers it reports

All figures are from the project's README (single RTX 3090, 24 GB); they are self-reported, not independently audited.

| Metric (Qwen4-35B-A3B, 64K FP16 KV) | Result |
|---|---|
| Short-context decode | 145–150 tok/s (README peak 153.5 tok/s) |
| HUD in the screenshot | 149.0 tok/s, PEAK 150.6 |
| Long-context decode at 12.2K ctx | 134.8 tok/s |
| Prompt prefill (`pp512`) | 3,093 tok/s |
| VRAM at 64K context | 22,398 / 24,576 MiB |

The repo also publishes a Linux static-ELF build of the same kernels for comparison: on `Qwen3.5-35B-A3B` `Q4_K_M` it claims **+46.3% decode and +9.8% prefill versus `llama.cpp` CUDA** (224.55 tok/s at `tg64`, 5,609.5 tok/s prefill). A smaller `Qwen3-0.6B` in `Q8_0` hits 711.3 tok/s bare-metal.

## What you need to boot it

- **GPU:** an RTX 3090 (24 GB, Ampere SM86). The repo carries porting notes for Ada `SM89`; newer architectures are not covered.
- **System RAM:** the Qwen4-35B-A3B image holds a **19.1 GiB GGUF** plus a **10.7 GiB PLE shard** in memory, so about **30.4 GiB (31,100 MiB)** is required — a 32 GB machine fits only if firmware leaves enough free, and 48 GB is the safe pick. The single-GGUF `Qwen3.5-35B-A3B` path needs ~20.5 GiB, so 32 GB is fine there.
- **Build host:** no `gcc`, `clang`, `libc` or CUDA toolkit.

## The parts that are more than a demo

Inside Ring 0 the project ships a **Tiny C compiler** that turns a Standard-C subset into bounds-checked bytecode in under a millisecond, a **32 KiB code / 32 KiB data sandbox** with a 500,000-step guard, and a 16-slot RAM filesystem with `app_write`, `app_read`, `app_list` and `app_run`. The model uses those tools to write and **hot-reload live apps** while it is still generating tokens; compile errors don't overwrite a running app.

The UI is a split pane running at about 22 Hz: chat on the left, the `nvtop` GPU HUD (F1), an app launcher (F2) or a running app (F3) on the right. `/effort off|low|high|xhigh` toggles visible reasoning without wiping the KV cache, and a pure-NASM TCP/IPv4 stack on the e1000 serves an **OpenAI-compatible HTTP/SSE API plus a web UI on port 8080**.

![The same llm.asm machine hot-reloading a 3D wireframe app in Ring 0 at 138.8 tok/s](../../../assets/images/blog/llm-asm-baremetal-2.png)

*The same setup at 138.8 tok/s: the model called `app_write("cube3d")` and the right pane hot-reloaded a compiled C app. Source: [github.com/alesha-pro/llm.asm](https://github.com/alesha-pro/llm.asm).*

## The catch list

- **Ring 0 with a network stack is a real risk.** There is no OS sandbox under this: an exposed web UI or API on `:8080` runs at the same privilege as the firmware-level loader. Treat it as a lab toy, not something to port-forward.
- **Ampere only, by hand.** Hand-written SASS doesn't carry over to the next GPU generation; every new architecture is another porting project.
- **All performance claims are the author's.** No third-party replication was published as of 2026-12-26.
- **Read the licence before you automate anything around it.** The LICENSE is **MITNC-1.0** — MIT plus a "No Claude" exclusion. Section 2 defines Anthropic PBC and its affiliates as "Excluded Parties" and reserves all rights against them, explicitly including Claude, Claude Code, ClaudeBot and "any automated system" operated by Anthropic, and forbids passing the work to them. GitHub's API reports `NOASSERTION` because it isn't an SPDX-standard licence. If a repo of yours is summarised by Claude Code in CI, this is the clause to read first.

## Electricity vs per-token

At 149 tok/s, one million output tokens takes about **1.86 hours** (6,711 seconds). The HUD reports a 350 W boost state, so that's roughly **0.65 kWh** — about **$0.07–0.10** at $0.10–0.15/kWh, not counting the card, cooling or your own time.

For comparison, Poixe AI's price feed on 2026-12-26 (official list price × the platform's 0.8 rate) for models of similar size:

| Model | Input $/1M | Output $/1M |
|---|---:|---:|
| `qwen3-30b-a3b` | 0.080 | 0.328 |
| `gpt-oss-120b` | 0.120 | 0.480 |
| `qwen3-235b-a22b` | 0.216 | 0.880 |
| `deepseek-v4-flash` | 0.239 | 0.955 |
| `gemini-3.8-flash` | 0.600 | 3.000 |

The point isn't that local is 3–5× cheaper per token; it's that one month of heavy API use won't buy the GPU. If you just need the tokens, [Poixe AI](https://poixe.com/pricing) returned **188 model ids** on 2026-12-26, lists about **106 free models** (its free page puts coverage at "57%+"), charges official list price at 0.8 (20% off) with a **$5 minimum top-up**, and takes OpenAI-compatible calls at `https://api.poixe.com/v1` (Anthropic Messages at `https://api.poixe.com`, no `/v1`). Build the bare-metal toy because it's genuinely fun; pay per token for work.

## Sources

- alesha-pro/llm.asm (README, performance tables, boot and build details): https://github.com/alesha-pro/llm.asm
- Repository metadata (9,547 stars, 1,414 forks, 74 open issues, created 2026-11-25, last push 2026-12-25), checked 2026-12-26: https://api.github.com/repos/alesha-pro/llm.asm
- llm.asm LICENSE — MITNC-1.0, Section 2 "No Claude Exclusion": https://github.com/alesha-pro/llm.asm/blob/main/LICENSE
- XERJ, "llm.asm: bare-metal UEFI Ring-0 AI OS" (2026-12-24): https://xerj.org/science/llm-asm-bare-metal-ai-os
- Poixe AI model list (`/v1/models`, 188 ids on 2026-12-26) and price feed (`backend.poixe.com/api/tool/price_v2`, 0.8 level): https://api.poixe.com/v1/models · https://poixe.com/pricing
- Poixe AI free tier page (57%+ free models): https://poixe.com/products/free

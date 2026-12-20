---
title: "Cline vs Zoo Code vs Kilo Code (2026): which VS Code coding agent to use with your own API key"
pubDatetime: 2026-12-20T03:20:00Z
modDatetime: 2026-12-20T03:20:00Z
description: "Cline, Zoo Code (the Roo Code successor) and Kilo Code all accept an OpenAI-compatible base URL. Compare platforms, licences, hosted credits, free tiers and custom-provider setup after Cline's Replit acquisition — plus how to run all three on one Poixe AI key."
tags: [cline, zoo-code, kilo-code, coding-agents, comparison, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/cline-vs-zoo-code-vs-kilo-code-cover.png"
---

![Kilo Code pricing page: Free & Open Source, Teams $15/user/month, Enterprise](../../../assets/images/blog/cline-vs-zoo-code-vs-kilo-code-cover.png)

*Kilo Code's pricing page (captured 2026-12-20): the extension is free and open source; platform, inference and cloud compute are billed separately.*

Three of the most-installed open-source coding agents for VS Code — **Cline**, **Zoo Code** and **Kilo Code** — share the same DNA: a VS Code panel, file and terminal access, MCP support, and a "bring your own model" mindset. All three can point at any OpenAI-compatible endpoint, which means one Poixe AI key (186 model IDs, official list × 0.8, $5 minimum) can drive any of them.

But 2026 changed the ownership and the paid services around them. Here is the current state, checked on 2026-12-20, and which one to pick.

## The short version

| | Cline | Zoo Code | Kilo Code |
|---|---|---|---|
| What it is | VS Code / JetBrains / CLI / Desktop agent | VS Code extension (continuation of Roo Code) | VS Code / JetBrains / CLI / Desktop agent |
| Licence | Apache-2.0 | Apache-2.0 | MIT |
| GitHub stars (2026-12-20) | ~72.3k | ~2.2k | ~28.3k |
| Hosted credits | Cline credits and ClinePass end **Jan 15, 2027** | None — you bring a provider | Kilo Gateway pay-as-you-go at provider rates; Kilo Pass with bonus credits |
| Free tier | App is free; pay your model provider | Free; pay your model provider | Platform free; "Auto Free" routes to free models via Kilo Gateway |
| Custom OpenAI-compatible | Yes (`OpenAI Compatible`) | Yes (`OpenAI Compatible`, native tool calling only) | Yes (`Custom provider`, three protocol options) |
| CLI | Yes | No (VS Code extension) | Yes (Kilo CLI 1.0) |
| Modes / orchestration | Plan & Act, subagents, Agent Teams | Architect / Code / Debug / Orchestrator + modes | Agent Manager, modes, Auto Model |

## Cline: the biggest ecosystem, now without its own billing

On **December 16, 2026** Replit acquired Cline. New Cline account sign-ups closed the same day; Cline credits and ClinePass keep working until **January 15, 2027**, then disappear from the provider lists; account data is deleted by February 12, 2027. The open-source product is unaffected: the VS Code extension, JetBrains plugin, CLI and desktop app are Apache-2.0 and run locally with any model provider.

So in 2026 "Cline" means the agent plus your own key. Its `OpenAI Compatible` provider takes three fields — Base URL, API key, Model ID — and Cline uses its own price fields for cost display, so fill in the relay's discounted rate (Poixe: 80% of official list) if you want the cost estimate to match the bill. Cline has the largest community and the most mature MCP/hooks/rules feature set; it is also the default recommendation in most tutorials, which is why so many people already have it installed.

## Zoo Code: what Roo Code became

Roo Code shut down on **May 15, 2026**; the repository is archived and read-only. The community fork **Zoo Code** continues the same extension with the same settings structure — API profiles, custom modes and modes like Architect, Code, Debug and Orchestrator all carry over. Migration is **Export** in Roo Code, then **Import Settings** in Zoo Code.

Since then Zoo has added its own features: **Semble** semantic code search, a **Destructive Command Guard** for longer autonomous runs, stronger Orchestrator delegation, and more providers (including its own Zoo Gateway, Moonshot, Kimi Code and others). The docs are candid that Zoo is token-hungry by design: "Zoo's approach is to trade tokens for quality."

Setup is identical to Roo: set API Provider to `OpenAI Compatible`, paste `https://api.poixe.com/v1` as the Base URL and your model ID. One constraint from the docs: this route uses **native tool calling exclusively**, no XML fallback, so the model must implement OpenAI-style function calling. Also fill in the Model Configuration fields (context window, max output, input/output prices) — a wrong context window is a classic cause of long-task failures.

![Zoo Code docs welcome page, Install button with 134.6k downloads](../../../assets/images/blog/cline-vs-zoo-code-vs-kilo-code-2.png)

*Zoo Code docs (captured 2026-12-20): the Install button shows 134.6k downloads; the docs describe it as Roo Code's continuation.*

## Kilo Code: the one that still runs a gateway

Kilo Code is the most commercially active of the three: MIT-licensed, ~28.3k GitHub stars, and a platform that spans VS Code, JetBrains, CLI and a desktop app that recently hit general availability. Its pricing separates three things: the **platform plan** (Free for individuals, Teams $15/user/month, Enterprise custom), **AI inference**, and **cloud compute**.

For inference you can pick: **Auto Free** (routes to free models through Kilo Gateway where available), **BYOK** (Anthropic, OpenAI, Google, Azure, Bedrock or any custom provider), local models via Ollama/LM Studio, **Kilo Gateway** (500+ models across 60+ providers, billed at exact provider rates with no markup), or **Kilo Pass** (monthly credit subscription with up to 50% bonus credits). That is more choice than the other two, and it is also the only one of the three that still offers a first-party hosted balance for individuals.

The custom provider dialog asks for a Provider ID, display name, Base URL, API key and models, and lets you choose the protocol: **OpenAI Compatible**, **OpenAI Responses** or **Anthropic Messages**. For Poixe, `OpenAI Compatible` plus `https://api.poixe.com/v1` is the right pair; the Anthropic route uses `https://api.poixe.com` without `/v1`. Kilo's CLI reads the same provider block from `~/.config/kilo/kilo.json`.

## Which should you install

- **Pick Cline** if you want the largest community, the most tutorials, and a mature feature set across VS Code, JetBrains, CLI and desktop. Just know that after January 15, 2027 your model billing is entirely your provider's.
- **Pick Zoo Code** if you are coming from Roo Code (migration is two clicks), like the Architect/Code/Orchestrator mode system, or want an extension that stays strictly a local VS Code tool with no hosted account.
- **Pick Kilo Code** if you want a CLI as well as an IDE, might use the hosted gateway or free-model routing at some point, or want one extension that supports Chat Completions, Responses and Anthropic Messages natively.

## Running all three on one Poixe key

The same three values work everywhere:

1. **Base URL:** `https://api.poixe.com/v1` (OpenAI-compatible route; for Anthropic Messages use `https://api.poixe.com`).
2. **API key:** a token from `poixe.com/token`.
3. **Model ID:** exact string from `GET https://api.poixe.com/v1/models`, e.g. `gpt-5.3-codex`, `claude-sonnet-5-5`, `gemini-3.8-flash`, `kimi-k3`, `deepseek-v4-flash`.

Poixe bills official list × 0.8 on a prepaid balance with a $5 minimum, and about 106 of the 186 models are free to call — enough to test which agent works best for you without spending anything. If a long agent task dies around the 120-second mark, move the Base URL to the bare-metal endpoint `https://api-eu-central-1-dc8.poixe.com/v1`, which has no CDN timeout.

## Sources

- [Cline docs — Cline is joining Replit](https://docs.cline.bot/joining-replit): timeline, credits end Jan 15 2027, open-source status (checked 2026-12-20)
- [Cline docs — OpenAI Compatible provider](https://docs.cline.bot/provider-config/openai-compatible): Base URL, API key, Model ID fields (checked 2026-12-20)
- [Kilo pricing](https://kilo.ai/pricing): Free / Teams $15 / Enterprise, Kilo Gateway, Kilo Pass, BYOK (checked 2026-12-20)
- [Kilo docs — OpenAI-compatible providers](https://kilo.ai/docs/ai-providers/openai-compatible): custom provider dialog and CLI config (checked 2026-12-20)
- [Zoo Code docs](https://docs.zoocode.dev/) and [Zoo Code README](https://github.com/Zoo-Code-Org/Zoo-Code): Roo Code continuation, Semble, Destructive Command Guard, providers (checked 2026-12-20)
- [Roo Code docs — Sunsetting Roo Code](https://docs.roocode.com/sunset): May 15, 2026 shutdown (checked 2026-12-20)
- GitHub API: [cline/cline](https://api.github.com/repos/cline/cline) 72,250 stars, Apache-2.0 · [Zoo-Code-Org/Zoo-Code](https://api.github.com/repos/Zoo-Code-Org/Zoo-Code) 2,197 stars, Apache-2.0 · [Kilo-Org/kilocode](https://api.github.com/repos/Kilo-Org/kilocode) 28,349 stars, MIT (checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) (186 IDs) · [pricing](https://poixe.com/pricing) (×0.8, $5 minimum) · [free models](https://poixe.com/products/free) (~106) (checked 2026-12-20)
- Related on this blog: [Cline with any OpenAI-compatible API](/blog/posts/en/cline-openai-compatible/), [Zoo Code API key setup](/blog/posts/en/roo-code-api-key-zoo-code-setup/), [Kilo Code API key](/blog/posts/en/kilo-code-api-key/), [Replit bought Cline](/blog/posts/en/replit-acquires-cline/)

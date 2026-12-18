---
title: "ChatGPT and Codex now share one usage allowance: what the Chat + Work merge changes (2026)"
pubDatetime: 2026-12-18T04:20:00Z
modDatetime: 2026-12-18T04:20:00Z
description: "OpenAI's December 2026 update folds Work's agentic tools into the main ChatGPT box and removes the Chat and Work tabs. ChatGPT and Codex now draw from one included allowance on Pro, eligible Business seats and shared-usage Plus — here is what counts, what stays free, and what it means for API users."
tags: [chatgpt, codex, openai, pricing]
draft: false
ogImage: "../../../assets/images/blog/chatgpt-codex-shared-usage-allowance-cover.jpg"
---

![The ChatGPT mobile app in dark mode](../../../assets/images/blog/chatgpt-codex-shared-usage-allowance-cover.jpg)

*The ChatGPT app, which no longer has separate Chat and Work tabs. Image: Digital Trends via Yahoo News, 2026-12-17.*

OpenAI quietly changed two things about ChatGPT in mid-December. The visible one: the separate **Chat** and **Work** tabs are gone, and Work's agentic tools — building a site, making slides, editing cloud files, driving the built-in browser — now live in the same chat box. The one that shows up on your bill: **ChatGPT and Codex now share a single included usage allowance**. The details come from OpenAI's help article "Bringing Chat and Work together in ChatGPT", updated 2026-12-18, and its December 15, 2026 release notes.

## What actually changed

| Area | How it works now |
|---|---|
| Interface | One conversation. Chat and Work tabs removed; Work's tools (slides, sites, cloud file edits, browser actions) unlock at medium reasoning or higher |
| Starting mode | No reasoning picker up front. Chats start on **Instant**; ChatGPT switches to higher reasoning automatically or suggests it |
| Availability | Pro and Business, beta in Enterprise workspaces, rolling out to Plus. **Codex remains a separate experience** in the ChatGPT desktop app |
| Auto-switching off | Settings → General → turn off **Higher Intelligence**. Chat and Work stay merged; ChatGPT can still suggest actions |
| Usage | ChatGPT and Codex share one included allowance on Pro, on Standard and Premium seats in eligible self-serve Business workspaces, and on Plus accounts with shared usage |

## The model slider, on Plus and Pro

Selecting **Default** in the model picker now opens a slider that mixes two models:

- **Plus**: GPT-6.2 Sol at Instant, Medium and High; GPT-6.3 Astra at Light and Medium.
- **Pro**: the same, plus GPT-6.3 Astra at **Pro** — the top level that Codex calls **Ultra**.
- Business options vary by workspace settings. `GPT-6.2 Sol Work` still exists under **Older models** if you need Fast or Ultrafast on Sol.

## What counts toward the shared allowance

The help article's list is specific:

| Activity | Draws on the shared allowance? |
|---|---|
| Text chats on Instant — including web search, questions about uploaded files, Python | No. Unlimited, subject to abuse safeguards |
| Higher reasoning or advanced models | Yes |
| Voice | Yes |
| Image generation | Yes |
| Deep research reports | Yes — can draw on it even when started on Instant |
| Tasks your dot runs | Not yet, unless the dot starts a task in ChatGPT or Codex |
| Codex activity | Yes |

Usage is measured in tokens. Resets differ by plan: **Plus and Business Standard** have a five-hour limit *and* a weekly limit — you need room in both — while **Pro and Business Premium** have only the weekly limit. Check **Settings → Usage** for the remaining percentage and reset times; the percentage does not map to a fixed number of images or messages.

## When you hit the limit

You can keep chatting on Instant. To use higher reasoning, advanced models like GPT-6.3 Astra, or Codex again, you either wait for the reset, or — on Plus or Pro — upgrade or buy personal credits where the feature is eligible. On Business, ask a workspace owner to check spending limits and the workspace credit balance. Purchased-credit history lives in the Codex desktop app under Settings → Usage & billing → Analytics.

## What this means if you also write code

The API is untouched. API keys are still billed per token on a separate balance, as OpenAI's own docs and our [Codex API key vs subscription breakdown](/blog/posts/en/codex-api-key-vs-subscription/) lay out. What changed is the **subscription** path: if you run Codex on a ChatGPT login, a heavy coding day now eats from the same pool as image generation, Voice and deep research — and Codex stays a separate app while everything else merges.

Three practical moves:

- **Watch Settings → Usage before blaming Codex.** A long agent session with Astra at high reasoning is the single most expensive thing in that pool.
- **Keep Instant for chat.** Instant text is still unlimited; forcing higher reasoning on every question is what burns the allowance.
- **Move heavy coding to an API key if you want a separate meter.** On [Poixe AI](/blog/posts/en/chatgpt-api-key-how-to-get/), the same GPT-6 family is billed at 8.0 折 (20% off list) against a prepaid balance with a $5 minimum top-up — no shared pool with Voice or images.

## Sources

- Bringing Chat and Work together in ChatGPT: https://help.openai.com/en/articles/20001733-bringing-chat-and-work-together-in-chatgpt
- ChatGPT rate card for Plus, Pro and Business: https://help.openai.com/en/articles/12642688-using-credits-for-flexible-usage-in-chatgpt-personal-plans
- OpenAI release notes, December 15, 2026: https://openai.com/products/release-notes
- Codex pricing and plan allowances: https://learn.chatgpt.com/docs/pricing
- Digital Trends/Yahoo report, December 17, 2026: https://tech.yahoo.com/ai/chatgpt/articles/chatgpt-combining-chat-won-t-192921730.html
- Poixe AI pricing and model list: https://poixe.com/pricing · https://api.poixe.com/v1/models (2026-12-18)

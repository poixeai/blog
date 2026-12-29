---
title: "qwen-plus and qwen-max stop new purchases today and go offline March 1, 2027 — the official replacement list"
pubDatetime: 2026-12-29T19:12:00Z
modDatetime: 2026-12-29T19:12:00Z
description: "Alibaba Cloud Model Studio stops new purchases of qwen-plus, qwen-max, qwen-flash and qwen-long on December 30, 2026, and shuts them down on March 1, 2027 at 10:00 UTC+8. The official replacement table (qwen-plus to qwen3.7-plus, qwen-max to qwen4-max, qwen-flash to qwen3.8-flash), which IDs are affected, Poixe prices for each, and the three traps in migrating."
tags: [qwen, model-deprecation, migration, llm-api]
draft: false
ogImage: "../../../assets/images/blog/qwen-plus-qwen-max-retirement-2027-cover.png"
---

![Alibaba Cloud notice 118917: legacy Model Studio models go offline March 1, 2027, with a replacement table](../../../assets/images/blog/qwen-plus-qwen-max-retirement-2027-cover.png)

*Alibaba Cloud notice 118917, published 2026-11-30 18:02 and read on 2026-12-30: impact time 2027-03-01 10:00 (UTC+8), with the old model list and recommended replacements below.*

If your code says `model: "qwen-plus"` or `model: "qwen-max"`, today is the day the door closes on new purchases. Alibaba Cloud's Model Studio notice (编号 118917, published 2026-11-30) puts **169 model IDs offline in all regions on March 1, 2027 at 10:00 UTC+8**, and per the platform's deprecation policy the **End of Marketing date is December 30, 2026** — 30 days after the announcement. Existing pay-as-you-go customers keep calling until the shutdown date; new customers can no longer activate billing for these models.

That list includes the four names most Chinese and many English tutorials still use: **`qwen-max`, `qwen-plus`, `qwen-flash`, `qwen-long`**, plus every dated snapshot of them (`qwen-plus-latest`, `qwen-plus-2025-12-01`, …), `qwen3.5-flash`, `qwen3.5-27b`, `qwen3.5-35b-a3b`, `qwen3.5-122b-a10b`, `qwen3-coder-flash`, `qwen3-vl-plus`, `qwen3-tts-flash`, `text-embedding-v1` / `v2`, and a long tail of `wanx` image/video models, `sambert` voices, `glm-5`, `kimi-k2.5`, `MiniMax-M2.5`, `llama-4`.

## The dates, in order

| Milestone | Date (UTC+8) | What it means |
|---|---|---|
| Announcement (启动下线) | 2026-11-30 | New users blocked, QPM/TPM may be lowered in steps |
| End of Marketing (停止新购) | **2026-12-30** | No new purchases or activations for these IDs |
| End of Service (停止服务) | **2027-03-01 10:00** | Calls fail; console pages and docs come down |

Two details from the policy page that people miss:

- **Snapshots retire on the same day.** Pinning `qwen-plus-2025-07-14` does not buy you time; it is in the same batch.
- **Coding Plan / Token Plan subscribers are affected too.** The notice explicitly says models in those plans go offline on the same schedule, so an IDE subscription that routes to `qwen-plus` needs the same migration. Prepaid resource packs can be refunded via a support ticket.

There is a separate, earlier batch: `qwen3.5-plus`, `qwen3.5-plus-2026-02-15`, `qwen3.5-plus-2026-04-20` and `qwen3.5-397b-a17b` stopped new purchases on 2026-11-18 and go offline **2027-01-19 10:00**. If you moved from `qwen-plus` to `qwen3.5-plus` earlier this year, you are migrating twice.

## The official replacement table

The notice does name a recommended replacement for most rows (169 rows in the "all regions" section, 2 more in the US-East deployment section). The ones that matter for text, code and embeddings:

| Retiring model | Official replacement |
|---|---|
| `qwen-max`, `qwen-long` | `qwen4-max` |
| `qwen-plus`, `qwen-plus-latest`, all `qwen-plus-*` snapshots | `qwen3.7-plus` |
| `qwen-flash`, `qwen-flash-2025-07-28` | `qwen3.8-flash` |
| `qwen3.5-flash`, `qwen3.5-122b-a10b` | `qwen3.8-flash` |
| `qwen3-coder-flash` | `qwen3.8-flash` |
| `qwen3-vl-plus` | `qwen3.8-flash` |
| `qwen3.5-35b-a3b` | `qwen4-35b-a3b` |
| `qwen3.5-27b` | `qwen3.8-27b` |
| `text-embedding-v1`, `text-embedding-v2` | `qwen3.7-text-embedding` |
| `qwen3-tts-flash`, `qwen-tts-flash` | `qwen-audio-3.1-tts-flash` |
| `glm-5` | `glm-5.4` |
| `kimi-k2.5`, `MiniMax-M2.5` | `kimi-k3.1-pro` |

The embedding one is the annoying one: swapping `text-embedding-v1` for `qwen3.7-text-embedding` changes the vector space, so an existing index cannot just be re-pointed — the collection has to be re-embedded.

![Replacement table rows: qwen-max to qwen4-max, qwen-plus and its snapshots to qwen3.7-plus, qwen-flash to qwen3.8-flash](../../../assets/images/blog/qwen-plus-qwen-max-retirement-2027-2.png)

*The replacement table on notice 118917, rows 30–51, captured 2026-12-30: `qwen-max` → `qwen4-max`, `qwen-plus` and its snapshots → `qwen3.7-plus`, `qwen-flash` → `qwen3.8-flash`.*

## What these models cost on Poixe right now

On a relay, the question is not only "which ID" but "what does the switch cost". Snapshot of Poixe's price list (from `backend.poixe.com/api/tool/price_v2`, read 2026-12-30) for the Qwen IDs on the retirement list — prices are the pre-discount list rate, and Poixe bills 8.0 折 (20% off):

| Model ID | List in / out (USD per 1M) | Poixe 8.0 折 in / out | Status on 2027-03-01 |
|---|---|---|---|
| `qwen-max` | 0.33 / 1.32 | 0.264 / 1.056 | offline |
| `qwen-plus` | 0.11 / 0.27 | 0.088 / 0.216 | offline |
| `qwen-long` | 0.068 / 0.27 | 0.0544 / 0.216 | offline |
| `qwen-turbo` | 0.04 / 0.08 | 0.032 / 0.064 | already retired 2026-10-10 |

`price_v2` shows `qwen-max` and `qwen-plus` priced under the `qwen/aliyun` channel, matching Alibaba's list exactly. Note `qwen-turbo` is not in the March batch at all — Alibaba already took it down on 2026-10-10, and `qwen-turbo-latest` went on 2026-05-13 — yet Poixe still lists and prices both on December 30. `qwen3.7-plus`, `qwen3.8-flash`, `qwen4-max` and `qwen4-35b-a3b` are **not** in Poixe's `GET /v1/models` (188 IDs on 2026-12-30), so the official replacements are not available through the relay today. What is in the catalog and not retiring:

| In-catalog alternative | Poixe 8.0 折 in / out |
|---|---|
| `qwen3-235b-a22b-instruct-2507` | 0.216 / 0.88 |
| `qwen3-32b` | 0.216 / 0.88 |
| `qwen3-coder-480b-a35b-instruct` | 0.656 / 2.624 |
| `deepseek-v4-flash` | 0.2388 / 0.9552 |

Base URL is `https://api.poixe.com/v1` for OpenAI-compatible chat completions, and `https://api.poixe.com` (no `/v1`) for Anthropic Messages. Minimum top-up is $5.

## Three traps before you switch

1. **Relay catalogs drift from the vendor's calendar.** Poixe's `/v1/models` on 2026-12-30 still lists `qwen-turbo`, `qwen-turbo-latest`, `qwen-max-latest` and `qwen-max-2025-01-25`. On Alibaba's side, `qwen-turbo` went offline on **2026-10-10** and the other three on **2026-05-13** — dates straight from the same deprecation table. So "the vendor retired it" and "the relay stopped routing it" are two different events: do not assume a March 1 cutoff means the ID vanishes from your aggregator, and do not assume it keeps working either. Test before you rely on it.
2. **A dated snapshot is not a hedge.** Every `qwen-plus-*` snapshot is on the same 2027-03-01 line. The only real hedge is a second model in a different family.
3. **QPM/TPM throttling starts at announcement, not at shutdown.** The policy says default rate limits can be lowered gradually between November 30 and the shutdown, and accounts with raised quotas are first cut back to default. Slowdowns now are a signal, not a bug.

## Migration checklist

- Grep for `qwen-max`, `qwen-plus`, `qwen-flash`, `qwen-long`, `qwen3.5-`, `qwen3-coder-flash`, `qwen3-vl-plus`, `text-embedding-v1/2`, `glm-5`, `kimi-k2.5`, `MiniMax-M2.5` across config, `.env`, SDK clients and IDE settings.
- Swap the model ID first on a staging key, then run your own prompts — the official replacements are different model generations, not renames.
- Keep a fallback model in the same client config; if you are on a relay, put both IDs behind your own routing rather than editing code.
- For embedding migrations, plan a full re-index instead of a config change.
- Re-check `GET /v1/models` the week before March 1 — catalogs move weekly.

## Sources

- [Alibaba Cloud notice 118917: 部分历史老旧模型下线通知](https://www.aliyun.com/notice/118917) (published 2026-11-30 18:02, impact 2027-03-01 10:00, replacement table)
- [Alibaba Cloud Model Studio: 模型下线机制说明](https://help.aliyun.com/zh/model-studio/model-depreciation) (EoM = announcement + 30 days; EoS = +3 months; 2027-01-19 batch; 2026-05-13 retirements)
- [Poixe AI pricing](https://poixe.com/pricing) and `backend.poixe.com/api/tool/price_v2` snapshot, 2026-12-30
- [`api.poixe.com/v1/models`](https://docs.poixe.com/) snapshot, 2026-12-30 (188 IDs)

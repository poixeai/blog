---
title: "Tencent WorkBuddy makes DeepSeek-V4.1-Flash and GLM-5.3-Flash free until January 14: the free window, the API prices, and how to point WorkBuddy at your own key (December 2026)"
pubDatetime: 2026-12-31T09:30:00Z
modDatetime: 2026-12-31T09:30:00Z
description: "Tencent's WorkBuddy made DeepSeek-V4.1-Flash and GLM-5.3-Flash free to Jan 14, 2027 and Hy4.1 flash free to Jan 31. Official API prices, Poixe's 8折 rates, and the custom-model fields that route WorkBuddy through api.poixe.com."
tags: [workbuddy, tencent, api-pricing, free-models, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/workbuddy-free-models-custom-api-cover.png"
---

![WorkBuddy homepage, workbuddy.cn, December 31 2026](../../../assets/images/blog/workbuddy-free-models-custom-api-cover.png)

*Screenshot: workbuddy.cn homepage, 2026-12-31 — "腾讯出品的全场景 AI 办公工作台".*

Tencent's desktop agent WorkBuddy announced on **December 31, 2026** that two more models are in its free window: **DeepSeek-V4.1-Flash and GLM-5.3-Flash are free until January 14, 2027**, joining **Hy4.1 flash**, which stays free until **January 31**. IT之家 reported the announcement at 11:40 CDT on December 31; WorkBuddy's official docs list all three among its built-in models.

The announcement is short on numbers, and that is the part worth being careful about. WorkBuddy's personal and enterprise-flagship tiers are open now, the enterprise-exclusive tier comes "later", and between Dec 31 and Jan 14 the platform grants a **daily free quota**, with subscribers getting a higher one. No token count is published. In the client's model picker the three entries are simply tagged 限时免费.

## What is free, and what the same model costs over an API

The free window applies inside WorkBuddy. If you want to call the same models from your own code, here is the official rate card next to Poixe's list price (8折 on the list price, checked 2026-12-31 17:00 CST).

| Model | Free in WorkBuddy until | Official API price per 1M | Poixe model ID + 8折 price per 1M |
|---|---|---|---|
| DeepSeek-V4.1-Flash | Jan 14, 2027 | $0.30 in / $1.20 out peak; $0.15 / $0.60 off-peak; cache hit $0.006 / $0.003 | `deepseek-flash` — $0.2388 / $0.9552 peak, $0.1194 / $0.4776 off-peak |
| GLM-5.3-Flash | Jan 14, 2027 | ¥0.8 in / ¥2.8 out; cache hit ¥0.23 | not listed in Poixe `/v1/models` (188 IDs on Dec 31) |
| Hy4.1 flash | Jan 31, 2027 | Tencent Cloud TokenHub (separate API key) | not listed in Poixe `/v1/models` |

The DeepSeek numbers come from DeepSeek's own **Models & Pricing** page (read December 31). The model name on the API is `deepseek-flash`, and that ID is now served by **DeepSeek-V4.1-Flash-1214**: 1M context, up to 384K output, vision input, JSON output, tool calls, both the Responses API and the Anthropic-format endpoint, concurrency limit 2,500. The legacy name `deepseek-v4-flash` is still accepted and billed at the Flash price.

The GLM numbers come from Zhipu's **API 定价** page: `GLM-5.3-Flash` is ¥0.8 input and ¥2.8 output per million tokens, ¥0.23 cache hit, cache storage listed as free for a limited time, 1M context, with image, video, file and text input.

## The free quota is WorkBuddy's quota, not your API key's

This is where people get burned. WorkBuddy's own documentation says custom-model usage is billed by the third party: "自定义模型产生的全部费用（Token、订阅等）由您向第三方支付". Putting your own key into WorkBuddy does **not** make you eligible for the 限免 promotion — it just means WorkBuddy forwards your prompts to whoever you configured. The promotion covers the built-in entries in the client.

It is also not an API promotion. Neither DeepSeek nor Zhipu announced a price cut here; the free tier exists only inside WorkBuddy's grant. Once the window closes on January 14, the built-in entries go back to normal billing.

## Pointing WorkBuddy at your own API

WorkBuddy supports custom models through the UI, and the flow is the same shape as CodeBuddy's. From the docs:

1. **设置 → 模型 → 自定义模型 → 添加模型**.
2. Provider: **自定义 / Custom**. Fill **接口地址**, **API Key**, **模型名称**.
3. For a Poixe model, the endpoint is `https://api.poixe.com/v1/chat/completions` (Poixe is OpenAI-compatible; the Anthropic-format base is `https://api.poixe.com`, without `/v1`), the model name is the exact ID from `/v1/models` such as `deepseek-flash`, and the key is your Poixe token.
4. Tick the capability flags that actually apply (工具调用 / 图片输入 / 推理模式). For `deepseek-flash`, tool calls and image input are both supported per DeepSeek's table.
5. If your endpoint is a gateway with a non-standard path, turn on **自定义协议** in advanced settings: it skips path validation and auto-completion and posts to exactly the URL you typed.

Two failure modes worth knowing: an entry with no URL or no key shows greyed out and returns error code **4100** if you somehow send it anyway; and the config, including the key, is stored only locally in `workbuddy/models.json`. Models previously added to `~/.codebuddy/models.json` still appear in the UI after upgrading.

I sent one request through the same endpoint WorkBuddy will use, at 17:04 CST: `POST https://api.poixe.com/v1/chat/completions` with `model: deepseek-flash` returned **HTTP 200**, the response's `model` field was `deepseek-flash`, and the usage block showed `prompt_tokens: 33`, `completion_tokens: 8`. That confirms the path and model ID, not the whole WorkBuddy flow — I did not drive the desktop client.

![WorkBuddy docs, 模型配置 page: custom models are configured in the UI and stored locally](../../../assets/images/blog/workbuddy-free-models-custom-api-2.png)

*Screenshot: workbuddy.cn docs, 模型配置 — custom model config lives in `workbuddy/models.json`.*

## Where the "free" math breaks

- **Peak and off-peak are 2x apart.** DeepSeek's peak hours are 01:00–04:00 and 06:00–10:00 UTC, Monday to Friday — 09:00–12:00 and 14:00–18:00 Beijing time. Off-peak is half price. Most office work happens in the expensive window.
- **The relay's feed is a hair under list.** Poixe's price feed lists `deepseek-flash` at $0.2985 input / $0.005970 cache / $1.1940 output before the 0.8 multiplier, which is 99.5% of DeepSeek's $0.30 / $0.006 / $1.20. Budget from the 8折 column, but don't expect the pre-discount number to match the vendor page to the cent.
- **Zhipu's price page disagrees with its own FAQ.** The pricing table on docs.bigmodel.cn now shows only standard rates (¥0.8 / ¥2.8), while the FAQ on open.bigmodel.cn still mentions a 限时五折 (¥0.4 / ¥1.4). Treat the billing statement as truth; a third-party price tracker noted the card stopped showing the discount on December 6.
- **Model retirement auto-switching does not touch your custom models.** WorkBuddy docs say a retired built-in model switches to a same-family successor automatically; added custom models are not replaced with a default. If you pin an old ID you own the outage.
- **No published daily number.** "每日赠送免费额度" has no token figure in the announcement, so a heavy agent loop can still run out mid-task and there is no way to predict when.

## Sources

- IT之家, 「腾讯 WorkBuddy 推出 DeepSeek-V4.1-Flash、GLM-5.3-Flash 大模型限免活动」, 2026-12-31 11:40 — https://m.ithome.com/html/1050193.htm
- WorkBuddy 官网 — https://www.workbuddy.cn/
- WorkBuddy 文档「模型配置」 — https://www.workbuddy.cn/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Model
- DeepSeek API Docs, Models & Pricing (2026-12-31) — https://api-docs.deepseek.com/quick_start/pricing/
- 智谱 AI 开放文档, API 定价 (2026-12-31) — https://docs.bigmodel.cn/cn/guide/start/pricing
- 智谱 BigModel 定价页 (GLM-5.3-Flash FAQ) — https://open.bigmodel.cn/pricing?model=glm-5.3-flash
- Poixe `/v1/models`（188 IDs）与价格源 `backend.poixe.com/api/tool/price_v2`，2026-12-31 17:00 CST 抓取 — https://poixe.com/pricing
- Poixe 三协议接入文档 — https://docs.poixe.com/

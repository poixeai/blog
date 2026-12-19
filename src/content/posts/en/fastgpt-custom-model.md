---
title: "FastGPT API key setup: add Poixe AI as a custom OpenAI-compatible channel (2026)"
pubDatetime: 2026-12-19T11:20:00Z
modDatetime: 2026-12-19T11:20:00Z
description: "Wire Poixe AI into FastGPT: add a channel under 管理员 > 系统模型, set the proxy address to https://api.poixe.com/v1, register custom model IDs, test the channel, and fix 401/404 plus the embedding gap."
tags: [fastgpt, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/fastgpt-custom-model-cover.png"
---

![The labring/FastGPT repository on GitHub, captured 2026-12-19](../../../assets/images/blog/fastgpt-custom-model-cover.png)

*The FastGPT repository on GitHub: 30.2k stars as of 2026-12-19.*

FastGPT is an open-source knowledge-base and visual workflow platform (labring/FastGPT, around 30.2k GitHub stars, commits daily). A self-hosted install never talks to a model vendor directly: every request goes through its own gateway, **AI Proxy**, which holds the channels, keys, load balancing and call logs. That is why the official docs already ship step-by-step examples for OpenAI-compatible aggregators such as TokenDance, SiliconCloud and MiniMax.

Poixe AI fits the same pattern. One key covers Claude, GPT, Gemini, DeepSeek, Qwen and Kimi at 80% of official list price, so the whole model list lives behind a single channel. Here is how to set it up properly.

## What you need

| Item | Value |
|---|---|
| FastGPT | Self-hosted (管理员 account), or commercial/cloud edition |
| API key | From the Poixe AI dashboard |
| 代理地址 (base URL) | `https://api.poixe.com/v1` |
| Model IDs | Copy from `https://api.poixe.com/v1/models` |
| Poixe terms (2026-12-19) | 186 models, ~106 free, official price × 0.8, $5 minimum top-up |

## Where the model settings live

In a self-hosted install, log in as the root admin and open **管理员 → 系统资源 → 系统模型** (community edition: **管理员 → 系统模型**). There are five tabs: 模型配置 (model definitions), 模型渠道 (channels), 调用日志 (call logs), 监控 and 模型探测 (health probes).

One rule trips people up: **a channel can only select models that already exist in 模型配置**. The built-in list only covers mainstream IDs, so if the model you want isn't there, add it first or use 新增模型 from inside the channel form.

On the commercial and cloud editions the same model management is under **账号 → 模型提供商**. Team-level model tabs appear only when `feConfigs.enable_team_model` is enabled, and the 管理员 entry does not exist on the cloud service.

## Step 1: create the channel

Go to **模型渠道 → 新增渠道** and fill in the form:

| Field | Value for Poixe AI |
|---|---|
| 渠道名 | `Poixe AI` (label only) |
| 协议类型 | **OpenAI** — most aggregators speak the OpenAI protocol |
| 模型 | The models you registered in 模型配置 |
| 模型映射 | Optional JSON, e.g. `{"fastgpt-fast": "deepseek-v4-flash"}`: the key is what FastGPT requests, the value is the model name sent upstream |
| 代理地址 | `https://api.poixe.com/v1` — a base URL, not the full `/chat/completions` endpoint |
| API 密钥 | Your Poixe AI key |

![FastGPT's channel configuration dialog from the official docs](../../../assets/images/blog/fastgpt-custom-model-2.webp)

*FastGPT's channel dialog (shown with an Alibaba Bailian channel in the docs). 代理地址 takes a base URL — the docs explicitly warn to check whether `/v1` is needed.*

The docs say it plainly: 代理地址 is **BaseUrl, 不要填完整的模型请求地址**. Paste `https://api.poixe.com/v1/chat/completions` here and every call becomes a 404. The same base URL works for every OpenAI-format model on Poixe; Claude is also reachable this way because Poixe exposes Claude through the Chat Completions protocol as well.

## Step 2: register the custom model IDs

If a model is missing, open **模型配置 → 新增模型**, choose the model type and fill in the provider, the 调用标识 (`model`, the string FastGPT sends), a display name, the price and the capability flags. The docs' JSON schema is the clearest list of what matters:

- `pricing.tiers[]`: `inputPrice` / `outputPrice` per million tokens (optional `cacheReadPrice`, `cacheCreationPrice`)
- `config.maxContext`, `maxResponse`, `quoteMaxToken`
- `config.vision`, `reasoning`, `toolChoice`, `functionCall`

FastGPT warns against duplicating an existing system model ID. If you use the 配置文件 JSON editor, note that confirming **replaces the whole system model list**, so keep every model you still need in the array.

## Step 3: test, enable, and watch

Each channel row has a 模型测试 button that runs a batch test across its models and reports per-model results with latency. After a pass, enable the model and run the per-type tests. Every request then shows up in **调用日志** with input/output tokens, duration, upstream URL and error text — kept for one hour by default (`LOG_DETAIL_STORAGE_HOURS` on the AI Proxy container).

Two extras worth knowing:

- **渠道优先级 1–100**: higher wins when several channels serve the same model, which is a simple failover lever.
- **模型探测**: optional periodic health checks (5–60 minute interval, 3 retries per round), a 48-hour uptime chart, and a webhook for `model_status_error` / `model_status_recovered`.
- Old OneAPI installs can import channels via `POST {{host}}/api/channels/import/oneapi` with a MySQL DSN.

## The catch: FastGPT still needs an embedding model

The docs state the minimum: **at least one language model and one index (embedding) model**, and only one speech-recognition model takes effect.

On 2026-12-19, Poixe's `/v1/models` listed 186 IDs — chat, reasoning, vision and image-output models. There were no `embedding`, `rerank` or speech IDs. So the clean split is: run your LLM channels on Poixe, and configure the embedding model separately (OpenAI, SiliconCloud, or a local Ollama embedding model, all covered by FastGPT's own examples). Swapping the embedding model on an existing knowledge base triggers a re-index, and a dimension mismatch is a documented failure ("向量维度不匹配").

## Cost reference

Poixe bills at 80% of official list price with a $5 minimum top-up. Per million tokens (input / output), checked 2026-12-19:

| Model | Official list | Poixe (×0.8) |
|---|---|---|
| `deepseek-v4-flash` | free tier | free tier |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.5-flash` | $1.50 / $9.00 | $1.20 / $7.20 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |

## Troubleshooting

| Symptom | Likely cause |
|---|---|
| 401 / channel auth failure | Key pasted wrong, or another platform's key in the Poixe URL |
| 404 | 代理地址 includes `/chat/completions`, or `/v1` is doubled |
| Empty response / 模型报错 | Model rejects a parameter (temperature range, max_tokens, tools); re-test with a bare `messages` request via curl and read 调用日志 |
| 向量检索得分大于 1 / dimension mismatch | Embedding model changed after the index was built |
| 上游负载已饱和 | Retry, or raise 渠道优先级 on a second channel |

## Sources

- FastGPT docs, 模型配置说明: https://doc.fastgpt.cn/self-host/config/model/intro
- FastGPT docs, TokenDance (OpenAI-compatible gateway) example: https://doc.fastgpt.cn/self-host/config/model/tokenDance
- FastGPT docs, 模型问题排查: https://doc.fastgpt.cn/self-host/troubleshooting/model-errors
- FastGPT docs, 模型提供商 (cloud/commercial): https://doc.fastgpt.cn/guide/workspace/models
- FastGPT repository: https://github.com/labring/FastGPT
- Poixe AI models: https://api.poixe.com/v1/models · pricing: https://poixe.com/pricing

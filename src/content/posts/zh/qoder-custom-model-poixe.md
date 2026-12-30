---
title: "Qoder 自定义模型怎么接 Poixe 中转：OpenAI / Anthropic 兼容接口、免费版 BYOK 与模型价格（2026-12）"
pubDatetime: 2026-12-30T20:20:00Z
modDatetime: 2026-12-30T20:20:00Z
description: "Qoder 的「自定义模型」支持 OpenAI Compatible（Chat Completions / Responses）和 Anthropic Compatible 两种接口，免费版就带 BYOK。本文给出接 Poixe AI 时要填的 Base URL、Claude/GPT/Gemini/DeepSeek/Kimi/Qwen 的模型 ID 与 8 折价、CLI 的 /model 向导步骤，以及官方文档里埋着的五个限制。"
tags: [qoder, api-gateway, custom-model, api-key, coding-agent]
draft: false
ogImage: "../../../assets/images/blog/qoder-custom-model-poixe-cover.png"
---

![Qoder 定价页，2026-12-31 截图：免费版卡片明确列出 Bring Your Own API Key (BYOK)](../../../assets/images/blog/qoder-custom-model-poixe-cover.png)

*Qoder 定价页，截图于 2026-12-31：Free（$0）卡片上写着「Bring Your Own API Key (BYOK)」——自定义接口不是付费功能。来源：qoder.com/pricing。*

**Qoder** 是阿里的编码 Agent 产品线（桌面 IDE、CLI、JetBrains 插件等）。它内置了一批预置供应商（阿里云百炼、DeepSeek、Z.ai、Kimi、MiniMax、小米 MiMo、OpenAI、Google、OpenRouter），另外开放了两种**自定义**供应商：**OpenAI Compatible** 和 **Anthropic Compatible**。这正好是 Poixe AI 这类中转提供的接口，所以一个 key 就能在 Qoder 里用上 Claude、GPT、Gemini、DeepSeek、Kimi、Qwen。

值得折腾的理由有两点：Qoder 的预置列表里**没有 Anthropic**，Claude 只能走 Anthropic Compatible 自定义入口；BYOK 的模型费用由供应商（也就是你的中转账户）结算，不消耗 Qoder Credits。下面是配置清单，依据是 2026 年 12 月 31 日核对过的 Qoder 官方文档。

## Qoder 允许什么，每个字段填什么

Qoder 的自定义模型文档（docs.qoder.com/qoder/custom-models）给了两种自定义供应商；选 OpenAI Compatible 后还要再选 **Chat Completions API** 或 **Responses API**。Base URL 只有一个输入框，所以协议必须和你粘贴的地址对得上。

| Qoder 选项 | 协议 | Poixe AI Base URL | 适合 |
| :--- | :--- | :--- | :--- |
| OpenAI Compatible → **Chat Completions API** | `/v1/chat/completions` | `https://api.poixe.com/v1` | GPT、Gemini、DeepSeek、Kimi、Qwen、Grok——优先用这个 |
| OpenAI Compatible → Responses API | `/v1/responses` | `https://api.poixe.com/v1` | 仅限 Poixe Responses 白名单里的模型（见下方坑） |
| Anthropic Compatible | `/v1/messages` | `https://api.poixe.com` | Claude（Sonnet 5.6、Opus 5.6、Haiku 5.5） |

Poixe 文档写的 Anthropic 端点是 `POST https://api.poixe.com/v1/messages`；客户端如果自己往 base 后面拼 `/v1/messages`，base 就填 `https://api.poixe.com`。Qoder 文档只说「填写模型服务商提供的准确 Base URL」，示例格式是 `https://api.example.com/v1`。如果 Anthropic 那条在 **Validate** 时返回 404，把 Base URL 改成 `https://api.poixe.com/v1` 再验一次；Qoder 保存前会逐个校验模型 ID，报错会告诉你错在地址还是 ID。

![Qoder 文档 Custom models 页面，2026-12-31 截图：预置供应商列表与两种自定义供应商 OpenAI Compatible、Anthropic Compatible](../../../assets/images/blog/qoder-custom-model-poixe-2.png)

*Qoder 的 Custom models 文档，截图于 2026-12-31：预置列表里没有 Anthropic，Claude 必须走 Anthropic Compatible。来源：docs.qoder.com。*

## 桌面端：七步

1. 打开 Qoder **Settings → Models**，点 **Add model**。
2. 选供应商——在 **Custom** 分组下选 **OpenAI Compatible**（再选 Chat Completions API）或 **Anthropic Compatible**。
3. 填上表的 Base URL 和 Poixe API Key（不要手加 `Bearer` 前缀，也别带空格）。
4. 至少填一个 **Model ID**；同一接口要多个模型就点 **Add Model ID**（例如 `gpt-6.1-terra` 和 `gpt-6-luna`）。
5. 填能力字段：**Display name**、**Context window**（勾选支持的上下文长度并选默认值）、模型支持图片就开 **Vision**、支持推理就开 **Thinking** 并勾选 reasoning effort 档位、以及 **Maximum output tokens**。
6. 点 **Validate and add model**。Qoder 会逐个校验 ID：报模型相关的错就查 ID 和账号权限；报接口配置的错就查 Base URL、Key 和协议。
7. 在聊天模型选择器里选中它。生成会话标题这类辅助请求也会用你选中的这个模型。

## CLI：在 `/model` 里走向导

Qoder CLI 走的是同一套 BYOK。Qoder 论坛公告：从 **v1.1.50**（2026-09-12）起，自定义模型对所有个人版用户开放，**免费和付费都可以**，Global 和 CN 版本都支持。CLI 文档（docs.qoder.com/cli/custom-models）的步骤：

1. 输入 `/model`，用 Tab 或左右方向键切到 **Custom** 标签页。
2. 选 `Add custom model...` 回车。
3. 向导会依次问：协议（OpenAI-compatible 或 Anthropic-compatible）、Base URL、Model ID、显示名、API Key、模型能力，最后确认保存。
4. 校验通过后模型自动保存，当前会话里即可在 Custom 标签页选中；选中某项按 `d` 删除。

CLI 文档有一条要划重点的警告：**不要手动改 `settings.json` 来配 BYOK**。可用供应商和凭据字段由当前账号能看到的目录决定。另外，以 service account 身份运行时 BYOK 会被自动禁用，请求一律走组织授权的 Qoder 模型服务。

## 模型 ID 与 Poixe 上的价格

2026 年 12 月 31 日查 Poixe 的 `/v1/models` 共 **188** 个 ID。下表价格来自它的公开价目接口（`backend.poixe.com/api/tool/price_v2`，同日读取）：标价，以及实际结算的 **8.0 折**。Poixe $5 起充，输入、缓存读、输出都按 8 折计。

| 模型 ID | 标价（输入 / 输出，每百万 Token） | 8.0 折（输入 / 输出） | Qoder 协议 |
| :--- | ---: | ---: | :--- |
| `claude-sonnet-5-6` | $2.00 / $10.00 | **$1.60 / $8.00** | Anthropic Compatible |
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** | Anthropic Compatible |
| `gpt-6.1-terra` | $1.00 / $5.00 | **$0.80 / $4.00** | OpenAI Compatible |
| `gpt-6-luna` | $0.10 / $0.50 | **$0.08 / $0.40** | OpenAI Compatible |
| `gemini-3.8-flash` | $0.75 / $3.75 | **$0.60 / $3.00** | OpenAI Compatible |
| `deepseek-v4-flash` | $0.2985 / $1.194 | **$0.2388 / $0.9552** | OpenAI Compatible |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | **$0.656 / $2.624** | OpenAI Compatible |
| `kimi-k2.7-code` | $0.96 / $3.97 | **$0.768 / $3.176** | OpenAI Compatible |

`gemini-3.8-flash` 的优惠价在 2027 年 1 月 1 日结束（标价输入 $0.75 → $1.50、输出 $3.75 → $7.50），如果 Poixe 跟随 Google 的标价，8 折会变成约 $1.20 / $6.00。`grok-4.7` 也在目录里：标价 $2.00 / $6.00，8 折 $1.60 / $4.80。

## 文档里埋着的五个坑

1. **BYOK 不能做图片和视频生成。** Qoder 原文：「Image and video generation are currently unavailable when using models connected with your own API key (BYOK)」。聊天、代码和工具调用没问题，多媒体还是得用 Qoder 自家模型。
2. **Repo Wiki 照旧扣 Qoder Credits，用的是固定的 Qoder 模型**，生成前会弹提示。自定义模型不等于整个 App 免额度。
3. **Responses API 在中转上坑最多。** 我们在 12 月 27 日把 188 个 Poixe ID 逐个打过 `/v1/responses`：46 个 200、98 个 400（"not allowed for provider default under relay format openai_responses"）、44 个 503；加 `provider/` 前缀能解锁 DeepSeek（`deepseek/deepseek-v4-flash`），裸名不行。Qoder 里除非你测过某个 ID，否则选 **Chat Completions API**。
4. **企业账号要权限才能添加自定义端点**（编辑也要权限）。受管工作区里 Custom 供应商可能根本不显示。
5. **Validate 会真实发一次请求。** Qoder 的排查清单让你依次查：Base URL 是否完整、协议/API 类型是否匹配、Key 是否有多余空格且未过期、Model ID 是否正确、账户余额是否充足、网络是否正常。余额为 0 的 key 即使地址对也过不了验证。

## 接中转图什么

Qoder 免费版就带 BYOK，所以充 $5 的 Poixe 就能在 IDE 和 CLI 里用 Claude、GPT、Gemini、DeepSeek、Kimi、Qwen，不用买 Qoder 订阅，按标价 8 折结算，一把 key 好轮换。代价就是上面五条：不能出图出视频、Repo Wiki 照扣 Credits、协议要一次选对。

## 参考来源

- [Qoder 文档：Custom models（IDE）](https://docs.qoder.com/qoder/custom-models)：自定义供应商、配置步骤、能力字段、校验、FAQ 与 BYOK 限制，2026-12-31 读取
- [Qoder 文档：Custom Models（CLI）](https://docs.qoder.com/cli/custom-models)：`/model` → Custom 向导、Individual 计划、settings.json 警告、service account
- [Qoder 文档：Pricing](https://docs.qoder.com/account/pricing) 与 [qoder.com/pricing](https://qoder.com/pricing)：免费版含 BYOK，Lite/Pro/Pro+/Ultra 标价，2026-12-31 读取
- [Qoder 论坛：Qoder CLI Now Supports Custom Models](https://forum.qoder.com/t/qoder-cli-now-supports-custom-models/12444)：v1.1.50、所有个人版用户免费与付费均可用，2026-09-12
- [Poixe 文档：OpenAI Chat Completions](https://docs.poixe.com/cn/api-reference/text-api/openai-completions/overview)、[Anthropic Messages](https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview)、[OpenAI Responses](https://docs.poixe.com/cn/api-reference/text-api/openai-responses/overview)
- [Poixe 博客：Responses API 白名单实测](https://poixeai.github.io/blog/posts/zh/responses-api-model-allowlist-test/)：188 个 ID 中 46 个 200 / 98 个 400 / 44 个 503，provider 前缀的作用
- `https://api.poixe.com/v1/models`（188 个 ID）与 `https://backend.poixe.com/api/tool/price_v2`（8.0 折），2026-12-31 读取
- [Poixe AI 价格页](https://poixe.com/pricing)

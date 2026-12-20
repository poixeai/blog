---
title: "Amp Model Routing 配置自定义模型：用 Custom URL 接 Poixe AI，一把 Key 跑 186 个模型（2026）"
pubDatetime: 2026-12-20T01:15:00Z
modDatetime: 2026-12-20T01:15:00Z
description: "Amp 的 Model Routing 允许自带 Key，免费 Hobby 套餐也能用，除 Enterprise 外不收 Amp 费用。接 Poixe AI 的 Custom URL 连接：四种 API 格式、模型映射箭头、Check Access，以及哪些功能仍扣 Amp 额度。Poixe：https://api.poixe.com/v1，186 个模型，官方价 8 折（2026-12-20 核对）。"
tags: [amp, ampcode, model-routing, openai-compatible, api-key, tutorial]
draft: false
ogImage: "../../../assets/images/blog/amp-model-routing-custom-url-cover.png"
---

![Amp 官网首页：The Agent for Companies of the Future](../../../assets/images/blog/amp-model-routing-custom-url-cover.png)

*Amp 官网首页。Amp 自称独立 Agent 研究实验室，产品含 CLI、桌面/手机 App 和云端 orb。来源：ampcode.com，2026-12-20 截图。*

Amp 是起源于 Sourcegraph、后来独立成公司的编程 Agent，About 页写的是「独立 Agent 研究实验室」。产品有 CLI、桌面端和手机 App，还有 orb——跑你代码仓库的云端机器。对钱包最要紧的是 **Model Routing**：除 Enterprise 外所有套餐，用你自己的 API Key 产生的 token 没有任何 Amp 手续费和额度限制。

这篇讲怎么把 Poixe AI 接成 **Custom URL** 连接：base URL 填什么、模型映射怎么写，以及加了 Key 之后哪些功能仍然扣 Amp 额度。

Poixe 的 OpenAI Chat Completions 和 Responses 地址是 `https://api.poixe.com/v1`，Anthropic Messages 地址是 `https://api.poixe.com`；`/v1/models` 在 2026-12-20 列出 186 个模型 ID，官方价 8 折、$5 起充。

## Model Routing 在哪里

打开 ampcode.com 的 **Settings → Model Routing**（个人连接），工作区管理员用 **Workspace Model Routing**。一个连接 = 一份凭证 + 一组设置，分四类：单厂商 API Key（Anthropic、OpenAI、Google AI Studio、xAI、Meta AI）、订阅（ChatGPT、Claude、SuperGrok）、云平台（Bedrock、Vertex、Foundry），以及 **模型路由器和网关**——OpenRouter、Vercel AI Gateway、Cloudflare AI Gateway、ngrok、Ollama Cloud、OpenCode Go，还有通过 **Custom URL** 接入的任何 OpenAI / Anthropic 兼容端点。

Custom URL 连接所有套餐都能用，包括免费的 Hobby。你仍然需要一个 Amp 账号来保存连接、运行 CLI（`amp login`，或设置 `AMP_API_KEY`），但 Hobby 本身不收费，定价页的 Hobby 就列着「Bring your own keys (BYOK)」。

## 把 Poixe 加成 Custom URL 连接

1. **Model Routing** 里点 **Add** → **Custom URL**。
2. 选 API 格式：Poixe 用 **`chat-completions`**（默认项），base URL 填 `https://api.poixe.com/v1`。
3. 粘贴 base URL。表单会实时显示实际请求地址，应该是 `https://api.poixe.com/v1/chat/completions`；如果 base URL 里已经带了 API 路径，Amp 会警告。
4. 粘贴 Poixe 的 Key。OpenAI 和 Anthropic 格式都用 `Authorization: Bearer <key>` 发送。
5. 写 **模型映射**（见下一节）。留空等于用该连接类型的默认值，对聚合平台来说不能这么干。
6. 点 **Check Access**：映射写得宽时它会拉取厂商的模型列表；映射写的是具体模型时，它会发一个 1 token 的请求，并报告厂商实际回答的是哪个模型。

想先看模型清单，点 **Refresh Models List**，它会调端点的模型列表路径（`<base URL>/models`，Anthropic 格式是 `/v1/models`）。Poixe 这里会返回 186 个 ID。Amp 不认识的模型会保留端点里的 ID，在选择器里归到 `custom/` 下。

## 四种格式分别对应哪个 Poixe 地址

| 格式 | Amp 请求发往 | Poixe base URL |
|---|---|---|
| `chat-completions`（默认） | `<base URL>/chat/completions` | `https://api.poixe.com/v1` |
| `responses` | `<base URL>/responses` | `https://api.poixe.com/v1` |
| `anthropic-messages` | `<base URL>/v1/messages`（以 `/v1` 结尾的 URL 不会重复拼） | `https://api.poixe.com` 或 `https://api.poixe.com/v1` |
| `google-genai` | `<base URL>/models/<model>:streamGenerateContent?alt=sse` | 不适用，这种走 Google AI Studio 或 Vertex 连接 |

![Amp 官方文档 Custom URL Connections 小节：四种 API 格式](../../../assets/images/blog/amp-model-routing-custom-url-2.png)

*Amp 文档里的 Custom URL Connections：四种格式，填一个 base URL，路径由 Amp 自己拼。来源：ampcode.com/docs/customize/model-routing，2026-12-20 截图。*

大多数人选 `chat-completions` 就行：默认格式、覆盖 Poixe 全部模型、工具调用正常。只映射 Claude 且想要原生 Anthropic 格式的话，再选 `anthropic-messages`。

## 模型映射：Amp 的 ID 和 Poixe 的 ID 不一样

映射是一行一个模式，用 Amp 的规范 ID（`provider/model`）。`#` 开头是注释，空行忽略；`*` 只能放在开头或结尾（`openai/*`、`*/*`）；行首的 `-` 表示排除；**最后匹配的那行生效**。精确包含行可以在末尾写 `-> providerModelID`，改掉发给厂商的模型 ID。

Poixe 的 ID 是连字符、不带厂商前缀。Amp 的 Claude ID 正好和它一致，所以只有带前缀的行才需要箭头：

```text
anthropic/claude-sonnet-5-5 -> claude-sonnet-5-5
anthropic/claude-opus-5-5 -> claude-opus-5-5
anthropic/claude-haiku-5-5 -> claude-haiku-5-5
openai/gpt-6.3-astra -> gpt-6.3-astra
openai/gpt-6.1-terra -> gpt-6.1-terra
google/gemini-3.8-flash -> gemini-3.8-flash
google/gemini-4-neon -> gemini-4-neon
moonshotai/kimi-k3 -> kimi-k3
```

不想走 Poixe 的别写进去——没有任何一行匹配的模型，这个连接就不会提供。写完去 **Settings → Model Selector → Top Models** 把常用的钉上去，每个 thread 可以单独选模型，CLI 里用 `--model`：

```bash
amp -x "Review this repository" --model openai/gpt-6.3-astra --effort high
```

## 优先级，以及哪些还在扣 Amp 额度

Amp 先按顺序试个人连接，再试工作区连接，最后才是 Amp 自己；第一个启用且映射包含该模型的连接生效。拖动即可调整顺序，或用 `amp config model-providers set-priority <connection-id> 0`。工作区管理员可以打开 **Block Amp-Billed Inference**，这样没有连接匹配时请求会直接报错，而不是悄悄回退到 Amp 额度。

BYOK 只覆盖 Agent 的模型请求，**不**覆盖 thread 里的所有东西：网页搜索、读网页、图像生成、听写、Puck 语音、orb / box / Mac satellite 的运行时间，仍然扣 Amp 额度。Painter（图像生成）可以用 Google AI Studio 或 Vertex 连接跑 Nano Banana 3，但 OpenRouter 和 Google AI Ultra 套餐会被跳过。你的 Poixe Key 只付 token，不付 Amp 的工具。

## 一把 Poixe Key 每百万 Token 多少钱

Poixe 公开价 = 官方标价 × 0.8（价格接口，2026-12-20）：

| 模型 ID | 输入 / 1M | 输出 / 1M | 10 万输入 + 1 万输出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| gpt-6.1-terra | $0.80 | $4.00 | $0.120 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

对照 Amp 自己的套餐：Hobby 免费，Megawatt $20/月含 $20 Amp 额度，Megawatt 50 $50，Megawatt 100 $100，Gigawatt $200 含 $200 额度，Teams 不加价，Enterprise 定制。Hobby、Individual 和 Teams 套餐用自己的 Key 时 Amp 不收手续费也不限额，费用由你的服务商收。

另外每个请求都会带一个 `x-amp-thread-id` 头，你也可以在连接设置里加自定义 Header（凭证类值记得标 **Secret**）。如果你自己的网关按 thread 归档日志，这个头现成可用。

## 参考来源

- [Amp 文档 — Model Routing](https://ampcode.com/docs/customize/model-routing)：连接类型、优先级、Block Amp-Billed Inference、模型映射、Models Amp Does Not Know、Custom URL Connections、`x-amp-thread-id`（最后修改 2026-12-16，2026-12-20 核对）
- [Amp 文档 — Model Selector](https://ampcode.com/docs/model-selector)：Top Models、effort、execute 模式下的 `--model` 和 `--effort`（2026-12-20 核对）
- [Amp 文档 — CLI Getting Started](https://ampcode.com/docs/cli)：安装命令、`amp login`、多账号（2026-12-20 核对）
- [Amp 定价](https://ampcode.com/pricing) 与 [文档 — Pricing](https://ampcode.com/docs/markdown/pricing)：套餐、含额度、Enterprise 之外自带 Key 不收 Amp 费用（2026-12-20 核对）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格](https://poixe.com/pricing)：186 个模型 ID、8 折、$5 起充（2026-12-20 核对）；[免费模型](https://poixe.com/products/free)（约 106 个）
- 本站相关：[Poixe Base URL 说明](/blog/posts/zh/poixe-base-url-guide/)、[OpenRouter 平替 2026](/blog/posts/zh/openrouter-alternatives-2026/)、[一把 Key 同时接 Claude Code 和 Codex CLI](/blog/posts/zh/using-one-api-key-for-claude-code-and-codex-cli/)

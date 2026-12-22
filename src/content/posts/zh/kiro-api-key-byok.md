---
title: "Kiro API Key 和 BYOK：KIRO_API_KEY 只给无头 CLI 用，接不了第三方中转（2026 年 12 月）"
pubDatetime: 2026-12-22T04:10:00Z
modDatetime: 2026-12-22T04:10:00Z
description: "搜「Kiro API Key」的人多半想把自己的 Key 填进 Kiro，但 Kiro 的 API Key（ksk_ 开头）只是给它自家无头 CLI 用的凭证，IDE/CLI/Web 全都没有 BYOK、也没有自定义 Base URL。顺手算一下 $0.04 一个 credit 的账，以及真要接中转该换哪些 Agent。"
tags: [kiro, byok, api-key, aws, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kiro-api-key-byok-cover.png"
---

![Kiro 定价页（2026 年 12 月 22 日截图）：Free 50 credits，Pro $20 给 1,000 credits，Pro+ $40，Pro Max $100，Power $200](../../../assets/images/blog/kiro-api-key-byok-cover.png)

*2026 年 12 月 22 日截的 kiro.dev/pricing。*

搜「Kiro API Key」的人，十有八九是想把 OpenAI、Anthropic 或 Gemini 的 Key 填进 Kiro，换个模型跑。这个理解是反的：Kiro 确实有 API Key，但它是 **Kiro 自己签发**、专门给 CI 里跑无头 CLI 用的凭证，不是通向别家模型接口的门。

下面说清这个 Key 到底能干什么、BYOK 到底有没有（截至 2026 年 12 月 22 日：没有），以及 credit 怎么算钱。

## KIRO_API_KEY 到底是什么

Kiro 的[认证文档](https://kiro.dev/docs/getting-started/authentication/)（2026 年 12 月 16 日更新）写得很直白：Key 在 `app.kiro.dev` 的 **API Keys** 里生成，`ksk_` 开头，只能在 **Kiro CLI 非交互模式**下用：

```bash
export KIRO_API_KEY=ksk_xxxxxxxx
kiro-cli chat --no-interactive "your prompt here"
```

有四个容易搞错的地方：

| 大家以为 | Kiro 文档写的 |
|---|---|
| 有了 Key 所有界面都能免登录 | 只在 CLI 能用，其它界面走浏览器登录 |
| 能指向任意模型厂商 | 只能用 Kiro 内置模型清单 |
| 按 token 向厂商付费 | 从你的 Kiro 订阅 credits 里扣 |
| 免费版也能生成 | 只有 Pro、Pro+、Pro Max、Power（企业托管还要管理员开启） |

还有一个细节：多份凭证并存时，**浏览器会话优先级高于环境变量**。想知道当前生效的是哪个，跑 `kiro-cli whoami`。另外 Kiro Free（50 credits）根本生成不了 Key，想在免费层测 CI 的人会卡在这一步。

![Kiro 认证文档：API key authentication (CLI) 一节，包含 Generate an API key 步骤和 KIRO_API_KEY / kiro-cli chat --no-interactive 两个代码块](../../../assets/images/blog/kiro-api-key-byok-2.png)

*2026 年 12 月 22 日截的 kiro.dev/docs/getting-started/authentication。*

## Kiro 支持 BYOK 或自定义 Base URL 吗？不支持

Kiro IDE、Kiro CLI、Kiro Web、手机端、Kiro Crew 全都**没有填外部 API Key 的地方，没有 Base URL 设置，也没有 provider 选择器**。官方文档索引里找不到「自定义推理端点」这类页面，设 `OPENAI_BASE_URL` 也不会被读取。模型清单是固定的，每个模型标的是 credit 倍率而不是价格——只有端点归 Kiro 管，才会这么写价格。

第三方客户端的指南结论一致：一篇 11 月 28 日更新的文章直接标注 Kiro 各端均「不支持自定义 API Key（BYOK）」，并专门解释了 `KIRO_API_KEY` 的误解从哪来。

社区里有个绕路方案：`kiro-provider`，一个本地网关，登录你的 AWS Kiro 账号，再把额度转成 OpenAI Responses / Anthropic Messages 接口，于是 Codex CLI 或 Claude Code 可以指向 `http://127.0.0.1:8787/v1`。它能用，但它是非官方的，会把你的 AWS Builder ID 或社交登录会话挂在本地 HTTP 端口后面，Kiro 一改接口就挂，而且这种把订阅额度拿来转发的玩法通常违反订阅条款。它也不是 BYOK，只是给 Kiro 的额度套了层壳。

## credit 的账：$0.04 一个 credit 能买什么

2026 年 12 月 22 日定价页上的套餐：

| 套餐 | 价格 | 每月 credits | 加购 |
|---|---|---|---|
| Free | $0 | 50 | — |
| Pro | $20 | 1,000 | $0.04 / credit |
| Pro+ | $40 | 2,000 | $0.04 / credit |
| Pro Max | $100 | 5,000 | $0.04 / credit |
| Power | $200 | 10,000 | $0.04 / credit |
| Teams | $20 / 席位 | 500 / 席位（池化） | $0.04 / credit |

注意 credit **不是 token**。Kiro 把它定义成「一次工作量的单位」，精确到 0.01：简单提示可能不到 1 个 credit，跑 spec 任务通常超过 1 个。不同模型按相对 Auto（1.0x）的倍率扣：Claude Opus 5.5 是 2.0x，Sonnet 5.5、Sonnet 4.6 是 1.3x，Haiku 5.5 在 100K token 以内只要 0.06x，Qwen3 Coder Next 0.05x，DeepSeek 3.2 和 MiniMax M2.5 0.25x，Kimi K3 2.4x，Grok 4.7 2.7x，GPT-5.6 Sol 4.4x。部分模型超过阈值倍率还会翻倍（GPT-5.6 是 272K token，Haiku 5.5 是 100K）。

所以没人能给你一个 Kiro 的「每百万 token 多少钱」：Pro 的 1,000 credits 大约值 $20，但一次任务吃几个 credit 只有跑完才知道。加购的 credit $0.04 一个，购买日起 12 个月过期；套餐内的 credit 每月清零。

还有个时间点值得记：Kiro 模型表（12 月 18 日更新）最新只到 Opus 5.5、Sonnet 5.5——Anthropic 21 日发的 Opus 5.6 和 Sonnet 5.6，22 日还没出现在表里。

## 想要按 token 计费，就换个能填 Base URL 的 Agent

同样的模型，别处是按 token 卖的。Poixe AI 上官方价打 8.0 折（2026 年 12 月 22 日快照，每百万 token）：

| 模型 | 官方价 输入 / 输出 | 8.0 折后 |
|---|---|---|
| claude-opus-5-5 | $4 / $20 | $3.20 / $16.00 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8.00 |
| claude-haiku-4-5 | $1 / $5 | $0.80 / $4.00 |
| gpt-5.6-sol | $5 / $30 | $4.00 / $24.00 |
| grok-4.7 | $2 / $6 | $1.60 / $4.80 |
| kimi-k3 | $2.94 / $14.71 | $2.35 / $11.77 |

这些 ID 都在 22 日当天核对的 186 个 `/v1/models` 里。预充值余额（$5 起充）即可用，一个 Key，没有席位最低消费。

真要自定义端点，实际做法是换 Agent 而不是改 IDE 配置：**Claude Code** 认 `ANTHROPIC_BASE_URL` 加一个 Key，**Codex CLI** 在 `config.toml` 里写自定义 provider，**Cline、Roo Code、OpenCode、Continue** 都有 Base URL 输入框。哪家中转靠谱，可以看我们的[Claude Code 中转挑选指南](https://poixeai.github.io/blog/posts/zh/claude-code-china-relay-guide/)。

Kiro 本身是个不错的 Agent 壳：specs、steering、hooks 和统一的 CLI 都是真功能。但要买就把它当带自家 credits 的订阅来买，别把它当接便宜 Key 的入口。

## 参考来源

- [Kiro 认证文档](https://kiro.dev/docs/getting-started/authentication/)：API Key 生成、`KIRO_API_KEY`、优先级、套餐要求（2026-12-16 更新）
- [Kiro 模型与 credit 倍率](https://kiro.dev/docs/models/)（2026-12-18）、[可用模型清单](https://kiro.dev/docs/models/available-models/)
- [Kiro 定价页](https://kiro.dev/pricing/)：套餐、credits、$0.04 加购、团队池化，2026-12-22 核对
- [SU8 Codes：Kiro available models and custom API key (BYOK)](https://www.su8.codes/blog/kiro-available-models-custom-api-key)（2026-11-28，各端均不支持 BYOK）
- [sunerpy/kiro-provider](https://github.com/sunerpy/kiro-provider)：非官方本地网关
- [Poixe AI 价格页](https://poixe.com/pricing) 与 `backend.poixe.com/api/tool/price_v2`，2026-12-22 快照

---
title: "Warp 自定义推理端点配置：给 Warp Agent 接 Poixe AI，一把 Key 跑 186 个模型（2026）"
pubDatetime: 2026-12-19T20:06:00Z
modDatetime: 2026-12-19T20:06:00Z
description: "Warp 自定义推理端点（custom inference endpoint）配置教程：Settings 搜 inference endpoint，Base URL 填 https://api.poixe.com/v1，一把 Key 接 Poixe AI。含 BYOK 与自定义端点的区别、公网 URL 要求、各套餐费用限制、CLI 不支持的坑。"
tags: [warp, custom-inference-endpoint, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/warp-custom-inference-endpoint-cover.png"
---

![Warp 官网首页：software factory infrastructure platform](../../../assets/images/blog/warp-custom-inference-endpoint-cover.png)

*Warp 官网首页（截图，2026-12-20）。Warp 现在卖的是终端 + Warp Agent CLI，两者共用同一账号和模型权限。*

Warp 最早是个现代终端，现在做成了 Agent 开发环境：带内置 Agent 的终端，加一个能在 macOS / Linux 任意终端里跑的 Warp Agent CLI。从 2026 年 5 月 20 日起，Warp 有两件事同时生效：免费套餐也能用自带 API Key（BYOK），以及支持**自定义推理端点**（custom inference endpoint），只要对方说的是 OpenAI Chat Completions 协议。

如果你在用 Poixe AI 这样的中转站，真正用得上的其实是第二个。Warp 的 BYOK 表单只给 OpenAI、Anthropic、Google 官方端点填 Key——没有 Base URL 字段。中转站的 Key 得走自定义推理端点。

## Warp 要你填什么

Warp 官方文档写得很具体：

| 字段 | Poixe AI 的填法 |
|---|---|
| Endpoint URL | `https://api.poixe.com/v1`（暴露 `/v1/chat/completions` 的 base URL） |
| API Key | 你的 Poixe Key |
| Model identifier(s) | 从 `https://api.poixe.com/v1/models` 原样复制，比如 `claude-sonnet-5-5`、`gpt-6.3-astra` |
| 协议 | `POST /v1/chat/completions`（OpenAI Chat Completions） |
| 可达性 | 必须是公网 HTTPS 地址；`localhost`、`127.0.0.1`、内网和只有 VPN 能通的网关会被直接拒绝 |

Poixe AI 的 Chat Completions 地址就是 `https://api.poixe.com/v1`，不用套任何中间层。Anthropic Messages 的 base 是 `https://api.poixe.com`（不带 `/v1`），但 Warp 自定义端点只问你要 Chat Completions。

请求是经 Warp 的服务器转出去的，不是从你电脑直连——这就是为什么本地的 LiteLLM 代理、11434 端口的 Ollama 直接填不行，文档说先用公网 HTTPS 隧道（ngrok、Cloudflare Tunnel、Tailscale Funnel 之类）暴露出来。

## 配置四步

![Warp 官方文档 Custom inference endpoint 页：How it works、Caution 提示框和四步配置](../../../assets/images/blog/warp-custom-inference-endpoint-2.png)

*Warp 官方文档的 Custom inference endpoint 页（截图，2026-12-20，页面更新日期 2026-12-18）。*

按官方文档，在 Warp 桌面端里：

1. 打开 **Settings**，搜 `inference endpoint` 直接跳到配置区。
2. 填 Endpoint URL（`https://api.poixe.com/v1`）和 Poixe API Key。
3. 指定要经这个端点路由的模型 ID。
4. 保存，自定义模型会出现在模型选择器里；选中它走的就是 Poixe，不再扣 Warp 自带的推理额度。

有两个坑先说清楚。第一，**Auto 模型不吃你的端点**：Warp 的 Auto 路由永远用 Warp 自己的推理、扣 Warp 的额度，配了端点也一样，必须手动选带端点路由的那个具体模型。第二，**自定义路由器（custom routers）也不能指向端点模型**，它的目标只能是 Warp 支持的模型。

## 谁能用、怎么算钱

| 套餐 | 价格 | 个人自定义端点 |
|---|---|---|
| Free | $0/月 | 可以（仅本地 Warp Agent 运行） |
| Build | $20/月（年付 $18） | 可以 |
| Max | $200/月（年付 $180） | 可以 |
| Business | 每用户 $50/月起 | 走管理员配的团队端点 |

个人端点面向个人和 10 人及以下的小团队；超过 10 人要上 Business 或 Enterprise，由管理员在 Admin Panel 配共享 Key。推理费由端点服务商（这里是 Poixe）直接收，但 Warp 的平台费另算：Business 和 Enterprise 的本地端点运行会收平台费，Free、Build、Max 不收。

**Warp Agent CLI 是另一回事**。CLI 支持在 `/api-keys` 里配 BYOK（OpenAI / Anthropic / Google 的 Key，或 SuperGrok 订阅），也支持 `warp --set-provider-api-key`，但官方定价 FAQ 写得很直白：「Custom inference endpoints are available only in the Warp app.」。想让终端里的 CLI 走 Poixe，目前不行。

## 走 Poixe 每百万 Token 多少钱

Poixe AI 同时提供 OpenAI Chat Completions、Responses 和 Anthropic Messages 三种格式。2026-12-20 实测：`/v1/models` 共 186 个模型，其中约 106 个免费，官方价 8 折，$5 起充。

| 模型 ID | Poixe 每百万 Token（入 / 出） | 10 万入 + 1 万出 |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.012 |
| `deepseek-v4-flash` | $0.24 / $0.96 | $0.034 |
| `gemini-3.8-flash` | $0.60 / $3.00 | $0.090 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.240 |
| `claude-opus-5-5` | $3.20 / $16.00 | $0.480 |
| `gpt-6.3-astra` | $6.40 / $32.00 | $0.960 |

## 换之前要知道的几件事

- **云端运行和 factory 推理用不了个人端点。** 共享推理要用团队托管端点（team-managed endpoints）。
- **Codebase Context 还是扣 Warp 的推理。** BYOK 文档把 Codebase Context 列为使用 Warp 自带推理，配个人端点不影响这个功能。
- **ZDR 不跟着走。** Warp 和模型厂商签的零数据保留不覆盖你自己的端点，保留策略看你、Poixe 和上游厂商。
- **单轮别拖太长。** Poixe 有 120 秒请求超时，终端 Agent 跑测试、读文件很容易把上下文堆很大。
- **端点是按设备存在本地的。** 不会同步成团队密钥，也不能给 Warp 的云端 Agent 用。

如果主力就在 Warp 桌面端、套餐是 Free，这套组合算是很省钱的 Agent 方案：不订 Warp、不买额度，一把 Poixe Key 加 $5 起充就能跑。如果你习惯在 CLI 里干活，那还是按官方文档用 BYOK 配厂商 Key 更稳。

## 参考来源

- [Warp — Custom inference endpoint](https://docs.warp.dev/agents/inference/custom-inference-endpoint/)（OpenAI Chat Completions 协议、公网 URL 要求、四步配置、Auto 路由、平台费、ZDR 说明；页面更新 2026-12-18）
- [Warp — Bring Your Own API Key](https://docs.warp.dev/agents/inference/bring-your-own-api-key/)（BYOK 支持的厂商、Key 存储、Codebase Context、失败回退；2026-12-20 核对）
- [Warp — Bring your own inference to Warp](https://www.warp.dev/blog/bring-your-own-inference-to-warp)（Zach Lloyd，2026-05-20：BYOK 下放 Free 套餐、自定义端点上线、10 人限制）
- [Warp — Pricing 与定价 FAQ](https://www.warp.dev/pricing)（Free / Build / Max / Business 价格；「Custom inference endpoints are available only in the Warp app」；2026-12-20 核对）
- [Warp — Warp Agent CLI quickstart](https://docs.warp.dev/agents/cli/quickstart/) 与 [Models and usage in the CLI](https://docs.warp.dev/agents/cli/models-and-usage/)（`/api-keys`、`--set-provider-api-key`；2026-12-20 核对）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [Poixe 价格页](https://poixe.com/pricing)（186 个模型、约 106 个免费、8 折、$5 起充；2026-12-20 核对）
- 站内相关：[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)、[goose 自定义模型提供商配置](/blog/posts/zh/goose-custom-provider/)、[OpenHands 自定义模型接入](/blog/posts/zh/openhands-custom-model/)

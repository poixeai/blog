---
title: "OpenCode 和 Claude Code 怎么选？开源免费对比订阅制：价格、模型与中转配置（2026 年 12 月）"
pubDatetime: 2026-12-21T20:12:00Z
modDatetime: 2026-12-21T20:12:00Z
description: "OpenCode 是 MIT 开源、GitHub 23.5 万星的编程 Agent，本身免费用；Claude Code 是 Anthropic 的产品，需要 $20–$200 每月的订阅或 API Key，但终端/VS Code/JetBrains 都支持第三方网关。对比两者的许可、终端形态、套餐价格、可用模型，以及怎么用同一个 Poixe AI Key 跑起来。"
tags: [opencode, claude-code, coding-agents, comparison, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/opencode-vs-claude-code-cover.png"
---

![GitHub 上的 anomalyco/opencode 仓库页，显示 23.5 万星、MIT 许可与「The open source coding agent」简介](../../../assets/images/blog/opencode-vs-claude-code-cover.png)

*GitHub 仓库 `anomalyco/opencode`，2026-12-22 截图：235,043 星、MIT 许可，最新版本 OpenCode v2.6.6。*

「**OpenCode 还是 Claude Code**」是 2026 年编程 Agent 讨论区里最常见的问题：一个是 MIT 开源、GitHub 23.5 万星、本身不收钱的客户端，另一个是 Anthropic 自家的 Agent，要 Claude 套餐或 API Key 才能跑。大多数对比漏掉的一点是：**两者都能指向第三方端点**，所以真正要选的是客户端，而不是被哪家绑定。

## OpenCode vs Claude Code 一眼对比

| | OpenCode | Claude Code |
|---|---|---|
| 开发方 | Anomaly，开源（`anomalyco/opencode`） | Anthropic |
| 许可 | MIT | 闭源 |
| 价格 | 免费；可选 Go 套餐 $10/月、Go Plus $40/月 | Pro $20/月（年付 $17）、Max $100/月、Ultra $200/月，或 API Key |
| 模型 | 任意厂商、本地模型、免费模型、托管 Models 目录 | Claude 系列；终端 CLI、VS Code、JetBrains 支持第三方 Provider |
| 形态 | 终端、桌面端、手机端、SDK | 终端、IDE 插件、桌面端、浏览器 |
| 当前版本 | v2.6.6（2026 年 12 月） | 滚动更新 |
| 接中转的配置 | `opencode.jsonc` 自定义 Provider 块 | `ANTHROPIC_BASE_URL` + `ANTHROPIC_AUTH_TOKEN` |

## OpenCode 免费能拿到什么

OpenCode 官方 FAQ 写得很直接：「OpenCode is 100% free to use. It also comes with a set of free models.」源码在 GitHub 上以 MIT 开源——截至 **2026-12-22** 有 **235,043 星**、32.4k fork、1,138 位贡献者，最新版 v2.6.6 是两天前发的。安装一条命令：

```bash
curl -fsSL https://opencode.ai/v2/install | bash
# 或者：npm install -g @opencode/cli
```

它有终端 UI、macOS/Windows/Linux 桌面端、手机端和 SDK；终端支持单次执行（`opencode run`）、恢复会话（`-c`、`-s`）、全自动批准（`--auto`）和用量统计（`opencode stats`）。已有订阅也能带进来：FAQ 说 ChatGPT Plus/Pro 和 GitHub Copilot 订阅可用，也支持本地模型。

OpenCode 另有可选付费套餐叠在免费客户端之上：**Go** $10/月、**Go Plus** $40/月，可用 31 个开放权重编程模型（Kimi K3、Kimi K3.1 Pro、Gemini 4 Argon、Qwen3.8 Max、Grok 4.7、GLM-5.4、MiniMax M4 等），官方明确写了这套套餐在 OpenCode、Claude Code、Codex 和 Pi 里都能用。另外还有独立的 **OpenCode Models** 控制台，按 Token 售卖 40 个模型的托管推理。

## Claude Code 要花多少钱，什么时候值

Claude Code 有终端、IDE 插件、桌面端和浏览器几种形态，多数形态需要 Claude 订阅或 Anthropic Console 账号。claude.com/pricing 上的美国区价格（2026-12-22 截图）：

| 套餐 | 价格 | 说明 |
|---|---|---|
| Free | $0 | 网页/桌面/手机聊天，用 claude.ai 登录不含 Claude Code |
| Pro | $20/月（年付 $17/月，$200 一次性付清） | 含 Claude Code，按 5 小时和每周限流 |
| Max | $100/月 | 5 倍 Pro 用量，含 $100/月 API 额度 |
| Ultra | $200/月 | 无 5 小时限制，10 倍 Pro 每周用量，含 $200/月 API 额度 |

![Claude 定价页：Free $0、Pro $17-20、Max $100、Ultra $200](../../../assets/images/blog/opencode-vs-claude-code-2.png)

*claude.com/pricing，2026-12-22 截图：Free $0、Pro 月付 $20（年付 $17）、Max $100、Ultra $200。*

如果你的工作完全围绕 Claude 模型，订阅制胜在账单固定，代价是 5 小时和每周的滚动限流（和 Claude 网页/桌面端共用额度）。另一个容易忽略的点：官方文档写明**终端 CLI、VS Code、JetBrains 支持第三方 Provider**，也就是说 Claude Code 本身并不绑定 Anthropic 的计费。

## 一个 API Key 跑两个客户端

两款客户端都接受 OpenAI 或 Anthropic 兼容的网关。在 Poixe AI 上，所有模型按官方价 **8.0 折**计费，**$5 起充**，模型列表共 **186 个 ID**（2026-12-22 查询）。`claude-sonnet-5-5` 在 Poixe 上是 **$1.60/$8.00 每百万 Token**，官方标价是 $2/$10。

Claude Code 走 Anthropic 兼容入口（**不带** `/v1`）：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-sonnet-5-5
```

OpenCode 用 `opencode.jsonc` 的自定义 Provider 块：

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "providers": {
    "poixe": {
      "name": "Poixe AI",
      "env": ["POIXE_API_KEY"],
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "https://api.poixe.com/v1" },
      "models": {
        "claude-sonnet-5-5": { "name": "Claude Sonnet 5.5" },
        "gpt-5.2-codex": { "name": "GPT-5.2 Codex" }
      }
    }
  }
}
```

一个值得知道的差别：Claude Code 的网关支持以 Anthropic Messages 协议为主，OpenCode 的自定义 Provider 块说 OpenAI Chat Completions；Poixe 两种都有，另外还给 Codex CLI 提供 Responses 入口。

## 到底该怎么选

- **选 OpenCode**：在意 MIT 开源许可、需要桌面端和手机端，或者想随时在 Claude、GPT、Gemini、Kimi 和本地模型之间切换，又不想交月费。
- **选 Claude Code**：依赖 Anthropic 围绕 Claude 做的那套工作流（hooks、Skills、MCP），或者团队本来就在付 Max、想用上附带的 API 额度。
- **两个都装很正常**：同一个 Poixe Key 两边通用，一次 $5 充值就能覆盖「便宜模型批量改、`claude-sonnet-5-5` 做规划」这种搭配。

有一点要提前确认：Poixe 的 Claude 目录目前到 `claude-sonnet-5-5` / `claude-opus-5-5` 为止，Anthropic 在 12 月 21 日新发的 5.6 还没进列表，所以无论选哪个客户端，这段时间用的都是 5.5 的 ID。

## 参考来源

- [OpenCode 产品页与 FAQ](https://opencode.ai/product)、[OpenCode Terminal](https://opencode.ai/terminal)、[OpenCode Go 套餐](https://opencode.ai/console/go)、[OpenCode Models](https://opencode.ai/console/models)
- [OpenCode GitHub 仓库](https://github.com/anomalyco/opencode) —— 星数与发布数来自 GitHub API，2026-12-22 查询
- [Claude Code 概览](https://code.claude.com/docs/en/overview)、[Claude 定价页](https://claude.com/pricing)（2026-12-22）
- [OpenCode 接入 Poixe AI 配置教程](https://poixeai.github.io/blog/posts/zh/opencode-custom-provider-poixe/)、[不订阅也能用 Claude Code](https://poixeai.github.io/blog/posts/zh/claude-code-without-subscription/)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 `https://backend.poixe.com/api/tool/price_v2`（2026-12-22）、[Poixe 价格页](https://poixe.com/pricing)

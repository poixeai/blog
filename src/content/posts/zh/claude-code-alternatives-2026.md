---
title: "Claude Code 平替有哪些？8 个开源编程 Agent 共用一个中转 API Key（2026 年 12 月）"
pubDatetime: 2026-12-21T23:22:00Z
modDatetime: 2026-12-21T23:22:00Z
description: "不想再订一个 $20–$200 的套餐？Codex CLI、OpenCode、Cline、Zoo Code、Aider、Continue、Qwen Code、Goose 这 8 个开源编程 Agent 都吃 OpenAI 兼容或 Anthropic 兼容 base URL。许可证、GitHub 星数（2026-12-22 查询）、每个工具改哪个配置文件，以及一个 Poixe AI 8 折 Key 怎么配。"
tags: [claude-code, coding-agents, open-source, api-gateway, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-alternatives-2026-cover.png"
---

![openai/codex 的 GitHub 仓库页：13.95 万 star、Apache-2.0 许可、最新版本 0.179.0](../../../assets/images/blog/claude-code-alternatives-2026-cover.png)

*`openai/codex` 仓库页，2026-12-22 截取：13.95 万 star、Apache-2.0、0.179.0 是四天前发的。*

搜「Claude Code 平替」的人，大多会被带到另一个订阅套餐上。这是最贵的读法。Claude Code 自己是 Pro $20/月、Max $100/月、Ultra $200/月（claude.com/pricing，2026-12-22），也可以不订阅，直接用 API Key 跑。各种「平替」清单最常忽略的一点是：**客户端本身是免费的**。下面 8 个都是开源、在活跃维护，并且都支持 OpenAI 兼容或 Anthropic 兼容的 base URL——也就是说，一个中转 Key 可以同时驱动它们。

星数与许可证来自 GitHub API（2026-12-22 查询），配置位置按每个项目当前文档：

## 八个客户端一览

| 客户端 | 许可证 | Star（2026-12-22） | 协议 | 在哪配 |
|---|---|---|---|---|
| Codex CLI（`openai/codex`） | Apache-2.0 | 139,513 | Responses | `~/.codex/config.toml` |
| OpenCode | MIT | 235,073 | OpenAI 兼容 Chat | `opencode.json` |
| Cline | Apache-2.0 | 72,280 | OpenAI 兼容 Chat | 设置 → API Provider → OpenAI Compatible |
| Zoo Code（Roo Code 继任） | Apache-2.0 | —（Roo 仓库已归档） | OpenAI 兼容 Chat | 同上 |
| Aider | Apache-2.0 | 50,562 | OpenAI 兼容 Chat | `.aider.conf.yml` 或环境变量 |
| Continue | Apache-2.0 | 36,710 | OpenAI 兼容 Chat | `~/.continue/config.yaml` |
| Qwen Code | Apache-2.0 | 31,513 | OpenAI / Anthropic / Gemini | `~/.qwen/settings.json` |
| Goose | Apache-2.0 | 57,999 | OpenAI 兼容 | `OPENAI_HOST` 环境变量或 `goose configure` |

## 2026 年 12 月刚发生的三件事

选之前先知道三处变动。**Cline** 12 月 16 日被 Replit 收购，客户端仍保持 Apache 2.0，但新用户注册已关闭，Cline 自家额度和 ClinePass 将在 **2027 年 1 月 15 日**停止——带自己的 Key 是唯一长期路线。**Roo Code** 已于 2026 年 5 月 15 日停运，仓库只读（冻结时 24,221 star），社区分叉 **Zoo Code** 沿用同一套设置面板，12 月 12 日刚发 v3.102.0。厂商那边，Cursor 于 11 月 30 日改名 **Grok Build**，老教程里的菜单名已经对不上了。

## 不论选哪个，配置就三个字段

所有客户端最后都归结为 base URL、Key、模型 ID。Poixe AI 的 OpenAI 兼容根路径是 `https://api.poixe.com/v1`，Anthropic Messages 根路径是 `https://api.poixe.com`——注意**没有** `/v1`，只有 Anthropic 协议是这样。

- **Codex CLI**：`~/.codex/config.toml` 里 `base_url = "https://api.poixe.com/v1"`、`wire_api = "responses"`、`env_key = "K_CODEX"`。
- **OpenCode**：在 `providers.poixe` 块里写 `"package": "@opencode/ai/providers/openai-compatible"`，`settings.baseURL` 填带 `/v1` 的地址，Key 导出为 `POIXE_API_KEY`。
- **Cline / Zoo Code**：API Provider 选 **OpenAI Compatible**，Base URL 填 `https://api.poixe.com/v1`，再填 Key 和精确的模型 ID。
- **Aider**：`OPENAI_API_BASE=https://api.poixe.com/v1`、`OPENAI_API_KEY=...`，模型加 `openai/` 前缀（`aider --model openai/claude-sonnet-5-5`），让 LiteLLM 走 Chat Completions。
- **Continue**：`~/.continue/config.yaml` 里 `provider: openai`、`apiBase: https://api.poixe.com/v1`，还要写 `capabilities: [tool_use]`——少了这行，Agent 模式会默默不调用工具。
- **Qwen Code**：`~/.qwen/settings.json` 的 `modelProviders`，OpenAI 协议模型填带 `/v1` 的 `baseUrl`，Anthropic 协议填 `https://api.poixe.com`。
- **Goose**：`OPENAI_HOST="https://api.poixe.com"` 只填主机名，`OPENAI_BASE_PATH` 保持默认 `v1/chat/completions`。

![Aider 文档的「OpenAI compatible APIs」页面：安装、设置 OPENAI_API_BASE 与 OPENAI_API_KEY，运行时加 openai/ 前缀](../../../assets/images/blog/claude-code-alternatives-2026-2.png)

*Aider 的 OpenAI 兼容文档，2026-12-22 截取：两个环境变量加一个 `openai/` 前缀。*

## 一个 Key，一张价目表

Poixe 在 2026-12-22 的模型列表是 186 个，按官方价 80%（8.0 折）结算，$5 起充；免费档按站点自己的「57%+」口径约 106 个模型。折后每百万 Token：

| 模型 ID | Poixe 输入 / 输出 | 适合 |
|---|---|---|
| `claude-sonnet-5-5` | $1.60 / $8.00 | 多文件修改、稳一点的 Agent 循环 |
| `claude-opus-5-5` | $3.20 / $16.00 | 难重构、长规划 |
| `claude-haiku-5-5` | $0.08 / $0.40 | 提交信息、摘要、补全 |
| `gpt-6.2-sol` | $1.60 / $8.00 | Codex CLI 默认档 |
| `gpt-6.1-terra` | $0.80 / $4.00 | 日常写码、写测试 |
| `gpt-6-luna` | $0.08 / $0.40 | 便宜的批量改动 |
| `gemini-helium` | $1.20 / $6.00 | 100 万上下文、长文档 |
| `gemini-3.8-flash` | $0.60 / $3.00 | 高并发（2027-01-01 起翻倍） |

别猜 ID：`curl -s https://api.poixe.com/v1/models | grep -o '"id":"[^"]*"'` 拿实时列表。各家写法还不一样（这里是 `claude-sonnet-5-5`，OpenRouter 是 `anthropic/claude-sonnet-5.5`）。

## 换掉之后你实际放弃了什么

没有定价页说得那么夸张，但三点要讲清楚。第一，订阅套餐给的是用量池而不是按 Token 计费，而且 Anthropic 的 Holiday 2026 活动正在把 Claude 用量翻倍（到 2027 年 1 月 3 日），按量付费的 Key 享受不到。第二，Claude Code 有些功能其他客户端只做到一部分，比如 hooks、memory 文件和它自己的权限模型，切之前先确认你的工作流是否依赖。第三，每个客户端都有自己的怪脾气：Codex CLI 要 Responses 协议，Cline 与 Zoo Code 强制原生 tool calling，Aider 要 `openai/` 前缀；Poixe 主域名 120 秒断请求，超时别用默认值，调到 120 以下。

反过来的好处是：一个 Key 可以规划用 `claude-opus-5-5`、批量改用 `gpt-6-luna`、长上下文用 `gemini-helium`，换客户端不用再开账号。Claude Code 本身也能这么用——`ANTHROPIC_BASE_URL=https://api.poixe.com`，不订套餐也行——所以这里的「平替」指的是换客户端，而不是被某一家绑死。

## 五分钟清单

1. 按上表选一个客户端，从官方仓库装。
2. 在 Poixe 建 Key，充 $5。
3. 填 base URL（OpenAI 兼容工具带 `/v1`，Anthropic 不带）。
4. 从 `/v1/models` 抄模型 ID，主模型之外再配一个便宜的弱模型做摘要。
5. 先看仪表盘日志里那条请求，再去相信聊天窗口的回复。

## 参考来源

- GitHub REST API：`openai/codex`、`anomalyco/opencode`、`cline/cline`、`RooCodeInc/Roo-Code`、`Aider-AI/aider`、`continuedev/continue`、`QwenLM/qwen-code`、`aaif-goose/goose`（星数与许可证，2026-12-22 查询）
- Claude 定价：https://claude.com/pricing
- Codex CLI 仓库与文档：https://github.com/openai/codex · https://code.claude.com/docs/en/overview
- OpenCode 产品页：https://opencode.ai/product
- Aider OpenAI 兼容 API：https://aider.chat/docs/llms/openai-compat.html
- Continue 配置参考：https://docs.continue.dev/reference
- Qwen Code 认证文档：https://github.com/QwenLM/qwen-code/blob/main/docs/users/configuration/auth.md
- Poixe AI 模型列表与价表（2026-12-22）：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://docs.poixe.com · https://poixe.com/pricing

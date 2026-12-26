---
title: "Poixe 免费模型能接进 Claude Code / Codex CLI 吗？三个接口实测：只有 Chat Completions 认"
pubDatetime: 2026-12-26T19:25:00Z
modDatetime: 2026-12-26T19:25:00Z
description: "`:free` 免费模型只在 /v1/chat/completions 响应。同一个免费模型分别发到 Anthropic Messages 和 OpenAI Responses，都返回 400「Free models are only available via /v1/chat/completions.」。哪些编程工具能用、哪些不能，以及 Claude Code / Codex CLI 真正该用的 CLI2API 免费额度。"
tags: [claude-code, codex-cli, free-models, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/poixe-free-models-claude-code-codex-cover.png"
---

![Poixe 文档 Claude Code 配置页](../../../assets/images/blog/poixe-free-models-claude-code-codex-cover.png)

*Poixe 的 Claude Code 教程：前提是「支持 Anthropic Messages 协议的令牌」。免费模型不走这条路，只在 Chat Completions 响应。截图 2026-12-27。*

有两件事同时成立，但拼不到一起：Poixe 有 80 个能调的 `:free` 免费模型 ID；Claude Code 和 Codex CLI 又都乐意接任何自定义 base URL。真拼起来，你会拿到一个 400。

规则写在 Poixe 自己的模型命名文档里：`:free` 后缀**只能走 OpenAI Chat Completions 接口**（其他协议暂未适配），而且 `:free` **只能走默认路由**、不能指定厂商。我们没只信这句话，直接打了三个接口。

![Poixe 文档 ::free 后缀规则](../../../assets/images/blog/poixe-free-models-claude-code-codex-2.png)

*Poixe 文档「模型命名」页：`:free` 的三条规则——不是所有模型都支持、只能默认路由、只能 Chat Completions。截图 2026-12-27。*

## 实测：同一个免费模型，三个接口

测试时间 2026-12-27 03:09–03:12 CST，同一个提示（「Reply with one word: OK」）、输出上限 8–16 token、同一个 API key：

| 接口 | 模型 | 状态码 | 响应正文 |
| :--- | :--- | ---: | :--- |
| `POST /v1/chat/completions` | `gpt-4o-mini:free` | 200 | `OK`（返回 model 为 `gpt-4o-mini-2024-07-18`） |
| `POST /v1/messages` | `claude-sonnet-4-5-20250929:free` | 400 | `Free models are only available via /v1/chat/completions.` |
| `POST /v1/messages` | `claude-sonnet-4-20250514:free` | 400 | 同上 |
| `POST /v1/responses` | `gpt-4o-mini:free` | 400 | 同上 |

报错非常一致：`invalid_request_error`，source 是 `system`，不是上游抖动。也就是说，按 Anthropic 协议或 Responses 协议说话的客户端，根本摸不到免费池。

## 那哪些编程工具能用免费模型？

| 工具 | 对接自定义服务时说的协议 | `:free` 能不能用 |
| :--- | :--- | :--- |
| Claude Code | Anthropic Messages | ✗（上面那个 400） |
| Codex CLI | OpenAI Responses（`wire_api = "responses"`） | ✗（同上） |
| Cline / Roo Code / Kilo Code | OpenAI Compatible → Chat Completions | ✓ |
| Aider | `openai/` + 自定义 base URL → Chat Completions | ✓ |
| OpenCode | OpenAI 兼容 provider → Chat Completions | ✓ |
| Cherry Studio / Chatbox / LobeHub | Chat Completions | ✓ |
| Grok Build（原 Cursor）、Zed、Continue | OpenAI 兼容 base URL | ✓ |

但就算 Chat Completions 能用，免费池的上限也决定了它只适合聊天客户端：**单次输入 4,000 token 封顶**，配额是 2 rpm / 每天 5 次（大杯）或 20 rpm / 每天 50 次（小杯），而且我们测的那个 Claude 免费 ID 还两次返回了 503 `model_overloaded`。

## Claude Code / Codex CLI 该用的，是另一组免费额度

免费模型页下面还有一组标着 **CLI2API** 的免费资源，专为编程 Agent 设计，未充值（Level 0）和已充值（Level 1–3）额度相同：

| 组 | 每分钟 | 每天 | Token 额度 |
| :--- | ---: | ---: | :--- |
| CLI2API · Claude Code（Anthropic Messages） | 10 | 200 | 10 万/分，200 万/天 |
| CLI2API · Codex（OpenAI Responses） | 20 | 1,000 | 20 万/分，1,000 万/天 |

2026-12-27 03:15 CST 实测，四个模型全部 200：

- `POST /v1/messages` → `claude-sonnet-4-6`、`claude-haiku-4-5-20251001`
- `POST /v1/responses` → `gpt-5.4`、`gpt-5.4-mini`

配置就是文档里那几行。Claude Code：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # Anthropic 路径不带 /v1
export ANTHROPIC_API_KEY=$POIXE_API_KEY
```

Codex CLI 的 `~/.codex/config.toml`：

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

## 「自己转一层协议行不行？」

原理上可以：本地起个代理（LiteLLM、claude-code-router，或者几十行 FastAPI），对外收 Anthropic Messages，对内转发成 `/v1/chat/completions` 并带上 `:free` 名字。但两个硬天花板让它只能当演示：

1. **4,000 输入 token。** 编程 Agent 一轮对话里系统提示、工具定义、文件片段加起来通常远超这个数，网关会直接 400「The number of input tokens exceeds the maximum allowed for the free model.」
2. **每分钟 2–20 次、每天 5–50 次。** 跑一次脚本化测试够用，跑读三个文件的 Agent 循环不够。

所以：想「便宜地用 Claude Code」，上面那组 CLI2API 才是正路；想「用免费模型跑 Claude Code」，目前免费聊天池只说 Chat Completions。

## 顺手发现两处过期 ID

测的过程里，官方两处「教你配 CLI」的页面默认模型都已经调不通了：

- Claude Code 教程里写的是 `ANTHROPIC_MODEL=claude-3-5-haiku-20241022`；
- 免费模型页示例默认选中 `claude-3-5-haiku-20241022:free`。

两个都会返回 400「The model you requested has been deprecated. Please choose another model.」先把它们换成当前 ID（Claude Code 用 `claude-sonnet-4-6` 走 `/v1/messages`；快速烟雾测试用 `gpt-4o-mini:free`），再排查你自己的配置。

## 参考来源

- [Poixe 文档 — 模型命名（`:free` 后缀规则）](https://docs.poixe.com/cn/api-reference/introduction/model-naming)
- [Poixe 文档 — Claude Code（Anthropic Messages 前提、环境变量配置）](https://docs.poixe.com/cn/use-cases/code/claude-code)
- [Poixe 文档 — Codex CLI（`wire_api = "responses"`、config.toml）](https://docs.poixe.com/cn/use-cases/code/codex)
- [Poixe 文档 — OpenCode](https://docs.poixe.com/cn/use-cases/code/opencode)
- [poixe.com/products/free](https://poixe.com/products/free) — 大杯 / 小杯 / CLI2API 配额卡，采集于 2026-12-27 03:00 CST
- 自测请求 `https://api.poixe.com/v1/chat/completions`、`/v1/messages`、`/v1/responses`，2026-12-27 03:09–03:15 CST
- `https://api.poixe.com/v1/models` — 188 个 ID、无一带 `:free`，2026-12-27 03:10 CST

---
title: "Codex app 和 Codex CLI 有什么区别：同一份 config.toml、同一个 API Key，该用哪个（2026 年 12 月）"
pubDatetime: 2026-12-26T09:20:00Z
modDatetime: 2026-12-26T09:20:00Z
description: "Codex 现在有两个入口：终端里的 Codex CLI 和 ChatGPT 桌面应用里的 Codex（也就是大家说的 Codex app）。两者读同一份 ~/.codex/config.toml，都支持 ChatGPT 登录或 API Key 登录，也都能接中转网关。真正的差别在并行任务、定时、无头服务器，以及 API Key 用不了的云端功能。"
tags: [codex, cli, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-app-vs-codex-cli-cover.png"
---

![OpenAI 的 ChatGPT 桌面应用，Codex app 就在这个应用里](../../../assets/images/blog/codex-app-vs-codex-cli-cover.png)

*OpenAI 文档里它叫 ChatGPT desktop app；大家口中的「Codex app」就是在这个应用里跑 Codex。图：OpenAI*

Codex 早就不是一个程序了。终端里有 `codex`，IDE 里有 Codex 面板，ChatGPT 桌面应用里也有一个 Codex。按 OpenAI 官方文档的说法，这是同一个 agent 的三个入口：同一批模型、同一个 `~/.codex` 目录、同一份 `AGENTS.md`，而且登录方式也一样——ChatGPT 账号或 API Key，两个入口都支持。

所以「Codex app 和 Codex CLI 有什么区别」这个问题，重点不是谁更正统，而是哪种入口适合你的工作方式，以及当你用 API Key 按量付费而不是买 ChatGPT 套餐时，会少掉哪些功能。

## Codex app vs Codex CLI 对照表

| | Codex CLI | Codex app（ChatGPT 桌面应用里的 Codex） |
|---|---|---|
| 界面 | 终端界面；`codex exec` 可写进脚本和 CI | 可视工作区：项目、对话、文件预览、内置浏览器 |
| 安装方式 | `npm install -g @openai/codex`、Homebrew 或 release 二进制 | 装 ChatGPT 桌面应用（macOS、Windows、Linux） |
| 并行任务 | `--worktree`、`codex fork` | 内置 worktree 和 Git 工具 |
| 定时执行 | 自己配 cron + `codex exec` | 应用里的定时任务 |
| 无头服务器 / SSH | 可以 | 不行 |
| 登录方式 | ChatGPT 登录或 API Key | ChatGPT 登录或 API Key |
| 用 Key 的计费 | 按 API 价、按 token | 按 API 价、按 token |

两个入口都读 `~/.codex/config.toml`，共用 `AGENTS.md` 和 MCP 配置。桌面应用适合同时盯三个任务；CLI 适合放进脚本、容器，或者只能通过 SSH 连的机器。

## 两边都能用 API Key 吗？

能，而且官方文档把两边的路径分开写了。

CLI：

```bash
printenv OPENAI_API_KEY | codex login --with-api-key
codex login status
```

桌面应用：在未登录界面选 **Sign in another way**，粘贴 Key，点继续。IDE 扩展里对应的是「Use API Key」。

用 Key 登录后按 API 价按量计费，不再占用 ChatGPT 套餐额度。代价写在官方功能表里：API Key 这一列下，**Codex cloud 不可用**，GitHub PR 自动审查、Slack 集成、ChatGPT 网页版的多步任务、网页版内置浏览器也都不可用。

本地功能则照旧可用：Codex CLI、桌面应用的本地对话、`/review`、自动审批审查、定时任务、worktree 与 Git 工具、本地环境与可重复操作、SDK 和 `codex exec`。

![OpenAI 价格页里的 API Key 方案卡：CLI、SDK 或 IDE 扩展，没有云端功能，按 API 价计费](../../../assets/images/blog/codex-app-vs-codex-cli-2.png)

*OpenAI 价格文档里的 API Key 方案卡：本地 Codex 可用，云端功能没有，按 API 价计费。图：OpenAI*

## 让两个入口都走中转

桌面应用、CLI、IDE 扩展都支持自定义模型提供商，所以一份配置就够：

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

```bash
echo 'export K_CODEX="你的 Poixe Key"' >> ~/.bashrc
source ~/.bashrc
```

三个容易踩的点：`base_url` 要带 `/v1`；`wire_api = "responses"` 必须写，Codex 用的是 Responses 协议，不是 Chat Completions；`env_key` 填的是环境变量名，不是 Key 本身。

模型 ID 以网关返回为准。2026 年 12 月 26 日实测 `curl -s https://api.poixe.com/v1/models` 共 188 个模型，其中 6 个是 Codex 系列（`gpt-5.3-codex`、`gpt-5.2-codex`、`gpt-5.1-codex`、`gpt-5.1-codex-mini`、`gpt-5.1-codex-max`、`gpt-5-codex`）。平台大部分对话模型按官方价 0.8 倍计费，少数通道不同，充值前以 [poixe.com/pricing](https://poixe.com/pricing) 为准，充值在账单页完成。

## 几个反方提醒

- **云端功能必须用 ChatGPT 登录。** 如果你的流程依赖 Codex cloud、GitHub PR 审查或 Slack，光有 API Key 不够。做法是留两个登录：云端用套餐，本地用 Key。
- **两个入口的登录缓存不是同一份。** 文档写明 CLI 和 IDE 扩展共用一份缓存，桌面应用自己的凭据存在 `~/.codex/auth.json`（或系统钥匙串）。这个文件要像密码一样对待。
- **定时任务只在应用运行的地方跑。** 用 Key 时桌面应用的定时任务是本地执行的，笔记本合盖就会漏跑；服务器上请用 cron 加 `codex exec`。
- **桌面应用不是 npm 装的。** 它跟 ChatGPT 桌面应用一起安装和更新，所以无头 Linux 机器只能上 CLI。
- **模型名不是别名。** 中转网关的 ID 是 `gpt-5.2-codex` 这种具体名字，教程里的 alias 可能直接报找不到模型。

## 怎么选

- 脚本、CI、SSH、服务器：选 **Codex CLI**。
- 一个窗口里并行几个任务、边看 diff 边审：选 **桌面应用**。
- 想两者兼得：两个都装，共用一份 `config.toml`，按任务切换入口。

## 参考来源

- [OpenAI 文档：Authentication](https://learn.chatgpt.com/docs/auth) — 各入口登录方式、登录缓存、自定义模型提供商
- [OpenAI 文档：Pricing 与功能可用性](https://learn.chatgpt.com/docs/pricing) — API Key 方案卡与 Plan 功能矩阵
- [OpenAI 文档：ChatGPT desktop app](https://learn.chatgpt.com/docs/app)
- [OpenAI Codex CLI](https://developers.openai.com/codex/cli) 与 [openai/codex](https://github.com/openai/codex) 仓库
- [Poixe 文档：Codex CLI](https://docs.poixe.com/en/use-cases/code/codex) — config.toml、环境变量与模型建议
- `https://api.poixe.com/v1/models` — 查询于 2026-12-26：188 个模型 ID，其中 6 个含 codex
- [poixe.com/pricing](https://poixe.com/pricing)

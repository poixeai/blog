---
title: "CC Switch 教程：Claude Code、Codex 一键切换 API 中转，还能把 19 个编程 CLI 的模型聚合到一起（2026 年 12 月）"
pubDatetime: 2026-12-26T04:20:00Z
modDatetime: 2026-12-26T04:20:00Z
description: "CC Switch 是一个免费的 Tauri 桌面应用：给 Claude Code、Codex、Gemini CLI、Grok Build 等 19 个编程 CLI 一键切 API 供应商，顺手管 MCP、Skills、Prompts，还能在本地做协议转换、模型聚合和用量统计。2026 年 12 月 26 日查到 164,084 star，v4.0.62 于 12 月 25 日发布。附安装步骤和 Poixe AI 自定义供应商要填的字段。"
tags: [claude-code, codex-cli, api-gateway, dev-tools]
draft: false
ogImage: "../../../assets/images/blog/cc-switch-claude-code-provider-switching-cover.png"
---

![CC Switch 主界面：Claude Code 的供应商卡片列表，含 Kimi For Coding、DeepSeek、Claude Official、Codex、xAI 等，带额度徽章和 Direct / Routing / Aggregation 三个标签](../../../assets/images/blog/cc-switch-claude-code-provider-switching-cover.png)

*CC Switch 4.0 的 Claude Code 页面：每张供应商卡片带额度或余额，顶部是直连 / 路由 / 聚合三个标签。截图来自 [farion1231/cc-switch](https://github.com/farion1231/cc-switch) 仓库 README。*

装了三个编程 Agent，就有三套配置格式：Claude Code 是 `settings.json`，Codex 是 `config.toml`，其他的是 `.env` 加 YAML。每换一次中转、每换一个模型，都要手改其中一个文件，还要小心别把之前写的 hooks 覆盖掉。

**CC Switch**（`farion1231/cc-switch`）把这堆活收进一个桌面应用。我们 **2026 年 12 月 26 日** 查 GitHub API 时它是 **164,084 star**，最新版本 **v4.0.62 发布于 2026 年 12 月 25 日**。免费、跨平台、Tauri 2 写的，覆盖 **19 个工具**、**90+ 供应商预设**。

## 它到底管什么

| 工具 | 供应商模式 | 本地路由 | 聚合 |
|---|---|---|---|
| Claude Code | Switch | ✓ | ✓ |
| Claude Desktop | Switch | ✓ | ✓ |
| Codex | Switch | ✓ | ✓ |
| Gemini CLI | Switch | ✓ | – |
| Grok Build | Switch | ✓ | – |
| Antigravity | Switch | ✓ | ✓ |
| OpenCode、Hermes、Pi、Kimi Code、MiniMax Code、DeepSeek Harness、Oh My Pi、GitHub Copilot CLI、Qoder CLI、WorkBuddy、CodeBuddy CLI、ZCode、OpenClaw | Coexist | – | – |

两种模式要分清：**Switch** 类工具同一时刻只有一个激活的供应商，主界面或托盘里点一下就切；**Coexist** 类是把多家供应商同时写进工具自己的配置里，切换在工具内部完成。第一次启动时，CC Switch 会把 Claude Code、Codex、Gemini CLI、Grok Build、Antigravity 现有的配置自动导入成名叫 `default` 的供应商，不会丢东西。

## 安装

| 平台 | 命令 / 文件 |
|---|---|
| macOS 12+ | `brew install --cask cc-switch` |
| Arch Linux | `paru -S cc-switch-bin` |
| Ubuntu 22.04+ / Debian 12+ | `CC-Switch-v4.0.62-Linux-x86_64.deb`（有 arm64 版） |
| Fedora 等 RPM 系 | `.rpm` 或 `.AppImage` |
| Windows 10+ | `.msi` 或便携版 `.zip`（有 arm64 版） |

Linux 要求 glibc 2.35+ 和 WebKitGTK 4.1，RHEL / Rocky / Alma 8–9 目前不支持。

## 把 Poixe AI 加成自定义供应商

添加面板支持按名称和域名搜预设，还会把同一家的不同套餐、不同地区合并成一行。如果你的中转没被收录，就选自定义配置。Claude Code 端要填的就是平时手写的那三行：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com     # Anthropic Messages 协议，不带 /v1
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
```

Codex 端走 OpenAI 兼容入口，key 放在环境变量里：

```toml
model_provider = "poixe"
model = "gpt-5.2-codex"

[model_providers.poixe]
name = "poixe"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "POIXE_API_KEY"
```

Poixe 的 `/v1/models` 在 2026 年 12 月 26 日返回 188 个模型 ID，多数按平台 **8.0 折**计费。好用的一点是：切换时只替换 endpoint、key、模型这三项，你自己加的插件、hooks、MCP 服务器和注释都留在原文件里，改之前还会自动备份。Claude Code 不用重启就生效；Codex、Gemini CLI、Grok Build 需要开一个新终端。

![CC Switch 的 Codex 聚合模式页面：OpenAI Official 作为默认供应商，另外挂了 6 家供应商，共 13 个模型](../../../assets/images/blog/cc-switch-claude-code-provider-switching-2.png)

*聚合模式下的 Codex 页面：1 个默认 + 6 个已添加供应商，13 个模型进同一个选择器。*

## 本地路由和聚合，以及缓存这个坑

**本地路由**会在你本机起一个代理，在 Anthropic Messages、OpenAI Chat Completions、OpenAI Responses、Gemini 原生协议之间互转——于是 OpenAI 格式的中转能拿来跑 Claude Code，Claude 中转能跑 Codex。还能给每个工具配故障转移队列和熔断。两个限制：官方供应商不能走路由（Codex 的 OpenAI Official 例外）；退出 CC Switch 时会写回直连配置，所以靠路由跑就得让程序一直开着。

**聚合**是把几家供应商的模型并进一个列表，Claude Code（2.1.243 及以上）、Codex、Claude Desktop、Antigravity 都支持，请求按你选的模型发给对应供应商。注意聚合不带故障转移，而且会话中途换模型会让新模型重建 prompt cache，切换后的第一轮会比平时贵。

## 用量、额度和几个不得不说的问题

Usage 页面不开路由也能用：它解析各工具的本地会话日志，统计请求数、token、缓存命中率、输出速度、按供应商和模型的支出，还有全年热力图。供应商卡片上直接显示订阅额度（"5-hour 94% left"）或 API 余额，覆盖 Claude、ChatGPT、Gemini、SuperGrok、Kimi、智谱 GLM、MiniMax、火山方舟、DeepSeek、OpenRouter 等。单模型价格可以从 models.dev 导入。

README 里没写在显眼处、但你该知道的三件事：

- **这个仓库靠中转商赞助挣钱。** README 里排了十几块赞助位，有的直接喊"官方价 38%"。预设收录不等于推荐。
- **Accounts（Beta）面板会把订阅账号代理给其他工具用**（Claude、ChatGPT、Copilot、xAI、Kimi Code）。CC Switch 自己的 README 也提醒：在官方客户端之外使用订阅可能违反厂商条款。
- **迭代非常快。** v4.0.62（12 月 25 日）修了两个 Codex 会话 bug——开着 Codex 迁移会话历史后对话丢失、聚合里的旧模型不可用时整个会话卡死——还有一个保存正在使用的 Codex 供应商会清掉你选过的设置的毛病。想稳的话，锁死一个大版本。

只用着一个 CLI、一个供应商的话，这工具跟你没关系；手上有两个 CLI、两家中转来回切的话，它能替掉一整个文件夹的手改配置。

## 参考来源

- [CC Switch README 与功能矩阵](https://github.com/farion1231/cc-switch) — 2026 年 12 月 26 日读取
- [CC Switch v4.0.62 发布说明](https://github.com/farion1231/cc-switch/releases) — 2026 年 12 月 25 日发布
- [GitHub API 仓库元数据](https://api.github.com/repos/farion1231/cc-switch) — 2026 年 12 月 26 日查询，164,084 star
- [CC Switch 用户手册](https://github.com/farion1231/cc-switch/blob/main/docs/user-manual/en/README.md) — 路由、聚合、MCP 与会话文档
- [Poixe AI 文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols.md)、[Claude Code 教程](https://docs.poixe.com/cn/use-cases/code/claude-code.md)
- [Poixe AI 模型列表接口](https://api.poixe.com/v1/models) — 2026 年 12 月 26 日 188 个 ID
- [Poixe AI 价格页](https://poixe.com/pricing)

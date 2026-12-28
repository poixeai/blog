---
title: "free-claude-code 怎么用：免费跑 Claude Code，61 家模型、每月 13 亿免费 token（2026）"
pubDatetime: 2026-12-28T03:25:00Z
modDatetime: 2026-12-28T03:25:00Z
description: "GitHub 82,420 star 的 free-claude-code（Alishahryar1/free-claude-code）怎么用：本地代理把 Claude Code 接到 61 家模型商、README 称每月合计 13 亿免费 token。三步安装、默认模型、四个 API 端口、不氪金路线和几个没人说的坑，外加单 key 中转的对比。"
tags: [claude-code, free-models, open-source, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/free-claude-code-fcc-cover.png"
---

![free-claude-code 项目 README 截图：Claude Code 通过本地代理调用模型](../../../assets/images/blog/free-claude-code-fcc-cover.png)

*项目自己放的截图：Claude Code 连的是 FCC 本地代理，请求被转发到你配置的模型商。*

「不订阅能不能用 Claude Code」是今年搜得最多的问题之一，而大家指的项目就是 [Alishahryar1/free-claude-code](https://github.com/Alishahryar1/free-claude-code)。它不小：**2026 年 12 月 28 日**查 GitHub API，**82,420 star**、12,696 fork、569 个 open issue，最后一次推送是 12 月 26 日。

先说清楚它不是什么：不是破解，也不给免费 Claude。它是一个本地 Python 代理，收下 Claude Code 发来的 Anthropic 格式请求，转给你选的那家模型——多数人用的是各家免费额度的模型。

## 这仓库到底是什么

| 项目 | 数值（GitHub API，2026-12-28） |
|---|---|
| 仓库 | `Alishahryar1/free-claude-code` |
| star / fork | 82,420 / 12,696 |
| 语言 | Python |
| 许可 | AGPL v3（README 徽章） |
| 支持的客户端 | 12 个（Claude Code、Codex、Pi、OpenCode、Cline、Hermes、Aider、Antigravity CLI、Grok Build、Muse Code、DeepSeek Harness、VS Code Chat） |
| 支持的模型商 | 61 家 |
| 宣称的免费额度 | 合计每月 1.3B+ token |
| 对外协议 | Anthropic Messages、OpenAI Chat Completions、OpenAI Responses、Gemini `generateContent` |

13 亿 token 是各家的免费额度加起来的总数：NVIDIA NIM、Groq、Google AI Studio、OpenRouter 免费池、Cerebras 等。每一家的 key 还是你自己去注册，限速也各自算。FCC 省掉的是接线的活：一个后台界面、一个 `MODEL` 设置、自动重试、模型和多 key 自动回退。README 也写得很直白：免费额度「可能随时变化」，某家条款不再允许接入时项目会移除该集成。

## 怎么装、怎么跑（照 README）

```bash
# macOS / Linux
curl -fsSL "https://raw.githubusercontent.com/Alishahryar1/free-claude-code/main/scripts/install.sh" | sh

# 1. 起本地服务，日志里会打印 Admin UI 地址
fcc-server

# 2. 在 Admin UI 里添加一家的 key（默认教程是 NVIDIA NIM），选模型，点 Apply
# 3. 通过代理启动 Claude Code
fcc-claude
```

Windows 有 PowerShell 安装脚本和托盘图标。文档里 NVIDIA NIM 的默认模型是 `nvidia_nim/nvidia/nemotron-3.5-super-vl-120b-a12b`，在 Claude Code 自带的 `/model` 选择器里能直接换成别的 FCC 模型。

![free-claude-code 的 Admin UI 截图：每个模型商卡片显示可用模型数](../../../assets/images/blog/free-claude-code-fcc-2.jpg)

*仓库里的 Admin UI：每张卡片显示发现了多少模型；key 存在 `~/.fcc/.env`。*

要给别的客户端用，代理监听在 `http://127.0.0.1:8082`：OpenAI 客户端填 `http://127.0.0.1:8082/v1`，Anthropic 和 Gemini 客户端用不带 `/v1` 的根地址。另外它有自定义模型商表单——base URL、可选 key、API 格式，模型 ID 留空就自动从 `/v1/models` 发现。

## 没人提的几个坑

- **你没有在用 Claude。** Opus、Sonnet、Haiku 在这里只是选择器里的档位名，请求发往你选的那家模型。效果全看那模型本身和它的工具调用能力。
- **免费额度会失效。** 13 亿 token 是 61 份各自变动的配额，把它当上限，别当承诺。
- **只从官方仓库装。** README 专门警告了同名山寨仓库和 issue 里贴的命令。star 到这个量级，这种提醒不是客套。
- **省 token 插件是可选项。** 安装时会问要不要加 RTK 和 Headroom，项目称最多省 90% token。它们会改变模型看到的内容，先在闲仓库试。
- **订阅登录是灰色地带。** 把 Claude Pro/Max 登录塞进 API 代理违反 Anthropic 条款；FCC 自己的路线是免费档 API key 和开源模型，不是你的订阅 cookie。

## 更省事的路：一个中转 key

如果你想把一堆免费额度薅起来又不介意本地多跑一个服务，FCC 很合适。如果你只是想让 Claude Code 别再要订阅，中转只要一段配置。

Poixe AI 的 Anthropic 兼容入口是 `https://api.poixe.com`（不带 `/v1`，Claude Code 自己会拼 `/v1/messages`）。在 `~/.claude/settings.json` 里写好 `ANTHROPIC_BASE_URL`、`ANTHROPIC_AUTH_TOKEN`，把 `ANTHROPIC_API_KEY` 置空，同一个 CLI 就按 token 计费：**官方价 8 折**、**$5 起充**，2026 年 12 月 28 日 `/v1/models` 共 188 个模型 ID，站内免费页称一半以上模型免费。

| | free-claude-code | Poixe 中转 |
|---|---|---|
| 安装 | Python 代理 + 安装脚本 | 三个环境变量 |
| 要几个 key | 61 家，自己逐个注册 | 一个 |
| 价格 | 各家的免费配额 | 官方价 × 0.8 |
| 适合 | 攒免费额度、同一个代理里跑 Codex/Cline/Aider | Claude Code、Codex CLI 共用一个稳定入口 |

两条路都是花不到 $20/月的正经做法。FCC 优化的是「免费」，中转优化的是「可预期」。你离开订阅的原因，决定你该选哪条。

## 参考来源

- GitHub 仓库与 API：https://github.com/Alishahryar1/free-claude-code、`https://api.github.com/repos/Alishahryar1/free-claude-code`（2026-12-28 查询）
- README（特性、安装、模型商清单、API 端口）：https://raw.githubusercontent.com/Alishahryar1/free-claude-code/main/README.md
- Anthropic Claude Code 安装文档（订阅要求）：https://code.claude.com/docs/en/setup
- Poixe AI：https://poixe.com/pricing、https://docs.poixe.com、`https://api.poixe.com/v1/models`（2026-12-28 查询）

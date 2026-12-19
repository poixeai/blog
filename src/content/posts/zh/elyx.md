---
title: "Elyx 上手：设计稿变成 .elyx 纯文本，Claude Code 和 Codex 直接改界面（2026 年 12 月）"
pubDatetime: 2026-12-19T20:11:00Z
modDatetime: 2026-12-19T20:11:00Z
description: "Elyx 2026-12-17 正式出测试版：一套 .elyx 设计标记语言 + 跨平台编辑器 + 免费 CLI，Claude Code / Codex 用插件就能读写设计文件。含 Elyx 自定义模型提供商接入 Poixe AI 的填法、价格（免费 / €20 Pro）与平台限制。"
tags: [elyx, design-tools, coding-agents, claude-code, poixe]
draft: false
ogImage: "../../../assets/images/blog/elyx-cover.png"
---

![Elyx 官网首页：Design should live where your product gets made](../../../assets/images/blog/elyx-cover.png)

*Elyx 官网首页（截图，2026-12-20）。编辑器、.elyx 格式和 CLI 免费，Pro 是每席位每月 20 欧元。*

Elyx 在 2026 年 12 月 17 日正式结束测试（launch 帖署名「The Elyx team」），观点很直：设计文件应该是仓库里的纯文本，而不是躺在云端、由限流的 MCP 服务器隔着的孤岛。原帖的说法是，Agent 得挤过「一根又窄又限流的 MCP 吸管」写设计，另一个 Agent 再顺着同一根吸管吸回来做实现。Elyx 的答案是给产品设计做一门自己的标记语言——`.elyx` 文件，一个能无限画布查看编辑的桌面编辑器，以及一个任何 Agent 都能调用的免费 CLI。

1.0.1 在 12 月 17 日随发布上线，1.0.2 在 18 日跟进，加了 Amazon Bedrock 作为模型提供商、不订阅 Pro 也能建分享链接、Quick Model 等。GitHub 上的 `elyx-design/agents` 仓库（MIT，2026-12-20 查询 33 star）放着技能和插件。

## Elyx 到底是什么

三块：

- **一门语言。** `.elyx` 是可读纯文本，包含 frame、text、shape、import、组件、token 和 override，能在 Git 里干净地 diff，就放在代码旁边。文档里的例子会 `import "./tokens.elyx"`，也能直接引入 `PlayButton.tsx` 这样的 React 组件。
- **一个编辑器。** 原生画布应用，支持 macOS（26 及以上、仅 Apple 芯片）、Windows x64 和 Linux（AppImage）。可以直接把仓库里的 React 组件渲染到画布上，不做转换；设计和代码共用同一套图片、资源和字体。
- **一个 CLI。** `npm install --global @elyx-design/cli`（需要 Node.js 24 及以上）。不用开编辑器就能校验、格式化、查看、渲染和导出 `.elyx`，所以 CI 和远程 Agent 都能用。

对开发者最有意思的是 CLI：`elyx diagnostics` 把解析、求值、导入和 lint 问题以 JSON 输出，发现问题就返回退出码 1，`elyx diagnostics || exit 1` 可以直接进 CI；`elyx tree` / `elyx find` 返回解析后的图层树和几何信息；`elyx render` 输出 PNG，支持 `--scale 2` 或 `--context appearance=dark`；`elyx css` / `elyx tokens` 把 token 导出给代码；`elyx man` 自带一份给 Agent 查的语言手册。

## 外面的 Agent 怎么接管它

Elyx 发了两个技能：`elyx`（读写、校验、渲染、评论）和 `elyx-code`（设计和网页代码互转）。按 Agent 一行装好：

```bash
# Claude Code
claude plugin marketplace add elyx-design/agents
claude plugin install elyx@elyx

# Codex（登录 shell 的 PATH 里要有 Node.js 22+）
codex plugin marketplace add elyx-design/agents
codex plugin add elyx@elyx

# 任意支持 Agent Skills 格式的 Agent
npx skills add elyx-design/agents --skill '*'
```

Cursor 走 Customize → From GitHub Repository 导入同一个仓库。注意一点：在 Agent 应用里把 `.elyx` 当画布看，目前只有 Codex 插件支持，Claude Code 插件只包含这两个技能。

## 编辑器里的 Agent 用你自己的模型

这里就是 Poixe AI 这类中转站的位置。Elyx 中间没有自己的 AI 订阅，内置 Agent（Pro 里叫 **Jets**）跑在你配置的提供商上：可以用浏览器登录 Claude、ChatGPT、SuperGrok 或 X Premium 订阅，也可以填 Anthropic、OpenAI、xAI 的 API Key；1.0.2 又加了 Amazon Bedrock。

其他服务走文档里的 **Add Custom Provider**（自定义模型提供商）：「任何支持 OpenAI Chat Completions 或 Responses API 的服务器都能用」。填一个名字、Base URL、选 Wire API、加 API Key 和需要的 Headers，点 **Fetch Models** 让它去问服务器有哪些模型，点 **Test** 在保存前测通。

在 App Settings（⌘, / Ctrl+,）→ Agents → Model Providers 里：

| 字段 | Poixe AI 的填法 |
|---|---|
| Name | `Poixe AI` |
| Base URL | `https://api.poixe.com/v1` |
| Wire API | Chat Completions |
| API Key | 你的 Poixe Key |
| Headers | 不用填 |

然后点 **Fetch Models**，Poixe 会返回 186 个模型；Default Model 选一个，比如 `claude-sonnet-5-5`，点 **Test** 再保存。对话里的模型芯片可以随时切模型和思考档位：小修小改用便宜的，画新界面再用强的。

文档里有三个细节值得记：

- Key 加密存在本机，Agent 只认你在应用里配的凭据，不会读环境变量里的 API Key。
- 联网搜索走模型提供商自己的搜索工具；自定义提供商必须单独打开 Web search 才可用。
- 图片生成是另一套：GPT Image 要用 OpenAI 的 API Key（只登录 ChatGPT 不够），或者用 xAI 的 Grok Imagine；自定义提供商不负责生图。

![Elyx 官方文档 Set up a model provider：模型提供商表格与 Add Custom Provider 段落](../../../assets/images/blog/elyx-2.png)

*Elyx 官方文档 Agents 页（截图，2026-12-20）。Add Custom Provider 的说明就在表格下面。*

## 价格与限制

| 方案 | 价格 | 内容 |
|---|---|---|
| Free | €0 | macOS / Windows / Linux 编辑器、CLI、Claude Code 与 Codex 插件、画布上的 React 组件 |
| Pro | 每席位每月 €20 | 多个 Jet 同时干活、评论、Git worktrees；分享链接自 1.0.2 起登录即可用（不再需要 Pro） |

不开 Pro 时一次只能跑一个 Agent，其他的排队；Pro 的 Jets 可以并行，还能把大任务拆给子 Jet。发布帖说编辑器、格式和 CLI 对「所有 Agent 免费开放」，价格按席位每月计、欧元结算、走 Stripe。

平台要求比较硬：macOS 26 及以上且必须是 Apple 芯片（不支持 Intel Mac）、Windows x64、Linux 用 AppImage（文档写 x64，下载页也有 ARM64 版本）。Agent 执行 shell 命令在 macOS 走系统沙箱、Linux 用 Bubblewrap，Windows 上没有沙箱会显示「No shell」，要自己切到 YOLO。Agent 每次请求前会读项目里的 `AGENTS.md`（或 `CLAUDE.md`），Claude Code 和 Codex 那套项目约定可以原样复用。

## 在 Elyx 里跑 Poixe 的 Token 多少钱

Poixe AI 同时提供 OpenAI Chat Completions、Responses 和 Anthropic Messages 三种格式。2026-12-20 实测：`/v1/models` 共 186 个模型，其中约 106 个免费，官方价 8 折，$5 起充。

| 模型 ID | Poixe 每百万 Token（入 / 出） | 10 万入 + 1 万出 |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.012 |
| `deepseek-v4-flash` | $0.24 / $0.96 | $0.034 |
| `gemini-3.8-flash` | $0.60 / $3.00 | $0.090 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.240 |
| `claude-opus-5-5` | $3.20 / $16.00 | $0.480 |
| `gpt-6.3-astra` | $6.40 / $32.00 | $0.960 |

Elyx 还很新：1.0 才上线两天，插件仓库很小，macOS 只支持 Apple 芯片。但思路是自洽的——设计文件就是仓库里的文本，你已经在付钱的那些 Agent 可以直接照着设计改代码，不用再单独「交付」一次。

## 参考来源

- [Elyx 发布帖 Design should live where your product gets made](https://elyx.design/updates/launch)（The Elyx team，2026-12-17；三个判断、对 MCP 的批评、免费 CLI 与 Jets）
- [Elyx — Changelog](https://elyx.design/changelog)（1.0.1 于 2026-12-17、1.0.2 于 2026-12-18：Bedrock、分享链接免费、Quick Model）
- [Elyx — Agents](https://elyx.design/docs/ai/agents)（模型提供商、Add Custom Provider 的 Base URL / Wire API / Fetch Models / Test、权限、命令沙箱；更新 2026-12-16）
- [Elyx — Setting Up Elyx](https://elyx.design/docs/get-started/setting-up-elyx) 与 [What is Elyx?](https://elyx.design/docs/get-started/what-is-elyx)（系统要求、安装、CLI 与技能；更新 2026-12-16）
- [Elyx — Elyx CLI](https://elyx.design/docs/ai/elyx-cli) 与 [Elyx Skills & Plugin](https://elyx.design/docs/ai/elyx-skills-plugin)（命令列表、Node 24 要求、Claude Code / Codex / Cursor 安装；更新 2026-12-17/18）
- [Elyx 官网与定价](https://elyx.design/)（Free €0、Pro 每席位每月 €20；2026-12-20 核对）
- [elyx-design/agents 仓库](https://github.com/elyx-design/agents) 与 [GitHub API](https://api.github.com/orgs/elyx-design/repos)（MIT，33 star；2026-12-20 核对）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [Poixe 价格页](https://poixe.com/pricing)（186 个模型、约 106 个免费、8 折、$5 起充；2026-12-20 核对）
- 站内相关：[goose 自定义模型提供商配置](/blog/posts/zh/goose-custom-provider/)、[一把 Key 同时跑 Claude Code 和 Codex CLI](/blog/posts/zh/using-one-api-key-for-claude-code-and-codex-cli/)、[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)

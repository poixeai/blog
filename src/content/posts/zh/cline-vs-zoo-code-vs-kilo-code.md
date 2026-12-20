---
title: "Cline、Zoo Code、Kilo Code 怎么选：2026 三款 VS Code 编程 Agent 对比（自带 API Key）"
pubDatetime: 2026-12-20T03:20:00Z
modDatetime: 2026-12-20T03:20:00Z
description: "Cline、Zoo Code（Roo Code 后继）和 Kilo Code 都能填 OpenAI 兼容的 Base URL。对比平台、开源协议、托管额度、免费档和自定义 provider 配置；Cline 被 Replit 收购后 2027 年 1 月 15 日停掉自营额度，三款都能用同一把 Poixe AI Key。"
tags: [cline, zoo-code, kilo-code, coding-agents, comparison, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/cline-vs-zoo-code-vs-kilo-code-cover.png"
---

![Kilo Code 价格页：Free & Open Source、Teams $15/人/月、Enterprise](../../../assets/images/blog/cline-vs-zoo-code-vs-kilo-code-cover.png)

*Kilo Code 价格页（2026-12-20 截图）：扩展本身开源免费，平台、推理和云算力分开计费。*

VS Code 里装机量最大的三款开源编程 Agent——**Cline**、**Zoo Code**、**Kilo Code**——内核是一路货：侧边栏面板、读写文件和跑终端、支持 MCP，以及「模型自己带」的路线。三款都能填任意 OpenAI 兼容端点，所以一把 Poixe AI 的 Key（186 个模型 ID、官方价 8 折、$5 起充）三家都能用。

但 2026 年三家的归属和付费服务都变了。下面按 2026-12-20 查到的现状对比，最后给选择建议。

## 先看结论

| | Cline | Zoo Code | Kilo Code |
|---|---|---|---|
| 形态 | VS Code / JetBrains / CLI / 桌面端 | VS Code 扩展（Roo Code 的延续） | VS Code / JetBrains / CLI / 桌面端 |
| 开源协议 | Apache-2.0 | Apache-2.0 | MIT |
| GitHub star（2026-12-20） | 约 72.3k | 约 2.2k | 约 28.3k |
| 托管额度 | Cline credits 和 ClinePass **2027-01-15 结束** | 无，自己接 provider | Kilo Gateway 按厂商原价按量计费；Kilo Pass 送奖励额度 |
| 免费档 | 扩展免费，模型钱付给 provider | 免费，模型钱付给 provider | 平台免费，「Auto Free」走 Kilo Gateway 的免费模型 |
| 自定义 OpenAI 兼容 | 支持（`OpenAI Compatible`） | 支持（`OpenAI Compatible`，只支持原生工具调用） | 支持（`Custom provider`，三种协议可选） |
| CLI | 有 | 无（只有 VS Code 扩展） | 有（Kilo CLI 1.0） |
| 模式 / 编排 | Plan & Act、subagents、Agent Teams | Architect / Code / Debug / Orchestrator 多模式 | Agent Manager、多模式、Auto Model |

## Cline：生态最大，但自营计费要停了

**2026 年 12 月 16 日**，Replit 收购了 Cline。当天起新账号注册关闭；Cline credits 和 ClinePass 用到 **2027 年 1 月 15 日**，之后从各客户端的 provider 列表里消失；账号数据 2 月 12 日前删除。开源产品不受影响：VS Code 扩展、JetBrains 插件、CLI 和桌面端都是 Apache-2.0，本地跑，接任何模型 provider 都行。

所以 2026 年说「Cline」，指的就是 Agent 加你自己的 Key。它的 `OpenAI Compatible` 只要三个字段——Base URL、API Key、Model ID；Cline 自己算费用用的是它的价格输入框，想让显示的金额和账单对上，就填中转的折后价（Poixe 是官方价 80%）。Cline 社区最大，MCP / Hooks / Rules 那套功能最成熟，绝大多数教程都默认讲它，所以很多人电脑里本来就装着。

## Zoo Code：Roo Code 变成了什么

Roo Code 在 **2026 年 5 月 15 日**停服，仓库归档只读。社区 fork **Zoo Code** 接着维护同一个扩展，设置结构完全一样——API profiles、自定义模式，以及 Architect、Code、Debug、Orchestrator 这些模式都能直接带走。迁移就两步：Roo Code 里点 **Export**，Zoo Code 里点 **Import Settings**。

之后 Zoo 加了自己的东西：**Semble** 语义代码搜索、给长时间自动运行用的 **Destructive Command Guard**、更强的 Orchestrator 委派，还有更多 provider（自营 Zoo Gateway、Moonshot、Kimi Code 等）。文档很直白：Zoo 靠消耗 token 换质量（"trade tokens for quality"）。

配置和 Roo 一样：API Provider 选 `OpenAI Compatible`，Base URL 填 `https://api.poixe.com/v1`，再填模型 ID。文档里有一条硬限制：这条路**只用原生工具调用**，没有 XML 降级，模型必须实现 OpenAI 风格的 function calling。另外记得把 Model Configuration 填全（上下文长度、最大输出、输入输出价格），上下文填错是长任务失败最常见的原因。

![Zoo Code 文档欢迎页，安装按钮显示 134.6k 下载](../../../assets/images/blog/cline-vs-zoo-code-vs-kilo-code-2.png)

*Zoo Code 文档（2026-12-20 截图）：安装按钮显示 134.6k 次下载，文档说明它是 Roo Code 的延续。*

## Kilo Code：还在认真做网关的那家

Kilo Code 是三家里商业化最活跃的：MIT 协议、GitHub 约 28.3k star，覆盖 VS Code、JetBrains、CLI 和刚转正式版的桌面端。它的定价拆成三块：**平台套餐**（个人 Free，Teams $15/人/月，Enterprise 定制）、**AI 推理**、**云算力**。

推理这部分选项最多：**Auto Free**（在 Kilo Gateway 有免费模型时自动路由过去）、**BYOK**（Anthropic、OpenAI、Google、Azure、Bedrock 或自定义 provider）、Ollama/LM Studio 本地模型、**Kilo Gateway**（60+ 家厂商 500+ 模型，按厂商原价不加价）、**Kilo Pass**（月度额度订阅，最高 50% 奖励额度）。三家里只有它还保留面向个人的自营余额。

自定义 provider 对话框要填 Provider ID、显示名、Base URL、API Key 和模型，协议三选一：**OpenAI Compatible**、**OpenAI Responses**、**Anthropic Messages**。Poixe 选 `OpenAI Compatible` + `https://api.poixe.com/v1` 是对的；走 Anthropic 协议则是 `https://api.poixe.com`（不带 `/v1`）。Kilo CLI 读的是同一份 provider 配置，放在 `~/.config/kilo/kilo.json`。

## 该装哪一个

- **选 Cline**：要最大的社区、最多的教程，还要在 VS Code、JetBrains、CLI、桌面端都用同一套。只要记住 2027 年 1 月 15 日之后，模型账单完全归你的 provider。
- **选 Zoo Code**：你是从 Roo Code 过来的（两步迁移），喜欢 Architect/Code/Orchestrator 那套模式，或者想要一个纯本地、没有托管账号的 VS Code 扩展。
- **选 Kilo Code**：既要 IDE 也要 CLI，以后可能用托管网关或免费模型路由，或者想要一个原生支持 Chat Completions、Responses、Anthropic Messages 三种协议的扩展。

## 三款共用一把 Poixe Key

三处填的都是同样三个值：

1. **Base URL：** `https://api.poixe.com/v1`（OpenAI 兼容路线；Anthropic Messages 用 `https://api.poixe.com`）。
2. **API Key：** 在 `poixe.com/token` 拿的令牌。
3. **模型 ID：** `GET https://api.poixe.com/v1/models` 里的精确字符串，比如 `gpt-5.3-codex`、`claude-sonnet-5-5`、`gemini-3.8-flash`、`kimi-k3`、`deepseek-v4-flash`。

Poixe 按官方价 8 折从预付费余额里扣，$5 起充；186 个模型里约 106 个是免费模型，足够你先把三款都跑一遍、不花钱就选出顺手的。如果长任务在 120 秒左右断掉，把 Base URL 换成裸金属端点 `https://api-eu-central-1-dc8.poixe.com/v1`，没有 CDN 超时限制。

## 参考来源

- [Cline 文档 — Cline is joining Replit](https://docs.cline.bot/joining-replit)：时间线、额度 2027-01-15 结束、开源状态（2026-12-20 查）
- [Cline 文档 — OpenAI Compatible provider](https://docs.cline.bot/provider-config/openai-compatible)：Base URL、API Key、Model ID 字段（2026-12-20 查）
- [Kilo 价格页](https://kilo.ai/pricing)：Free / Teams $15 / Enterprise、Kilo Gateway、Kilo Pass、BYOK（2026-12-20 查）
- [Kilo 文档 — OpenAI-compatible providers](https://kilo.ai/docs/ai-providers/openai-compatible)：自定义 provider 对话框与 CLI 配置（2026-12-20 查）
- [Zoo Code 文档](https://docs.zoocode.dev/) 与 [Zoo Code README](https://github.com/Zoo-Code-Org/Zoo-Code)：Roo Code 延续、Semble、Destructive Command Guard、provider（2026-12-20 查）
- [Roo Code 文档 — Sunsetting Roo Code](https://docs.roocode.com/sunset)：2026-05-15 停服（2026-12-20 查）
- GitHub API：[cline/cline](https://api.github.com/repos/cline/cline) 72,250 star，Apache-2.0 · [Zoo-Code-Org/Zoo-Code](https://api.github.com/repos/Zoo-Code-Org/Zoo-Code) 2,197 star，Apache-2.0 · [Kilo-Org/kilocode](https://api.github.com/repos/Kilo-Org/kilocode) 28,349 star，MIT（2026-12-20 查）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（186 个 ID）· [价格页](https://poixe.com/pricing)（8 折、$5 起充）· [免费模型](https://poixe.com/products/free)（约 106 个）（2026-12-20 查）
- 站内相关：[Cline 接 OpenAI 兼容 API](/blog/posts/zh/cline-openai-compatible/)、[Zoo Code API Key 配置](/blog/posts/zh/roo-code-api-key-zoo-code-setup/)、[Kilo Code API Key](/blog/posts/zh/kilo-code-api-key/)、[Replit 收购 Cline](/blog/posts/zh/replit-acquires-cline/)

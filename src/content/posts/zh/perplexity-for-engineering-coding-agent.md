---
title: "Perplexity 也来做编程 Agent 了：一个订阅调度多家模型，单任务成本 10.92 美元"
pubDatetime: 2026-12-18T06:10:00Z
modDatetime: 2026-12-18T06:10:00Z
description: "Perplexity 于 2026 年 12 月 17 日发布 Perplexity for Engineering：Mac 应用 + CLI，任务中途换模型、写作+评审双模型搭配、shell 工具跑在你自己的笔记本或 GPU 服务器上。AA 编程 Agent 指数 60 并列第一，但每个任务 API 成本 10.92 美元，是并列第一里最贵的那条路。"
tags: [perplexity, coding-agent, benchmarks, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/perplexity-for-engineering-cover.png"
---

![Artificial Analysis 编程 Agent 指数 v2.1 排名与成本散点图](../../../assets/images/blog/perplexity-for-engineering-cover.png)

*Artificial Analysis 编程 Agent 指数 v2.1（2026-12-17）：Perplexity CLI 挤进并列第一，成本散点落在右上角的贵价区。图：Artificial Analysis。*

12 月 17 日，Perplexity 正式变成一家编程 Agent 厂商。产品叫 **Perplexity for Engineering**：一个 Mac 应用加一条 `perplexity` 命令行（macOS 和 Linux），Pro、Max、Enterprise 订阅直接包含。它卖的不是新模型，而是那套「壳」——同一个工作区里可以调不同厂商的前沿模型，任务做到一半换模型，两个模型一个写代码一个当评审，shell 和文件工具还能跑在你指定的任意一台机器上。

## 这次发了什么

| 部件 | 干什么 |
|---|---|
| Mac 应用 + CLI | 两边是同一个 Agent；CLI 支持 macOS / Linux，Windows 和浏览器「即将到来」 |
| 壳（Code Mode） | 任务历史、代码库上下文和决策都留在壳里，换模型不丢 |
| 中途换模型 | 一条任务的消息之间就能换厂商，上下文保留 |
| 写作 + 评审 | 同一任务两个模型，一个写代码一个审代码 |
| Connected Devices | 导入已有 SSH 配置，工具可在笔记本、工作站、远程 Linux/GPU 服务器上跑 |
| Teammates | 常驻 Agent，给它长期任务，合上笔记本还继续干 |
| 远程盯盘 | 网页、Slack、iOS、Android 上看进度、审 diff |

它还能从 Claude Code 和 Codex 迁移：聊天记录变 session，skills 和斜杠命令变个人 skill，远程 MCP 服务器变插件。但据第三方对官方文档的整理，hooks、subagent 定义、settings 文件和本地 MCP 服务器搬不过去，CLI 读的是 `AGENTS.md` 而不是 `CLAUDE.md`；也没有 VS Code 插件，只能在集成终端里跑。

## 跑分：两家模型拼出来的 60

Perplexity 报的成绩是 Artificial Analysis 编程 Agent 指数 v2.1 **60.2**（Artificial Analysis 自己四舍五入记 60）。这个分数和 GitHub Copilot Fusion（max）并列第一，高于 Claude Code + Claude Opus 5.5（max）的 58，也高于 Antigravity CLI 里 Gemini 4 Carbon（high）的 55。

拿到这个分的组合才是重点：**Gemini 4 Carbon（high）写代码，Claude Opus 5.5（max）当评审。** 单拎任何一个模型、在自己厂商的工具里都到不了 60。FrontierCode-AA 2.0 上这个组合 46%，Gemini 4 Carbon 单跑只有 38%，只输给 Claude Code 里的 Claude Fable 5.2（49%）；Terminal-Bench 4.1 是 68%，SWE-Atlas-QnA-AA 67%，各比 Gemini 单跑高 3 分。

## 这个 60 分要花多少钱

Artificial Analysis 所有 Agent 都按 API 单价折算成本，评审模型的钱一下就显出来了：

| Agent 与模型 | 指数 | 每任务 API 成本 |
|---|---|---|
| Perplexity CLI — Gemini 4 Carbon + Opus 5.5 评审 | 60 | **$10.92** |
| GitHub Copilot Fusion（max） | 60 | $4.13 |
| Claude Code — Claude Opus 5.5（max） | 58 | $12.61 |
| Antigravity CLI — Gemini 4 Carbon（high） | 55 | $9.75 |

其中 Opus 5.5 评审占了 $2.79。也就是说，多请一个评审模型比 Gemini 单跑多拿 5 分，但成本是「同样 60 分里最便宜那条路」的 **2.6 倍**。它还慢：每任务 58.7 分钟，所有 Agent 的中位数是 38.5 分钟。

这两个美元数字要打个折看：它们是按 token 计算的 API 等价成本，不是订阅用户实际付的钱。CLI 会话属于 Computer 会话，扣的是 **Computer credits**，不是 Perplexity API 额度，用 `/usage` 或 `perplexity computer usage` 查。发布当天其计费帮助页被反爬拦住；第三方援引的说明是 Max 每月 10,000 credits，额度用完 CLI 直接以退出码 9 退出。

反面证据是 Perplexity 自己放出的壳子对比测试（有利益相关，但是目前唯一公开的壳数据）：Terminal-Bench 4.1 上，它的 Computer 壳在每个模型上都落在厂商原生壳 2 个百分点以内，API 成本比 Codex 低 21%、比 Claude Code 低 28%；Claude Opus 5.5 高思考档 56% 通过率、单任务 $3.04，对比 Claude Code 的 55%、$4.31。

## 对只用 API 的人意味着什么

这次发布最明确的信号是：2026 年编程 Agent 之间的差距，主要已经不在模型，而在**壳 + 路由**。Perplexity 的第一名是把 Google 的模型和 Anthropic 的模型拼起来拿到的——Copilot Fusion、Devin 的多模型配置也在走同一条路。想自己拼也完全可行：Claude Opus 5.5、Claude Fable 5.2 和 Gemini 4 系列（`gemini-4-neon`、`gemini-4-hydrogen`、`gemini-4-argon`）在 Poixe AI 上都在同一把 key 下，官方价 8.0 折，$5 起充，支持三种协议——Claude Code、Codex CLI 或你自己的脚本都能直接连，不用再开一份订阅。你买不到的是 Perplexity 的 Code Mode 壳和写作/评审编排，那正是他们现在收费的东西。

## 参考来源

- Perplexity 官方发布文《Introducing Perplexity for Engineering》（2026-12-17）：https://www.perplexity.ai/hub/blog/introducing-perplexity-for-engineering
- Artificial Analysis《Perplexity CLI ties GitHub Copilot Fusion to lead the Coding Agent Index at 60》：https://artificialanalysis.ai/articles/perplexity-cli-ties-github-copilot-fusion-to-lead-the-coding-agent-index
- Artificial Analysis 编程 Agent 指数页：https://artificialanalysis.ai/agents/coding-agents
- Smarter Than Us：Perplexity CLI 安装、计费与迁移细节（2026-12-18）：https://smarterthanus.ai/perplexity-cli-coding-agent-index-cost-setup/
- SiliconANGLE 发布报道：https://siliconangle.com/2026/12/17/perplexity-moves-into-vibe-coding-with-its-rival-to-claude-code-and-cursor
- Poixe AI 价格与模型列表：https://poixe.com/pricing · https://api.poixe.com/v1/models（2026-12-18）

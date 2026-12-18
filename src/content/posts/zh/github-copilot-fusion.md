---
title: "GitHub Copilot Fusion 是什么：自动挑模型的 Copilot，比 Opus 5.5 Max 便宜 58%（2026 年 12 月）"
pubDatetime: 2026-12-18T16:10:00Z
modDatetime: 2026-12-18T16:10:00Z
description: "Copilot Fusion 是 GitHub 的运行时模型路由器：模型选择器里选 Fusion 而不是某个模型，它再决定用单模型、草稿+评审的级联，还是并行互评。GitHub 自己给的数据：Terminal-Bench 4.1 上比 Claude Code + Opus 5.5 Max 便宜 58%、能耗低 41%。"
tags: [github-copilot, coding-agent, model-routing, news]
draft: false
ogImage: "../../../assets/images/blog/github-copilot-fusion-cover.jpg"
---

![GitHub Copilot Fusion 模型选择器，effort level 选在 High](../../../assets/images/blog/github-copilot-fusion-cover.jpg)

*GitHub 官方 Copilot Fusion 配图：开启 Fusion，effort level 选 High。*

12 月 15 日 GitHub 直播了 Copilot Day，12 月 17 日又把现场高频问题整理成问答发在 GitHub Blog。主角是 **GitHub Copilot Fusion**：一个摆在模型选择器位置上的路由器——你选的不是某个模型，而是 Fusion，由 GitHub 决定每个请求用哪个模型、用几个模型来处理。

它到底怎么路由、effort level 分几档、GitHub 公布的账单和能耗数字，以及团队切换到它之前要知道的限制，下面一次讲清。

## 三种执行模式

每个请求，Copilot Fusion 先看任务需要什么（推理、写代码、调试、工具调用），再在你所选的 effort level 下挑满足质量门槛的最省方案，路由前还会检查各模型的实时健康状况和可用性。

| 模式 | 发生什么 |
|---|---|
| **Single** | 一个模型干完整件事。大多数请求走这里。 |
| **Cascade** | 便宜模型先写草稿，裁判模型判断采纳还是升级给更强的模型。 |
| **Critique** | 一个模型起草，多个模型并行评审，再由原模型修改。评审只提问题，不改草稿。 |

模式是按每个 prompt 分别选的，同一段对话里前后两条提问可能用不同模式。GitHub 说选模式这一步很轻，只有任务值得时才追加模型调用。回答出来后，把鼠标移到 effort level 名字上就能看到用了哪些模型。

![GitHub Docs：About GitHub Copilot Fusion](../../../assets/images/blog/github-copilot-fusion-2.png)

*GitHub 官方文档「About GitHub Copilot Fusion」（2026-12-18 截图）：「You select Copilot Fusion in the model picker, but you aren't selecting a specific model.」*

## Effort level 怎么分

| 档位 | 侧重 | 适合 |
|---|---|---|
| **Fusion Standard** | 成本、质量、延迟平衡 | 日常工作，每个任务只选一个模型 |
| **Fusion High** | 有节制的编排，适度省 token | 较大的、边界清晰的编码任务，修复杂 bug、跨文件改动 |
| **Fusion Max** | 前沿能力，同时仍考虑 token 效率 | 需要最深推理和最彻底分析的任务 |
| **Fusion Fast** | 只在需要快模型的场景用 | 用户选不了，仅 VS Code inline chat |

Fusion 已在 VS Code、Visual Studio、JetBrains IDE、Copilot CLI、Copilot app、github.com 云端 Copilot 和 GitHub Mobile 全面可用。按 GitHub Blog 的说法，它是所有 Copilot 套餐的一部分；文档也提醒，如果它要用的模型你一个都没有，Fusion 根本不会出现在模型选择器里。

## 多少钱：用 GitHub 自己的数字说话

Fusion 本身不额外收费，用哪个模型就按那个模型的标价付。Fusion High 和 Fusion Max 可能为一个任务调用多个模型，所以 AI credits 会比 Standard 烧得多。2026 年 12 月 31 日之前，付费套餐使用 Fusion 的模型费用打 7 折（30% off）。

省钱的说法来自 GitHub 和微软 AI for Good Lab 在 **Terminal-Bench 4.1** 上的分析：66 个任务，每个配置跑 5 次，每个 agent 共 330 次尝试，成功失败都计入平均值。

| Terminal-Bench 4.1 单次尝试 | Copilot Fusion Max | Claude Code + Opus 5.5 Max | Claude Code + Kimi K3.1 Pro（最强开源模型） |
|---|---|---|---|
| 成功率 | 71.2%（235/330） | 65.8%（217/330） | 59.7%（197/330） |
| 平均成本 | $6.02 | $14.30 | $3.29 |
| 估算能耗 | 471 Wh | 800 Wh | 258 Wh |

对比当时的第二名，Fusion Max 成本低 **58%**、估算能耗低 **41%**，还多成功了 18 次。能耗是按 token 用量建模估算的，不是遥测实测，误差范围对应节省 36%–46%。

省在哪：

| 单次尝试平均 token | Copilot Fusion Max | Opus 5.5 Max + Claude Code |
|---|---|---|
| 新输入 token | 557,075 | 744,202 |
| 缓存输入 token | 9,852,386 | 23,332,368 |
| 输出 token | 261,396 | 269,135 |
| 总 token | 10,670,857 | 24,345,704 |

Fusion Max 总 token 少 **56%**，输出 token 只少 3%。在 37,447 个请求里，便宜模型写了它近三分之二的输出；GitHub 估算约三分之二的能耗节省来自这个模型搭配，而不是 token 数量本身。在 Artificial Analysis Coding Agent Index 上，GitHub 称 Fusion Max 的 token 用量约为 Claude Code + Opus 5.5 Max 的一半，每个任务省约 40% 时间。

## 代码评审：Adaptive 即将成为默认

同一篇问答还给了代码评审的改动，和同一份 AI credits 预算有关。**Adaptive review effort** 已正式可用：按每个 PR 的复杂度和风险在 Lite、Balanced、Max 之间选档，绝不会超过企业/组织/仓库设置的上限，每份评审都会显示它选的档位。

| 档位 | 单次评审平均估算 AI credits |
|---|---|
| Lite | $0.25 |
| Balanced | $1.50 |
| Max | $10 |

Max 会用不同厂商的模型做多轮独立评审再合并成一份。**2027 年 1 月 14 日**起，没有其它设置指定档位时，Adaptive 成为默认评审档。2026 年 12 月 31 日前 Adaptive 自动评审也是 7 折。密钥保护 AI 扫描、依赖漏洞和许可证合规三项已正式可用——默认关闭，开了都会增加 credits 消耗。

## 本地模型与限制

本地模型处于公开预览，只能在 Fusion Standard 档用。Windows 上 Fusion 可以路由到本地安装的 MAI Code 1.1 Flash；Copilot CLI 里可以走 Ollama 之类的本地 Qwen3.8 Flash Next（模型要显示为 `qwen3.8-flash-next-local`）。得先开实验功能：CLI 用 `copilot --experimental` 或会话内 `/experimental on`，app 里在 Settings → Experimental 打开「Local model auto routing」。

交给团队前，几条限制要知道：

- Fusion 只从你套餐包含、组织允许的模型里选。企业管理员可以只在 Fusion 里关掉某个模型而不影响别处；如果 Max 必需的模型被关了，Max 会从选择器里消失。
- Fusion 没有自己的上下文窗口。每一步都按执行它的模型的上下文上限来，选择器里显示的是它用的最小模型对应的保守值。
- Fusion 独立于 subagent，不会启动 subagent。如果 Fusion 把草稿丢掉了，草稿已经改过的文件不会自动回滚，提交前要自己看 diff。
- 模型池和执行模式会随时间变。GPT-6.3 Astra 已正式进入 GitHub Copilot，包括 Fusion。

## 想自己挑模型的话

Copilot Fusion 优化的是「留在 GitHub 生态、用它的 AI credits」这件事。如果你的工作流本来就是 API 优先——脚本、n8n、Claude Code、Codex CLI——另一条路是自己接聚合平台。Poixe AI 目前有 185 个模型（106 个免费，2026-12-18 实测），包含 GPT-6.3 Astra，官方价 8 折后输入 $6.40 / 输出 $32 每百万 Token，Claude、Gemini、Qwen、DeepSeek 一把 Key 全通，最低充值 $5。同样是一把 Key 调多家模型，只是前面不压一个订阅。

## 参考来源

- GitHub Blog：[How GitHub Copilot Fusion picks a model, and other questions from GitHub Copilot Day](https://github.blog/ai-and-ml/how-github-copilot-fusion-picks-a-model-and-other-questions-from-github-copilot-day/)（2026-12-17）
- GitHub Blog：[How GitHub Copilot Fusion can save energy on coding agent tasks](https://github.blog/ai-and-ml/github-copilot/how-github-copilot-fusion-can-save-energy-on-coding-agent-tasks/)（2026-12-15）
- GitHub Docs：[About GitHub Copilot Fusion](https://docs.github.com/en/copilot/concepts/models/copilot-fusion)
- Poixe AI：`GET https://api.poixe.com/v1/models`、`backend.poixe.com/api/tool/model_statistics`、`backend.poixe.com/api/tool/price_v2`（2026-12-18 核对）
- 站内相关：[GitHub Copilot 与 Claude Code 成本算账](/blog/posts/zh/github-copilot-vs-claude-code-cost/)、[GPT-6.3 Astra API](/blog/posts/zh/gpt-6-3-astra-api/)

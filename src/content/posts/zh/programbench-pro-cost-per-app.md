---
title: "ProgramBench Pro 实测：Claude Sonnet 5.5 拿第一却要每份应用 $580，GPT-6.1 Sol 只花 $38 拿 64.6%（2026-12）"
pubDatetime: 2026-12-27T07:05:00Z
modDatetime: 2026-12-27T07:05:00Z
description: "Einsia AI 的 ProgramBench Pro 让 11 个编程 Agent 在看不到源码的情况下用 8 小时重建 37 个真实软件。Claude Sonnet 5.5（max）以 69.1 分排第一，但每个任务平均花 $580.1；GPT-6.1 Sol（max）64.6 分只花 $38.0——两者单价同为 $2/$10。附完整榜单、拆子 Agent 的消融实验和成本账。"
tags: [programbench, coding-agents, benchmarks, claude, openai]
draft: false
ogImage: "../../../assets/images/blog/programbench-pro-cost-per-app-cover.jpg"
---

![ProgramBench Pro 官方封面：37 个真实应用、5 个类别、3,756 个隐藏测试回合、每任务 8 小时、最高分 69.1 由 Claude Sonnet 5.5 取得](../../../assets/images/blog/programbench-pro-cost-per-app-cover.jpg)

*官方封面图（lab.einsia.ai/programbench-pro）：37 个应用、5 类、3,756 个隐藏回合、每任务 8 小时、最高分 69.1。*

新基准 **ProgramBench Pro** 的问题比 SWE-bench 那类直白得多：把源码藏起来，只给你一个能运行的应用，再给编程 Agent 八小时，看它能不能从零把这软件重建出来。论文发在 arXiv（`2612.33947`，2026-12-21 提交），代码与 37 个应用的运行轨迹在 12 月 23 日开源。11 个前沿模型、21 种「模型 × 推理努力」配置、777 次评测，覆盖 Gitea、Joplin、Zotero、Audacity、lazygit 等 37 个成熟开源项目——它们合计 670,251 个 GitHub star。

结论一句话：没有任何配置摸到 70 分。

## 榜单

回合通过率（%），取每个模型的最佳配置：

| # | 模型（推理努力） | 总榜 | 全栈 Web | 桌面媒体 | 终端 TUI |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Claude Sonnet 5.5（max） | **69.1** | 84.9 | 48.3 | 84.7 |
| 2 | GPT-6 Astra（max） | 67.4 | 69.6 | 52.6 | 86.6 |
| 3 | Claude Opus 5.5（max） | 67.2 | 70.9 | 47.3 | 80.6 |
| 4 | GPT-6.1 Sol（max） | 64.6 | 65.6 | 48.5 | 83.8 |
| 5 | Kimi K3.1 Pro（max） | 34.0 | 35.0 | 21.7 | 59.6 |
| 6 | GPT-6 Luna（max） | 22.0 | 26.6 | 11.7 | 39.1 |
| 7 | DeepSeek-V4.1-Flash-1017（max） | 21.9 | 33.3 | 12.5 | 29.6 |
| 8 | HY4（max） | 19.9 | 17.0 | 6.1 | 40.9 |
| 9 | Doubao-Seed-Evolving-1105（high） | 17.2 | 25.3 | 5.2 | 26.4 |
| 10 | Qwen3.8 Max（xhigh） | 15.9 | 22.5 | 5.7 | 29.3 |
| 11 | GLM 5.3 Flash（max） | 13.6 | 28.8 | 3.2 | 15.9 |

11 个模型里有 7 个，就算开到最好配置也停在 35 分以下。推理努力档位的影响和换模型差不多：Claude Sonnet 5.5 从 low 的 35.1，到 high 的 57.6，再到 max 的 69.1；GPT-6 Astra 是 49.7 → 62.1 → 67.4。GPT 系模型跑在 Codex CLI 里，其它都在 Claude Code 里跑。

![ProgramBench Pro 流程图：参考软件隐藏源码，Agent 只靠交互和观察，从零重建；前端和后端检查点全部通过才算一个回合通过](../../../assets/images/blog/programbench-pro-cost-per-app-2.webp)

*测试方式：只能黑盒访问参考软件，八小时内重新实现；一个回合要求所有前端与后端检查点全部匹配才算通过，不给部分分。*

## 同一个单价，账单差 15 倍

这是最能改变选型的一段。看网关自己的价格表：**Claude Sonnet 5.5 和 GPT-6.1 Sol 的单价一模一样，都是 $2/百万输入、$10/百万输出**——在 Poixe 上折后也都是 $1.60 / $8.00。

但账单完全不是一回事。论文给出的「每个任务平均模型成本」是：**Sonnet 5.5（max）$580.1，GPT-6.1 Sol（max）$38.0**；官方介绍页的原话是最高分「成本是它的 15 倍」。按 Poixe 的 8 折算，同样的 token 量是 $464.1 对 $30.4。一次满分跑的钱够买大约 15 次 Sol，而分数只差 4.5。

同样的八小时、同样的每 token 单价，差的只是 Agent 决定花多少 token：Sonnet 5.5 在 max 档会跑得更久、探索更多、派更多子 Agent。

## 八小时都花在哪

- **子 Agent 是差距来源。** 关掉子 Agent，同样预算下 Sonnet 5.5 从 69.1 掉到 54.2，Opus 5.5 从 67.2 掉到 60.3。子 Agent 带来了 7.6 倍的探索动作和 8.3 倍的新检查。
- **Agent 不知道时间过了多久。** 没有临近读时钟时，它对剩余时间的低估中位数是 40.6 分钟；777 次运行里有 **335 次结束时还剩两小时以上没用**。
- **自己给自己打分很宽松。** Agent 自己的测试通过率 97.2%，同一批运行在隐藏测试上只有 46.0。
- **桌面媒体是墙。** 终端类任务 80.6–86.6 分，桌面音频/图像软件只有 47.3–52.6：命令行输出可以精确 diff，GUI 得从截图里读。

## 看这份榜单要留的心眼

- **缺了最新模型。** 12 月 21 日及之后发布的 Opus 5.6、Sonnet 5.6、GPT-6.3 Astra 都没进测试，69.1 不是现在的天花板。
- **成本只算模型。** 不含 harness、机器时间和人工标注，就是作者口径的「每任务平均模型成本」。
- **裁判是模型。** 前端检查点由跑在 Kimi K3（high）上的 Agent 验证器打分，作者报告它和人工标注在 370 个回合上的一致率是 92.8%，参考应用的 oracle 分是 98.4%。对抗性提示词可以骗裁判，那 7.2% 就是你要打出的余量。
- **全员通过制。** 每个回合要求所有检查点都匹配，所以分数不能跟给部分分的基准直接比。

## 按 token 付费的人该拿走什么

如果你在挑一个跑长任务的编程 Agent（本站之前写 Claude Code、Codex CLI 长任务时讲的就是这个场景），这份榜单说明：**token 单价便宜的不等于每份活便宜，反过来也一样**。GPT-6.1 Sol 的 max 档用第一名 6.6% 的账单拿到 93.5% 的分数。Sonnet 5.5 的 max 档只在「最后几分决定这软件能不能用」的场合值得上——15 倍成本得是一个主动选择，不是默认档。日常任务记得把推理努力降下来：Sonnet 5.5 到 high 是 57.6 分，但已经不是「每份 $580」的账了。

基准和轨迹都开源（`github.com/Einsia/ProgramBench-Pro`），在信任何一个数字之前，你可以用自己用的服务商重跑一个任务。

## 参考来源

- ProgramBench Pro 论文（arXiv:2612.33947，2026-12-21 提交）：https://arxiv.org/abs/2612.33947
- ProgramBench Pro 榜单、应用清单与成本图：https://lab.einsia.ai/programbench-pro/
- Einsia AI 开源发布新闻稿（2026 年 12 月）：https://www.prnewswire.com/news-releases/einsia-ai-open-sources-programbench-pro-to-evaluate-coding-agents-ability-to-build-real-world-software-from-scratch-302974304.html
- Anthropic 定价（Claude Sonnet 5.5：$2 / $10 每百万 token）：https://platform.claude.com/docs/en/about-claude/pricing
- OpenAI API 定价（gpt-6.1-sol：$2 / $10 每百万 token）：https://developers.openai.com/api/docs/pricing
- Poixe 价格接口，2026-12-27 核对（`claude-sonnet-5-5` 与 `gpt-6.1-sol` 官方价同为 $2 / $10，结账 8 折）：https://backend.poixe.com/api/tool/price_v2

---
title: "DeepMind MultiVerse 实测：最强的 Agent 也只搞定 70% 的日常任务，29.5% 干脆不问用户"
pubDatetime: 2026-12-25T15:15:00Z
modDatetime: 2026-12-25T15:15:00Z
description: "Google DeepMind 新基准 MultiVerse：12 个模型 × 5 套 harness，在 35 个模拟服务（Gmail、Slack、Stripe、GitHub）里跑 796 个日常任务。GPT 6 Astra 最高 70.0%，开源模型 Kimi K3 最好 52.4%，多轮任务里 29.5% 的尝试一次都没问用户。附完整分数表、harness 影响，以及「测试跑在 9 月」这个要注意的点。"
tags: [deepmind, benchmark, agents, tool-use, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/deepmind-multiverse-benchmark-cover.png"
---

![MultiVerse 沙盒桌面：GridwellMail 邮箱、Reminders、Messages 三个模拟应用](../../../assets/images/blog/deepmind-multiverse-benchmark-cover.png)

*MultiVerse 沙盒的一个冻结状态：Gmail 风格的邮箱、提醒事项、联系人消息和日历，全都挂在同一个用户档案下（arXiv 2611.37957，Figure 1）。*

12 月 25 日，Google DeepMind 的新基准 MultiVerse 被各路媒体转了一圈，结论有点扎心：哪怕是最强的「模型 + harness」组合，在跨应用的日常任务里也只完成 **70.0%**。论文 [arXiv:2611.37957](https://arxiv.org/abs/2611.37957)（2026 年 11 月 27 日挂出）测的不是算法题，而是我们真会交给 Agent 的活——「发邮件给老公把今晚的饭改个时间」、「付款前先对一下发票」。

## MultiVerse 到底怎么测

- **35 个模拟服务、809 个工具**，按真实 API 文档实现：Gmail 的复刻版（沙盒里叫 GridwellMail）、Google Calendar、Drive、Slack、WhatsApp、Zendesk、Salesforce、HubSpot、Stripe、Instagram、GitHub、Spotify。全部跑在自带的沙盒里，每次从同一个初始状态开始。
- **796 个任务**：396 个验证集（对外公布的分数用这套）+ 400 个隐藏测试集（留给第三方提交榜单）。
- **四种设定**：单轮执行（ST）、单轮 + 行为指令（IF）、多轮澄清（MT，缺的信息在故意「不主动说」的用户模拟器手里）、以及两者叠加（MTIF）。
- **12 个模型**（9 个闭源、3 个开源）× **5 套 harness**（裸循环 + Hermes、OpenCode、OpenHands、OpenClaw 四套终端 harness），每种组合跑 3 次：共 71,280 次评分，单次最多 320 次模型调用，开高推理档。
- 任务不小：候选工具中位数 **148.5 个**、跨 6 个服务，参考解法中位数 **17 次工具调用**、至少 3 个工具 2 个服务。

## 榜单：70% 就是天花板

裸 harness 下四种设定的平均成功率（3 次均值）：

| 模型 | 成功率 | 模型 | 成功率 |
|---|---|---|---|
| GPT 6 Astra | **70.0%** | Kimi K3 | 50.1% |
| Gemini 3.8 Flash | 67.3% | Claude Sonnet 5 | 43.9% |
| Claude Fable 5 | 67.1% | Claude Opus 4.6 | 38.3% |
| GPT 5.6 Sol | 57.8% | Gemini 3.1 Pro | 37.7% |
| GPT 5.4 | 55.7% | GLM 5.2 | 31.8% |
| Gemini 3.5 Flash | 53.4% | DeepSeek V4 Flash | 18.2% |

![MultiVerse 论文 Figure 3：各模型 × 各 harness × 各设定的成功率热力图](../../../assets/images/blog/deepmind-multiverse-benchmark-2.png)

*论文 Figure 3：12 个模型 × 5 套 harness × 4 种设定，左边深蓝色的 Average 块就是上面这张表（arXiv 2611.37957）。*

单组合最高是 **GPT 6 Astra 配裸 harness 或 OpenHands，都是 70.0%**；按 harness 平均仍是 Astra 第一（68.2%）。开源模型最好的是 **Kimi K3 在 OpenClaw 下 52.4%**（裸跑 50.1%），离第一名差 17 个百分点。还得注意稳定性：所有尝试的总平均成功率 49.2%，但三次都解出来的任务只有 **32.9%**。

## 失败都失败在哪

- **不问用户。** 多轮设定里，**29.5%** 的尝试在 Agent 说完第一轮后就结束了，压根没等用户回复。这些「没问」的尝试只有 **4.7%** 成功，而问到了回复的有 **50.5%**。主动询问的比例从 Gemini 3.5 Flash 的 47.7% 到 GPT 6 Astra 的 96.2% 不等。
- **结果对、过程错。** 指令设定（IF / MTIF）里，**30.6%** 的失败尝试其实最终状态和回复格式都过了，但违反了行为指令；违规最多的是回复格式、该不该先问再动手、以及别做多余的工具调用。DeepSeek V4 Flash 九类指令的违规率全部最高；GPT 6 Astra 在「澄清」这一类最低（1.1%）。
- **harness 平均影响很小，个别组合差异巨大。** 四套终端 harness 平均只比裸循环低 0.05 个百分点；但多轮任务里 OpenHands 让 Claude Sonnet 5 高出裸跑 10.3 个百分点，却让 Claude Opus 4.6 低了 10.7 个百分点。没有哪套 harness 一直更好。

## 要注意：测试跑在 9 月

评测时间是 **2026 年 8 月 25 日到 9 月 25 日**，所以模型名单里还是 Gemini 3.1 Pro、Claude Opus 4.6、GLM 5.2，而不是 12 月的 Claude Opus 5.6、Gemini 4 Neon、GLM 5.4。MultiVerse 更适合当「harness 稳定性测试」和「为什么 Agent 用起来总不靠谱」的证据，而不是当下模型的排名。仓库 [google-deepmind/MultiVerse](https://github.com/google-deepmind/MultiVerse)（Apache-2.0，2026-12-25 查看 50 star）放出了任务、沙盒和 harness 配置，可以自己重跑。

## 想自己复跑的话

榜单里 12 个模型有 10 个在 [Poixe AI](https://poixe.com/pricing) 线上列表里就有——`gpt-6-astra`、`gemini-3.8-flash`、`claude-fable-5`、`gpt-5.6-sol`、`gpt-5.4`、`gemini-3.5-flash`、`kimi-k3`、`claude-sonnet-5`、`claude-opus-4-6`、`deepseek-v4-flash`（缺 GLM 5.2 和 Gemini 3.1 Pro）。一个 key 全覆盖、官方价 8 折、$5 起充，OpenAI 兼容入口 `https://api.poixe.com/v1`；论文里那几套开源 harness（Hermes、OpenCode、OpenHands、OpenClaw）都能填自定义 base URL。最便宜的实验是：固定 harness，只换模型，看 70% 这个天花板在你自己的任务上还成不成立。

## 参考来源

- Yang et al., *MultiVerse: A Trustworthy Tool-Use Benchmark for Real-World Task Delegation under Harnesses*, arXiv:2611.37957 — 摘要、第 4–5 节与 Figure 1 / 3 / 5：https://arxiv.org/abs/2611.37957
- 论文 HTML 版（本文图与表）：https://arxiv.org/html/2611.37957v1
- 代码与 harness 配置：https://github.com/google-deepmind/MultiVerse（Apache-2.0；2026-12-25 GitHub API 为 50 star、8 fork）· 项目主页：https://multiverse-benchmark.com
- The Decoder 报道「Even top AI agents still miss nearly a third of everyday tasks」（2026-12-25）：https://the-decoder.com/even-top-ai-agents-still-miss-nearly-a-third-of-everyday-tasks-new-google-deepmind-benchmark-finds/
- Poixe AI 价格与在线模型列表：https://poixe.com/pricing · `GET https://api.poixe.com/v1/models` → 2026-12-25 为 188 个 id

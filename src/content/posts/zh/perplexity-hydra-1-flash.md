---
title: "Perplexity 开源 Hydra 1 Flash：321B 研究模型、$0.15/$0.50，4 个 Agent 组队打平 Opus 5.5 还更便宜"
pubDatetime: 2026-12-17T10:12:00Z
modDatetime: 2026-12-17T10:12:00Z
description: "Perplexity 12 月 16 日发布 Hydra 1 Flash：321B MoE，基于 GLM-5.3-Flash 纯强化学习后训练，MIT 权重、100 万上下文，Perplexity API 上 $0.15/$0.50 每百万 tokens。附基准成绩、注意事项和一条 4-peer 命令行。"
tags: [perplexity, open-weights, multi-agent, 新闻]
draft: false
ogImage: "../../../assets/images/blog/perplexity-hydra-1-flash-cover.png"
---

![Hugging Face 上 perplexity-ai/hydra-1-flash 的模型卡页面](../../../assets/images/blog/perplexity-hydra-1-flash-cover.png)

*Hugging Face 模型卡，2026-12-17 截取：一个 321B 参数的 MoE（每层 288 个专家、每 token 激活 8 个），在 GLM-5.3-Flash 基础上用大规模异步强化学习后训练，面向单 Agent 和多 Agent 的网页研究。*

**2026 年 12 月 16 日**，Perplexity 发布 **Hydra 1 Flash**——一个开放权重的研究模型，训练目标就是让它的几个副本组队做同一个问题。这次一起放出来的有权重（MIT、FP8-GPTQ）、技术报告，以及 GitHub 上 Apache-2.0 的 Rust harness。这是 Perplexity 第一个开放权重模型，而它的定价大概是最容易被同行抄的一段。

## Hydra 1 Flash 是什么

| 项目 | 内容 |
|---|---|
| 基座模型 | `zai-org/GLM-5.3-Flash`，321B 总参数，每层 288 个专家、每 token 激活 8 个 |
| 训练方式 | 纯强化学习后训练（rank-32 LoRA、CISPO、混合 effort 训练），agent 之间的消息不做监督 |
| 最后一次训练 | 约 212B tokens，12,000 个实时网页沙箱，1,000 张 NVIDIA GB300 跑约 5 天 |
| 权重 | MIT 许可，合并后的 FP8-GPTQ |
| 上下文 | 输入 1,048,576 tokens，单次最多输出 32,768 tokens |

关键在副本之间怎么通信。各 peer 共享同一套策略权重，在沙箱里跑短的 JavaScript 程序批量搜索、解析页面，通过共享消息板异步协调，最后指定一个 peer 提交答案。训练时 harness 把外部网页请求代理到托管服务，由那边负责凭据和费用记账，并过滤掉任务屏蔽的站点结果以防答案泄漏。

## 价格与调用方式

Perplexity 的 changelog 把 `perplexity/hydra-1-flash` 同时挂在 **Agent API 和 Orchestrator API** 上，所有用量档位可用，价格为 **输入 $0.15、输出 $0.50、缓存输入 $0.03（每百万 tokens）**。这跟基座 GLM-5.3-Flash 的标价完全一样——后者的 $0.00 促销价也在 12 月 16 日同一天结束。

上下文是另一个卖点：输入 1,048,576 tokens、输出 32,768 tokens，一条长研究链能塞进一个窗口。

## 基准成绩，以及要看清的小字

Perplexity 自己跑的基准是 **WANDR**，一个宽而深的网页研究任务，表格每一行都要带引用来源。技术报告里的数字：

- 单 Agent、high effort：训练从起点扩到 212B tokens 时，平均奖励从 **29.8% 升到 63.6%**。
- 同等 effort 下，单 Agent Hydra 比 GLM-5.3-Flash **高 35 个百分点以上**，超过 Claude Sonnet 5.5，并以更低的单任务成本**打平 Claude Opus 5.5**。
- 团队规模是第二条扩展轴。high effort 下从 1 个 peer 加到 4 个，得分从 **65.5% 升到 80.6%**，**建模延迟**从 **97 分钟降到 69.3 分钟**；8 和 16 个 peer 直接复用 4-peer 的 checkpoint，不用再训练。
- 四 Agent 配置相对 Sonnet 5.5 和 Opus 5.5 处在帕累托最优位置，也以更低成本赢过 GPT-6.2 Sol。

独立评测来自 Vals AI，用它自己的 harness 和检索工具。**Legal Research Bench v2** 上 Hydra 得分 **55.77%、单任务 $0.09**，基座 GLM-5.3-Flash 是 47.60%、$0.23——截至 12 月 16 日，它是开放权重模型里的第一名。**Finance Agent v2.1** 上是 63.52% / $0.06，基座为 60.59% / $0.07。

两点要注意。WANDR 是 Perplexity 自家基准，延迟和成本是**建模估算**而不是真实墙钟时间：里面算了 token、网页工具调用和并行时间。而且每个 peer 的 token 和搜索都要计费，所以 4-peer 团队即便更快，单题成本也比单 Agent 高。

## 和闭源模型算笔账

每百万 tokens，输入 / 输出：

| 模型 | 价格 | 10 万输入 + 1 万输出 |
|---|---:|---:|
| Hydra 1 Flash（Perplexity API） | $0.15 / $0.50 | $0.020 |
| GLM-5.3-Flash（Perplexity API） | $0.15 / $0.50 | $0.020 |
| Claude Sonnet 5.5（官方价） | $2.00 / $10.00 | $0.30 |
| Claude Sonnet 5.5（Poixe，8.0 折） | $1.60 / $8.00 | $0.24 |
| Claude Opus 5.5（官方价） | $4.00 / $20.00 | $0.60 |
| Claude Opus 5.5（Poixe，8.0 折） | $3.20 / $16.00 | $0.48 |

按标价算，同样的流量下 Opus 5.5 的 token 成本大约是 Hydra 的 **30 倍**，走中转是 24 倍。哪怕 4-peer 团队按四倍 token 计费，这一条请求也就 $0.08 左右——这就是 Perplexity 想讲的账。

## 自己跑一遍

![perplexityai/hydra 的 GitHub 仓库首页](../../../assets/images/blog/perplexity-hydra-1-flash-2.png)

*harness 仓库首页，2026-12-17 截取：简介是「一个用于研究的异步多智能体强化学习系统」，Apache-2.0，Rust CLI。*

```bash
cargo install --locked --git https://github.com/perplexityai/hydra.git hydra-harness
export PERPLEXITY_API_KEY=...

# 交互模式，4 个 peer（含协调者）
hydra chat --model perplexity/hydra-1-flash --peers 4 --allow-shell

# 单次提问
hydra run --model perplexity/hydra-1-flash --peers 4 --allow-shell \
  "对比 Voyager 1 和 Voyager 2 的发射，并用 NASA 资料核对日期。"
```

README 要求 macOS 或 Linux、Rust 1.95+，并提醒 `--allow-shell` 会让 agent 用你的权限跑本地命令，建议放进 Docker 沙箱。常用参数：`--no-search` 关掉网页搜索，`--steps` 限制每个 peer 的步数，`--max-tokens` 限制每次回复的 token。也可以用 vLLM 或 SGLang 本地起 FP8 权重，再把 CLI 指向那个 OpenAI 兼容端点。

## 现在能在 Poixe 上调用吗

还不能——**2026-12-17** 核对：`GET https://api.poixe.com/v1/models` 返回 186 个 ID，没有任何一个含 `hydra` 或 `glm`，目录里目前没有 GLM 家族。想用 Hydra 得自己开 Perplexity API Key 或者自备 GPU。目录里的其它模型，一个中转 Key 就能覆盖 Claude、GPT、Gemini，8.0 折、$5 起充——接入写法看 [OpenAI API 国内怎么用](https://poixeai.github.io/blog/posts/zh/openai-api-china/) 或 [Base URL 指南](https://poixeai.github.io/blog/posts/zh/poixe-base-url-guide/)。

## 参考来源

- Hugging Face — perplexity-ai/hydra-1-flash 模型卡：https://huggingface.co/perplexity-ai/hydra-1-flash
- 技术报告 — Hydra: Scaling Multi-Agent Reinforcement Learning for Research：https://r2cdn.perplexity.ai/research/perplexity-hydra-1.pdf
- Perplexity changelog（Hydra 1 Flash 上 Agent / Orchestrator API、定价、100 万上下文）：https://docs.perplexity.ai/changelog
- Perplexity 博客 — Hydra: Scaling multi-agent reinforcement learning for research（2026-12-16）：https://www.perplexity.ai/hub/blog/hydra-multi-agent-rl-for-research
- GitHub — perplexityai/hydra（harness、CLI、参数、Apache-2.0）：https://github.com/perplexityai/hydra
- Poixe AI 模型列表：https://api.poixe.com/v1/models （186 个模型，2026-12-17 核对）
- Anthropic API 定价（Opus 5.5、Sonnet 5.5）：https://platform.claude.com/docs/en/about-claude/pricing
- Poixe AI 价格页（8.0 折）：https://poixe.com/pricing

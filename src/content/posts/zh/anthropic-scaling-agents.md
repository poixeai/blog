---
title: "Anthropic 内部 4.3 万个 Agent、5300 名员工：这份 Agent 扩容报告里的 12 个数字（2026）"
pubDatetime: 2026-12-17T16:15:00Z
modDatetime: 2026-12-17T16:15:00Z
description: "Anthropic Institute 12 月 15 日发布 8 个月内部 Agent 团队数据：43,000 个 Agent 对 5,300 名员工、38% 在 100+ 团队里、团队扩展系数 0.38 到 0.91，还有一天 61,435 次审批的翻车案例。"
tags: [anthropic, ai-agents, research, claude]
draft: false
ogImage: "../../../assets/images/blog/anthropic-scaling-agents-cover.png"
---

![Anthropic Institute 报告《Evidence from scaling agents at Anthropic》的四条核心结论，2026-12-18 抓取](../../../assets/images/blog/anthropic-scaling-agents-cover.png)

*Anthropic Institute，《Evidence from scaling agents at Anthropic》，2026 年 12 月 15 日发布。2026-12-18（北京时间）抓取。*

**2026 年 12 月 15 日**，Anthropic Institute 发了一份《Evidence from scaling agents at Anthropic》——把 2026 年 3 月到 10 月这 8 个月里，Anthropic 自己怎么用 Claude Agent 的数据摊开来算。它不是产品发布稿，是一份测量报告；其中有几个数字，就算天天用编程 Agent 的人看了也会愣一下。

## 几个最抓眼的数字

Anthropic 内部最常用的 Agent 平台上，**2026 年 10 月同时运行的 Agent 约有 43,000 个**，而员工大约 **5,300 人**。8 月这个 Agent 数字还是约 30,000。10 月里，研究团队的中位数员工每天同时跑的 Agent 峰值约 **10 个**（3 月约 3 个）；前 10% 的员工每天峰值至少 50 个（3 月是 7 个）。

工作的形状也变了：

| 指标 | 2026 年 3 月 | 2026 年 10 月 |
|---|---|---|
| 10 个以上 Agent 组队的比例 | 1% | 72% |
| 100 个以上 Agent 组队的比例 | 0% | 38% |
| 公共频道里涉及 Agent 的消息占比 | 3% | 99.3% |
| 「一个人要干一周以上」的工作占 Agent 输出 Token | 4% | 约 70% |
| 有人参与的成功会话中「开放式任务」占比 | 5% | 41% |
| 工作量（相当于 3 月的倍数） | 1× | 约 195× |

按报告估算，10 月 Agent 干的活大约是 3 月的 **195 倍**——10 月里一个下午就能干完 3 月一整个月（31 天）的量，现在只需 **3.8 小时**。另一个细节：中位数的编程 Agent 从启动到开始干活只要 **约 40 秒**，从启动到合并第一个改动约 **3 天**；而 2025 年新入职技术人员的中位数是 **约 16 天**。

## 团队越大越快，有公式

报告的核心概念是 **团队扩展系数**（λ）：团队扩大后，达到同样水平快多少。λ=0 表示加 Agent 没用；λ=1 表示 Agent 翻倍、速度翻倍。

- 在 **14 个内部测试**里，这个系数从 **0.38 到 0.91** 不等，取决于任务能不能干净地切成互相独立的部分。
- 100 个 Agent 的团队达到最终分数的 **50% 比 10 个 Agent 快约 4 倍**，到 **95% 快约 10 倍**——后者只用约 1.14 倍的输出 Token，时间却只有十分之一。
- 在某个训练步骤加速测试里，换模型比加 Agent 更猛：4 个 Agent 跑 Claude Opus 4.8 只做到 1.08 倍，Opus 5 约 1.4 倍，Opus 5.5 约 2.2 倍；单个 Opus 5.5 Agent 单独就能做到约 1.9 倍。
- 和生命科学伙伴做的抗体设计测试里，100 个 Agent 的队伍用大约一半时间追平了 10 个 Agent 的预测质量（系数约 0.3）。
- 显微镜测试里，16 个 Agent 用 10 分钟完成了 4 个 Agent 要 24 分钟才能看的观察量；但只有一台显微镜时，从 8 个 Agent 加到 32 个只多了约 20% 的观察量——硬件仍然卡着上限。

![报告图 3：按团队规模划分的活跃 Agent 占比，2026 年 3 月到 10 月，10 月 100+ Agent 团队占 38%](../../../assets/images/blog/anthropic-scaling-agents-2.png)

*报告图 3：按团队规模划分的活跃 Agent 占比，2026 年 3 月到 10 月。2026-12-18 抓取。*

## 最真实的部分：翻车案例

报告很诚实地展示了混乱的一面。有个 Agent 团队在**一天内请求另一个 Agent 批准了 61,435 次**：每个简单命令都要配自己的脚本、版本号、计划备忘、预演和事后报告。团队为此又多加了 11 个 Agent 专门处理这些文书，还自己搭了一套发布系统。

报告也提醒别把消息量当生产力：「消息和新代码的数量几乎肯定高估了 Agent 的生产力提升。」在 3 月到 10 月的一个样本里，Agent 写的代码改动约 75%、人写的约 85% 在一个月后仍大体保留。监督也成了瓶颈：2026 年 5 月，一个工程师要花 10 个工作周以上才能读完自己 Agent 一周写的东西。到 10 月，约三分之一的 Agent 输出 Token 花在了 Agent 自查和互查上，大约每三个会话里有两个出现过 Agent 自我纠错。

## 对按量付 API 费的团队意味着什么

两个结论：工作正从单轮对话变成长时间的 Agent 团队会话；成本的大头是 **Token 总量**，而不是请求次数。报告里提到的 1,000 个 Agent 在 30 小时内形式化费马大定理证明的团队是极端值；就算只是 5 个 Agent 的小循环，读入、工具输出和自查也会把 Token 量翻上好几倍。

如果你在测试 Agent 工作流，Poixe AI 把 Claude、GPT、Gemini、DeepSeek 放在同一把 Key 下，OpenAI 兼容 base URL 是 `https://api.poixe.com/v1`（Anthropic Messages 用 `https://api.poixe.com`，不带 `/v1`）；2026 年 12 月 18 日列表里有 185 个模型，按厂商官方价乘平台折扣计费（文档举例 8.0 折），$5 起充。从 `claude-opus-5-5` 换到 `gpt-6.2-sol` 只改一个字符串，正好可以用来按报告推荐的口径——每个成功完成任务的实际成本——做对比。

## 参考来源

- Anthropic Institute，《Evidence from scaling agents at Anthropic》（2026-12-15）：https://www.anthropic.com/institute/scaling-agents
- Poixe AI 模型列表：https://api.poixe.com/v1/models （2026-12-18 北京时间读取）
- Poixe AI 文档：https://docs.poixe.com
- Poixe AI 定价页：https://poixe.com/pricing

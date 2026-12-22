---
title: "Modal-Bench 实测 30 个编程 Agent：Fable 5.2 分最高但最贵，Gemini 4 Neon 用 1/3 的钱追平（2026 年 12 月）"
pubDatetime: 2026-12-22T17:05:00Z
modDatetime: 2026-12-22T17:05:00Z
description: "Modal 在 12 月 21 日发布 Modal-Bench：16 个真实云端任务、30 个编程 Agent 端到端跑完。Claude Fable 5.2 拿 91.7 分但一次 $29.28、156 分钟；Gemini 4 Neon 91.3 分只要 $8.89、48 分钟；GPT-6.3 Astra 用 8 分钟、$3.75 拿到 84.0。开源模型 GLM-5.4、MiniMax M4 进了第一梯队但并不便宜。附这些模型在 Poixe AI 上 8 折后的每百万 Token 价格。"
tags: [modal-bench, coding-agents, benchmarks, claude-code, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/modal-bench-coding-agents-2026-cover.jpg"
---

![Modal-Bench 官方封面：Modal 云平台上的编程 Agent 基准](../../../assets/images/blog/modal-bench-coding-agents-2026-cover.jpg)

*Modal 官方封图（modal.com/benchmark）。*

**2026 年 12 月 21 日**，Modal 发布了 [Modal-Bench](https://modal.com/benchmark)。它不跑单元测试：每道题都来自 Modal 真实客户的负载，Agent 自己写代码、部署上线，评分器再去调这个活着的服务，按正确性、延迟、吞吐、可靠性和成本打分。16 道题、4 个方向（推理、沙箱、训练、批处理），发布博客里是 28 个 Agent，两天后榜单上是 30 个。

有意思的不是谁第一，而是：榜首三名的分数在误差范围内打平，花的钱差了 8 倍。

## 分数是怎么算的

榜单页的方法说明（2026-12-23 读取）：正确性 48%、速度 28%、成本 21%、可靠性 3%。题目包括「给呼叫中心托管多个微调语音模型」这种：要求单次调用延迟、突发延迟、流式速度、被杀容器后的恢复时间，还要给闲置时保温的 GPU 算钱。

每个 Agent 每题跑 5 次（Claude Fable 5.1 和 Gemini 4 Argon 因为很快被新版本取代只跑了 2 次），统一用厂商**默认思考强度**，在 Modal Sandbox 里通过 Harbor 跑。分组用 Scott-Knott ESD，同一档里的 Agent 在统计上无法区分。16 道题和判分器开源在 [GitHub](https://github.com/modal-projects/modal-bench)，参考答案和 Agent 的对话记录不公开。

## 榜单前十

![Modal-Bench 榜单前 8 名：Fable 5.2 91.7 分、$29.28、156 分钟，Gemini 4 Neon 91.3 分、$8.89、48 分钟](../../../assets/images/blog/modal-bench-coding-agents-2026-2.png)

*modal.com/benchmark 截图（2026-12-23）。前八行分数都在 84 分以上，成本差了 8 倍。*

| # | Agent（工具 · 思考强度） | 分数 | 单次成本 | 耗时 |
|---|---|---|---|---|
| 1 | Claude Fable 5.2（Claude Code · high） | **91.7 ±5.0** | **$29.28** | 156 分钟 |
| 2 | Gemini 4 Neon（Cursor CLI · high） | 91.3 ±3.8 | $8.89 | 48 分钟 |
| 3 | Gemini 4 Hydrogen（Cursor CLI · high） | 88.5 ±3.0 | $5.87 | 37 分钟 |
| 4 | Gemini Helium（Devin · high） | 88.5 ±3.6 | $5.76 | 31 分钟 |
| 5 | Claude Opus 5.5（Claude Code · medium） | 87.9 ±6.6 | $12.90 | 77 分钟 |
| 6 | Gemini 4 Carbon（Cursor CLI · medium） | 87.3 ±5.5 | $13.27 | 69 分钟 |
| 7 | Gemini 4 Argon（Cursor CLI · medium） | 85.6 ±7.4 | $11.25 | 64 分钟 |
| 8 | GPT-6.3 Astra（Codex · low） | 84.0 ±7.4 | $3.75 | 8 分钟 |
| 9 | Claude Fable 5.1（Claude Code · high） | 83.7 ±8.6 | $15.44 | 63 分钟 |
| 10 | GPT-6.2 Sol（Codex · medium） | 83.6 ±6.6 | $4.28 | 15 分钟 |

看误差范围：第一名和第二名差 0.4 分，落在 ±3.8 的区间里，分数算打平。成本不平：$29.28 对 $8.89，156 分钟对 48 分钟。这也是 Modal 博客开篇先讲的那句，按 Token 付钱的人更该看这列。

## 开源模型不再是「便宜角落」

GLM-5.4 最终是 **83.0 分、$43.69、212 分钟**——全榜最贵的一次，比 GPT-6.3 Astra 贵 12 倍，分数还低 1 分。MiniMax M4 82.6 分 $23.36、197 分钟；Kimi K3 71.9 分 $14.72；DeepSeek V4.1 Flash 71.7 分 $21.74；Qwen 3.8 2.4T 67.4 分 $15.41。Modal 自己的解读是：GLM-5.4 比 GLM-5.3 的 72.1 分高，是「干得更久」换来的；Kimi K3.1 Pro 反过来，71.5 分只要 32 分钟、$6.59，而 Kimi K3 是 71.9 分、85 分钟、$14.72。

也就是说，开源权重买到的是质量上的平权，不是账单上的。这张榜里真正的便宜线路是低思考强度：GPT-6.3 Astra 开 `low`，8 分钟、$3.75、84.0 分。

## 这些模型在 Poixe 上的 Token 价

先说清一件事：榜单里的**单次成本 = Agent 的 Token 费 + Modal 的算力费**，每 Token 打折不改变后一半。在这个前提下，下面给出榜单里 Poixe AI 有上架的模型、2026 年 12 月 23 日的官方价与 8.0 折价：

| Poixe 上的模型 ID | 官方价（输入 / 输出，每百万 Token） | Poixe 8.0 折 | 分数 |
|---|---|---|---|
| `claude-fable-5-2` | $8 / $40 | $6.40 / $32.00 | 91.7 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 | 91.3 |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $1.20 / $6.00 | 88.5 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 | 88.5 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 | 87.9 |
| `gemini-4-carbon` | $4 / $20 | $3.20 / $16.00 | 87.3 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 | 84.0 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | 74.5 |
| `kimi-k3` | $2.94 / $14.71 | $2.35 / $11.77 | 71.9 |

最突兀的是 **Gemini 4 Hydrogen**：88.5 分，Poixe 上 $1.20 / $6.00，Token 单价只有 91.3 分 Neon 的一半。GLM-5.4、MiniMax M4、Kimi K3.1 Pro 在 12 月 23 日的 Poixe `/v1/models` 里还没有，想跑这几个得另找渠道。

Poixe 的 OpenAI 兼容入口是 `https://api.poixe.com/v1`，Anthropic Messages 是 `https://api.poixe.com`（不带 `/v1`），$5 起充。

## 该记住的几条保留意见

- 16 道题都长成 Modal 的样子。作者原话是这些能力「可能」泛化到别的云，不是说已验证。
- 全部在默认思考强度下跑，调高后的分数未知。
- Fable 5.1 和 Gemini 4 Argon 每题只跑 2 次，误差条更宽。
- 榜单会变。发布博客写 28 个 Agent、第一梯队 83.0–91.7；两天后页面写 30 个，前五名是 91.7、91.3、88.5、88.5、87.9。引用时把日期一起写上。

## 参考来源

- Modal, "Modal-Bench: measuring coding agent performance on production cloud workloads"（2026-12-21）: https://modal.com/blog/modal-bench-measuring-coding-agent-performance-on-production-cloud-workloads
- Modal-Bench 榜单（30 个 Agent、分档方法、判分权重，2026-12-23 读取）: https://modal.com/benchmark
- Modal-Bench 题目与判分器（开源）: https://github.com/modal-projects/modal-bench
- Poixe AI 价格与模型列表（价格/ID 快照 2026-12-23）: https://poixe.com/pricing · https://docs.poixe.com · https://api.poixe.com/v1/models

---
title: "AI Agent 跑一个任务多少钱：3 天流片一颗 28nm 芯片，账单大约 50 美元（2026 年 12 月 API 价格换算）"
pubDatetime: 2026-12-31T13:20:00Z
modDatetime: 2026-12-31T13:20:00Z
description: "两位清华研究者让 GPT-5.5 和 Claude Opus 4.7 的编码 Agent 写参考模型、RTL、testbench 和版图，3 天从规格做到流片，按订阅折算约 50 美元。论文没公布 token 数，所以这里把同样的 50 美元按 2026 年 12 月 per-token API 价格换算：今天的前沿模型能买 156 万到 313 万输出 token，也把 50 美元没算进去的钱列清楚。"
tags: [ai-agents, llm-api, pricing, chip-design, cost-per-task]
draft: false
ogImage: "../../../assets/images/blog/ai-agent-cost-per-task-vibe-attention-chip-cover.png"
---

![Vibe-Attention 论文第 1 页：左边是 28nm 芯片的裸片显微照片与版图，右边是标题和摘要](../../../assets/images/blog/ai-agent-cost-per-task-vibe-attention-chip-cover.png)

*arXiv:2612.43926 第一页（2026 年 12 月 27 日提交）。左：流片回来的芯片裸片照片，边长 0.91 mm；右：同比例版图。来源：Zhishuai Zhang、Zengchun Chen，arXiv。*

2026 年 12 月 27 日挂上 arXiv 的一篇论文，给「Agent 能不能干真活」这场争论提供了一个很具体的数据：在两名人类 supervising 下，AI 编码 Agent 把一颗 28nm 注意力加速器从规格做到**流片只用了三天**，「按订阅折算的成本约 50 美元」。

论文是 [Vibe-Attention: A Silicon-Validated 28 nm Attention Chip Designed and Taped Out with AI Agents in Three Days](https://arxiv.org/abs/2612.43926)，作者 Zhishuai Zhang（清华大学，现 ETH Zürich）和 Zengchun Chen（清华大学）。12 月 30–31 日它在 AI 日报和 X 上传开。如果你想给「**AI Agent 跑一个任务多少钱**」找个参照，这是目前最具体的公开数字，也是最容易被读歪的一个。

## 论文到底做了什么

芯片算的是**一个 INT8 注意力头**（64 token、128 维特征），是大模型的积木块，不是完整的 LLM 处理器。两个人定指标、选架构、逐阶段评审；Agent 写定点 Python 参考模型、SystemVerilog RTL、testbench 和测试向量，然后跑综合、布局布线。

| 指标 | 2605（已流片） | 2612（重设计，仅仿真） |
|---|---|---|
| 工艺 / 核心面积 | 28nm CMOS，0.31 mm²（540 × 576 µm） | 算术、SRAM、映射逻辑面积相同（−0.16%） |
| 频率 | 0.95 V 下 390 MHz（395 MHz 挂） | 390 MHz 是设计目标 |
| 单元 | 21,602 个叶单元，其中 6,355 个时序单元 | — |
| 每头核心周期 | 924,928 | 66,511（少 13.91 倍） |
| 含数据传输的每头周期 | 7,351,820 | 83,935（少 87.6 倍） |
| MAC 利用率 | 28.34% | 98.53% |
| SystemVerilog 行数 | 2,414 | 932 |
| 功耗 | 0.90 V / 100 MHz 下核心 5.81 mW；全轨每头 58.4 µJ | — |

硅上验证：一颗封装好的芯片在室温下，14 组输入共 458,752 个数值与参考模型逐比特一致；MNIST 跑完的 1,638,400 个数值同样一致。整数模型前 50 张测试图答对 44 张，浮点模型是 86%。

## 50 美元那句话，以及它没算进去的东西

关键就一句：

> "With four to eight concurrent sessions of GPT-5.5 and Claude Opus 4.7, this work took three days, at a prorated subscription cost of about $50."

引用之前先看清边界：

- **三天只是设计。** 测试又花了三天，「从焊接到最后一次测量」。
- **这是订阅折算价，不是 API 账单。** 论文没公布 token 数、没公布两个模型各占多少、也没给 session 日志，所以这 50 美元没法从外部复算。
- **流片、封装、测试是另外的钱。** 致谢里感谢两位清华教授资助流片、封装和测试，并提供了 MPW 档期。真做芯片，掩膜和 shuttle 才是大头，这些不在 50 美元里。
- **重设计用的是更新的模型。** 2612 版是「GPT-6.3 Astra in Codex」从 2605 的 RTL 出发改的，用了「数轮、每轮不到一小时」。

## 50 美元在 API 上能买多少 token

如果不用订阅、改成按 per-token API 跑同样三天，你能控制的就是每百万 token 的单价。下表是 2026 年 12 月的官方价，以及 Poixe AI 的 8 折档（论文用的两个模型 + 今天的对应型号），2026-12-31 对照 `api.poixe.com/v1/models`（188 个 ID）和 poixe.com/pricing 背后的价格表核对。

| 模型（Poixe ID） | 官方价 输入 / 缓存 / 输出（每百万） | 8 折 输入 / 缓存 / 输出 | 50 美元只买输入 | 50 美元只买输出 |
|---|---|---:|---:|---:|
| `gpt-5.5` | $5 / $0.5 / $30 | $4.00 / $0.40 / $24.00 | 1,250 万 token | 208 万 token |
| `claude-opus-4-7` | $5 / $0.5 / $25 | $4.00 / $0.40 / $20.00 | 1,250 万 token | 250 万 token |
| `claude-opus-5-6` | $4 / $0.2 / $20 | $3.20 / $0.16 / $16.00 | 1,563 万 token | 313 万 token |
| `gpt-6.3-astra` | $8 / $0.4 / $40 | $6.40 / $0.32 / $32.00 | 781 万 token | 156 万 token |
| `deepseek-flash`（空闲时段） | $0.149 / $0.003 / $0.597 | $0.119 / $0.0024 / $0.478 | 4.19 亿 token | 1.05 亿 token |

表里能看出两件事。第一，50 美元在论文用的前沿模型上约等于 **156 万到 313 万输出 token**。三天、4–8 个并行编码 session，量级上确实装得进去——所以这个数字不离谱，但它只是合理，不是被验证：token 数没人公布。

第二，**他们用的模型现在反而是贵的那个**。8 折下 Claude Opus 5.6 是 $3.20 / $16.00，Opus 4.7 是 $4.00 / $20.00，两边都便宜 20%。同样的 50 美元，今天能买 313 万输出 token，而不是 250 万。2027 年重跑同样三天，账应该低于 50 美元，而不是高于。

## 这 50 美元证明不了什么

- **只有一个注意力头、一颗芯片。** 核心面积 0.31 mm²，算的是 64 token 的一个头，是 demo 模块，不是能跟量产加速器竞争的东西。
- **13.91 倍是仿真结果。** 2612 重设计只用录下来的硅上数据在仿真里验证过，没有流片；390 MHz 是目标频率，87.6 倍的传输加速来自一条只存在于纸面的并行总线。
- **没有时钟门控。** 流片芯片空闲时核心仍耗 4.36 mW，关时钟是 0.64 mW，因为寄存器没有门控——Agent 优化的是 RTL，不是低功耗方法学。
- **模型落后两代。** 原始设计用 GPT-5.5 和 Opus 4.7，这让结果成了 2027 年 Agent 能力的下限而不是上限，也让「AI 设计芯片」的跨论文对比很难做。
- **瓶颈是人，不是 Agent。** 论文表 1 里人类那一列写着：设计目标、架构、trade-off、评审、参考脚本、floorplan 评审、顶层电源和时钟布线。

## 用 API 跑同样的事

芯片的 RTL、参考模型和录下来的输出都公开在 [github.com/cascode-ai/vibe-attention-rtl](https://github.com/cascode-ai/vibe-attention-rtl)（MIT 许可，2026-12-31 查是 9 个 star）。

![GitHub 仓库 cascode-ai/vibe-attention-rtl 页面：2605 与 2612 目录，README 写明只有 2605 已流片](../../../assets/images/blog/ai-agent-cost-per-task-vibe-attention-chip-2.png)

*2026-12-31 的仓库页。README 把边界说得很直：「Only 2605 has been fabricated... The 2612 design still needs physical implementation and hardware validation.」9 个 star、MIT 许可，语言占比 SystemVerilog 54.4% / Python 41.4%。截图：github.com。*

论文里那三个模型 ID 在同一个 OpenAI 兼容 key 上都能调：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-opus-4-7","messages":[{"role":"user","content":"Write a fixed-point INT8 attention head reference model in Python."}]}'
```

把 `model` 换成 `gpt-5.5`、`gpt-6.3-astra` 或 `claude-opus-5-6` 即可（Anthropic Messages 走 `https://api.poixe.com`，不带 `/v1`）。$5 起充够单个 session 用；够不够三天、8 个并行 Agent，完全取决于你的 harness 烧多少 token——而这正是论文没给的数字。

## 参考来源

- Zhishuai Zhang、Zengchun Chen，[Vibe-Attention: A Silicon-Validated 28 nm Attention Chip Designed and Taped Out with AI Agents in Three Days](https://arxiv.org/abs/2612.43926)（arXiv:2612.43926v1，2026-12-27 提交；2026-12-31 核对 PDF 正文）
- [github.com/cascode-ai/vibe-attention-rtl](https://github.com/cascode-ai/vibe-attention-rtl) — RTL、参考模型、芯片输出记录，MIT 许可；仓库数据经 GitHub REST API 2026-12-31 查询
- Crypto Briefing，[Tsinghua researchers say AI agents designed a working AI chip in three days](https://cryptobriefing.com/tsinghua-ai-agents-design-chip-three-days)（2026-12）
- Dosa AI Tools，[Today in AI, December 31 2026](https://ai.dosa.dev/blog/today-in-ai-2026-12-31)（当日汇总）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models) 与 [poixe.com/pricing](https://poixe.com/pricing) 背后的价格表（188 个 ID、官方价与 8 折档，2026-12-31 核对）

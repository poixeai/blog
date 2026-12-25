---
title: "LLM-jp-4.2 8B 发布：日本 NII 的 Apache-2.0 思考模型，67.14 分反超自家 33B（2026）"
pubDatetime: 2026-12-25T13:20:00Z
modDatetime: 2026-12-25T13:20:00Z
description: "日本国立情报学研究所（NII）2026-12-25 发布 llm-jp-4.2-8b-thinking：预训练底座和 4.1 8B 完全相同，只重做了后训练（SFT+DPO、数学/编程/SWE 三路 RL、Task Arithmetic 合并、MOPD 蒸馏），综合分从 55.45 升到 67.14，超过自家 33B 的 65.16。附规格、分项分数表、本地跑的体积和它仍输给 Qwen 的地方。"
tags: [llm-jp, 日本, 开源权重, 推理模型, 本地模型]
draft: false
ogImage: "../../../assets/images/blog/llm-jp-4-2-8b-cover.png"
---

![Hugging Face 上的 llm-jp/llm-jp-4.2-8b-thinking 模型卡](../../../assets/images/blog/llm-jp-4-2-8b-cover.png)

*Hugging Face 上的 `llm-jp/llm-jp-4.2-8b-thinking` 模型卡（2026-12-25 截图），下面是 NII 自己的综合分柱状图。*

日本国立情报学研究所（NII）大规模语言模型研究开发中心在 **2026 年 12 月 25 日**放出了 **llm-jp-4.2-8b-thinking**，是 LLM-jp-4.2 系列的第一个模型。这次发布最值得看的一点是：**预训练底座根本没换**。它还是 9 月 LLM-jp-4.1 8B 用的同一个 `llm-jp-4-8b-base`，NII 只重写了后训练流水线，综合分就从 55.45 涨到 67.14——超过了自家 LLM-jp-4.1 的 33B 模型（65.16），在 NII 自己的评测里和 Qwen3.5-9B（67.02）打平。

## 规格与发布内容

| 项目 | llm-jp-4.2-8b-thinking |
|---|---|
| 参数量 | 总计 8,590,200,832（嵌入 8.05 亿 + 非嵌入 77.8 亿） |
| 结构 | Dense，32 层，隐藏维度 4,096，32 头 |
| 上下文 | 65,536 tokens |
| 语言 | 日语、英语 |
| 预训练 | 11.7T tokens，与 LLM-jp-4.1 8B 同一底座 |
| 后训练 | SFT + DPO，分领域 RL 专家，Task Arithmetic 合并，MOPD 蒸馏 |
| 协议 | Apache-2.0 |
| 权重 | Safetensors BF16、FP8、GGUF，另有一个 Eagle-3 草稿模型 |
| 数据 | SFT / DPO / RL 数据集一并公开 |

Hugging Face 仓库建于 12 月 22 日，发布当天才更新完；GGUF 仓库里 **Q4_K_M 是 5.50 GB**，BF16 GGUF 17.19 GB（2026-12-25 查文件列表）。NII 说系列里的 32B-A3B 和 33B 准备好就放。

## 分项分数表，包括它输在哪

模型卡把 8 个 10B 以下模型放在五个类别上等权平均：

| 模型 | 综合 | 知识 | 推理 | 编程 | 指令跟随 | Agent |
|---|---|---|---|---|---|---|
| granite-4.2-8b | 68.4 | 59.9 | 79.0 | 86.5 | 79.9 | 36.9 |
| **llm-jp-4.2-8b-thinking** | **67.1** | 73.0 | 71.6 | 81.5 | 75.1 | 34.5 |
| Qwen3.5-9B | 67.0 | 74.1 | 79.9 | 83.4 | 64.7 | 33.0 |
| llm-jp-4.1-8b-thinking | 55.5 | 71.1 | 55.7 | 72.2 | 63.7 | 14.6 |

（模型卡正文给的是 67.14、67.02、55.45 两位小数，柱状图取一位。）

![NII 评测图：8 个 10B 以下模型的综合分](../../../assets/images/blog/llm-jp-4-2-8b-2.png)

*模型卡里的综合分柱状图（NII，2026-12-25）：granite-4.2-8b 以 68.4 排第一，llm-jp-4.2-8b-thinking 67.1 排第二。*

这行分数要照着看：涨得最猛的是 **Agent（+19.9 分）和推理（+15.9 分）**，知识只动了 +1.9。推理上它仍然输给 Qwen3.5-9B（71.6 对 79.9），编程输给 granite（81.5 对 86.5），NII 的技术博客自己也承认数学和科学类评测还是短板。它是一枚「日语优先」的模型把自己做到能打了，不是新的榜主。

## 训练上改了什么

- **第一阶段，SFT + DPO。** 约 350 亿 token 的 SFT 数据（大约是 4.1 的 3 倍），里面有终端操作和修 bug 的 Agent 轨迹；DPO 用了约 53 万组回答对（4.1 8B 的 1.7 倍）。Agent 数据大部分由 gpt-oss-120b 通过 mini-swe-agent 和 OpenCode 两套 harness、三档 reasoning effort 生成。
- **第二阶段，分领域 RL 专家。** 数学、竞技编程（会津大学 AOJ 题）、软件修 bug 三路分别做强化学习。NII 报告 SWE 专家训练过程中 SWE-bench Verified 的 pass@1 从 **17.2% 涨到 34.4%**。
- **第三阶段，合并与蒸馏。** 先用 Task Arithmetic 把三个专家参数合起来，再用 Multi-Teacher On-Policy Distillation（MOPD）把它们蒸回一个学生模型。
- **Chat Template v2.1.1。** 默认改成 `toolloop`：调用工具前的推理不再被删掉，而是在这一轮内保留在历史里，模型可以拿之前对 bug 的假设去对照命令返回的结果。

Agent 环境的工程量也值得一嘴：NII 从 8 个数据源收任务，筛选、去重、验证后留下 **47,794 条**；SFT 轨迹过滤掉「自称 ChatGPT」这类身份污染后剩 57,776 条（4.1 就有这个毛病）。

## 本地怎么跑

8.6B 的 Dense 模型，Q4_K_M 只要 5.5 GB，16 GB 的笔记本就能装；65,536 的上下文塞一个仓库绰绰有余。坑在 tokenizer：聊天模板写着「兼容 OpenAI Harmony 响应格式」，但它用的 tokenizer 和 `openai-harmony` 假设的那个不一样，用自己解析 Harmony 的工具会直接乱码。用仓库自带的 tokenizer（cookbook 里有示例）。

模型卡里还有两个提醒：这些是**研究与开发用模型，不建议直接用在生产服务**；投机解码用的 Eagle-3 草稿模型就是 LLM-jp-4.1 8B 那个，权重没有为 4.2 重新训练。

API 这边，Poixe AI 的 `/v1/models` 在 2026-12-25 查没有 llm-jp 的 ID（共 188 个模型），眼下只能自己部署。要是想按 token 付费，该网关的 Claude Haiku 5.5 也是官方价 8 折（每百万输入 $0.08 / 输出 $0.40），最低充 5 美元。

## 参考来源

- [llm-jp/llm-jp-4.2-8b-thinking（Hugging Face）](https://huggingface.co/llm-jp/llm-jp-4.2-8b-thinking) — 模型卡、结构表、评测设置、协议（2026-12-25 读取）
- [llm-jp/llm-jp-4.2-8b-thinking-GGUF](https://huggingface.co/llm-jp/llm-jp-4.2-8b-thinking-GGUF) — Q4_K_M 5.50 GB、BF16 17.19 GB 文件列表
- [NII LLMC：LLM-jp-4.2 モデルの公開](https://llmc.nii.ac.jp/llm-jp/blog/llm-jp-4-2-8b/) — 2026-12-25 技术博客：RL 各阶段、47,794 条任务、chat template 改动
- [NII LLMC 公告：LLM-jp-4.2 8B モデルを公開](https://llmc.nii.ac.jp/topics/llm-jp-4-2-8b) — 55.45 → 67.14、33B 65.16、Qwen3.5-9B 67.02、数据规模
- [llm-jp-4-cookbook](https://github.com/llm-jp/llm-jp-4-cookbook) — 用法与 tokenizer 说明
- Poixe AI：[模型列表](https://api.poixe.com/v1/models) · [价格](https://poixe.com/pricing) · [文档](https://docs.poixe.com)

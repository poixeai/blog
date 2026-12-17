---
title: "英伟达 Nemotron 3.5 Decision：开源 8B 决策模型，一次前向直接给概率"
pubDatetime: 2026-12-17T12:27:00Z
modDatetime: 2026-12-17T12:27:00Z
description: "英伟达 12 月 15 日发布 Nemotron 3.5 Decision：8.49B 开源权重决策模型，不生成文字，一次前向返回每个选项的概率，RTX PRO 6000 上约 18ms，OpenRouter 有免费端点。"
tags: [nvidia, open-weights, models, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/nemotron-3-5-decision-cover.png"
---

![Hugging Face 上 NVIDIA-Nemotron-3.5-Decision-8B-BF16 的模型卡](../../../assets/images/blog/nemotron-3-5-decision-cover.png)

*截图：Hugging Face 模型卡——8.49B 参数、131,072 Token 输入、OpenMDW 1.1 协议，2026-12-17 抓取。*

问聊天模型「这张工单急不急」，它会回你一段话，然后你的代码还得从这段话里抠出「是」或「否」，而且完全不知道模型有多确定。英伟达 **Nemotron 3.5 Decision**（2026 年 12 月 15 日发布）干脆不写这段话：你给它证据、一个问题、几个选项，它一次前向就返回每个选项的概率。

这是英伟达第一个专门的决策模型，权重开源，体量小到可以放在 Agent 旁边当分类器，而不是当第二个大脑。

## 它到底做什么

一次请求三部分：**state**（工单、文档、待执行工具调用、Agent 的推理片段——纯文本或 JSON）、**question**（要决定什么）、**options**（选项）。同一个调用支持三种题型：`noul`（是非题，返回「是」的概率）、`choice`（每个选项一个概率并给出最可能项，OpenRouter 页面写最多 256 个选项）、`score`（有序评分量表每档一个概率，外加期望分数）。全程不生成文字，所以没有回复要解析。

它有两种注意力布局：**准确模式**（默认）让 state 和每个问题一起读；**吞吐模式**把 state 只编码一次，一次前向回答多个问题。英伟达和模型卡都提醒：吞吐模式下 state 不再关注问题，预测可能变、准确率可能下降——而公开榜单上的分数是在这种打包模式下测的，不是 BF16。

## 规格

| 项目 | 数值 |
|---|---|
| 参数量 | 8.49B |
| 架构 | Ministral 3 稠密 Transformer，双向注意力 |
| 最大输入 | 每次读取 131,072 Token（state + 问题 + 选项 + 模板） |
| 权重 | BF16（约 17 GB）或 NVFP4（推荐） |
| 输出 | JSON 决策、概率、分数 |
| 发布时间 | 2026 年 12 月 15 日（Hugging Face、NVIDIA API Catalog） |
| 协议 | OpenMDW 1.1，允许商用 |

部署方式给得很全：Transformers 5.23.0+ 的 `decision` pipeline、`transformers serve`（HTTP 端点 `POST /v1/systemone`）、vLLM 镜像 `vllm/vllm-openai:nemotron-3.5-decision-8b`、SGLang、llama.cpp、NVIDIA NIM。托管侧有 OpenRouter、BLACKBOX.AI、SageMaker JumpStart、Microsoft Foundry 和一串 GPU 云。

## 英伟达给的数字

核心卖点是速度：在 Decision Index 上，英伟达称单张 RTX PRO 6000 上**每次决策中位延迟约 18ms**，是 5B–10B 参数档里最快的；同尺寸分数更高的模型更慢，比它更快的只有小得多、分数低得多的模型。在 EXO Labs 的 local.ai 基准里，它落在 DGX Spark 上的速度-准确率前沿。

公布的成绩（均为 NVFP4 权重）：

- **Artificial Analysis Decision Index v2.1：66**（吞吐模式，DeepInfra 端点）。
- **Hugging Face Decision Index 0.4.1：总分 56.53**，公开指数 70.61，单张 RTX PRO 6000 实测。
- 分项：When2Call 91.48（准确率）、BFCL 98.05（case 完全匹配）、PhishNChips 98.80、MMLU-Pro 66.80、GPQA Diamond 46.43、HLE 13.17。

这些公开分项也划出了小决策模型的边界：工具调用时机、分类很强，硬推理一般——这正是设计意图，难题本来就该交给更大的模型。

## 早期用户测出来的数字

英伟达列了一批合作方结果，读的时候记住它们**是针对任务后训练过的**，不是开箱数字：

- **SAP**：发票到付款流程，把业务规则写进 prompt，4,062 条留出决策答对 **98.7%**，重复发票几乎 100% 抓到。
- **Thoughtworks**：银行助手基准，66 次隐藏提示注入抓到 59 次、72 条客户敏感数据抓到 72 条，每条消息全部检查耗时 **0.48 秒**，推理模型要 14.2 秒。
- **CrowdStrike**：安全告警分流微调后相对准确率提升 **15%**，算力约为原先的五分之一。
- **Docusign**：短 LoRA 把文档分类 F1 从约 **66% 提到 82%**。
- **Plurai**：后训练后自家决策基准 **37.6% → 52.3%**；**WRITER** 在线索评分上报告提升 17 个百分点。

## 这个品类为什么突然挤满人

英伟达博客里有个数据解释了时机：2026 年 9 月中到 10 月底，决策模型在 **OpenRouter 全部请求里的占比从零涨到超过 20%**，仅次于文本模型。逻辑是直白的成本账：如果每个「下一步调哪个工具」都交给旗舰模型，Agent 成本就跟着步数线性上涨；而一个 18ms 返回校准概率的模型，能让你的代码设个阈值，只在低置信度时升级。

![OpenRouter 上 NVIDIA: Nemotron 3.5 Decision 8B 的模型页](../../../assets/images/blog/nemotron-3-5-decision-2.png)

*截图：OpenRouter 模型页——131K 上下文、免费端点，付费价卡标 $0.042 输入 / $0 输出每百万 Token，2026-12-17 抓取。*

OpenRouter 上除了付费条目还有一个**免费端点**。英伟达在免费端点上的提示写得很明白：不要上传机密或个人数据，会话会被记录用于改进英伟达产品。生产环境要么付费端点，要么自部署。

## 怎么试，以及和 Poixe 的关系

最快的路是 OpenRouter 免费端点或 NVIDIA API Catalog。本地测试装 `transformers>=5.23.0`，用 `trust_remote_code=True` 调 `decision` pipeline；17 GB 的 BF16 权重，只要显存有余量的 Ampere 及更新 GPU 都能跑。

一句实话：2026-12-17 实测 `https://api.poixe.com/v1/models` 仍是 **186 个模型**，里面没有 Nemotron 决策模型。Poixe 承接的是循环的另一半——决策模型把活交出去的那批文本模型，按官方价 **8.0 折** 计费、**5 美元起充**：`gpt-6-luna` $0.08 / $0.40 每百万 Token，`claude-haiku-5-5` $0.08 / $0.40，正好是「18ms 模型不确定时才升级」这个价位段。

## 参考来源

- NVIDIA 技术博客 — Nemotron 3.5 Decision：https://developer.nvidia.com/blog/nvidia-nemotron-3-5-decision-brings-fast-accurate-decisions-to-ai-agents/
- Hugging Face — NVIDIA-Nemotron-3.5-Decision-8B-BF16 模型卡：https://huggingface.co/nvidia/NVIDIA-Nemotron-3.5-Decision-8B-BF16
- NVIDIA build — 模型卡与托管端点：https://build.nvidia.com/nvidia/nemotron-3.5-decision-8b/modelcard
- OpenRouter — Nemotron 3.5 Decision 8B 页面：https://openrouter.ai/nvidia/nemotron-3.5-decision-8b
- Google Cloud — 迁移到 Interactions API（generateContent 状态）：https://docs.cloud.google.com/gemini/platform/models/capabilities/interactions/migrate-to-interactions-api
- Poixe AI 价格页：https://poixe.com/pricing
- 模型列表：https://api.poixe.com/v1/models（186 个，2026-12-17 实测）

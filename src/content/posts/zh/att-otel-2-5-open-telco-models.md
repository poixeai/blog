---
title: "AT&T 开源 OTel 2.5：四个电信专用模型，底座是 Muse Glimmer 和 EmbeddingGemma（2026）"
pubDatetime: 2026-12-21T13:22:00Z
modDatetime: 2026-12-21T13:22:00Z
description: "GSMA 的 Open Telco AI 于 2026-12-18 发布 OTel 2.5：30B 生成模型、740M 向量模型、1B 重排和 26B-A4B 决策模型，底座分别是 Muse-Glimmer-30B、EmbeddingGemma-2 和 Nemotron rerank。哪些真开源、AT&T 自报了什么、哪些还没验证。"
tags: [open-weights, telecom, gsma, open-models, ai-agents]
draft: false
ogImage: "../../../assets/images/blog/att-otel-2-5-open-telco-models-cover.png"
---

![GSMA 新闻稿配图：OTel 2.5 发布](../../../assets/images/blog/att-otel-2-5-open-telco-models-cover.png)

*GSMA 为 OTel 2.5 发布准备的配图，文章发布于 2026-12-18。来源：gsma.com。*

AT&T 和 GSMA 的 Open Telco AI 项目在 2026 年 12 月 18 日发布了 **OTel 2.5**：四个面向电信业务的开放权重模型，从生成回答到检索技术文档。这是该系列第二个版本（OTel 2.0 在 7 月发布），也是今年大型企业「拿别人的开源模型当底座、自己后训练、然后开源」这一路线里最具体的一次。

发布稿在基准测试上很克制，在架构和底座上写得很清楚。

## 四个模型分别是什么

| 模型 | 用途 | 底座（据 AWS / Databricks） |
|---|---|---|
| OTel-2.5-LLM-30B | 生成回答 | `meta-models/Muse-Glimmer-30B` |
| OTel-2.5-Embedding-740M | 检索技术资料 | `google/embeddinggemma-2` |
| OTel-2.5-Reranker-1B | 对检索结果重排 | `nvidia/llama-nemotron-rerank-1b-v2` |
| OTel-2.5-Decision-26B-A4B | 分类判断 | `StrandsAgents/strands-decider-26B-A4B-gemma4-v2-261` |

权重挂在 AT&T 技术负责人 Farbod Tavakkoli 的 Hugging Face 账号（`farbodtavakkoli`）下，训练和推理代码在 GitHub 的 `farbodtavakkoli/OTel` 仓库，Apache-2.0——**1,871 star、949 fork**，最近一次推送 2026-12-17（2026-12-21 查询）。

## 拿什么数据训出来的

GSMA 的说法是这次处理了**超过 3 万亿 token** 的电信专业和运营数据，来源包括标准组织文档和真实网络工作流；Databricks 的文章写得更具体：「处理了 3 万多亿 token 的数据，其中约 1 万亿用于训练」。覆盖 3GPP、ETSI、ITU、GSMA、O-RAN、CAMARA、Mplify 和 TM Forum ODA。数据生成用了 5 家以上厂商的 16 个模型，做了多模型打分和去重，然后全参 SFT、再做 GRPO/DPO。Farbod Tavakkoli 的原话是：他们「在 Databricks 上微调了一个 30B 模型，没有为此自建 GPU 集群」。

第二个卖点是部署自由：27 种训练软件、9 种推理软件可选，云端或本地都行，硬件覆盖 AMD、NVIDIA、AWS、Intel、Apple 和 Tenstorrent。GSMA 还引用 NVIDIA 的调查说 89% 的运营商已经在投入开源模型。

![Databricks 的 OTel 2.5 架构图：open models、AI compute、unified governance、data generation、open infrastructure 五层](../../../assets/images/blog/att-otel-2-5-open-telco-models-2.png)

*Databricks 的「OTel 2.5, layer by layer」分层图：图中 Databricks 组件是构建流水线，不属于开源的模型权重。*

## 为什么电信公司要自己训模型

OTel 不是要取代通用模型，GSMA 明确说它是「补充」。理由很朴素：前沿实验室拿不到电信的标准库和运营日志，通用模型回答电信问题经常是「自信地近似」。OTel 1.0 在 MWC 发布并配了论文（arXiv 2610.07766），现在这个系列在 Hugging Face 上有 GSMA 的排行榜，Databricks 说累计下载约 3,100 万次。

这个模式在 2026 年反复出现：运营商或大企业拿一个能力够强的开源底座，用行业数据后训练，然后直接发权重而不是只卖 API。垂直模型自托管成本低，也不存在被单一厂商锁定。

## 还没验证的部分

- 这次发布里的所有性能数字都来自 AT&T、GSMA 或 Databricks，公告没有附独立第三方评测。
- GSMA 文章标注 12 月 18 日，ET Telecom 的报道在 12 月 21 日；四个模型的清单在 GSMA、Databricks、AWS 三处一致。
- 名字和 OpenTelemetry 撞车：这里的 OTel 指 Open Telco，不是可观测性那个标准。
- AT&T 的下一步是把 OTel 放到 Databricks Unity Gateway 后面先服务自家业务单元，再给其他运营商——公告里这是计划，不是已上线。

## Poixe AI 的数字

如果只是想要一把 key 用主流模型，Poixe AI 目前有 **186 个模型 ID**，2,000 档按官方价 0.8 倍计费，约 106 个免费，$5 起充，base URL `https://api.poixe.com/v1`（Anthropic Messages 不带 `/v1`）。2026-12-21 本轮 Poixe 接口不可达，以上为前一天核对结果；OTel 是否已上架也没法核实。

## 参考来源

- GSMA 新闻稿 — OTel 2.5，四个新的 AT&T 模型（2026-12-18）：https://www.gsma.com/newsroom/article/otel-2-5-open-telco-ai-builds-momentum-with-four-new-att-models-for-practical-telco-grade-ai
- Databricks — How AT&T Built Open Telco (OTel) 2.5 on Databricks: https://www.databricks.com/blog/breaking-telco-ai-glass-ceilings-how-att-built-open-telco-25-databricks
- AWS for Industries — Fine-tuning and serving Open Telco (OTel) models on AWS Trainium: https://aws.amazon.com/blogs/industries/fine-tuning-and-serving-open-telco-otel-models-on-aws-trainium
- OTel 仓库：https://github.com/farbodtavakkoli/OTel
- OTel 模型页：https://huggingface.co/farbodtavakkoli/models
- GSMA Open Telco 排行榜：https://huggingface.co/spaces/GSMA/open-telco-leaderboard
- Poixe AI 价格与文档：https://poixe.com/pricing ，https://docs.poixe.com

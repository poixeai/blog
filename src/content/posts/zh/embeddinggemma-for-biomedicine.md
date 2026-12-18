---
title: "Google 发布 EmbeddingGemma for Biomedicine：440M 的医学嵌入模型，把 X 光、病历和单细胞数据放进同一个向量空间"
pubDatetime: 2026-12-18T09:20:00Z
modDatetime: 2026-12-18T09:20:00Z
description: "Google DeepMind 12 月 16 日发布 EmbeddingGemma for Biomedicine：把医学影像、临床文本和单细胞表达谱映射到同一个 768 维向量空间，激活参数 270M–440M，端侧版本小于 200 MB，hospital 内网离线就能跑。规格、Google 公布的基准成绩、本地怎么跑，以及它不能做什么。"
tags: [google, gemma, embedding-models, product-update]
draft: false
ogImage: "../../../assets/images/blog/embeddinggemma-biomedicine-cover.png"
---

![EmbeddingGemma for Biomedicine 官方主视觉](../../../assets/images/blog/embeddinggemma-biomedicine-cover.png)

*Google 官方主视觉。图：blog.google，2026-12-16。*

2026 年 12 月 16 日，Google DeepMind 发布了 EmbeddingGemma for Biomedicine，一个面向医疗 AI 开发者的开放嵌入模型。它不是聊天模型——只输出向量、不生成文字——而这恰恰是重点：医学影像、临床文本和单细胞基因表达谱被映射到同一个 768 维空间，模型小到能在医院内网、工作站，甚至断网的手机上跑起来。

## 为什么通用嵌入模型不够用

医院数据同时有两个麻烦：模态多（胸片、钼靶、病理切片、化验单、病历），而且通常出不了楼。通用嵌入模型主要用网页文本和日常照片训练，对临床缩写和影像细节不敏感；走云端嵌入 API 又要把病人数据发出去。Google 的说法是它两个问题一起解决：医学专用的检索能力，权重放在自己的硬件上。

还有一个让它从“能演示”变成“能用”的细节：上下文窗口 8,192 token，一次可以塞进一整份放射报告、一份多来源的 FHIR 患者摘要，或者一次四视图乳腺筛查，并且在不同分辨率下保留原始宽高比。

## 规格一张表

| 项目 | 数值 |
|---|---|
| 基于 | EmbeddingGemma 2，Gemma 4 架构 |
| 激活参数 | 纯文本约 270M；文本 + 图像约 440M |
| 检查点 | 约 740M 的统一包，还保留了 EmbeddingGemma 2 的 300M 音频编码器以兼容工具链 |
| 向量维度 | 768，可用 Matryoshka 截断到 512 或 256，索引存储最多省 3 倍 |
| 上下文 | 8,192 token |
| 权重内存 | 纯文本约 550 MB，含图像约 880 MB |
| 端侧 | LiteRT-LM 压缩版本最小 200 MB 以下 |
| 输入 | 2D 医学影像（放射、乳腺、病理、眼科、皮肤科）、临床文本、序列化的单细胞 RNA 表达谱 |
| 许可 | HAI-DEF 使用条款（Hugging Face 上需申请放行） |

## Google 公布的基准成绩

Google 称该模型在模型卡的 33 项主要生物医学基准里赢了 32 项，在 27 项影像和临床文本任务里有 26 项超过 MedSigLIP（后者激活的图像 + 文本参数接近它的两倍），并在 6 项单细胞线性探测基准上全部领先 scFoundation、Geneformer 这类专用模型。

![EmbeddingGemma for Biomedicine 评测数据表](../../../assets/images/blog/embeddinggemma-biomedicine-2.png)

*Google 公告帖里的评测对照表。图：blog.google。*

| 任务（指标） | EmbeddingGemma Biomedicine | EmbeddingGemma 2 | MedSigLIP |
|---|---|---|---|
| CheXpert，线性探测（AUROC） | 91.0 | 75.1 | 89.7 |
| MIMIC-CXR，图像生成报告（Recall@5） | 50.0 | 0.6 | 13.7 |
| VinDr-Mammo，零样本（AUROC） | 87.0 | 66.4 | 68.8 |
| SCIN 皮肤科（AUROC） | 83.6 | 77.0 | 81.2 |
| EyePACS 眼底（AUROC） | 86.8 | 75.2 | 85.7 |
| NCT-CRC-HE-100K 病理（平衡准确率） | 96.1 | 86.8 | 93.7 |
| PubMed QA 检索（Recall@1） | 88.0 | 79.3 | — |
| 纵向 FHIR 病历问答（Recall@5） | 98.5 | 87.6 | — |
| CZ CELLxGENE 单细胞（AUPR） | 89.8 | 46.5 | — |
| Tahoe-100M 药物扰动（AUPR） | 30.3 | 1.6 | — |

这些全是 Google 自己选的基准、自己跑的数，其中 PubMed QA 和纵向 FHIR 病历问答两行还标注为内部基准（基线由内部评测）。当厂商数据看就好，不是独立排名。

## 配 MedGemma 2 做本地 RAG

更实用的说法是院内检索增强生成。Google 表示，在模型卡的 10 项临床与多模态 RAG 基准上，用 EmbeddingGemma for Biomedicine 检索后，MedGemma 2 26B A4B 相对“不检索”全部提升。在一项合成的纵向病历问答测试里，只把嵌入模型返回的前 5 条记录交给 MedGemma 2，准确率就到 **95.0 %**，而把全部相关记录直接给它的上限是 **97.4 %**。每一条被检索出来的病历条目、指南都还能追溯到原文，这点对审计很关键。

Google 还提到乌干达的 Crane AI Labs 在用这个模型，让基层医务人员在没有网络的情况下，离线检索国家临床指南和影像资料。

## 怎么跑起来

权重在 Hugging Face、Kaggle 和 Google Cloud 的 Gemini 平台，按 HAI-DEF 使用条款分发；Hugging Face 仓库需要先接受条款才能看到文件。开箱支持 Transformers、Sentence Transformers、LiteRT-LM、vLLM、SGLang、MLX、llama.cpp（GGUF）和 Ollama，Ollama 里的名字是 `embeddinggemma-biomed`（`ollama pull embeddinggemma-biomed`）。Hugging Face 上有 4 个可交互的 Space 演示：胸片分类、相似病例检索、临床指南检索、数字病理；Google AI Edge Gallery 的 Android / iOS 版里还有一个搭配 MedGemma 2 E4B 的离线演示。

## 它不能做什么

- 它是嵌入模型：只返回向量，用于搜索、分类、聚类和检索，不负责回答问题。
- 许可是 HAI-DEF，不是 Apache；下载要过门槛，还附带一份禁止用途政策。
- Google 自己的免责声明写明：输出不用于直接指导诊断、患者管理或治疗，基准成绩只代表基线能力。
- 包里保留的音频编码器是为了兼容 EmbeddingGemma 2 的现有工具，公告并没有把音频当作医学能力来讲。

对调用 API 的人多说一句：嵌入模型走的是单独的接口。截至 2026 年 12 月 18 日，Poixe AI 的 `/v1/models` 里 185 个模型都是对话和生成类，没有嵌入模型——所以这个模型是典型的“自己部署”故事，而它 550 MB、可离线的设计本来也是奔着这个去的。如果你要的是用 API 调对话模型，Base URL 是 `https://api.poixe.com/v1`，按官方价 8.0 折计费，$5 起充。

## 参考来源

- Google 博客 — Introducing EmbeddingGemma for Biomedicine（2026-12-16）：https://blog.google/innovation-and-ai/technology/health/embeddinggemma-biomed/
- Google DeepMind — EmbeddingGemma for Biomedicine 模型页：https://deepmind.google/models/gemma/embeddinggemma-biomed/
- Google for Developers — HAI-DEF 文档与模型卡：https://developers.google.com/health-ai-developer-foundations/embeddinggemma-biomed
- Hugging Face — google/embeddinggemma-biomed（需申请）：https://huggingface.co/google/embeddinggemma-biomed
- Ollama 模型库 — embeddinggemma-biomed：https://ollama.com/library/embeddinggemma-biomed
- Poixe AI 模型列表（`/v1/models`，2026-12-18 实测 185 个）：https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing

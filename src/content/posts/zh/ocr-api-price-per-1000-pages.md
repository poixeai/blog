---
title: "OCR API 价格对比：识别 1000 页多少钱？Document AI、Textract、Mistral OCR 与自建全算一遍"
pubDatetime: 2026-12-29T06:25:00Z
modDatetime: 2026-12-29T06:25:00Z
description: "2026-12-29 官方标价：Google Document AI 每千页 $1.50，AWS Textract 纯文本 $1.50 但带表格 $15，Mistral OCR 4.1 统一 $4，自建 0.8B 开源模型 GPU 时价低于 $58.90 就划算。附按 token 计费的视觉模型怎么算。"
tags: [ocr, api-价格, mistral, google-cloud, aws]
draft: false
ogImage: "../../../assets/images/blog/ocr-api-price-per-1000-pages-cover.png"
---

![Mistral 文档定价页截图：OCR 4.1 每千页 $4，OCR 3 每千页 $2](../../../assets/images/blog/ocr-api-price-per-1000-pages-cover.png)

*Mistral 文档定价页，2026-12-29 截图：OCR 按每 1,000 页计费，不是按 token。*

OCR 是少数还在按「页」而不是按 token 计价的 AI 接口，好处是比价很直观，坏处是你最容易踩的坑也在这——最便宜的那个标价，通常读不了表格。下面把 **2026 年 12 月 29 日** 各家官网的标价摆到一张表里，再算一下自己跑开源模型的盈亏平衡点。

## 每千页标价

| 路线 | 纯文本 | 表格 / 表单 | 免费额度 | 计费单位 |
|---|---|---|---|---|
| Google Document AI — Enterprise Document OCR | $1.50 / 1,000 页（1,000–5,000,000 页），500 万页以上 $0.60 | 「OCR add ons」$6.00 / 1,000 | 每月前 1,000 页免费 | 每千页 |
| AWS Textract — DetectDocumentText | $1.50 / 1,000 页（前 100 万页），之后 $0.60 | AnalyzeDocument 带表格：**$15 / 1,000 页**（前 100 万），之后 $10 | 定价页未写 | 每页 |
| Mistral OCR 4.1 | **$4 / 1,000 页**（统一价） | 含在内；带标注 $5 / 1,000 页 | 无 | 每千页 |
| Mistral OCR 3 | $2 / 1,000 页 | 含在内 | 无 | 每千页 |
| 自建 DT-OCR-1.0（0.8B，Apache-2.0） | 你自己的 GPU 账单 | 同一个模型 | — | GPU 小时 |
| Poixe 视觉模型（按 token） | 约 $0.62 / 1,000 页（估算） | 未测 | — | 每 token |

脚注两条：Google 的数字是标准按量价（同一页还有 1 年 / 3 年 Flexible Savings Plan 的 $1.35 和 $1.20）；AWS 的数字取自其定价页示例里的美西（俄勒冈）区域。Mistral 标美元，括号里是欧元价。

## 100 万页到底多少钱

| 路线，100 万页 | 账单 |
|---|---|
| Mistral OCR 4.1 | $4,000 |
| Mistral OCR 3 | $2,000 |
| AWS Textract，DetectDocumentText | $1,500 |
| AWS Textract，AnalyzeDocument 带表格 | $15,000 |
| Google Document AI，Enterprise Document OCR | $1,498.50（前 1,000 页免费） |
| 自建 DT-OCR-1.0，单张 A800 @ 4.09 页/秒 | 68 个 GPU 小时 |

最后一行就是自建的全部理由：按蚂蚁公布的吞吐（单张 A800、并发 160）算，100 万页是 **68 个 GPU 小时**；用 6.77 页/秒的 HPS 口径是 41 小时。

## 表格陷阱

如果你的文档是发票、银行流水、论文，「纯文本」那一列对你没有意义。Textract 读表格的价格是读纯文本的 **10 倍**——每千页 $15 对 $1.50，这是整张表里最大的一档价差。Google 的单独收费温和一些但也存在：OCR add-ons 每千页 $6.00，官方脚注写明只对 Enterprise Document OCR 处理器（v2）开放。Mistral 和开源模型都把表格算在同一个「每页」或「每 GPU 小时」的价格里。

Mistral OCR 4.1 的模型页还把原本要加钱的能力列成了标配：段落级 bounding box、结构化区块标签、区块级置信度，以及批处理。它的表格还原能不能打过专用流水线是另一个问题——从开源基准分看（见我们另一篇 DT-OCR-1.0 的稿子），头部已经挤成一团。

![Google Cloud Document AI 定价页截图：Enterprise Document OCR 那一行](../../../assets/images/blog/ocr-api-price-per-1000-pages-2.png)

*Google Document AI 定价页，2026-12-29 截图：前 1,000 页免费，之后每千页 $1.50，500 万页以上 $0.60。*

## 自建：算盈亏平衡的 GPU 时价

拿 DT-OCR-1.0 公布的吞吐（0.8B、Apache-2.0、BF16 权重约 1.7 GiB、16 GB 以上显卡）去反推托管价：

| 托管对标价 | 平衡点 GPU 时价（4.09 页/秒） | HPS 口径（6.77 页/秒） |
|---|---|---|
| Mistral OCR 4.1（$4 / 1,000 页） | **$58.90** | $97.49 |
| Mistral OCR 3（$2 / 1,000 页） | $29.45 | $48.74 |
| Google Document AI（$1.50 / 1,000 页） | $22.09 | $36.56 |

也就是说，只要租卡、折旧加电费摊下来的一小时成本低于这几个数——小显卡通常都低于——自建在单价上就赢。代价是模型以外的一切：排队、重试（vLLM 0.17.0 的异步 tokenizer 在突发并发下偶发 HTTP 400「Already borrowed」）、用 PP-DocLayoutV4 做版面检测，以及在你自己文档上做评测。别把并发 160 测出来的吞吐当成单请求速度。

## 按 token 计费的第三选项

token 计费的视觉模型是第三条路，也是网关（比如 Poixe）的位置：`/v1/models` 里 188 个模型（2026-12-29 查）**没有专门 OCR 模型**，你调的是通用视觉模型。按现价表、平台 8 折之后：

| 模型（Poixe ID） | 标价 输入/输出 每百万 token | 8 折后 | 粗算每千页* |
|---|---|---|---|
| `doubao-1.5-vision-lite-250315` | $0.20 / $0.60 | $0.16 / $0.48 | 约 $0.62 |
| `doubao-1-5-vision-pro-32k-250115` | $0.40 / $1.20 | $0.32 / $0.96 | 约 $1.25 |
| `grok-2-vision-1212` | $2.00 / $10.00 | $1.60 / $8.00 | 约 $8.80 |

\*按每页 1,500 输入图像 token + 800 输出 token 估算，是假设口径不是厂商数字。Poixe 起充 $5，API base 是 `https://api.poixe.com/v1`（Anthropic 风格客户端指向 `https://api.poixe.com`，不带 `/v1`）。

问题不在价格在质量：通用视觉模型在 OmniDocBench 上大约 94–95 分，专用 OCR 模型在 97 分以上，差距体现在公式、密集表格和多栏扫描件上。随手抽个便签可以，做账就别赌。

## 怎么选

- **每月不到 1,000 页**：用 Google Document AI 免费额度，一分钱不用花。
- **基本都是纯文本、量很大**：Textract 或 Document AI 的每千页 $1.50 是托管里的地板价。
- **表格、表单、公式多，想要统一价**：Mistral OCR 4.1 每千页 $4；文档简单就 OCR 3 每千页 $2。
- **百万页级 + 有显卡**：自建 DT-OCR-1.0，100 万页 68 个 GPU 小时。
- **文档已经在 LLM 流水线里**：走网关调视觉模型，但上线前拿真实基准测一下表格。

## 参考来源

- Mistral 定价：https://docs.mistral.ai/inference/pricing 与 https://docs.mistral.ai/models/ocr-4-1（2026-12-29 读取）
- Google Cloud Document AI 定价：https://cloud.google.com/document-ai/pricing（2026-12-29 读取）
- AWS Textract 定价示例：https://aws.amazon.com/textract/pricing/（2026-12-29 读取）
- DT-OCR-1.0 吞吐与许可：https://huggingface.co/inclusionAI/DT-OCR-1.0（2026-12-29）
- Poixe 价格：`https://backend.poixe.com/api/tool/price_v2` 与模型列表 `https://api.poixe.com/v1/models`（188 个 ID，2026-12-29）

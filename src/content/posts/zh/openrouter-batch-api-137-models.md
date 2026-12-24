---
title: "OpenRouter Batch API 扩到 137 个模型：半价批处理、7 分钟中位周转，什么时候用它、什么时候用中转（2026 年 12 月）"
pubDatetime: 2026-12-24T12:30:00Z
modDatetime: 2026-12-24T12:30:00Z
description: "OpenRouter 的 Batch API 已覆盖 137 个模型、13 家供应商，累计处理 984.6M 请求，中位周转 7.0 分钟。梳理 9 月 beta 之后新增的回调、分页、取消、多模态，50% 折扣不适用的地方，批处理做不了的事（ZDR、联网搜索），以及 Claude Sonnet 5.6 一个 1000 万入 / 200 万出任务：批处理、同步、8 折中转各要多少钱。"
tags: [openrouter, batch-api, api-gateway, 价格, claude]
draft: false
ogImage: "../../../assets/images/blog/openrouter-batch-api-137-models-cover.png"
---

![OpenRouter 博客：Scaling Batch API — reliable and half-price inference at scale](../../../assets/images/blog/openrouter-batch-api-137-models-cover.png)

*OpenRouter 12 月 21 日发布的 Batch API 更新（2026-12-24 截图）。*

OpenRouter 12 月 21 日发了一篇 Batch API 的进展报告：137 个模型、13 家供应商、每月超过 5 亿请求、中位周转 7.0 分钟，还补上了一堆 9 月 beta 时缺的生产功能。如果你有跑一夜的活——评测、分类、文档抽取、embedding——半价批处理现在是个能用的选项，而不只是 demo。但它是不是比按量实时中转划算，要看你跑的是什么。

## OpenRouter 公布的数字

- 自 9 月 beta 以来累计处理 **984.6M 请求、3.10T tokens**；
- **最近 30 天 517.4M 请求**，占历史总量的 53%；
- **周请求量涨到 8.3 倍**：上线周 22.5M，11 月 30 日那周 187.1M，单日峰值 51.96M；
- 11 月 22 日至 12 月 20 日的 231 万个批次，**中位周转 7.0 分钟**，89.7% 在一小时内完成，73.7% 在 10 分钟内完成——承诺的窗口是 24 小时，实际大多提前很多交卷；
- 最近 30 天，**46.5% 的批处理输入 token 命中提示缓存**。

## 9 月 beta 之后补了什么

最早的流程是提交后轮询、一次性把整个结果拉回内联响应。现在加了：

- **带签名的回调**（`callback_url`），批次进入 `completed`、`failed`、`expired`、`cancelled` 时发 webhook；
- **游标分页结果**：`GET /api/v1/batches/{id}/results`；
- **取消**（`POST /api/v1/batches/{id}/cancel`，仅 OpenAI 与 Google Vertex 任务，按组织开放）和删除批次数据；
- **多模态输入**：base64 文件与音频、公开图片/视频 URL、YouTube URL、企业账号的图片；
- **批量生图与语音转文字**的 batch 变体。

![OpenRouter Batch API 文档：Key facts 表格，价格、体积、周转、结果与数据保留规则](../../../assets/images/blog/openrouter-batch-api-137-models-2.png)

*OpenRouter Batch API 文档（2026-12-24 截图）：通常 50% 计价、单批内联上限 200 MB、24 小时窗口（Vertex 部分任务 96 小时）、结果保留 30 天。*

动手前先看清机制：单批最多 200 MB，直接写在 JSON body 里，不用传 JSONL；一个批次只能是同一个模型加同一个 endpoint；多数供应商 24 小时完成窗口，Google Vertex 最长 96 小时；结果用 `custom_id` 对回去。

## 价格：50% 折扣，但有例外

批处理通常按模型同步价的 50% 计费。博客给了一个 Claude Sonnet 5.6（$2 / $10 每百万 token）分类 1,000 张工单的算例，说明它和提示缓存怎么叠加：

| 模式 | 输入 / 输出单价 | 总成本 | 比未缓存同步省 |
|---|---|---|---|
| 普通同步（未缓存） | $2.00/M / $10.00/M | $19.89 | — |
| Batch API | $1.00/M / $5.00/M | $9.94 | 50.0% |
| Batch + 提示缓存（命中 97.9%） | 缓存读 $0.05/M + 入 $1.00/M / 出 $5.00/M | $1.21 | 93.9% |

有些部分不打折：联网搜索按原价计费，提示缓存价格因模型而异，部分图片模型按张计费，xAI 生图没有 batch 折扣。第三方（i10X News，12 月 23 日）抽查了 94 个有 batch 报价的模型，发现 17 个（18.1%）并没有输入输出都打满 50%，还有 6 个开源权重模型的 batch 输入价比实时推理还贵——所以别默认就是半价，看模型页。

另外充值手续费要算上：OpenRouter 对刷卡充值收 5.5%（最低 $0.80），加密货币 5%，模型本身按供应商原价透传。

## 批处理还是做不了的事

文档的 limitations 里最容易踩的几条：

- **不支持零数据保留（ZDR）**：批处理会保留数据 30 天，隐私设置要求 ZDR 的模型用不了；
- **不能用 OpenRouter 的联网搜索**（`:online` / web 插件），只能用模型自己带搜索的工具；
- **只跑美国基础设施**，没有区域数据驻留选项；
- **Chat Completions 的音频输出、图片编辑、转写批次里的内联音频**都不支持；除 YouTube 外的 base64 图片/视频只能走同步；
- **取消有范围**：只有 OpenAI 和 Google Vertex 任务能取消，且非 OpenAI 供应商取消后拿不到任何结果，已完成请求照样计费；
- **先估费**：预估价超过余额，提交直接返回 `402`。

## 批处理 vs 同步 vs 中转：以 Claude Sonnet 5.6 的 1000 万入 / 200 万出为例

同一个任务走不同路（2026-12-24 核对：Sonnet 5.6 官方价输入 $2、输出 $10 每百万 token；Poixe AI 按 8.0 折卖，即 $1.60 / $8.00）：

| 路径 | 输入 | 输出 | 合计 |
|---|---|---|---|
| Anthropic 同步（官方价） | $20 | $20 | **$40** |
| Anthropic Message Batches（50%） | $10 | $10 | **$20** |
| OpenRouter Batch（50%） | $10 | $10 | **$20**（刷卡 5.5% 手续费约 $21.10） |
| OpenRouter 同步（透传） | $20 | $20 | **$40**（加手续费约 $42.20） |
| Poixe AI 中转同步（8.0 折） | $16 | $16 | **$32** |

结论对中转站不太客气：一个能等 24 小时、又没有可缓存前缀的任务，批处理的 50% 折扣比 8 折（少 20%）的实时中转更便宜。如果有一大段共享系统提示可以缓存，批处理优势更大——OpenRouter 的例子是 $1.21 对 $19.89；单次 200 MB 的量级也是同步接口比不了的。

但中转也有批处理进不去的场景：交互式编程 Agent、要求秒级出结果的任务、靠跨会话提示缓存省钱的活、需要联网搜索或 ZDR 的请求，以及那些没提供 batch 变体的模型。Poixe AI 不卖批处理接口——文档里只有同步的 Chat / Messages / Responses 调用，外加一个把超时响应捞回来的 Recoveries API——所以批量任务的真实选择是「半价异步」还是「8 折实时」。

## 谁该换过去

- **夜里跑评测、打标注**：用 batch，给共享前缀显式加上提示缓存；
- **消化积压文档抽取**：用 batch，base64 的 PDF 和音频都能内联；
- **编程 Agent、对话、任何面向用户的调用**：还是同步。OpenRouter batch 的 24 小时窗口和中转的同步接口在这件事上没区别；
- **要求 ZDR 的敏感数据**：在 OpenRouter 上只能同步；用中转的话先确认它的数据处理方式。

## 参考来源

- OpenRouter Blog，Scaling Batch API: reliable and half-price inference at scale（2026-12-21）：https://openrouter.ai/blog/announcements/batch-api-update
- OpenRouter Docs，Batch API — key facts、定价、限制：https://openrouter.ai/docs/guides/features/batch-api
- OpenRouter FAQ — 充值手续费（刷卡 5.5% / 加密货币 5%）与透传定价：https://openrouter.ai/docs/faq
- i10X News，94 个模型批处理定价抽查（2026-12-23）：https://i10x.ai/news/ai-batch-api-pricing-openrouter-open-weight-models-cost-more
- Anthropic，Batch processing（50% 计价）：https://platform.claude.com/docs/en/build-with-claude/batch-processing
- Poixe AI 文档，Claude Code / Anthropic Messages 入口：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 文档，中断响应找回（Recoveries）：https://docs.poixe.com/cn/api-reference/extension-api/recoveries/overview
- Poixe AI 价格（8.0 折、$5 起充）：https://poixe.com/pricing

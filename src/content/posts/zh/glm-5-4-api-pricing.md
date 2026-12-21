---
title: "GLM 5.4 API 价格：Z.ai 官方 $1.40/$4.40，Amazon Bedrock 同价上架，Loop Transformer 到底改了什么（2026 年 12 月）"
pubDatetime: 2026-12-21T19:22:00Z
modDatetime: 2026-12-21T19:22:00Z
description: "Z.ai 给 GLM 5.4 的定价是每百万输入 $1.40、输出 $4.40、缓存命中 $0.26，与 GLM 5.3 同价。Amazon Bedrock 的模型卡显示 12 月 4 日上架，12 月 18 日发布 OpenAI 兼容调用教程，但分全球/美国两档跨区价格且仅限受邀客户。附 Z.ai、Bedrock、Mistral、OpenRouter 四条渠道价格表、模型 ID 和几个容易忽略的坑。"
tags: [glm-5-4, z-ai, api-pricing, amazon-bedrock, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/glm-5-4-api-pricing-cover.jpg"
---

![Z.ai 官方 GLM-5.4 LOOP 主视觉图](../../../assets/images/blog/glm-5-4-api-pricing-cover.jpg)

*Z.ai 官网 z.ai/blog/glm-5.4 的 og:image 官方主视觉（2026-12-22 下载）。*

**GLM 5.4** 是 Z.ai 第一个基于「Loop Transformer」的旗舰模型，而它的定价刻意平淡：**每百万输入 Token $1.40、输出 $4.40、缓存命中 $0.26**，和 GLM 5.3 的价格表一模一样。12 月真正变化的是「在哪买得到」：Amazon Bedrock 模型卡上的上线日期是 **2026 年 12 月 4 日**，AWS 博客在 **12 月 18 日**发了《Introducing GLM 5.4 on Amazon Bedrock》，给出 Chat Completions、Responses 和 OpenCode 的接入示例。

下面把 **2026 年 12 月 22 日**核实到的各官方渠道价格、Loop Transformer 到底做了什么、模型 ID，以及标题价背后的几个坑一次说清楚。

## GLM 5.4 API 价格：四条渠道对比

| 渠道 | 输入 / 百万 | 输出 / 百万 | 缓存命中 | 缓存写入 | 备注 |
|---|---|---|---|---|---|
| Z.ai 官方 API（`glm-5.4`） | $1.40 | $4.40 | $0.26 | 缓存存储限时免费 | 与 GLM-5.3 同价，1M 上下文 |
| Amazon Bedrock 全球跨区（`global.zai.glm-5.4`） | $1.40 | $4.40 | $0.26 | $1.75（30 分钟） | Standard 档，仅支持跨区推理 |
| Amazon Bedrock 美国跨区（`us.zai.glm-5.4`） | $1.54 | $4.84 | $0.286 | $1.925（30 分钟） | 推理限定美国区域 |
| Mistral Cloud（`zai-glm-5-4`） | $1.40 | $4.40 | $0.14 | — | 12 月 2 日起，欧洲托管 |
| OpenRouter（`z-ai/glm-5.4`） | $1.20（Prime Intellect）/ $1.40（Z.ai） | $4.00 / $4.40 | $0.22 / $0.26 | — | 12 月 2 日上架，按供应商而异 |

两个值得注意的点：Bedrock 全球档和 Z.ai 官方价完全一致，但**美国跨区档每一行都贵约 10%**；Mistral Cloud 的缓存输入价几乎是 Z.ai 的一半（$0.14 vs $0.26），其发布说明写明数据留在欧盟基础设施、不共享给 Z.ai——对欧洲团队是真差异点。

## GLM 5.4 是什么，Loop Transformer 改了什么

Z.ai 文档说得很直白：GLM-5.4 **把 GLM-5 基座的 28 层在两次迭代里复用**，而不是继续堆新层，因此「不增加参数量也能推理更深」。Z.ai 称其规模在 **750B 参数级**，智能水平可比 2T–3T 参数模型；配合优化的 KV 缓存和稀疏注意力，1M 长上下文下的部署成本也能压住。

规格表：

- **上下文：** 1,000,000 Token；**最大输出：** 128K Token。
- **模态：** 视频、图片、文本、文件输入，文本输出。视觉能力是相对纯文本 GLM-5.3 的新增项。
- **思考模式：** 关不掉——`thinking.type` 只支持 `enabled`。Z.ai 建议 `temperature: 1`、`top_p: 0.95`、`reasoning_effort: max`；Bedrock 上 reasoning effort 可选 `low` / `high` / `max`，默认 `max`。
- **速度：** Z.ai 口径是低峰最高 200 Token/s，高峰 70–80 Token/s。
- **Coding Plan：** 周配额订阅用户的 GLM-5.4 额度提升到 GLM-5.3 的 1.5 倍；Lite 套餐月付 $18 起（季付/年付更低）。

时间线：GLM 5.4 于 **11 月 23 日**上线 Coding Plan、ZCode 和 Z.ai Chat；**12 月 2 日**按量 API 开放，价格与 GLM-5.3 持平；**12 月 4 日** Bedrock 模型卡上线。权重**至今未发布**——Z.ai 表示完成安全加固后会「负责任地」开源，但没有日期；Bedrock 模型卡补充说，在 GLM 5.4 许可发布到 Hugging Face 之前，沿用 GLM 5.3 的许可。

![AWS 博客中的 Amazon Bedrock Workbench 截图，模型选择为 GLM 5.4](../../../assets/images/blog/glm-5-4-api-pricing-2.png)

*AWS《Introducing GLM 5.4 on Amazon Bedrock》一文中的 Bedrock Workbench 截图，模型选择为 GLM 5.4（博客发布于 2026-12-18）。*

## 在 Bedrock 上调 GLM 5.4

Bedrock 模型卡推荐通过 `bedrock-runtime` 的 OpenAI 兼容 **Chat Completions** 与 **Responses** 接口调用，**Converse**、**Invoke** 也都支持。有两条区域规则要记住：

- **只支持跨区推理。** 请求必须用 `global.zai.glm-5.4` 或 `us.zai.glm-5.4`，不支持 In-Region 按需推理。
- **仅限受邀客户（eligible customers）。** 模型卡让你联系 AWS 客户团队——这不是自助勾选就能开的。

功能方面，模型卡确认支持流式输出、隐式与显式 Prompt 缓存（显式缓存每个检查点至少 1,024 Token，保留时间至少 30 分钟）、结构化输出、客户端工具调用、服务端 Web 搜索工具、Guardrails 和应用推理配置文件。明确**不支持**的有：Count tokens、Knowledge bases 和 Intelligent prompt routing。Bedrock 的 ZOA（零操作员访问）模式意味着 Z.ai 看不到你的 prompt 和日志，数据也不用于训练。

做编程 Agent 的话，AWS 的教程用 **OpenCode v2** 的原生 `amazon-bedrock` provider，通过 `opencode.jsonc` 直接接，不用填 API Key、只用 AWS 凭证，让 GLM 5.4 一把生成浏览器游戏原型。

## 几个容易踩的坑

- **权重还没开源。** 想自托管「开源 GLM」的团队还得等；在 Z.ai 正式发布 5.4 权重前，许可以 GLM 5.3 为准。
- **Bedrock 最便宜那档不是自助的。** 「仅限受邀客户」可能直接卡住只走 Bedrock 的方案；Z.ai 官方 API 没有这道门。
- **缓存写是实打实的一笔钱。** Bedrock 上写缓存要 $1.75/百万（30 分钟 TTL），而全球档读缓存只要 $0.26；Z.ai 目前把缓存*存储*做成「限时免费」，属于没有公布截止日的促销。
- **思考模式强制开启。** `thinking.type` 锁死 `enabled`，对延迟敏感的分类任务也要为思考 Token 付钱。
- **基准测试是厂商自报的。** Z.ai 公开对比只有未说明任务集的胜率图；第三方 Artificial Analysis Intelligence Index v5.1（Fello AI 引述）在最高 effort 下给它 37.2 分。性能说法请当厂商口径看。
- **Poixe AI 目前还没上。** 2026-12-22 实测 `GET https://api.poixe.com/v1/models` 返回 186 个 ID，其中没有任何 GLM 模型——目录覆盖 Claude、GPT、Gemini、Grok、DeepSeek、Qwen、Kimi、豆包等。想要「一个 Key + 官方价 8 折」的打包方案，GLM 5.4 暂时不在里面；要用 GLM，只能分别走 Z.ai、Bedrock、Mistral 或聚合平台。

一句话总结：如果你本来就付 GLM 5.3 的价，GLM 5.4 在 Z.ai（和 Bedrock 全球档）同价，换来了 1M 上下文、视觉输入和 loop 架构；如果你要自托管、要单 Key 网关，或者要能关掉思考模式按次算成本，2026 年 12 月的现实比 $1.40/$4.40 这个标题价复杂。

## 参考来源

- Z.ai 文档 — Pricing（2026-12-22 获取）：https://docs.z.ai/guides/overview/pricing
- Z.ai 文档 — GLM-5.4 模型页（架构、模态、推荐参数）：https://docs.z.ai/guides/llm/glm-5.4
- Z.ai — GLM-5.4 博客：https://z.ai/blog/glm-5.4
- AWS Machine Learning Blog — Introducing GLM 5.4 on Amazon Bedrock（2026-12-18）：https://aws.amazon.com/blogs/machine-learning/introducing-glm-5-4-on-amazon-bedrock/
- Amazon Bedrock User Guide — GLM 5.4 模型卡（上线日期 2026-12-04；价格、区域、功能、受邀限制）：https://docs.aws.amazon.com/bedrock/latest/userguide/model-card-zai-glm-5-4.html
- Mistral AI 文档 — Z.ai GLM 5.4 上架 Mistral Cloud 与 API（2026-12-02）：https://docs.mistral.ai/resources/release-notes/2026-12-02-zai-glm-5-4-release
- OpenRouter — GLM 5.4 模型页：https://openrouter.ai/z-ai/glm-5.4
- Poixe AI — 模型列表（`GET https://api.poixe.com/v1/models`，186 个 ID，2026-12-22 核查）：https://poixe.com/pricing

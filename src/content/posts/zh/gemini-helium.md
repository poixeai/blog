---
title: "Gemini Helium 是什么：Google 把 Gemini 4 Hydrogen 换掉只隔了 5 周，价格仍是 $1.50/$7.50（2026 年 12 月）"
pubDatetime: 2026-12-18T17:05:00Z
modDatetime: 2026-12-18T17:05:00Z
description: "Gemini Helium 发布：Google 新一代高速低价模型，接替发布仅 5 周的 Gemini 4 Hydrogen，默认思考档省 40% 输出 Token、五档思考深度，价格不变 $1.50/$7.50；附基准成绩、免费额度和中转站现状。"
tags: [gemini, model-release, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/gemini-helium-cover.png"
---

![Google 官方发布的 Gemini Helium 封面图](../../../assets/images/blog/gemini-helium-cover.png)

*Google 官方封面图，来自 blog.google「Introducing Gemini Helium」，2026-12-18。*

2026 年 12 月 18 日，Google 发布 **Gemini Helium**，距离 Gemini 4 Hydrogen 上线只过了大约 5 周，并在 Gemini App 里直接让 Helium 取代 Hydrogen。模型 ID 也去掉了代际数字：是 `gemini-helium`，不是 `gemini-4-helium`——Google 正在简化现有模型的命名，以后这类不带数字的名字会越来越多。

它的卖点不是「比旗舰更聪明」，而是相反：快、便宜，适合给更大的规划模型（Gemini 4 Neon 或 Carbon）当工人，跑并行子 Agent 和高频编码任务。

## 价格：没变，这才是重点

| 每百万 Token（标准档） | Gemini Helium | Gemini 4 Hydrogen |
|---|---|---|
| 输入 | $1.50 | $1.50 |
| 输出（含思考 Token） | $7.50 | $7.50 |
| 上下文缓存 | $0.075 | $0.075 |
| 免费档 | 有（数据用于改进产品） | 有（相同） |

价格与 Hydrogen 完全一样，省下来的是 Token：Google 称默认思考档下 Helium 达到 Hydrogen 最高智能分数，同时**输出 Token 少 40% 以上**；在其内部实时编码测试里，medium 思考档估算成本降低 20%–30%，xhigh 档编码轮次最快提速 2 倍。另外，开发者对它编辑的取消或回滚次数比 Hydrogen 少 **40%**。

缓存只支持隐式缓存：缓存文档写明 Gemini 4 系列不支持显式缓存，命中缓存的提示前缀门槛是 4,096 Token，所有档位读取均享 95% 折扣、不收存储费。依赖显式创建缓存的代码需要改。

## 规格与思考档

- **上下文窗口**：1,048,576 Token，输入、思考、输出共用同一份额度（统一窗口）。
- **最大输出**：默认每次 65,536 Token，最多可到 1M（受共享窗口限制）。
- **思考档 5 档**：`minimal`、`low`、`medium`、`high`（默认）、`xhigh`。`minimal` 号称「接近关闭思考」，是为了让延迟敏感的流量从老款 Flash 迁过来。
- **输入模态**：文本、图片、视频、音频、文档（PDF、Office、OpenDocument）；**输出**只有文本。
- **默认处理方式**：未指定 `processing` 的视频片段默认自动处理——短片走静态、长录像走 Agent 式（官方称长视频可省最多 88% Token），后台任务（`background=true`）则默认回退到静态，要显式传 `processing: "auto"`。PDF 默认发送 288 DPI 渲染的页面图而不是抽取文本，两者都要可以同时指定。
- **支持**：function calling、结构化输出、代码执行、computer use、文件搜索、Google 搜索与地图接地、Batch / Flex / Priority 推理。
- **不支持**：图像生成、音频生成、Live API。

## 基准成绩（Google 自测）

官方发布页和评测表里，Helium 几乎全面领先 Hydrogen，只有一项例外——Google 自己贴出来的表里也标了出来：

| 基准 | Gemini Helium | Gemini Hydrogen | 说明 |
|---|---|---|---|
| Artificial Analysis 智能指数 v5.1 | 55（xhigh） | 50 | 仅次于更大的旗舰 |
| SWE-sweep（mini-SWE） | 9.1% | 5.3% | 仓库级修 Bug |
| SWE-sweep（Antigravity CLI 并行子 Agent） | 18.9% | 13.5% | |
| Terminal-Bench 4.1（作弊校正版） | 60.0% | 59.7% | Claude Sonnet 5.5 为 63.9% |
| AutomationBench v1.5 | 52.0% | 44.0% | Zapier 的基准 |
| HLE-Diamond | 64.7% | 58.8% | xhigh |
| Agents' Last Exam v1.1 | 74.3% | 67.3% | |
| GraphWalks（256k–1M） | 86.8% | 58.5% | 长上下文准确度 |

![Gemini Helium 官方评测表](../../../assets/images/blog/gemini-helium-2.png)

*Google 发布页里的评测表（公开图表首帧），2026-12-18。*

以上都是 Google 或其合作伙伴跑的评测，目前还没有独立复现，差距只能当作方向性参考。

## 哪里能用

- **Gemini API 和 AI Studio**：免费档和付费档都能用，`generateContent` 和 Interactions API 都支持。
- **Gemini App**：取代 Hydrogen 成为低档模型。Pro / Ultra 可手动选，免费用户通过自动模型选择用到它。
- **Google 搜索 AI Mode**：面向 Google AI Pro / Ultra 订阅用户推送。
- **Google Antigravity 和 Gemini for business**：今天起可用。Google 建议把 Helium 和 Gemini 4 Neon 搭配，Neon 负责规划和协调，Helium 跑并行子任务。
- **Google Cloud**：据 The Next Web，目前在部分区域仅对已认证的企业客户开放。

## 如果你用中转（例如 Poixe）

截至 2026-12-18 17:00 UTC，**Poixe 的 `/v1/models` 里还没有 `gemini-helium`**：共 185 个模型，有 `gemini-4-hydrogen`、`gemini-4-neon`、`gemini-4-argon`，没有 Helium。Poixe 上 `gemini-4-hydrogen` 按官方价 × 0.8 计费，即每百万 Token 输入 $1.20、缓存 $0.06、输出 $6.00；Helium 官方定价与 Hydrogen 相同，等它上架后应该也是同一套算法。想马上切过去，得等中转加上这个模型 ID。

用官方 API 的话，迁移就是改模型字符串为 `gemini-helium`，再把 `thinking_level` 设到能满足质量的最低档。Google 建议先用较大的 `max_output_tokens` 把各档跑一遍，因为这个上限同时包含可见输出和思考 Token——撞上限可能得到截断或空回复，而思考 Token 照样计费。

## 参考来源

- Google 官方博客，[Introducing Gemini Helium](https://blog.google/innovation-and-ai/models-and-research/gemini-models/introducing-gemini-helium/)（2026-12-18）
- Google AI Studio 文档，[What's new in Gemini Helium](https://aistudio.google.com/docs/whats-new-gemini-helium)（2026-12-18 查阅）
- Google AI Studio 文档，[Gemini Helium 模型页与定价](https://aistudio.google.com/docs/models/gemini-helium)（2026-12-18 查阅）
- Gemini API 文档，[Models](https://ai.google.dev/gemini-api/docs/models)、[上下文缓存](https://aistudio.google.com/docs/caching)（2026-12-18 查阅）
- The Next Web，[Google replaces Gemini 4 Hydrogen with Helium after five weeks](https://thenextweb.com/news/gemini-helium-replaces-hydrogen-google)（2026-12-18）
- Poixe AI，[价格页](https://poixe.com/pricing) 与 `GET https://api.poixe.com/v1/models`（2026-12-18 实测）
- 本站相关：[Gemini 4 Argon 弃用 / Carbon](/blog/posts/zh/gemini-4-argon-deprecated-carbon/)、[Gemini API 免费额度](/blog/posts/zh/gemini-api-free-tier-2026/)、[Gemini CLI 接 Poixe](/blog/posts/zh/gemini-cli-poixe-ai-setup/)

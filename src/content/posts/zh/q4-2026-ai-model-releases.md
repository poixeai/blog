---
title: "2026 年 Q4 一共发了 228 个 AI 模型：平均每天 3 个，中位参数从 12B 掉到 2B"
pubDatetime: 2026-12-29T19:10:00Z
modDatetime: 2026-12-29T19:10:00Z
description: "SemiAnalysis 12 月 28 日统计：截至 12 月 15 日，2026 年 Q4 全球发布 228 个 AI 模型，Q3 是 118 个、Q2 是 61 个；OpenAI/Anthropic/Google/xAI 四家只占 31 个，88 家公司分掉其余 197 个，中位参数从 2025 年的 12B 降到 2B。附 2023→2026 逐季数据、厂商分组表，以及按 token 付费的用户该怎么看。"
tags: [model-releases, ai-industry, open-weights, llm-api]
draft: false
ogImage: "../../../assets/images/blog/q4-2026-ai-model-releases-cover.jpg"
---

![SemiAnalysis 柱状图：每季度发布的 AI 模型数量，从 2023 年 Q1 的 18 个涨到 2026 年 Q4 的 228 个](../../../assets/images/blog/q4-2026-ai-model-releases-cover.jpg)

*SemiAnalysis 随 12 月 28 日推文发布的原图：2023 年 Q1 到 2026 年 Q4 每季度发布的 AI 模型数量，Q4 2026 只统计到 12 月 15 日。*

平均一天 3 个新模型。研究机构 **SemiAnalysis** 在 12 月 28 日的推文中数出：**2026 年 Q4 截至 12 月 15 日一共发布了 228 个 AI 模型**，Q3 是 118 个，Q2 是 61 个——连续两个季度接近翻倍。光这一个季度，就已经相当于 2025 年全年（279 个）的 82%。

第二天 Yahoo Finance、Stocktwits 等媒体转的时候都抓着同一句：四家头部实验室只贡献了 228 个里的 31 个。下面把完整数字摊开，包括标题里没写的那部分。

## 2023 到 2026 的逐季数据

推文配的图里每季度都有，比只看一个季度更有意思：

| 年份 | Q1 | Q2 | Q3 | Q4 | 全年 |
|---|---|---|---|---|---|
| 2023 | 18 | 26 | 27 | 45 | 116 |
| 2024 | 38 | 58 | 59 | 59 | 214 |
| 2025 | 69 | 87 | 53 | 70 | 279 |
| 2026 | 66 | 61 | 118 | 228* | 473* |

\*2026 年 Q4 只统计到 12 月 15 日。

直接读：2024、2025 两年基本平在每季度 55–70 个；2026 上半年还在回落（66、61），Q3 突然翻倍到 118，Q4 又往上跳了 1.9 倍。2026 年到 12 月中旬已经 473 个，比 2025 全年高 70%，而且年底还没走完。

## 228 个模型都是谁发的

OpenAI、Anthropic、Google、xAI 四家合计 **31 个**，占 13.6%。其余 197 个来自 **88 家公司**，名单里有 Cloudflare、Canva 这种主业根本不做模型的公司。随推文流传的分组表：

| 分组 | Q4 2026 发布数 | 公司数 |
|---|---|---|
| OpenAI、Anthropic、Google、xAI | 31 | 4 |
| 美国 AI 创业公司与实验室 | 60 | 25 |
| 欧洲、加拿大、亚洲等地实验室 | 48 | 22 |
| 中国实验室与科技公司 | 35 | 17 |
| 主业不是做模型的公司 | 34 | 16 |
| 大型科技公司与芯片公司 | 20 | 4 |

四家之外，绝大多数发布要么是小参数开放权重模型，要么是专才模型（语音识别、TTS、图像编辑、embedding、OCR）。这一点比总数更重要——里面很多不是你会拿来跑编程 agent 的通用对话模型。

## 模型不是在变大，是在变小

SemiAnalysis 专门看了名字里带参数量的一批（那种 `9B`、`4B`、`35B-A3B`），**中位参数从 2025 年的 120 亿掉到 2026 年 Q4 的 20 亿**。

能力上它举了开放模型的例子：2025 年 4 月，研究生水平科学测试里能拿 80 分以上的最小开源模型是 Qwen3 235B（81.1 分）；到 2026 年 3 月，Qwen3.5 9B 已经 81.7 分，参数少了大约 26 倍。这两个分数是厂商模型卡口径、换基准会变，而且是媒体转述的线程内容——趋势可以信，具体这一对数只能当例子看。

## 头部实验室其实也没慢

故事的另一半：四家 2026 年一共发了 **26 个旗舰模型**，差不多每两周一个：

- Anthropic：6 月 9 日 Claude Fable 5
- OpenAI：9 月 3 日 GPT-6，12 月 11 日 GPT-6.3（相隔 99 天）
- Google：9 月 30 日 Gemini 4
- xAI 补齐第四家

所以小模型爆发不是前沿实验室撤退，而是同时发生：顶端旗舰迭代更快，底下涌出一整条专才小模型的长尾。

![LiteLLM 的 2026 年 12 月新模型页，显示当月新增 228 条模型](../../../assets/images/blog/q4-2026-ai-model-releases-2.png)

*LiteLLM 的「2026 年 12 月新模型」页面，12 月 29 日更新，写着当月价格库新增 228 个模型。和 SemiAnalysis 的 Q4 数字撞出同一个 228，但口径完全不同：一个是 12 月一个月的价格库条目，一个是 Q4 已发布的模型。*

## 按 token 付费的人该怎么看

如果你是通过中转（比如 [Poixe](https://poixe.com/)）买 API 的，实际影响不是"选择更多都是好事"，而是三条：

1. **目录变化比你测模型快。** 2026 年 12 月 30 日拉 [Poixe 的 `GET /v1/models`](https://docs.poixe.com/)，188 个模型 ID，其中约 106 个免费（页面口径 57%+），而且 ID 每周都在变。任何写进配置的模型名都值得复查，不要默认它明天还在。
2. **便宜的价格点都在专才模型。** 一个只做 OCR、转写或窄提取任务的 2B–9B 模型，成本和延迟都吃得少。中转的价值是这些模型能一个账号一个 key 打通，不用每换一家厂商就注册一遍；Poixe 全部按官方价 8 折计费，$5 起充。
3. **旗舰那道天花板没动。** 一个季度 228 个新模型也不会让 GPT-6.3 或 Gemini 4 Carbon 变便宜。需要顶层推理的任务还是得在旗舰跑，长尾只是帮你省掉"用 400B 模型去总结一张收据"的浪费。

## 需要留个心的地方

SemiAnalysis 这条推文没公布计数规则：什么算一次发布、变体和微调算不算、"Big Four" 指四家实验室还是它们发布的全部型号，都没写。媒体转述时也点了这个空白。这也是上面那个 228 巧合要单独讲清楚的原因——两个 228 后面是两套定义。看方向（创纪录的季度、小模型洪水、旗舰节奏不变）就好，别把小数点后那一位当结论。

## 参考来源

- [SemiAnalysis 推文线程，2026-12-28](https://x.com/SemiAnalysis_/status/2137337925952024709)（第 1、3 条直接读取；第 2 条原文见 [Threads 镜像](https://www.threads.com/@semianalysis)）
- [i10x News：AI Model Releases Hit a Record in Q4 2026](https://i10x.ai/news/analysis-ai-model-releases-q4-2026-specialized-models)（分组表、26 个旗舰数）
- [Yahoo Finance / Stocktwits：Three New AI Models Were Reportedly Released Every Day In Q4](https://finance.yahoo.com/technology/ai/articles/three-ai-models-were-reportedly-070520663.html)
- [LiteLLM Models：New AI models in December 2026](https://models.litellm.ai/new-models/2026-12)（12-29 更新，228 条）
- [Poixe AI 价格页](https://poixe.com/pricing) 与 [`api.poixe.com/v1/models`](https://docs.poixe.com/) 12-30 快照

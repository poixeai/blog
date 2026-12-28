---
title: "Amazon Ergo 1.0 多少钱：Bedrock $1/$3 每百万 Token，Perplexity 订阅用户免费用到 1 月 31 日"
pubDatetime: 2026-12-28T07:20:00Z
modDatetime: 2026-12-28T07:20:00Z
description: "Amazon Ergo 1.0 是亚马逊 12 月 1 日发布的 1.1 万亿参数开放权重 MoE（550 亿激活、100 万上下文），Bedrock 定价输入 $1、输出 $3 每百万 Token，缓存读 $0.03。12 月 27 日起 Perplexity 对 Pro/Max/Enterprise 订阅用户在 Mac、Windows 和 CLI 里免掉它的 Token 费，直到 2027 年 1 月 31 日。到底免了什么、还收什么、哪里买不到。"
tags: [amazon-ergo, api-pricing, perplexity, open-weights, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/amazon-ergo-1-0-api-price-cover.jpg"
---

![AWS 官方公告图：Introducing Amazon Ergo，一款面向 Agent 编程与专业工作的开放权重模型](../../../assets/images/blog/amazon-ergo-1-0-api-price-cover.jpg)

*AWS 为 Amazon Ergo 发布的官方公告图，2026 年 12 月 1 日。*

**Amazon Ergo 1.0** 大概是现在最贵的「能免费用」的开放权重模型——只不过免费期只有大约五周。**2026 年 12 月 27 日**，Perplexity 宣布：付费的 Pro、Max、Enterprise 订阅用户，在它的 Mac 应用、Windows 应用和 CLI 里把 **DeepSeek V4.1 Flash** 或 **Amazon Ergo 1.0** 设为编排模型（orchestrator），到 **2027 年 1 月 31 日**前不收 Token 费。而在别处，Ergo 有明确标价：Amazon Bedrock 上**输入 $1.00、输出 $3.00 每百万 Token，缓存输入 $0.03 每百万 Token**。

下面是价格表、免费窗口到底覆盖什么，以及标题旁边那个容易被忽略的坑。

## Amazon Ergo 1.0 的价格

| 项目 | Amazon Ergo 1.0 | 来源 |
|---|---|---|
| 输入 | **$1.00** / 百万 Token | Bedrock、Hugging Face 模型卡 |
| 缓存输入 | **$0.03** / 百万 Token | 同上 |
| 输出 | **$3.00** / 百万 Token | 同上 |
| 上下文窗口 | 1,000,000 Token | AWS Service Card、Perplexity 文档 |
| 最大输出 | 131,072 Token（Perplexity API） | Perplexity Orchestrator 文档 |
| 速度 | Bedrock 上 400+ 输出 Token/秒 | Hugging Face 模型卡 |
| Turbo 模式 | 2,200 输出 Token/秒，限量预览，价格「待公布」 | Hugging Face 模型卡 |
| 参数 | 总参数 1.1 万亿，激活 550 亿（MoE） | AWS Service Card |
| 输入类型 | 文本进、文本出，不能读图或截图 | AWS Service Card |

![Perplexity Orchestrator API 价格表：amazon/ergo-1.0，Tier 0，上下文 1,000,000，最大输出 131,072，输入 $1.00，输出 $3.00，缓存读 $0.03](../../../assets/images/blog/amazon-ergo-1-0-api-price-2.png)

*Perplexity 的 API 卖同一个模型，价格和 Bedrock 完全一致——「Orchestrator Models & Pricing」表的 Amazon 标签页，2026 年 12 月 28 日截图。*

Perplexity 对 `amazon/ergo-1.0` 的缓存写入按**输入价的 1.25 倍**计费，并且这个模型在**所有用量层级**都可用（包括零消费的 API 账号）。所以「免费」是订阅福利，不是 API 降价：直接调 API 仍然是 $1/$3。

## 免费窗口覆盖什么、不覆盖什么

说法来自 Perplexity 官方账号 12 月 27 日的帖子：*「在 Mac 应用、Windows 应用和 Perplexity CLI 里免费使用 DeepSeek V4.1 Flash 和 Amazon Ergo 1.0，到 1 月 31 日。付费的 Pro、Max、Enterprise 订阅用户可以在应用里的模型选择器，或用 CLI 的 /model 命令选择这两个模型。」*

- **只有付费订阅用户。** 免费账号不算，**网页版也不算**。
- **只有编排模型免。** 免的是那个负责规划、路由的模型的 Token 费。它把难任务转交给前沿模型时，被转交的那部分照常计费——一场会话完全可能编排那一行是 $0，总账还是花了钱。
- **只在应用和 CLI 里免。** Perplexity 的 Orchestrator API 照样收 $1/$3；更早那次 API 免费（DeepSeek V4.1 Flash 与 GLM 5.3 Flash 记 $0.00）只跑了 12 月 2 日到 16 日，没有续。
- **可以叠加假期额度。** 12 月 24 日发的 $1,000（100,000 credits）额度到 2027 年 1 月 2 日 23:59（太平洋时间）过期，是另一笔钱、另一个时钟。
- **资格说明互相矛盾。** Perplexity 帮助中心一篇 12 月 25 日更新的文章写：Ergo 1.0 在 Computer 里只有 Pro 和 Max 能用，Enterprise Pro / Enterprise Max **没有**，而且「促销访问可能不含它」；官方公告却把 Enterprise 列为适用。信模型选择器，别信任何一份文档。

## 这个价钱买到什么水平

AWS 在 **2026 年 12 月 1 日** re:Invent 上发布 Ergo，定位是 Agent 编程和长流程专业工作，官方称兼容 **Claude Code、Codex、Kiro、OpenCode** 等 harness。跑分都是亚马逊自己给的，来自 Hugging Face 模型卡：

| 基准 | Ergo 1.0 | Kimi K3.1 Pro | GLM 5.3 |
|---|---|---|---|
| DeepSWE pass@1 | 74.2 | **77.9** | 69.5 |
| Terminal-Bench 4.0 pass@1 | 46.2 | **63.3** | 36.9 |
| FrontierSWE v2 分数 | **31.5** | 29.3 | 30.2 |
| 内部 FMR-Bench AI SWE | **65.4** | 58.6 | 44.3 |

两句提醒。AWS Service Card 写 FrontierSWE v2 是 32.0，模型卡写 31.5；而在公开的 Agent 编程基准上，Ergo 并没有赢 Kimi K3.1 Pro。模型卡另外给了 GDPval 86.2%、AutomationBench 70.0%，同样是厂商自报。

## 上生产前值得知道的细节

- **它看不见。** Ergo 是纯文本模型，不能读图片、截图或图表；DeepSeek V4.1 Flash 支持图像输入。
- **Perplexity 自己的工具调用限制照样生效。** 在 Orchestrator API 上，一次请求里带 `strict: true` 的函数工具超过 70 个，或这些 schema 里的联合类型参数合计超过 16 个，整条请求的严格模式会被**静默关掉**；历史函数调用的 `arguments` 不是 JSON 对象时，会被替换成 `{}`。该模型也暂不支持 Perplexity 的 AI 内容水印。
- **自托管是硬件题。** 三个精度的权重分别 626 GB（MXFP4）、1.17 TB（MXFP8）、2.22 TB（BF16）；vLLM 和 SGLang 首日支持。许可证是**亚马逊自己的 Amazon Ergo Open-Weights License**——可以免费运行、微调、商业转售，但要遵守可接受使用政策，不是 MIT。
- **第三方实测成本。** DataCamp 12 月 21 日用一个 Python 编程任务做了端到端对比：DeepSeek V4.1 Flash 约 7 分钟、花了大约 **$0.10**；Ergo 约 10 分钟、**$0.74**，时间大半花在规划上。审阅者还在两份代码里找到同一个安全漏洞，并建议在修好之前谁都别给它仓库的私有 GitHub Token。

## 所以呢

对买 API 的人来说，实话是一句话：**Ergo 是中间价位的模型。** 它明显低于 Claude Opus 5.5（$4/$20），高于 DeepSeek V4.1 Flash（$0.30/$1.20）；12 月 27 日之后，如果你本来就付了 Perplexity 订阅、又在它的应用里干活，编排那一行可以是 $0。亚马逊在 Bedrock 按 $1/$3 卖，Perplexity 在 API 上也是同价，所以不订阅、只想试几百万 Token 的最便宜方式就是按量付费的 API。

我们 2026 年 12 月 28 日在 Poixe AI 上核过 **188 个模型 ID**：`amazon/ergo-1.0` 没上中转，DeepSeek V4.1 Flash 也没以本名上架。有的是同一个模型带旧 ID 的 `deepseek-v4-flash`，Poixe 打 **8.0 折**后**输入 $0.2388 / 输出 $0.9552 每百万 Token**；Kimi K3 是 $2.352 / $11.768，Claude Opus 5.5 是 $3.20 / $16.00。一个 key、`https://api.poixe.com/v1` 就能全调，$5 起充——如果你的目的是横向比较编排模型而不是买一张订阅，这样更省。

## 参考来源

- [Introducing Amazon Ergo — Amazon，2026 年 12 月 1 日](https://www.aboutamazon.com/amazon-ergo)
- [Amazon Ergo — AWS AI Service Card（价格、跑分、限制）](https://docs.aws.amazon.com/ai/responsible-ai/amazon-ergo/overview.html)
- [Amazon-FMR/Ergo — Hugging Face 模型卡（价格、速度、跑分表）](https://huggingface.co/Amazon-FMR/Ergo)
- [Perplexity Orchestrator Models & Pricing — amazon/ergo-1.0 一行](https://docs.perplexity.ai/docs/orchestrator/models)
- [Perplexity API 更新日志 — Amazon Ergo 1.0 上 Orchestrator API](https://docs.perplexity.ai/docs/resources/changelog)
- [Perplexity 官方 X，2026 年 12 月 27 日：Ergo 1.0 与 DeepSeek V4.1 Flash 免费用到 1 月 31 日](https://x.com/perplexity_ai/status/2137306673471742213)
- [Perplexity 帮助中心：订阅包含哪些模型（12 月 25 日更新）](https://www.perplexity.ai/help-center/en/articles/10354919-what-advanced-ai-models-are-included-in-my-subscription)
- [Amazon Ergo vs. DeepSeek V4.1 Flash：编程、成本与速度 — DataCamp，2026 年 12 月 21 日](https://www.datacamp.com/blog/amazon-ergo-vs-deepseek-v4-1-flash)
- [AI Timeline 日报，2026 年 12 月 28 日](https://aitimeline.news/Daily/2026-12-28-X%E6%97%A5%E6%8A%A5)
- [Poixe AI 价格](https://poixe.com/pricing) · [Poixe AI 文档](https://docs.poixe.com)

---
title: "Claude Opus 5.6 拒答的东西比想的要多：骂声、MITNC 许可证和 API 里的 refusal 怎么处理（2026 年 12 月）"
pubDatetime: 2026-12-22T12:25:00Z
modDatetime: 2026-12-22T12:25:00Z
description: "12 月 21 日 Opus 5.6 带着四个领域的分类器上线：生物学、密码学与数论、LLM 预训练、网络安全，被挡的请求会被重定向回 5.5。结果这两天 HN 上全是吐槽，GitHub 还冒出把 Anthropic 排除在外的 MITNC-1.0 许可证，1.2 万个仓库在用。附 API 端 stop_reason=refusal 长什么样、fallback 怎么配，以及 Poixe 的现状。"
tags: [claude-opus-5-6, anthropic, ai-safety, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-refusals-mitnc-cover.png"
---

![the-shop/mitnc 仓库页：MIT + NO CLAUDE License（MITNC-1.0），21.1k stars](../../../assets/images/blog/claude-refusals-mitnc-cover.png)

*GitHub 上的 the-shop/mitnc 仓库（2026-12-22 截图）：许可证就叫「MIT + NO CLAUDE」，12 月 19 日创建，截图时 21.1k stars、568 forks。*

这周 Anthropic 做了两件事：12 月 18 日宣布从下一代 Opus 起拦截 LLM 预训练研究，12 月 21 日把 Opus 5.6 和 Sonnet 5.6 发了出来，分类器跟着上线。接下来两天 Hacker News 首页就没消停——家谱研究被拦（537 分）、取消 Max 订阅（488 分）、「你从 Claude Code 迁去哪了」（465 分），GitHub 上还有一份专门排除 Anthropic 的许可证被 1.2 万个仓库采用。

这篇不讲立场，只说三件事：官方挡了什么、用户实际撞到了什么、调 API 的人怎么处理。

## 时间线

| 日期（2026） | 事件 |
| --- | --- |
| 12-18 | Anthropic 发布《Expanding our safeguards on AI research》：从下一代 Opus 起拦截预训练数据、tokenizer、架构、优化器、scaling 相关研究 |
| 12-19 | 联合创始人 Sam McCandlish 在 X 上解释这个决定；GitHub 上出现 MITNC-1.0 许可证仓库 |
| 12-21 | Opus 5.6 / Sonnet 5.6 发布，四个领域的分类器一起上线 |
| 12-22 | HN 三条相关帖子同时在首页；家谱研究被拦那帖 537 分、83 条评论 |

## 分类器挡了什么

官方发布稿把 safeguards 分成五块，前四块会重定向到旧模型，最后一块只在应用里拦截、不换模型：

| 领域 | 触发内容（官方描述） | Opus 5.6 被挡后转给 | Sonnet 5.6 被挡后转给 |
| --- | --- | --- | --- |
| 生物学 | 高风险生物研究；Anthropic 判定 Opus 5.6 没防护时达到 RSP 的 CB-2 阈值 | Opus 5 | Sonnet 5.5（首次给 Sonnet 上生物防护） |
| 密码学与高等数学 | 「大部分」密码学、数论、复杂度理论、量子算法研究，以及代数几何、组合数学的部分研究 | Opus 5.5 | Sonnet 5.5 |
| LLM 预训练 | 预训练数据、tokenizer、模型架构、优化器、scaling；官方估计少于 0.1% 的会话 | Opus 5.5 | 没有这个分类器 |
| 网络安全 | 与 5.5 相同的分类器；Defense Access 档位的误报据称降了 60% 以上 | 走 Cyber Verification Program 申请 | 同左 |
| 有害图像 | 应用内的图像分类器 | 不重定向，直接拦 | 同左 |

官方特意说明：预训练这个分类器不针对日常写代码、传统机器学习、微调、与预训练无关的 AI 安全研究，也不针对强化学习和标准加速器上的 kernel；Sonnet 5.6 没有这个分类器（它本身在 AI 研究上能力较弱）。另外 Opus 5.6 的正式发布为此推迟过一段时间，官方说「现在这套 safeguard 是保守的，我们宁愿一开始过严」。

## 用户撞到了什么

最出圈的是 HN 上这条：有人把一份 gist 原样丢给 Opus 5.6 查自己的家谱，得到一句「Opus 5.6's safeguards stopped the response above」。帖子 537 分、83 条评论，评论区里有人说自己 5 小时被挡了 5 次，也有人说是 5.5 上就开始了。

其他几条：有评论说 5.6 和 5.5 水平差不多，「就是 blocker 更多」；有人直接取消了 Max 订阅；还有 233 条评论在讨论从 Claude Code 迁去哪。

Sam McCandlish 的解释帖（12-19 02:49 UTC 发出，12-22 查看）数据：18,589 个赞、3,126 万次浏览、2.4 万次书签、12,753 条回复、10,465 次引用转发。他在推里写：「我知道这个决定不会受欢迎。一部分正当研究会被挡，有时还会误伤不相干的工作。」

Anthropic 在 12-21 的发布稿里也承认「宣布以来收到了批评」，并说内部也有对应动作——下一条预训练大跑推迟了至少六周，新的更强模型要过内部延迟部署的试点。

## MITNC：一份点名排除 Anthropic 的许可证

12 月 19 日创建的 the-shop/mitnc 仓库给出了另一种回应：一份叫 MITNC-1.0 的许可证，形式上照搬 MIT，但把 Anthropic 及其关联方排除在外（包括爬虫、训练和评估管线、内部研究模型），并保留文本与数据挖掘权利。

| 指标 | 数字（2026-12-22 查） |
| --- | --- |
| GitHub 仓库 | 21,079 stars、568 forks，2026-12-19 13:24 UTC 创建 |
| 第三方追踪站 mitncpulse.dev | 12,719 个仓库、2,749 个用户/组织 |
| 来源构成 | 47.8% 从 MIT 迁移，39.8% 原本没有根许可证，4.2% 从 Apache-2.0 改过来，2.2% 从第一笔提交起就是 MITNC |

几个前提：它是 source-available，不是 OSI 认可的开源许可证（OSD 第 5 条不允许针对特定主体的限制），SPDX 写法是 `LicenseRef-MITNC-1.0`，GitHub 会显示成 Other。HN 上的评论也提醒这个数字要打折看——有人翻了列表，两个人各自改了 300 多个仓库，有些仓库只有一个 README 和 LICENSE，没有代码。

Simon Willison 的评价更直接：Anthropic 把这事说成安全问题，但「很难不把这看成他们爬上去之后把梯子抽走」——保证外面的研究者没法用 Claude 追上来。

## 顺带说一句模型本身

Simon Willison 的实测挺有意思：让 Opus 5.6 用代码把旧金山机场变成会走路的机甲、做一段「最像 AI slop 的视频」（跑了 50 分钟）、五个 effort 档位各画一只骑自行车的鹈鹕。有个细节：他撞见 Opus 5.6 把音频渲染成图片，再用视觉判断音量对不对。他的结论是 Sonnet 5.6 成了 claude.ai 免费档默认模型，「大概现在是免费模型里最强的」。

## 调用 API 的话，要处理三件事

**第一，拒答不是错误码。** HTTP 状态还是 200，`stop_reason` 是 `refusal`，`stop_details` 里带 `type`、`category`、`explanation`（后两个可能是 null），`content` 可能是空数组，或者只有前半截。错误处理函数和自动重试都捕获不到它。

```json
{
  "id": "msg_01XFDUDYJgAACzvnptvVoYEL",
  "type": "message",
  "role": "assistant",
  "model": "claude-opus-5-5",
  "content": [],
  "stop_reason": "refusal",
  "stop_details": {
    "type": "refusal",
    "category": "cyber",
    "explanation": "This request was declined because it could enable cyber harm."
  },
  "usage": { "input_tokens": 412, "output_tokens": 0 }
}
```

流式请求里 refusal 可能在已经有文本输出之后才出现，所以每个流事件都要看 `stop_reason`。`category` 为 `reasoning_extraction` 时，官方文档的说法是换 prompt，不是换模型。

![Claude 文档「Refusals and fallback」页面：A refusal has stop_reason set to refusal](../../../assets/images/blog/claude-refusals-fallback-docs.png)

*Claude 开发者文档的 Refusals and fallback 一节（2026-12-22 截图）。*

**第二，fallback 有三种做法。**

| 方式 | 适合 | 代价 |
| --- | --- | --- |
| Server-side fallback | 想让 API 在同一次请求里重试 | beta，请求带 `anthropic-beta: server-side-fallback-2026-07-01`，`fallbacks` 填 `"default"` 或最多 3 个允许的模型；只有 Messages API 和 Anthropic 托管的环境支持 |
| Client-side fallback | 用 SDK，想省事 | 也是 beta，每次重试是另一次请求 |
| 自己重试 | 需要自定义逻辑 | 自己写；另外可以领 fallback credit 抵掉第二次 cache 写入 |

Server-side fallback 的文档还提到：被拒后的约 1 小时内，同一对话的后续请求会直接路由给 fallback 模型（sticky routing）。

**第三，账单和限流。** 被拒的请求照样算进速率限制；中途才被拒的回答仍然计费。自己重试时，文档写明「重试按 fallback 模型全价付一次 cache 写入」。

官方给的三条建议可以照抄：refusal 单独计数（别混进错误率）、每条请求路径都配好 fallback（重试器、后台 worker、子 agent、工具里的模型调用）、fallback 写在请求上而不是用共享开关。

## Poixe 上的现状

12 月 22 日查 `https://api.poixe.com/v1/models`，共 188 个模型 ID，`claude-opus-5-6` 和 `claude-sonnet-5-6` 都在。按 `price_v2` 里 `claude/default` 的 8 折算：

| 模型 ID | 官方价（输入/输出，每百万 Token） | Poixe 折后 | 缓存读取折后 |
| --- | --- | --- | --- |
| claude-opus-5-6 | $4 / $20 | $3.20 / $16 | $0.16 |
| claude-sonnet-5-6 | $2 / $10 | $1.60 / $8 | $0.08 |

`fallbacks` 那个 beta 字段是 Claude 原生 API 的能力，官方只列了 Claude API 和 Anthropic 托管的 Google Cloud 两个 beta 环境；经第三方网关调用时是否透传，我们没有在 Poixe 上验证过，别直接照抄。稳妥的做法是在客户端检查 `stop_reason == "refusal"`，然后换 `model` 重发一次，记一笔日志。

## 参考来源

- [Anthropic — Introducing Claude Opus 5.6 and Claude Sonnet 5.6](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)（2026-12-21，「Safeguards」一节）
- [Anthropic — Expanding our safeguards on AI research](https://www.anthropic.com/news/expanding-safeguards-ai-research)（2026-12-18）
- [Sam McCandlish 的推文](https://x.com/Sam_McCandlish/status/2134118897267728668)（2026-12-19 02:49 UTC；12-22 查看 18,589 赞、3,126 万次浏览、2.4 万书签、10,465 次引用）
- Claude 文档：[Refusals and fallback](https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback)、[Server-side fallback](https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback/server-side-fallback)、[Fallback models](https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback/reference/fallback-models)（2026-12-22 读）
- [the-shop/mitnc](https://github.com/the-shop/mitnc)（GitHub API 2026-12-22：21,079 stars、568 forks、创建于 2026-12-19 13:24 UTC）
- [MITNC Pulse](https://mitncpulse.dev/)（2026-12-22 查看：12,719 个仓库、2,749 个用户/组织）
- Hacker News：[家谱研究被拦](https://news.ycombinator.com/item?id=51000903)（537 分 / 83 评论）、[MITNC 7,500 仓库](https://news.ycombinator.com/item?id=50986383)（149 分 / 100 评论）、[取消 Max 订阅](https://news.ycombinator.com/item?id=51002983)（488 分 / 127 评论）、[从 Claude Code 迁走](https://news.ycombinator.com/item?id=51002896)（465 分 / 233 评论），分数与评论数为 2026-12-22 用 HN API 读取
- [Simon Willison — Claude 5.6 Sonnet and Opus, provided Anthropic will let them work for you](https://simonwillison.net/2026/Dec/21/claude-5-6/)（2026-12-21）
- Poixe 实测（2026-12-22）：`GET https://api.poixe.com/v1/models` 共 188 个 ID；`price_v2` 里 `claude/default/claude-opus-5-6` 与 `claude/default/claude-sonnet-5-6` 的 price_config 为 4/0.2/20 与 2/0.1/10，level_config 0.8

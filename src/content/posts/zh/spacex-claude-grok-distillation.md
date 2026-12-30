---
title: "SpaceX 被曝用 Claude 蒸馏训练 Grok 一年多：Anthropic 11 月断供，Tesla 连坐几天"
pubDatetime: 2026-12-30T17:10:00Z
modDatetime: 2026-12-30T17:10:00Z
description: "《纽约时报》12 月 30 日报道：SpaceX 工程师用 Claude 训练 Grok 超过一年，Anthropic 高层投诉后，SpaceX 内部备忘录写「立即停用」，Tesla 工程师也连带失去 Claude 几天。附时间线、Anthropic 商业条款 D.4 原文，以及这对用 API 的普通开发者意味着什么。"
tags: [claude, anthropic, xai, news]
draft: false
ogImage: "../../../assets/images/blog/spacex-claude-grok-distillation-cover.jpg"
---

![SpaceX 位于得州博卡奇卡的 Starbase 基地](../../../assets/images/blog/spacex-claude-grok-distillation-cover.jpg)

*SpaceX 位于得州博卡奇卡的 Starbase。摄影：Alexander Hatley，CC BY 2.0，来自 Wikimedia Commons。*

2026 年 12 月 30 日，《纽约时报》报道称：SpaceX 的工程师用 Anthropic 的 Claude 模型来改进 Grok，持续了一年多；Anthropic 高层在 11 月提出抗议后，SpaceX 立刻切断了自己工程师的访问权限，Tesla 的工程师也连带被停用了几天 Claude。

这件事双方都没有正面回应：SpaceX 和 Tesla 没有回复《纽约时报》的提问，Anthropic 拒绝置评（据 The Next Web 的转述）。下面的内容都是报道里说的，不是已经确认的法院认定。

## 报道说了什么

| 项目 | 《纽约时报》2026-12-30 报道 |
|---|---|
| 发生了什么 | SpaceX 工程师用 Claude 等 Anthropic 模型训练 Grok（即蒸馏） |
| 持续多久 | 一年多 |
| 怎么做 | 把 Grok 的回答和 Claude 的对比，有时把 Claude 的回答直接上传给 Grok |
| 其中一个项目 | 收集 100 万条 Claude 一步步解编程题的样例——做到 10 万条停下 |
| 升级过程 | 1 月被封→改个人账号→再改第三方服务 |
| 断供 | 2026 年 11 月，内部备忘录写「disabled effective immediately（立即停用）」 |
| 谁受影响 | Tesla 工程师也短暂失去 Claude，几天后恢复 |

《纽约时报》采访了十几位 SpaceX 在职及离职员工。报道顺带提到：马斯克今年 4 月在法庭上也承认，他的 AI 公司「部分地」用蒸馏方式使用过 OpenAI 的模型。

## 时间线

| 时间 | 事件 |
|---|---|
| 2026-01 | Anthropic 切断 SpaceX 的模型访问 |
| 2026-02 | 马斯克在 X 上称 Anthropic「厌人且邪恶」 |
| 2026-04 | 双方达成算力租赁协议，许多 SpaceX 工程师重新拿到 Claude |
| 2026-10 | 马斯克宣布 Grok Bot 会把部分任务转给 Claude；Anthropic 担心每个任务都是一份「分步记录」 |
| 2026-11 | Anthropic 投诉，SpaceX 立即停用；做 Grok 训练的工程师被永久切断；Anthropic 取得审计权 |
| 2026-12 | SpaceX 禁止多数员工使用 OpenAI 模型，并警告违规将被纪律处分；OpenAI 同意在更严格的限制下继续供货 Grok Build |

两家公司的商业关系还很微妙。Electrek 转述《纽约时报》说，Anthropic 预计每月要付给 SpaceX 约 30 亿美元租算力。也就是说，被指蒸馏 Claude 的客户，同时是 Claude 背后 GPU 的房东。

## Anthropic 拿的是哪一条

Anthropic 商业服务条款（Commercial Terms of Service）D.4「使用限制」写明，客户不得：

> "(a) access the Services to build a competing product or service, including to train competing AI models or resell the Services except as expressly approved by Anthropic; (b) reverse engineer or duplicate the Services; or (c) support any third party's attempt at any of the conduct restricted in this sentence."

![Anthropic 商业服务条款 D.4 使用限制条款](../../../assets/images/blog/spacex-claude-grok-distillation-2.png)

*Anthropic 商业服务条款 D.4，2026-12-30 抓取自 anthropic.com。*

比标题更值得注意的是三点：它不只是「禁止爬取」，而是禁止拿来造竞品；(c) 把「支持第三方这么做」也算进来，这条会覆盖承包商、子公司和中间商；"resell the Services"（转售服务）就在同一句里，转售是另一个需要单独授权的问题。

SpaceX 对自己的客户也写了同类规则：企业条款禁止未经许可用 Grok 的回答训练任何 AI 系统（TNW 报道）。

## 普通开发者用 Claude API 要注意什么

- **拿 Claude 做产品没问题。** 写应用、做编程助手、用自己的数据跑评测都是正常使用；用它的输出训练另一个模型才是那条线。
- **走中转、走聚合站不改变合同关系。** 条款跟着账号走。Anthropic 的执法力度也不小：官方透明度数据里 2026 上半年封了 1140 万个账号，它还有专门的蒸馏防御页面，描述的就是「大量相似提示词」这类识别特征。
- **那些「接近官方五折」的前沿模型中转值得多问一句。** 如果某个中转对前沿模型长期远低于官价，折扣总得从哪来：订阅转 API 的渠道、转售的访问权、或者盗来的 Key。如果是后两者，最后承担执法结果的账号可能是你自己的。
- **大批量任务放 Batch API。** Anthropic 的 Message Batches、OpenAI 的 Batch API、Gemini 的 Batch API 都是 5 折，比大多数中转折扣更便宜，而且是被官方认可的用法。

## 报道没说的部分

目前没有任何诉讼，也没有公布数字。《纽约时报》自己正在起诉 SpaceX 的 AI 部门（内容用于训练 Grok 的版权案），并在文中披露了这一点——看匿名信源报道时，这个背景值得记着。SpaceX、Tesla、Anthropic 均拒绝置评。

## 参考来源

- [The New York Times: How Elon Musk Copied Anthropic's A.I. and Got Caught](https://www.nytimes.com/2026/12/30/technology/ai-elon-musk-spacex-anthropic-openai.html) — 2026-12-30
- [The Next Web: SpaceX reportedly used Claude to improve Grok for more than a year](https://thenextweb.com/news/spacex-grok-training-claude-anthropic-distillation) — 2026-12-30
- [Electrek: Tesla lost access to Claude after SpaceX used it to train Grok](https://electrek.co/2026/12/30/tesla-claude-access-spacex-grok-training) — 2026-12-30
- [Bloomberg: SpaceX, Tesla Lose Anthropic AI Access After Reported Covert Model Use](https://www.bloomberg.com/news/articles/2026-12-30/spacex-and-tesla-lose-anthropic-access-after-covertly-lifting-models-nyt) — 2026-12-30
- [Anthropic: Commercial Terms of Service](https://www.anthropic.com/legal/commercial-terms) — D.4 使用限制，2026-12-30 核对
- [Anthropic: Distillation defenses](https://www.anthropic.com/news/distillation-defenses)
- [Poixe AI 价格页](https://poixe.com/pricing)

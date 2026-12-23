---
title: "ChatGPT 金融版换上 GPT-6.3 Astra：OpenAI 自测 56 道投行题 50.9%，对手 Claude Fable 5.2 为 46.8%（2026-12-22）"
pubDatetime: 2026-12-23T05:20:00Z
modDatetime: 2026-12-23T05:20:00Z
description: "2026 年 12 月 22 日 OpenAI 更新 ChatGPT for Financial Services：接入 GPT-6.3 Astra、重建金融搜索索引、新增 Company Screeners，并接入 LSEG 一致预期与 Grata 私有公司数据。官方自测 56 道内部投行任务，Astra 50.9%、Claude Fable 5.2 46.8%，每任务成本低约 70%。只走销售、无公开报价；开发者要模型本身，API 早就能调 gpt-6.3-astra（$8/$40，Poixe 8 折后 $6.40/$32）。"
tags: [openai, gpt-6-3-astra, finance, news]
draft: false
ogImage: "../../../assets/images/blog/chatgpt-financial-services-gpt-6-3-astra-cover.png"
---

![OpenAI 公告配图：The new ChatGPT for Financial Services gets smarter with GPT-6.3 Astra](../../../assets/images/blog/chatgpt-financial-services-gpt-6-3-astra-cover.png)

*OpenAI 2026 年 12 月 22 日 ChatGPT for Financial Services 更新的官方公告图。*

2026 年 12 月 22 日，OpenAI 给 **ChatGPT for Financial Services** 推了更新，最大的变化是换模型：产品现在跑 **GPT-6.3 Astra**——12 月 11 日发布的旗舰模型。但真正对金融分析师有用的可能是另外三件不太显眼的事：重建的金融搜索索引、**Company Screeners** 工具，以及两家新数据源。

## 这次改了什么

- **GPT-6.3 Astra** 替换了产品里的 GPT-6 Astra，官方说法是金融推理和判断更强——「把多份金融文档里的信息串起来，弄明白是什么在推动公司业绩」。
- **新的金融搜索索引**，建在与 ChatGPT 网页搜索相同的基础设施上。OpenAI 的说法是模型会「在用户搜索之前花更多时间处理和总结金融文档」，埋在长文件脚注里的细节更好找。
- **Company Screeners**：按投资标准筛选公司，并展示业绩驱动因素。
- **两家新数据源**：**LSEG** 的一致预期（I/B/E/S）和 **Grata Intelligence** 的私有公司数据，加入原有的数据供应商名单。**Datasite** 集成也扩大了，授权交易团队可以通过 MCP 在 ChatGPT 里直接打开尽调文件。
- **企业部署控制**：符合条件的机构可以选择内容存储位置，在支持的区域还能选择推理运行地点。

## 官方重点展示的那个数字

OpenAI 用 **56 道内部投行任务**评测了 GPT-6.3 Astra。每道题都把所需材料全部交给模型，官方称为的是只测推理与判断、不测检索。结果是：**GPT-6.3 Astra 平均 50.9%，Claude Fable 5.2 为 46.8%**，且「每任务成本低约 70%」。

转发之前先看清几点：题目是 OpenAI 自己出、自己评的，没有第三方复测，没有逐题明细，也没有公布「成本低 70%」背后的 token 数。这是 56 道题的平均分上 4.1 个百分点的差距，而且既是能力宣称也是成本宣称——有参考价值，不是独立榜单。

还有一个时间点值得记住：对标的 **Claude Fable 5.2** 定价 $8 输入 / $40 输出（每百万 token），和 GPT-6.3 Astra 同一个价位段。而在前一天（12 月 21 日），Anthropic 刚发布 Claude Opus 5.6（$4/$20）和 Sonnet 5.6（$2/$10）。OpenAI 这份评测既没对比这两款新模型，发布时机又恰好在它们上线之后一天。

## 谁能买，多少钱

ChatGPT for Financial Services 卖给机构——银行、资产管理公司、投资公司。现有的 ChatGPT Enterprise 客户找客户经理申请，其他公司走销售。**没有自助注册，也没有公开报价**，谁跟你说一个「每席位价格」基本都是猜的。金融搜索索引、Company Screeners 和 LSEG/Grata 数据都是产品功能，你自己的 API key 拿不到这些。

这正是对开发者的关键区别：你只是想要这个模型的话，`gpt-6.3-astra` 从 12 月 11 日起就能通过 API 调，价格没变——**每百万输入 $8、缓存输入 $0.40、输出 $40**。12 月 22 日这次更新，卖的是模型上面那层打包工作区。

## gpt-6.3-astra 与 Claude Fable 5.2 的 token 价

2026 年 12 月 23 日核对 `GET https://api.poixe.com/v1/models`（返回 188 个模型，两个 ID 都在）与 Poixe 价格表。Poixe 按官方价 8 折计费，$5 起充。

| 模型 | 官方 输入 / 输出 | Poixe（8 折）输入 / 输出 | 缓存输入 |
|---|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32 | $0.40 → $0.32 |
| `claude-fable-5-2` | $8 / $40 | $6.40 / $32 | $0.20 → $0.16 |

两款模型都能走 `https://api.poixe.com/v1` 的 OpenAI 兼容入口；`claude-fable-5-2` 的 Anthropic 协议入口是 `https://api.poixe.com`（不带 `/v1`）。按这个价目，「每任务成本低 70%」只可能来自 Astra 每题用的 token 更少，而不是 token 单价更低——两者官方价完全相同，而 Fable 5.2 的缓存价只有 Astra 的一半。

## 结论

如果你在有 OpenAI 客户经理对接的金融机构工作，12 月 22 日这次更新就是你申请开通的理由：护城河是搜索索引和授权数据，不是模型本身。如果你是个人开发者或小团队，这次更新不会改变你的账单——`gpt-6.3-astra` 在 API 上早就能用，值得记住的评测数字是「OpenAI 自家 56 道题，50.9% 对 46.8%」，而不是「打败了 Claude」。想看独立结论，等第三方金融 Agent 榜单把新模型和 Opus 5.6、Sonnet 5.6 放在一起打分。

## 参考来源

- OpenAI，[The new ChatGPT for Financial Services gets smarter with GPT-6.3 Astra](https://openai.com/index/chatgpt-financial-services-updates/)（2026-12-22 发布）
- OpenAI，[Introducing GPT-6.3 Astra](https://openai.com/index/introducing-gpt-6-3-astra/)（API 定价 $8 / $0.40 / $40；2026-12-11 发布）
- Poixe AI，`GET https://api.poixe.com/v1/models` 与 `GET https://backend.poixe.com/api/tool/price_v2`（2026-12-23 核对）、[价格页](https://poixe.com/pricing)
- 本站相关：[GPT-6.3 Astra API 价格](/blog/posts/zh/gpt-6-3-astra-api/)、[Claude Opus 5.6 API 价格](/blog/posts/zh/claude-opus-5-6-api-pricing/)

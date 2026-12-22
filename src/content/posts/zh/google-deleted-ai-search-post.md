---
title: "Google 删掉了自己承认「AI 搜索让人越来越少点链接」的博客：原话、数字和官方回应（2026 年 12 月）"
pubDatetime: 2026-12-22T15:20:00Z
modDatetime: 2026-12-22T15:20:00Z
description: "12 月 15 日 Google Cloud 博客发文说网站与爬虫之间的「契约正在断裂」、「越来越少人点进原始来源」，21 日文章被删除，Google 称之为「编辑失误」，但没有否认「点击变少」这句话。文章原话、Pew 的两组数字、Search Console 新增的 AI 点击报表，以及网站主该做什么。"
tags: [google, ai搜索, seo, 内容生态, ai爬虫]
draft: false
ogImage: "../../../assets/images/blog/google-deleted-ai-search-post-cover.png"
---

![Google Cloud 博客文章《Is your website AI-crawler ready?》的 Wayback Machine 存档截图（2026 年 12 月 21 日）](../../../assets/images/blog/google-deleted-ai-search-post-cover.png)

*Google Cloud 博客这篇《Is your website AI-crawler ready?》的 Wayback Machine 存档（12 月 21 日抓取），原链接现在返回 404。*

12 月 15 日，Google Cloud 博客发了一篇《Is your website AI-crawler ready? How to optimize content so bots can read it》，作者是 Cloud CDN 产品组经理 Vinod Muralidhar 和客户工程师 Mike Hansen。文章本意是卖云服务：把页面预先生成一份 Markdown，在边缘节点上便宜地喂给 AI 爬虫。但它顺手把一件 Google 一直不肯正面承认的事写明白了。

Search Engine Roundtable 周末发现了它。12 月 21 日文章被删，404，只剩 Wayback Machine 的存档和满地的截图。

## 原文说了什么

被转得最多的是开头两段：

> "For twenty-five years, the contract between websites and crawlers was simple: a bot indexes your HTML, ranks it against competitors, and hands a human ten blue links to click. That was SEO.
>
> That contract is breaking. AI answer engines, the LLM-powered assistants and search experiences now mediating a growing share of how people find information, don't crawl to build an index of links. They ingest page content directly, summarize it, and hand the user one answer. Far fewer people click through to see the source. If those crawlers can't parse your page, your product or your content doesn't make it into the response. There's no ranking penalty to notice. You're just absent."

意思是：25 年来网站和爬虫之间的契约很简单——索引、排名、给你十个蓝色链接；现在这个契约正在断裂，AI 答案引擎直接吞页面、总结、给一个答案，「越来越少人点进去看原始来源」；如果你的页面这些爬虫解析不了，你不是被降权，而是直接不存在。

后面是标准的 Google Cloud 推销：JS 单页应用对不执行 JS 的爬虫是空白；通用解析器会把表格、价格弄乱；每个机器人请求都是你付的带宽。解决方案是预渲染 Markdown 副本、在边缘识别 AI 爬虫并下发小文件——他们的例子是模板重的商品页 HTML 约 **150 KB**，干净的 Markdown 只有约 **2 KB**。

文章还推荐了 `llms.txt`，然后同一段自我拆台：「adoption is still early, and there's little public evidence yet that it changes how AI systems treat a site, but it costs almost nothing to publish.」

## Google 的回应：「编辑失误」

Google 发言人给 TechCrunch 和 The Verge 的声明：

> "This post was written by our Cloud Networking team for customers focused on specific AI agent crawling use cases, but it was framed too broadly and didn't reflect Google Search's guidance. Search drives significant traffic to millions of websites… We removed the post to avoid confusion, and we're sorry for the editorial lapse."

注意：Google 收回的是「框定方式」，没有说「越来越少人点击」那句是错的。

![The Verge 报道标题：Google admits AI search is making 'far fewer people' visit websites](../../../assets/images/blog/google-deleted-ai-search-post-2.png)

*The Verge 12 月 22 日的报道。*

## 为什么这事在 Google 内部很尴尬

| 时间 | Google 说过或做过什么 |
|---|---|
| 2025 年 7 月 | Pew 研究显示出现 AI 摘要时点链接的人更少，Google 质疑其方法 |
| 2025 年 8 月 | 搜索负责人 Liz Reid：来自 Google 搜索的总自然点击量「同比相对稳定」 |
| 2025 年 9 月 | Penske Media 起诉，称网站是用内容换读者流量 |
| 2026 年 9 月 30 日 | 法官 Amit Mehta 驳回该案，裁定不存在「抓取换流量」的合同（Penske 已上诉） |
| 2026 年 10 月 | 三季度财报：搜索广告增速放缓；Google 表示会把 AI Overviews 和 AI Mode 里的广告铺开 |
| 2026 年 12 月 15 日 | Cloud 博客把同一段关系叫做「正在断裂的契约」 |
| 2026 年 12 月 21 日 | 文章被删 |

最扎的是法律那条：Google 的律师花了一年论证 Google 和网站之间没有合同；三个月后，它的云部门写了「契约正在断裂」。

## 两组独立数字

| 研究 | 样本 | 结论 |
|---|---|---|
| Pew 研究中心，2025 年 7 月 | 68,879 次真实 Google 搜索 | 有 AI 摘要时 8% 用户点了网站链接，没有时 15%；只有 1% 点了摘要里的链接；26% 直接关浏览器（无摘要时 16%） |
| Pew 研究中心，2026 年 12 月 | 5,166 名美国成年人 | 59% 经常看到 AI 摘要（2025 年为 45%）；只有 7% 很信任它们 |

两组都不是 Google 的数据，第一组 Google 还公开质疑过方法。但它们是出版方最常引用的数字。被删的那篇文章里一个流量数字都没有，所以它并不回答「到底掉了多少」。

## Google Search 现在怎么说

Google 自己的文档没变。12 月 2 日更新的《为 Google 搜索的生成式 AI 功能优化网站》仍然写：为生成式 AI 搜索做优化「仍是 SEO」，并让网站主去看 Search Console 里的 **生成式 AI 表现报告**——这个报表本月才开始显示来自 AI Overviews 和 AI Mode 的点击。Google 说，其中一半站点从这两个功能拿到的点击率比从搜索整体拿到的还高；但这和「总访问量」是两回事。

至于 `llms.txt` 和 Markdown 副本，Search 文档的说法更直接：想出现在 Google 搜索（包括其生成式 AI 功能）里，不需要创建 AI 文本文件或 Markdown，而且「Google 搜索会忽略它们」。这是搜索团队的答案，不是 Cloud CDN 团队的答案——这也是为什么这篇文章读起来像两家公司在各说各话。

## 网站主该做什么

- **先看爬虫看到了什么。** 用自己的页面、带爬虫 User-Agent 请求一次。如果拿到的是空壳，后面都无从谈起。
- **再决定放行还是屏蔽。** `robots.txt` 对搜索爬虫和训练爬虫仍然是分开控制的，我们另写了一篇[各爬虫 token 与可复制的写法](/blog/posts/zh/llms-txt-robots-txt-ai-crawlers-2026/)。
- **`llms.txt` 给 Agent 看，别指望它提升 Google 排名。** 它免费、对文档工具友好，但 Google 搜索忽略它。我们的文档站就在 `docs.poixe.com/llms.txt` 放了一份，并给每页配了 Markdown 文件——和被删文章描述的是同一套做法，只是没有排名承诺。如果你需要的是这场故事里「答案那一端」用到的模型 API，那正是 [Poixe AI](https://poixe.com/pricing) 在做的事。

## 参考来源

- Google Cloud Blog《Is your website AI-crawler ready? How to optimize content so bots can read it》（2026-12-15，Wayback 存档）：https://web.archive.org/web/20261221010113/https://cloud.google.com/blog/products/networking/make-your-website-ai-crawler-ready-with-cloud-cdn
- TechCrunch（2026-12-21）：https://techcrunch.com/2026/12/21/google-blames-editorial-lapse-for-deleted-blog-post-on-ai-search-and-traffic-declines/
- The Verge（2026-12-22）：https://www.theverge.com/tech/1060907/google-admits-ai-reducing-search-traffic-websites
- Search Engine Land（2026-12-21）：https://searchengineland.com/google-removes-blog-post-saying-it-broke-the-contract-with-the-web-504754
- Search Engine Roundtable：https://www.seroundtable.com/google-far-fewer-people-click-through-to-see-the-source-42804.html
- India Today（2026-12-22）：https://www.indiatoday.in/technology/news/story/google-deletes-blog-post-ai-search-fewer-website-clicks-3066598-2026-12-22
- Google Search Central《Optimizing your website for generative AI features on Google Search》（2026-12-02 更新）：https://developers.google.com/search/docs/appearance/ai-features
- Search Engine Land《Google says llms.txt files won't harm or help your search rankings》（2026-06-15）：https://searchengineland.com/google-says-llms-txt-files-wont-harm-or-help-your-search-rankings-480264
- TechSpot：https://www.techspot.com/news/115051-google-team-admitted-ai-answers-cutting-clicks-websites.html
- Poixe 文档与 llms.txt（2026-12-22 实测）：https://docs.poixe.com/llms.txt · https://poixeai.github.io/blog/llms.txt · https://poixe.com/pricing

---
title: "llms.txt 到底有没有用？2026 实测：Google 说忽略它，以及放行/屏蔽 GPTBot、ClaudeBot、Google-Extended 的 robots.txt 写法"
pubDatetime: 2026-12-22T15:25:00Z
modDatetime: 2026-12-22T15:25:00Z
description: "Google Cloud 刚推荐发 llms.txt 和 Markdown 副本，转头就把文章删了；Google 搜索的官方文档则说它忽略 llms.txt。两句话都成立，因为说的是不同读者。本文讲清 llms.txt v2.1 规范、每个 robots.txt token 管哪只爬虫（OAI-SearchBot、GPTBot、ChatGPT-User、ClaudeBot、Claude-SearchBot、Google-Extended、CCBot）、一份放行搜索屏蔽训练的 robots.txt 模板，以及 JS 空壳、robots 只是君子协定、277 KB 自动生成索引这些坑。"
tags: [llms-txt, robots-txt, ai爬虫, seo, gptbot]
draft: false
ogImage: "../../../assets/images/blog/llms-txt-ai-crawlers-2026-cover.png"
---

![llmstxt.org 规范页：The /llms.txt file, v2.1，作者 Jeremy Howard，2024 年 9 月 3 日发布](../../../assets/images/blog/llms-txt-ai-crawlers-2026-cover.png)

*llmstxt.org 规范页 v2.1（2026 年 12 月 22 日截图）。*

一周之内，Google 的两个团队对 `llms.txt` 说了相反的话。12 月 15 日 Google Cloud 博客建议网站主发布页面 Markdown 副本加一份 `llms.txt`，文章 21 日被删；Google 搜索自己的文档（2026 年 6 月更新）则说：想出现在 Google 搜索里不需要 AI 文本文件或 Markdown，而且「Google 搜索会忽略它们」。

两句话可以同时为真，因为它们说的不是同一个读者。下面讲清楚这个文件是什么、不是什么，以及怎么正确地管 AI 爬虫。

## llms.txt 是什么

`llms.txt` 是 Jeremy Howard 在 2024 年 9 月提出的提议，现在到 [v2.1](https://llmstxt.org/)。做法是在站点根目录（或任意路径，覆盖该路径下的页面）放一份 Markdown 索引：一级标题写站点名，引用块一句话简介，然后用 `##` 分节列出重要页面的链接和一句话说明，让 Agent 不用从导航、广告和 JS 里猜。

规范还建议给每页配一份干净的 Markdown：`/docs/page.html` 对应 `/docs/page.html.md` 或 `/docs/page.md`。

它**不是** `robots.txt` 的替代品。规范写得很清楚：`robots.txt` 说的是「哪些访问可以接受」，`llms.txt` 给的是「精选目录」。`sitemap.xml` 给搜索引擎列全站页面，`llms.txt` 给机器读者一份简短版。

采用程度有但不是满格：v2.1 页面说已有「数千个站点」发布，文档平台会自动生成，Chrome Lighthouse 也把它作为 agentic browsing 检查项之一；OpenAI、Anthropic 和 Google Gemini 的开发者文档自己都发了一份。

## 对 Google 搜索有没有用？没有

Google 2026 年 6 月的文档更新说得很直白（Search Engine Land 当时原文引用）：

> "You don't need to create new machine readable files, AI text files, markup, or Markdown to appear in Google Search (including its generative AI capabilities), as Google Search itself doesn't use them."
>
> "It's completely fine if you decide to create and maintain LLMS.txt files (or other similar files) for other services or systems that use these files. Doing so won't harm (nor help) your visibility or rankings in Google Search, as Google Search ignores them."

连被删的那篇 Google Cloud 文章自己也承认证据不足：「采用仍处早期，目前几乎没有公开证据表明它会改变 AI 系统对待一个站点的方式，但发布的成本几乎为零。」

所以：`llms.txt` 当成给编程 Agent 和文档工具的便利来做（反正你已经有 Markdown 文档），别当成 SEO 杠杆。Google 对生成式 AI 功能的官方建议没变：内容、可抓取的结构，再加上 Search Console 新增的生成式 AI 表现报告。

## robots.txt：哪个 token 管哪只爬虫

这才是真正能改变行为的部分，而且是按爬虫分开的。各家都文档化了搜索、训练、用户触发三类不同的 token。

![OpenAI 爬虫文档页：OAI-SearchBot 一行及 robots.txt 说明](../../../assets/images/blog/llms-txt-ai-crawlers-2026-2.png)

*OpenAI 爬虫文档把搜索、训练、用户触发分成了不同 token（2026 年 12 月 22 日截图）。*

| Token | 所属 | 用途 | 屏蔽后的效果 |
|---|---|---|---|
| `OAI-SearchBot` | OpenAI | 让网站在 ChatGPT 搜索里出现 | 不会出现在 ChatGPT 搜索回答里（导航链接可能仍在） |
| `GPTBot` | OpenAI | 抓内容用于模型训练 | 表示内容不希望被用于 OpenAI 模型训练 |
| `ChatGPT-User` | OpenAI | 用户提问时按需抓页面 | 只影响用户触发的访问；OpenAI 注明这类请求可能不受 robots.txt 约束 |
| `Claude-SearchBot` | Anthropic | 为 Claude 搜索质量建索引 | 可能降低你在用户搜索结果里的可见度与准确度 |
| `ClaudeBot` | Anthropic | 收集可能用于训练的内容 | 表示以后的素材不希望进训练数据集 |
| `Claude-User` | Anthropic | Claude 代用户访问网页 | 阻止 Claude 按用户提问取你的内容 |
| `Googlebot` | Google | Google 搜索、图片、Discover、新闻 | 从 Google 搜索消失——通常是你想保留的那个 |
| `Google-Extended` | Google | 你的内容是否用于训练 Gemini 等 Google AI 产品 | 不影响你在 Google 搜索里的收录 |
| `CCBot` | Common Crawl | 公开网页语料，很多开源模型拿它训练 | 间接对一大批模型说「别用」 |

Google 爬虫文档还有两点值得记：请求里的 `User-Agent` 可以被伪造，真要认真就按 IP 段或反向 DNS 校验；Google 计划在 2027 年初支持一个共享的训练偏好信号 `user-agent: __usage_ai-training`。

## 一份「放行搜索、屏蔽训练」的 robots.txt

```txt
# 搜索与回答 —— 保持放行
User-agent: OAI-SearchBot
Allow: /
User-agent: Claude-SearchBot
Allow: /

# 训练爬虫 —— 屏蔽
User-agent: GPTBot
Disallow: /
User-agent: ClaudeBot
Disallow: /
User-agent: Google-Extended
Disallow: /
User-agent: CCBot
Disallow: /
```

如果你希望 AI 助手在用户粘贴链接时能读到页面，就别把 `ChatGPT-User` 放进屏蔽列表。改完之后拿真实请求测一遍，因为 `User-agent: *` 规则仍然会管到你没点名的那部分。

## 先看爬虫到底看到了什么

Google Cloud 那篇文章说的三个失效场景，大半跟 `llms.txt` 无关，而是不执行 JS 就渲染成空白的页面。它给的排查命令是对的：

```bash
curl -s -H 'User-Agent: Mozilla/5.0 (compatible; Googlebot/2.1; +http://www.google.com/bot.html)' \
  https://your-domain.com/your-most-important-page | head -50
```

拿回来是空壳，先修渲染再谈 Markdown。渲染没问题的话，可以顺手跑一下文章里的体积对比：它举的例子是模板重的商品页 HTML 约 150 KB，干净 Markdown 约 2 KB——是他们的例子，不是通用比例。

## 容易踩的坑

1. **误屏蔽 `Google-Extended` 或不屏蔽。** 它只管训练，跟 `Googlebot` 是两条线。屏蔽前者不影响搜索；屏蔽后者就把自己从搜索里删了。
2. **robots.txt 是请求，不是防火墙。** OpenAI 说 `ChatGPT-User` 可能不受 robots 规则约束；Anthropic 说自家爬虫遵守 robots.txt、不绕 CAPTCHA——这些都是自愿声明。要硬拦得在服务器层做。
3. **自动生成的 `llms.txt` 会很大。** 我们 2026 年 12 月 22 日量了自己：博客的 `/llms.txt` 构建时生成、列出全部文章，**277 KB**——当机器索引没问题，当规范说的「精选概览」就太胖了；`docs.poixe.com/llms.txt` 链接了每页的 Markdown 文件，**7.9 KB**。发的时候手写那几节要短。
4. **指望它带来引用。** 没有哪家的答案引擎在文档里说会读 `llms.txt`，Google 还明说忽略。发布它是为 Agent，不是为排名。
5. **忘了 sitemap。** 我们的 robots 文件就一行策略加 sitemap 指针。`llms.txt` 替代不了它。

## Poixe 自己怎么做

Poixe AI 的文档是 Markdown 优先：`docs.poixe.com/llms.txt` 用 `.md` 链接列出文档，博客的 `llms.txt` 在构建时从文章集合生成、按时间倒序，277 KB。就是被删文章描述的那套做法，只是不附带任何排名承诺。如果你站在「被爬」的另一边、要做「给答案」的那一边，一张 key 调 OpenAI、Anthropic 和 Gemini 协议模型就是 [Poixe AI](https://poixe.com/pricing) 在做的事。

## 参考来源

- llmstxt.org《The /llms.txt file, v2.1》（Jeremy Howard，2024-09-03 初版）：https://llmstxt.org/
- Google Search Central《Optimizing your website for generative AI features on Google Search》（2026-12-02 更新）：https://developers.google.com/search/docs/appearance/ai-features
- Search Engine Land《Google says llms.txt files won't harm or help your search rankings》（2026-06-15）：https://searchengineland.com/google-says-llms-txt-files-wont-harm-or-help-your-search-rankings-480264
- Google Cloud Blog《Is your website AI-crawler ready?》（2026-12-15，Wayback 存档）：https://web.archive.org/web/20261221010113/https://cloud.google.com/blog/products/networking/make-your-website-ai-crawler-ready-with-cloud-cdn
- OpenAI《Overview of OpenAI Crawlers》：https://platform.openai.com/docs/bots
- Anthropic《Does Anthropic crawl data from the web, and how can site owners block the crawler?》：https://support.claude.com/en/articles/8896518-does-anthropic-crawl-data-from-the-web
- Google for Developers《List of Google's common crawlers and user agents》：https://developers.google.com/crawling/docs/crawlers-fetchers/google-common-crawlers
- Common Crawl《CCBot》：https://commoncrawl.org/ccbot
- Poixe 文件实测（2026-12-22）：https://poixeai.github.io/blog/llms.txt（277,595 字节）· https://poixeai.github.io/blog/robots.txt · https://docs.poixe.com/llms.txt（7,930 字节）· https://poixe.com/pricing

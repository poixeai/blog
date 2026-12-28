---
title: "Nature 研究：2025 年至少 12.8 万条参考文献是 AI 编的，46% 还活过了同行评审（2026）"
pubDatetime: 2026-12-28T01:15:00Z
modDatetime: 2026-12-28T01:15:00Z
description: "Nature 12 月 23 日的研究查了 arXiv、bioRxiv、SSRN、PubMed Central 共 550 万篇论文：仅 2025 年就有 128,193 条引用指向不存在的文章。arXiv 被拒稿件的幻觉率 1.86% vs 接收 0.30%，bioRxiv 上 46.3% 的假引用进了正式期刊，ICLR 2026 有 648 篇投稿在复审后被拒。附全部数字、研究与局限，以及 30 秒验一条文献的办法。"
tags: [ai-research, hallucination, citations, nature, ai-trends, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/hallucinated-citations-nature-cover.png"
---

![UC Berkeley Haas 新闻页，2026-12-23：虚假引用正在学术圈蔓延，同行评审漏掉近一半](../../../assets/images/blog/hallucinated-citations-nature-cover.png)

*哈斯商学院对该研究的报道，2026-12-28 抓取：2025 年四个数据库里 10 万条以上假引用，多数通过了 arXiv 预审，近一半过了同行评审。*

如果你曾把 AI 写的参考文献贴进论文，这份研究值得在下次投稿前看一眼。2026 年 12 月 23 日《Nature》发表《Large language model use distorts the scientific record with hallucinated citations》（作者 Zhao、Wang、Stuart、de Vaan、Ginsparg、Yin，来自康奈尔、UCLA 与 UC Berkeley）。规模：arXiv、bioRxiv、SSRN 和 PubMed Central 随机 10% 样本共 **550 万篇论文**，每条被引标题都在 Semantic Scholar、OpenAlex、Google Scholar 里查过，再对照 ChatGPT 发布（2022 年底）之前的基线算出「查不到的超额量」。

## 值得记住的数字

| 研究测了什么 | 数字 |
|---|---|
| 2025 年四个数据库里的幻觉引用 | **128,193 条**——同行评审文件把论文摘要里「10 万条以上」的推算下调了 13% |
| 2025 下半年假引用占比（超额部分） | SSRN **1.71%**、arXiv **0.39%**、PubMed Central **0.30%**、bioRxiv **0.16%** |
| 至少含一条幻觉引用的论文比例 | 到 2025 年底上升 **2–12 个百分点**（各库不同） |
| arXiv 2025 年投稿 | 被拒稿件引用里 **1.86%** 是幻觉，接收稿件 **0.30%**（6.2 倍） |
| bioRxiv 假引用进入正式期刊的比例 | **46.3%**（95% CI 38.0–54.7） |
| ICLR 2026 | **648** 篇投稿在会后幻觉审计后被拒；它们平均评审分 **3.99**，其余 13,811 篇是 **4.52** |

上面有两行比头条数字更重要。46.3% 的「存活率」是把同行评审的失守量化了：bioRxiv 样本里近一半编造的参考文献，在正式期刊版本里还在。arXiv 的对比则是筛查的边界——被拒稿件的幻觉率是接收稿件的 6 倍，说明预审确实在挡东西，但预审跟逐条核对参考文献不是一回事。

![Nature 图 3a：2025 年逐月幻觉引用，分为被拒（灰）与接收（绿）；插图显示约 1.9% 对 0.3% 的幻觉率差别](../../../assets/images/blog/hallucinated-citations-nature-2.png)

*Nature 图 3(a)：2025 年逐月幻觉引用数，灰色为被拒、绿色为接收；插图为 arXiv 筛查那组 1.86% 对 0.30% 的差距。*

## 谁在写、谁在「收好处」

论文的第二个发现关于署名，而不是数量。指向不存在文章的引用是**弥散在很多论文里**的，不是集中在少数烂稿上，但比例会随几个因素升高：AI 采用快的学科、带有 **AI 辅助写作语言特征**的稿件、小团队，以及过往发表较少的作者。在 148 个 arXiv 子领域里，幻觉率与估计的 LLM 使用率相关系数 r = 0.453。

被编造出来的文献里的人名，**更不可能对应到真实作者档案**；一旦能对上，就更多落在**已经成名的、高被引的、男性化名字的学者**头上：出现在幻觉引用里的作者，属于「低产出作者」的概率比对照组低 14.1 个百分点（按被引数算是 12.4 个百分点）。换句话说，错误并没有惩罚制造它的人，反而给本来最有优势的人加了虚名，借用了引用本身该有的权威。有些假标题已经出现在 Google Scholar 条目里，并被后续论文引用。

## 这份研究没有说什么

- **「查不到」是推断，不是定罪。** 方法是拿「查不到的标题」相对 LLM 前的基线算超额，分不清「编造」和「打错字」，作者自己也说这个数是保守估计。
- **分不出主观意图。** 分析无法区分是模型编了文献，还是作者抄错了。
- **不要拿四个平台排榜。** 作者明确提醒：四个库的学科结构、筛查力度、引文元数据质量都不同，这些比例不能当作平台排名。
- **「AI 写作特征」是相关关系。** 有 AI 语言特征的稿件幻觉引用率更高，但不代表每篇 AI 参与写作的稿子都粗糙。

另外，研究还各抽了 100 篇 arXiv 预印本做核查：2025 年第三季度，有查不到引用的论文出现实质性技术错误的比率是 57.1%，没有的是 35.6%；这个差距在 2022 年并不存在。

## 30 秒验一条文献

只要是用模型起草带参考文献的东西——论文、综述、基金申请、博客——补救办法廉价又无聊：

1. **强制给 DOI。** 提示词里写「标题、作者、期刊、年份、DOI」，并让模型在不确定时返回 `N/A` 而不是猜。一条看起来合理但没 DOI 的引用，本身就是红旗。
2. **解析 DOI。** `https://doi.org/<doi>` 必须能打开，且 Crossref 记录里的标题和第一作者要对得上。DOI 打开了却指向另一篇论文，是这类研究里最典型的翻车方式。
3. **原样搜标题**，查 Semantic Scholar、OpenAlex 或 Google Scholar——就是研究用的那三个库。本该存在的论文零命中，是第二个红旗。
4. **批量做。** 让便宜模型写查找脚本或做初筛，只人工看没过的那些。Poixe AI 上 2026-12-28 查到 188 个模型 ID，平台 8.0 折、$5 起充；按折后价，小模型 `gpt-6-luna` 是每百万 token **$0.08 / $0.40**（in/out），「给 200 条文献抽出 DOI、作者、年份」这种活几乎是零头。带联网检索的模型能降低编造率，但不会降到零：上面这四个库本来就是有筛查的语料，错还是照样进来了。

## 为什么这跟 API 网关有关

如果你在用 API 网关跑文档流水线，风险敞口和这篇论文一样：模型输出看起来很合理的字符串，下游系统把它当事实。不管调用 Claude、GPT、Gemini 还是 DeepSeek，最便宜的控制手段都在模型外：拿权威库解析标识符、留下失败清单、重跑一遍。Nature 这篇的数据和代码都是公开的（Zenodo 记录 24733015），拿它们的语料校准你自己的检查脚本，比凭感觉调提示词靠谱。

## 参考来源

- [Nature：Large language model use distorts the scientific record with hallucinated citations（2026-12-23 发表）](https://www.nature.com/articles/s41586-026-11457-9) — 摘要、图表、扩展数据
- [UC Berkeley Haas News：Fake citations are spreading through academic research（2026-12-23）](https://newsroom.haas.berkeley.edu/fake-citations-are-spreading-through-academic-research-and-peer-review-misses-nearly-half-of-them/) — 128,193 的统计与各库占比、2–12 个百分点
- [CASRAI：Nature study estimates more than 100,000 hallucinated citations（2026-12-23）](https://casrai.org/news/hallucinated-citations-2025-papers-nature-study-2026) — 同行评审文件里修正后的数字、arXiv 被拒/接收率、46.3% 存活率
- [The Decoder：AI generated more than 100,000 fake citations in scientific papers last year](https://the-decoder.com/ai-generated-more-than-100000-fake-citations-in-scientific-papers-last-year-and-peer-review-missed-nearly-half/) — 报道与「无法区分意图」的说明
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格表](https://backend.poixe.com/api/tool/price_v2) — 188 个 ID、`gpt-6-luna` 官方价 $0.10 / $0.50，2026-12-28 查询；[poixe.com/pricing](https://poixe.com/pricing)

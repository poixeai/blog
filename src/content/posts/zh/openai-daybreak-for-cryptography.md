---
title: "OpenAI 要给密码学家开一道缝：Daybreak for Cryptography 试点只有意向表，时间、资格、模型全没定（2026 年 12 月）"
pubDatetime: 2026-12-22T10:45:00Z
modDatetime: 2026-12-22T10:45:00Z
description: "2026 年 12 月 21 日，OpenAI 网络安全与预备负责人 Fouad Matin 在 X 上宣布 Daybreak for Cryptography 试点，Sam Altman 转发后拿到 4,760 个赞。意向表原文写得很直白：什么时候开、谁有资格、给哪些模型、怎么给，全都还没定。十天前 338 位密码学者联名写信要的正是这个，而同一天 Anthropic 发布的 Opus 5.6 把大部分密码学研究重定向回了 5.5。"
tags: [openai, anthropic, cryptography, ai-safety]
draft: false
ogImage: "../../../assets/images/blog/daybreak-cryptography-cover.png"
---

![A Statement from Cryptography Researchers，2026 年 12 月 11 日](../../../assets/images/blog/daybreak-cryptography-cover.png)

*密码学研究者的联名公开信首页，2026 年 12 月 11 日。截至 12 月 22 日页面列了 338 个签名。截图自 cryptography-letter.ai。*

现在去搜「Daybreak for Cryptography」，能找到的是 X 上两条推和一个 Google 表格。截至 2026 年 12 月 22 日，这个项目就这么多：没有开放日期，没有模型清单，没有申请条件。门还在画图纸，没打开——但这是 OpenAI 第一次公开承认，自己的密码学防护条款正在挡住它本来依赖的那批研究者。

## 谁在什么时候说的

12 月 21 日 20:54 UTC，OpenAI 网络安全与预备（cyber preparedness / safety）负责人 Fouad Matin 发推：

> We trust modern cryptography in large part because independent researchers have spent decades on exploratory research. Safeguards can sometimes get in the way of that work. We're working on a trusted access pilot: Daybreak for Cryptography

推文里的链接指向一个 Google 表格，标题是 **Daybreak for Cryptography (Alpha Interest Form)**。12 月 22 日上午查看时，这条推有 422 个赞、约 28.5 万次浏览。

12 月 22 日 01:02 UTC，Sam Altman 引用转发了这条推：「AI can help make the internet much more secure than it is today, and we want to work with the cryptography community to do that.」同一次查看时，这条转发有 4,760 个赞、33.4 万次浏览、632 条回复。

这个试点在 OpenAI 12 月 21 日的 GPT-6.2 Cyber 发布稿末尾也占了一段：先说模型在「cryptography and cryptanalysis domains」的能力有明显提升，再说新增的防护「can also get in the way of legitimate research, including in areas of mathematics」，因此打算「iteratively extend trusted access through a pilot program, Daybreak for Cryptography」。

## 意向表里实际写了什么

表是公开的，但要先用 Google 账号登录才能填。它自己就把预期压得很低：

- 「We're planning to extend Daybreak to support research in cryptography.」
- 「We haven't yet decided when the program will open, who will be eligible, which models will be available, or how access will work.」
- 「Submitting this form registers your interest and does not guarantee access.」
- 别在表里填私钥、机密数据，或还没公开的漏洞细节。

要填的内容：ChatGPT 邮箱；是否「completed Daybreak verification and set up a hardware security key」；主要身份；想做的研究方向；论文、预印本、代码、审计报告的公开链接。换句话说，这是一份给高门槛身份核验项目用的问卷，不是通行证。

## 走到这一步的五个日期

| 日期（2026 年） | 发生了什么 |
|---|---|
| 12 月 2 日 | NSA 建议机构立即向抗量子密码迁移 |
| 12 月 5 日 | OpenAI 与 Anthropic 联合声明：两家的研究人员在测试未发布模型时，「separately found weaknesses in some of the cryptography that protects the internet」；已上报美国政府，两家都在收紧防护，并把自家系统的抗量子迁移提前到 2027 年上半年 |
| 12 月 8 日 | Anthropic 更新使用政策，禁止用 Claude 开发「novel or improved methods to break widely used cryptography」；已上线 Opus 5.5、Fable 5.2、Mythos 5.2，官方估计在 Opus 上影响不到 0.006% 的会话 |
| 12 月 11 日 | 《A Statement from Cryptography Researchers》发出，截至 22 日有 338 个签名，包括图灵奖得主 Martin Hellman、Dan Boneh、Nadia Heninger、Matthew Green；诉求是两家公司在「窄范围防滥用」前提下向密码学界开放最先进的模型 |
| 12 月 21 日 | OpenAI 发布 GPT-6.2 Cyber，并首次公开点名这个密码学试点；同一天 Anthropic 发布 Opus 5.6 与 Sonnet 5.6，分类器会把「most research on cryptography, number theory, complexity theory, and quantum algorithms」重定向到 5.5 系列 |

联名信的核心论点是「不对称」：攻击者可以去找别的模型来做同样的事，所以只卡住防御者，反而帮了攻击者。十天之后，两家的回答方式刚好相反——OpenAI 选择审人，Anthropic 选择限题。

![Anthropic Opus 5.6 发布页的「Cryptography and advanced mathematics」一节](../../../assets/images/blog/daybreak-cryptography-2.png)

*Anthropic 的 Opus 5.6 发布页：分类器会把「most research on cryptography, number theory, complexity theory, and quantum algorithms」重定向到 Opus 5.5 和 Sonnet 5.5。截图自 anthropic.com，2026-12-22。*

## 同一个问题，两扇不同的门

| | OpenAI | Anthropic |
|---|---|---|
| 谁可以放宽 | 通过审核的个人研究者（计划中） | 内部一个小团队之外，谁都不行；该团队与美国政府密切磋商 |
| 机制 | Daybreak 可信访问试点 + 意向表 | 分类器把请求重定向到 Opus 5.5 / Sonnet 5.5 |
| 12 月 22 日的状态 | 时间、资格、模型、访问方式「not yet decided」 | 12 月 21 日发布即生效 |
| 公开披露 | 表格里没提 | 承诺长期的分阶段披露框架，「additional details soon」 |

两边各自的代价也很清楚：审人对不了规模问题，还会造出一小群掌握着其他人无法复核的结论的研究者；限题能防误用，却会拖慢让现代密码学赢得信任的公开检验——而且拦不住有人换个没那么受限的模型来做。Anthropic 自己也说这一版防护是故意偏严的：「We would rather start too strict, and narrow the safeguards as we reduce false positives over time.」

## 接下来看什么

- **资格。** 表里问的是是否为「an individual security researcher」；独立学者能不能申请、还是只有已经在 Daybreak 组织体系内的人能进，这是最直接的一个悬念。
- **模型清单。** 如果批下来的只是明显落后的旧模型，就没回答联名信要的「state-of-the-art」。
- **披露规则。** 参与者能公开什么、多久之后能公开。
- **Anthropic 的分阶段披露框架。** 两家里面只有它给出了时间轮廓。

## 如果只是调用 API

日常写代码、做分析没有变化：两家都说分类器针对的是密码分析类研究，Anthropic 也说 Opus 5.5 和 Sonnet 5.5 仍在原样提供。API 上的重定向是可选开关——Anthropic 的发布稿说应用里会自动发生，「can be enabled by developers using our API」，走的是 fallback models 这项能力。

Poixe AI 这边，12 月 22 日 `/v1/models` 里两个模型都已列出（当天上午共 188 个模型 id）。换模型只改 `model` 字段：`claude-opus-5-6` 官方价 $4/$20 每百万 token，按 8 折算 $3.20/$16，缓存读 $0.16；`claude-sonnet-5-6` 官方价 $2/$10，折后 $1.60/$8，缓存读 $0.08。

## 参考来源

- [Fouad Matin 的推文，2026-12-21](https://x.com/fouadmatin/status/2135116661737111860)（20:54 UTC 发布；22 日查看 422 赞、约 28.5 万浏览）
- [Sam Altman 的引用转发，2026-12-22](https://x.com/sama/status/2135179055028662577)（01:02 UTC；22 日查看 4,760 赞、33.4 万浏览、632 条回复）
- [Daybreak for Cryptography (Alpha Interest Form)](https://forms.gle/KViPhe8JE5qEN6C17)（2026-12-22 读取）
- [OpenAI — Introducing GPT-6.2 Cyber and cyber-critical models in Daybreak](https://openai.com/index/introducing-gpt-6-2-cyber/)（2026-12-21）
- [OpenAI 与 Anthropic 关于密码学进展的联合声明](https://openai.com/index/joint-statement-recent-advances-cryptography/)（2026-12-05）
- [Anthropic — Updates to our Usage Policy and cyber safeguards for cryptanalysis](https://claude.com/changelog/cyber-safeguards-cryptanalysis)（2026-12-08）
- [A Statement from Cryptography Researchers](https://cryptography-letter.ai/)（2026-12-11；338 个签名为 12-22 页面计数）
- [Anthropic — Introducing Claude Opus 5.6 and Claude Sonnet 5.6](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)（2026-12-21，「Cryptography and advanced mathematics」一节）
- [Anthropic 文档 — fallback models](https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback/reference/fallback-models)
- Poixe 实测（2026-12-22）：`GET https://api.poixe.com/v1/models` 共 188 个 id，含 `claude-opus-5-6`、`claude-sonnet-5-6`；`price_v2` 里 `claude/default/claude-opus-5-6` 与 `claude-sonnet-5-6` 的 level_config 均为 0.8
- 前文：[GPT-6.3 Astra 开始拒答密码分析：CryptoScan 的 13 个主题](https://poixeai.github.io/blog/posts/zh/astra-cryptanalysis-refusal/)（2026-12-20）

---
title: "Anthropic 称挡下本周攻击，Amodei 把安全列为 2027 头号优先：预训练已推到 1 月，对 Claude API 用户意味着什么（2026-12-31）"
pubDatetime: 2026-12-31T06:20:00Z
modDatetime: 2026-12-31T06:20:00Z
description: "12 月 30 日 Dario Amodei 发帖称 Anthropic「已避开本周攻击」，2027 年会把安全放在第一位，哪怕拖慢模型研发。帖子背后的一周：12 月 24–25 日 Google Gemini 4 代码被拷走、早就推迟到 1 月的六周预训练、以及 Claude API 用户这周需要知道的事。"
tags: [anthropic, claude, security, news, ai-industry]
draft: false
ogImage: "../../../assets/images/blog/anthropic-security-first-2027-cover.png"
---

![Dario Amodei《We Must Pace the Frontier, Part 2》（2026 年 11 月）](../../../assets/images/blog/anthropic-security-first-2027-cover.png)

*Amodei 的《We Must Pace the Frontier, Part 2》（2026 年 11 月），正是他在 12 月 30 日帖子里引用的那篇。*

Anthropic 说它挡住了本周的入侵尝试——就在 Google 确认有人拷走两款 Gemini 4 模型代码的几天之后。CEO Dario Amodei 于 12 月 30 日（周三）在 X 上写道，公司「已避开本周攻击」（avoided being compromised by this week's attacks），Anthropic「新的一年将把安全作为头号优先」，1 月还会进一步加码。公司没有向 AFP 提供更多细节，AFP 在 12 月 31 日报道了这条帖子。

## 这一周的时间线

| 日期（2026） | 发生了什么 |
|---|---|
| 12 月 24–25 日 | 攻击者进入 Google 一个存放 Gemini 模型的独立云测试环境 |
| 12 月 29 日 | Google 发公告：Gemini 4 Hydrogen 与 Gemini 4 Carbon 的代码被拷贝；「没有模型篡改、内部人员参与或客户/用户/训练数据被访问的迹象」 |
| 12 月 30 日 | 路透报道 Anthropic 检测并拦下类似尝试，没有迹象表明有东西被偷；Anthropic 未对细节置评 |
| 12 月 30 日 | Amodei 发帖：Anthropic 把安全列为 2027 头号优先，会「大幅加大」安全投入，即使拖慢模型研发 |

![Google 12 月 29 日的公告：Unauthorized exfiltration from a testing environment](../../../assets/images/blog/anthropic-security-first-2027-2.png)

*Google 2026 年 12 月 29 日的公告，2026-12-31 截图。文中点名 Gemini 4 Hydrogen 与 Gemini 4 Carbon，并称攻击者是通过一名员工的凭据进入的。*

Amodei 的帖子对行业激励说得很直白：他仍然认为民主国家要在 AI 发展上保持领先，「但我同意批评者的说法——如果 IP 和模型能被直接偷走，领先就没有意义」。他呼吁各家实验室来一场安全上的「向上竞赛」（Race to the Top），并表示 Anthropic 大体支持把可用 AI 研发算力和安全里程碑挂钩的立法。

## Anthropic 此前已经在做的事

具体数字大多出自 Amodei 11 月 30 日的文章《We Must Pace the Frontier, Part 2》，也就是帖子里点名引用的那篇。文中写道：

- 下一代模型的**预训练至少推迟六周，从 11 月推到 1 月**，用来加强权重安全和对齐质量；如果 1 月前安全目标没达到，还会继续延期。
- 作为实验，公司实行**14 天等待期**：训练出一个前沿模型后，头两周不把它用于「提升未来模型能力」的研究。
- 把数十名来自 RL、预训练、推理的技术人员转到对齐、安全与防护岗位，并「正在再转 100 多人」。
- 建了高度受限的计算集群，最敏感的前沿模型做推理和训练现在必须用它，目的是让权重更难被偷。
- 内部系统里「发现并修掉 18,000 多个安全问题」，还在用 Claude 加速自研软件以替换第三方依赖。
- 曾一度暂停新前沿模型的公开发布，直到滥用分类器达到更高标准。

这篇文章明确说这些都不是因为出了事故，是主动的——发布时间比 Gemini 代码被偷早了整整三周。

## 对 Claude API 用户意味着什么

- **模型节奏只会变慢，不会变快。** 预训练本来就推到了 1 月，别把迁移 deadline 压在没官宣的 Claude 新模型上。
- **本周 API 可用性和价格没变。** Claude Opus 5.6 官方价仍是输入 $4 / 输出 $20 每百万 token，Poixe AI 8.0 折后 $3.20 / $16；Sonnet 5.6 官方 $2 / $10，折后 $1.60 / $8。12 月 31 日 `/v1/models` 的 188 个模型 ID 里，Claude 那条线今天没有变化。
- **你能管的是自己的 Key。** 如果拿订阅 Key 接中转，确认令牌有授权范围、可随时删；Poixe 文档写了令牌的授权额度、过期时间、模型限制、速率限制，以及平台判定密钥泄漏时会返回的 403「Token locked due to a potential leak」。
- **把贴进过聊天或仓库的 Key 换掉。** Google 和 Anthropic 这次都没涉及客户 Key，但在一周「AI 实验室被入侵」的头条之后检查一遍，成本很低。

## 参考来源

- Dario Amodei 的 X 帖子（2026-12-30）：https://x.com/DarioAmodei/status/2138418069097906601
- AFP（经 Yahoo News），[Anthropic CEO says hack prevented, days after Google code stolen](https://news.yahoo.com/anthropic-ceo-says-hack-prevented-004226523.html)（2026-12-31）
- 路透关于 Anthropic 挡下类似尝试的报道（2026-12-30），经 [The Jerusalem Post 转载](https://www.jpost.com/business-and-innovation/article-919888)
- Dario Amodei，[We Must Pace the Frontier, Part 2](https://darioamodei.com/post/we-must-pace-the-frontier-part-2)（2026 年 11 月）
- Google，[Unauthorized exfiltration from a testing environment](https://blog.google/innovation-and-ai/technology/safety-security/unauthorized-exfiltration-testing-environment/)（2026-12-29）
- Claude Platform 文档 [Pricing](https://platform.claude.com/docs/en/about-claude/pricing)；Poixe AI [定价页](https://poixe.com/pricing) 与 [api.poixe.com/v1/models](https://api.poixe.com/v1/models)（2026-12-31 查）
- Poixe AI 文档 [创建令牌](https://docs.poixe.com/en/docs/dashboard/create-tokens) 与 [令牌被锁定](https://docs.poixe.com/en/api-reference/introduction/errors/common/token-locked)

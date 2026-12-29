---
title: "Google 承认圣诞期间 Gemini 4 Hydrogen 与 Carbon 的代码被抄：官方原话、8-K 原文与没说的部分（2026 年 12 月）"
pubDatetime: 2026-12-29T17:25:00Z
modDatetime: 2026-12-29T17:25:00Z
description: "2026 年 12 月 29 日，Google 发了一篇五行短文，Alphabet 同时向 SEC 递交 Form 8-K 的 Item 1.05：12 月 24–25 日，有人利用「涉及员工凭据的漏洞」进入托管 Gemini 模型的独立云测试环境，拷走了 Gemini 4 Hydrogen 与 Gemini 4 Carbon 某版本的代码。两份文件说了什么、没说什么，以及如果你通过 API 调这两个模型意味着什么。"
tags: [gemini, security, google, news]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-code-theft-cover.png"
---

![Google 安全博客《Unauthorized exfiltration from a testing environment》，2026 年 12 月 29 日](../../../assets/images/blog/gemini-4-code-theft-cover.png)

*Google 自己的披露贴，2026 年 12 月 29 日，署名 Heather Adkins（安全工程副总裁）与 Chris Betz（Google Cloud CISO）。来源：blog.google。*

2026 年 12 月 29 日，两份文件同时出现，用两种语气说了同一件事：Google 博客上一篇五行短文，和 Alphabet 向 SEC 递交的 Form 8-K 里 Item 1.05「重大网络安全事件」那一条。12 月 24 日和 25 日，有人进入了 Google 一个用于托管 Gemini 模型的云端测试环境，拷走了其中两个模型某些版本的代码。

被点名的两个模型是 **Gemini 4 Hydrogen** 和 **Gemini 4 Carbon**——不是实验室里的内部版本，按 Google 原话是「widely available（已广泛提供）」、通过 API 按 token 收费的商用模型。

## 8-K 里写了什么

| 项目 | Alphabet 8-K 的 Item 1.05 |
|---|---|
| 时间 | 2026 年 12 月 24 日与 25 日 |
| 地点 | 一个托管 Gemini 模型的独立（standalone）云测试环境 |
| 方式 | 原文：「The attacker exploited a vulnerability involving an employee credential」 |
| 被拷走的东西 | 原文：「copies of code from versions of two widely available AI models — Gemini 4 Hydrogen and Gemini 4 Carbon」 |
| Google 的处置 | 安全团队阻断了攻击者对该测试环境的访问 |
| 攻击者 | 未点名；Google 称正与执法部门合作 |
| 递交日期 | 2026 年 12 月 29 日（由公司秘书 Kent Walker 签署） |

博客短文补了三个「没有」：没有迹象显示模型被篡改、没有内部人员参与、没有对客户/用户/训练数据的未授权访问；也没有迹象显示攻击者访问了 Google 的其他模型，包括未发布的下一代产品；产品与运营照常。

![Alphabet Form 8-K 的 Item 1.05 原文，2026 年 12 月 29 日递交](../../../assets/images/blog/gemini-4-code-theft-2.png)

*8-K 正文的 Item 1.05，截于 2026-12-30。来源：sec.gov（Alphabet Inc.，备案号 0001652044-26-000091）。*

## 两份文件都没说的

披露很短，缺口一眼能列完：

- **抄走多少、抄的是哪部分。** 没有数量，没有组件清单，也没说拿到的是源码、部署代码、配置，还是训练好的权重。博客和 8-K 里都没出现「weights」这个词。
- **凭据是怎么漏的。** 「涉及员工凭据的漏洞」就是全部描述；是令牌被偷、接口没打补丁，还是测试账号没隔离，一概没讲。
- **是谁干的。** 没有归因，也没给执法调查的时间表。
- **影响范围。** 路透社 12 月 29 日报道时也写了一句：Google 没有说明这次窃取的范围。

唯一透露规模的是博客那句话：这次入侵发生在「a number of attempts（一连串尝试）」之中，攻击目标是 Google 以及其他 AI 公司的模型代码——访问、蒸馏、或者用别的办法反推出来。

## 两个涉事模型的来历

Carbon 于 2026 年 10 月 28 日发布，最初只面向网络安全防御方向的用户，11 月 10 日向消费者开放；Hydrogen 在 11 月 12 日上线，如今在 Google 的产品序列里已被 Helium 顶到后面。两个都在付费 API 上卖：Google 价目表里 Carbon 是每百万 token 输入 4 美元、输出 20 美元；Hydrogen 是 1.50 / 7.50 美元。

这也是为什么这件事是商业新闻而不只是内部 IT 事件：被拷走代码的型号，正是外面开发者按 token 付费在调的型号。

## Google 怎么描述更大的背景

博客最后两段在安全披露里不太常见。Google 说它用「automated detection（自动检测）、anti-distillation sampling（反蒸馏采样）、rapid account enforcement（快速账号处置）」，再叠上 Google 安全 AI 框架（SAIF）的分层控制，然后呼吁全行业「collective defense（集体防御）」——共享威胁情报、与伙伴协作、「把门槛抬高」。

这段话的落点其实是「蒸馏」（distill）：把别家的模型当老师，批量生成提示与回答来训自己的模型。所以一篇讲入侵的安全贴，最后落到账号封禁策略上。

## 如果你通过 API 调这两个模型，意味着什么

入侵发生在测试环境，不是应答 API 请求的服务链路；Google 也没有要求任何人轮换密钥、改密码或者停调 API。如果你通过 Poixe AI 这样的中转调用 Gemini 4 Carbon 或 Hydrogen，这次披露不改变你的任何操作：

- Poixe AI 的模型列表（2026-12-30 查为 188 个 ID）里仍有 `gemini-4-carbon`、`gemini-4-hydrogen`、`gemini-helium`；没有 `gemini-4-pro`。
- 计价是官方价 × 0.8：Carbon 每百万 token 输入 3.20 / 缓存输入 0.16 / 输出 16 美元，Hydrogen 是 1.20 / 0.06 / 6 美元。
- 中转那边的风险是另一码事——如果你担心的是密钥泄露而不是模型代码泄露，你会看到的是一个普普通通的 403，解决办法是轮换，细节见「[Gemini API Key 泄露怎么办](https://poixeai.github.io/blog/posts/zh/gemini-api-key-leaked/)」。

真正会改变判断的，是后续披露里出现权重，或者出现与生产服务链路相连系统的信息泄露。那种情况下 Alphabet 会补交一份修订版 8-K（8-K/A）。

## 接下来值得盯的三件事

1. **后续备案。** 如果 Google 之后量化了范围，SEC 这条路径就是 8-K 修订件。12 月 29 日这份文件里没说「范围尚未确定」。
2. **其他实验室会不会披露类似尝试。** Google 明确把「其他 AI 公司」写进了那段话，所以这个线索的下一条新闻，很可能来自另一家厂商的同类披露。
3. **反蒸馏会不会写进产品条款。** 「anti-distillation sampling」是 Google 之前提过的技术手段；一份入侵披露还在重复这个词，说明 2027 年的 API 条款与滥用规则大概会怎么写。

## 参考来源

- Google，《Unauthorized exfiltration from a testing environment》，2026-12-29：https://blog.google/innovation-and-ai/technology/safety-security/unauthorized-exfiltration-testing-environment/
- Alphabet Inc.，Form 8-K Item 1.05，2026-12-29 递交：https://www.sec.gov/Archives/edgar/data/1652044/000165204426000091/goog-20261224.htm
- Reuters（经 CNA 转载），《Google says attacker stole code of two Gemini AI models in data breach》，2026-12-29：https://www.channelnewsasia.com/business/google-says-attacker-stole-code-two-gemini-ai-models-in-data-breach-6741601
- 9to5Google，Gemini 4 Carbon 发布（2026-10-28）：https://9to5google.com/2026/10/28/gemini-4-carbon-announcement/
- 9to5Google，Gemini 4 Carbon 面向消费者开放（2026-11-10）：https://9to5google.com/2026/11/10/gemini-app-4-carbon/
- 9to5Google，Gemini 4 Hydrogen 上线（2026-11-12）：https://9to5google.com/2026/11/12/gemini-4-hydrogen-launch/
- Google，Gemini API 定价：https://ai.google.dev/gemini-api/docs/pricing
- Poixe AI 模型列表与价格（`GET https://api.poixe.com/v1/models`、`backend.poixe.com/api/tool/price_v2`，2026-12-30 核）：https://api.poixe.com/v1/models 与 https://poixe.com/pricing

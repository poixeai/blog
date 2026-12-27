---
title: "BBVA 2027 年 2 月 24 日起禁止把网银密码交给 AI 代理：HSBC 直接说不行，美国银行让客户自己担责"
pubDatetime: 2026-12-27T10:15:00Z
modDatetime: 2026-12-27T10:15:00Z
description: "BBVA 修改客户合同：网银密码属于「个人专用、不可转让」，AI 代理和机器人也一样，2027 年 2 月 24 日生效；HSBC 12 月 16 日直接禁止第三方代理访问账户，富国、摩根大通把责任写给客户。"
tags: [ai-agents, api-keys, security, policy]
draft: false
ogImage: "../../../assets/images/blog/bbva-ai-agent-bank-password-cover.jpg"
---

![The Next Web：BBVA 将禁止客户把网银密码交给 AI 代理](../../../assets/images/blog/bbva-ai-agent-bank-password-cover.jpg)

*The Next Web 12 月 25 日报道。图片：The Next Web / Jakub Żerdzicki on Unsplash。*

如果你让 AI 代理替你登录过银行，现在银行开始写规则了——出了事谁负责，写进合同。BBVA 正在修改客户合同，明确网银密码是「个人专用、不可转让」，这里的「他人」包括 AI 代理和机器人。新条款 2027 年 2 月 24 日生效。

银行已经开始给客户发通知。西班牙 Europa Press（经 Forbes España）先拿到了这份通知，The Next Web 12 月 25 日做了报道。

## BBVA 的条款到底写了什么

- 密码「个人专用、不可转让」（personal and non-transferable），交给 AI 代理也算转让。
- 通知写明 BBVA「不对第三方 AI 代理的决定、行为和错误负责」。
- 银行说它无法控制或监督这类工具，并提醒它们会犯错、会误读指令。
- 客户仍然把登录信息交出去，那么后续产生的交易由客户自己承担。
- 收到通知起有两个月时间可以取消合同；不回复视为接受。
- 西班牙法律一般把丢失或被盗支付工具的客户损失上限压到 50 欧元，欺诈或重大过失除外（这两种要银行举证）。但密码是「你自己交给代理的」算不算，法官还没判过。

BBVA 并不禁止 AI。它做的是把风险推给共享登录信息的那个人。同时银行自己在试这套技术：7 月 BBVA 宣布完成了第一笔由 AI 代理发起、通过 Visa 完成的支付。

## HSBC：第三方代理就是不开放

HSBC 走得更远。12 月 16 日它发了一份公开声明，标题就叫《保护你的网银安全——不要把登录信息交给第三方代理》：

> 「HSBC 不允许第三方 AI 代理访问客户账户，也不允许它们在我们的数字银行平台内进行交易。」

声明列出了要保护的操作范围：支付、存款、托管与合同执行、无限制转账、安全设置修改、个人信息和授权权限。HSBC 说，只有在「相关风险能被安全管理」之后，才可能重新考虑这个立场。它还提醒客户不要把一次性密码（OTP）或 Secure Key 生成的代码交给第三方——「包括第三方 AI 代理」。

![HSBC 2026 年 12 月 16 日声明：不要把登录信息交给第三方代理](../../../assets/images/blog/bbva-ai-agent-bank-password-2.jpg)

*HSBC 2026 年 12 月 16 日声明。图片：hsbc.com 页面截图。*

## 美国银行：责任已经写给客户了

HSBC 是自己发公告，美国几家银行更早就动手了。路透 12 月 7 日报道，富国银行（Wells Fargo）和摩根大通（JPMorgan Chase）已经在合同里加入条款，客户授权代理造成的损失由客户自己负责；花旗（Citi）的更新则是告知风险、强调客户责任。加州金融保护与创新部正在审查，美国最大的几家银行是不是把本该银行或 AI 厂商承担的责任不公平地推给了客户。该部门负责人 Rohit Chopra 对路透说：「其他州也会跟进看这件事。」

## 那代理到底该怎么连账户？

银行自己给出的答案是：根本不该用你的密码。据美联社报道，Google 和 Anthropic 是通过金融科技公司 Plaid 以只读方式读取银行数据的；Anthropic 的 Personal Finance 测试版能让 Claude 看到美国账户，但不能动钱。The Next Web 报道过的英国试点里，Papa John's 的 AI 代理通过 TrueLayer 在客户设定的限额内完成银行支付，全程看不到登录信息。

安全研究员 Alex Stamos 11 月的说法更直接：把金融账号登录信息交给 AI 代理是「完全疯了（totally insane）」。

## 放到 API 上，结论一模一样

同样的逻辑不只适用于银行。代理手里应该拿的是「可限定范围、可吊销、可审计」的凭证——这正是 API Key，而密码不是。

- **一个项目一把 Key。** 泄露就吊销那一把，不影响别的；密码泄露等于整个账户被打开。
- **别把用户密码写进代理的 prompt 或记忆里。** 银行现在写进合同要禁的，正是这件事。
- **花销要能算，不要靠盯面板。** Poixe 的账单接口以「美分」为单位返回用量（`/dashboard/billing/usage`），你可以在代码里自己设提醒或硬停。能被计量的 Key，才是能被限额的 Key。
- **出事后就换。** Key 一旦被贴到外面就当它烧了：吊销、重发，并查清它原本能访问什么。

在 Poixe 上接东西时，Key 只放在你的服务器或本机环境变量里，不要放进模型能读回的文件：OpenAI 兼容 base 是 `https://api.poixe.com/v1`，Anthropic Messages 协议用 `https://api.poixe.com`（不带 `/v1`），今天 `/v1/models` 返回 188 个模型 ID。这些都不是银行密码，而这恰恰是重点。

相关阅读：[Claude 的 Saved Logins 测试版](/blog/posts/zh/claude-saved-logins/)面对的是同一个问题；Key 真的泄露了，看[前十分钟该做什么](/blog/posts/zh/claude-code-api-key-leaked-what-to-do/)。

## 参考来源

- The Next Web，《BBVA will bar customers from giving AI agents their bank passwords》，2026-12-25 — https://thenextweb.com/news/bbva-ai-agents-bank-passwords-contract-clause
- Forbes España / Europa Press 关于 BBVA 合同通知 — https://forbes.es/ultima-hora/1093960/bbva-incluye-una-clausula-en-sus-contratos-para-blindarse-frente-al-mal-uso-de-agentes-de-ia-por-sus-clientes/
- HSBC，《Keep your online banking safe – do not share login details with third-party agents》，2026-12-16 — https://www.hsbc.com/news-and-views/news/media-releases/2026/keep-your-online-banking-safe-do-not-share-login-details-with-third-party-agents
- 路透（Kitco 转载）关于美国银行条款与加州 DFPI 审查，2026-12-07 — https://www.kitco.com/news/off-the-wire/2026-12-07/us-banks-face-pushback-efforts-shift-liability-ai-agents-consumers
- 美联社（PBS NewsHour）关于 Plaid 只读授权与 Anthropic Personal Finance — https://www.pbs.org/newshour/economy/ai-can-help-manage-your-finances-banks-have-concerns
- Poixe API 与模型列表，查询于 2026-12-27 — https://api.poixe.com/v1/models · https://poixe.com/pricing

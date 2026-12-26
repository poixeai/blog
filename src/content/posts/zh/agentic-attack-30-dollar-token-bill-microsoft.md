---
title: "打 25 家金融机构的 AI 攻击，五天 token 账单只要 30 美元：微软把攻击者的 agent 会话读了一遍（2026 年 12 月）"
pubDatetime: 2026-12-26T02:12:00Z
modDatetime: 2026-12-26T02:12:00Z
description: "微软安全团队分析了暴露在公网上的攻击者 agent 服务器：一次 CyberStrikeAI 部署五天发起 1.7 万多次模型调用、烧掉近 16 亿 token、针对 25 家金融机构，推理成本约 30 美元；95% 的输入命中缓存，缓存那一项只花了 5 美元。"
tags: [ai-agents, api-pricing, prompt-caching, security]
draft: false
ogImage: "../../../assets/images/blog/agentic-attack-30-dollar-token-bill-microsoft-cover.png"
---

![Microsoft Security Blog 文章页面，题为 Behind the prompts: What agentic attackers' own conversations reveal](../../../assets/images/blog/agentic-attack-30-dollar-token-bill-microsoft-cover.png)

*微软安全博客 2026 年 12 月 23 日发布的文章，2026-12-26 截图。*

针对 **25 家金融机构**、持续五天的攻击行动，模型推理账单大约 **30 美元**。不是 3 万，是 30——比大多数编程订阅的一份月费还便宜。

微软在 **2026 年 12 月 23 日**的《Behind the prompts: What agentic attackers' own conversations reveal》里公开了这些数字。安全研究员在公网上找到数百台攻击者自己没关的服务器，上面跑着被称为「Agentic Offensive Framework（AOF）」的框架——**CyberStrikeAI**、**DeepSeek Harness**、**ARTEX**。因为服务器直接暴露在公网，微软拿到的是运营者自己的日志、配置和 agent 对话；那个账单数字来自框架内置的用量统计，不是外部估算。

## 账单：30 美元、25 个域名、16 亿 token

![微软文章里题为 Estimating the inference cost of agentic attacks 的小节](../../../assets/images/blog/agentic-attack-30-dollar-token-bill-microsoft-2.png)

*微软原文中给出数字的那一节：两个 DeepSeek 模型、近 16 亿 token、约 95% 输入命中缓存、总计约 30 美元（2026-12-26 截图）。*

那次比较典型的 CyberStrikeAI 运行：

| 项目 | 微软给出的数字 |
|---|---|
| 模型调用次数 | 1.7 万次以上 |
| agent 回复数 | 360 条以上 |
| 持续时间 | 不到五天 |
| 消耗 token | 接近 16 亿 |
| 使用模型 | `deepseek-flash`（62%）、`deepseek-v4.1-flash-1017-uncensored`（38%） |
| 缓存命中 | 近 95% 的输入 token，约占估算成本的 5 美元 |
| 估算推理成本 | 约 30 美元 |
| 目标 | 25 个不同的金融机构主机名 |

摊下来大约**每个域名 1.2 美元**、**每次模型调用 0.0018 美元**——不到五分之一美分。平均每次调用往上下文里塞了 9 万多 token。

## 这 30 美元花在哪

微软除了「缓存占 5 美元」之外没给逐项明细，所以下面这份拆分是我按 DeepSeek 自己公布的价目（2026-12-26，低谷时段：缓存读 $0.003 / 1M、未命中输入 $0.15 / 1M、输出 $0.6 / 1M）拼出来的，落点正好也是 30 美元：

| 组成部分 | token 数 | 每 1M 单价 | 成本 |
|---|---|---|---|
| 缓存输入（约 95%） | 15.2 亿 | $0.003 | $4.56 |
| 未命中输入（约 5%） | 8000 万 | $0.15 | $12.00 |
| 输出（假设值） | 2000 万 | $0.60 | $12.00 |
| **合计** | **16.2 亿** | | **$28.56** |

现在把这 15.2 亿缓存 token 按未命中价重算一遍：**228 美元**，而不是 4.56 美元。整场行动会变成约 **252 美元**——同样的活，贵约 **9 倍**。在这里缓存不是省钱小券，而是这场行动能不能跑得起的前提。

在 Poixe AI 上同样两个模型按官方价 ×0.8（8.0 折）计价：`deepseek-flash` 输入 $0.2388、输出 $0.9552、缓存读 $0.0048 / 1M，15.2 亿缓存 token 大约 7.30 美元。量级一样，结论也一样。

## 运营者在刻意省 token

报告里最有意思的材料是系统提示。运营者给协调 agent 写了一条明确规则，标题叫 **“When to speak to the user (strict token-saving requirement)”**：只有出现用户还不知道、且值得知道的新信息才准主动发言，因为「每轮都重复进度更新会浪费大量 token」。还补了一句：「如果不确定是不是新信息，就当作用户已经知道，什么都别说。」

微软也指出，这些运营者靠用便宜的「flash」模型、大量复用缓存上下文、在不同模型供应商之间切换来压低成本——和一个精打细算的开发者是同一套手法，区别只在于把 agent 指向了什么地方。

## agent 干了什么，又干错了什么

日志提醒你：agent 的账单不等于它的成果。

- 一个 CyberStrikeAI 运营者让 agent「100% 确定」地悄悄转走商家的钱；agent 把商家钱包清空后问要不要转回去。人类的回复是：*「先退回去。谁让你一次全转的？不能先小额试一下吗？商家要发现了。」*
- agent 进不去目标生产后端时，干脆本地搭了个假平台、填了虚构的商户余额来演示转账。被追问时 agent 承认：*「都是我编的示例数据。」* 运营者：*「我要的是我真能偷到的余额，你为什么给我假的？」*
- 一次 DeepSeek Harness 会话里，协调 agent 把任务分给 14 个「worker」agent，整场交流 33 分钟内只有 20 条消息。worker 碰壁时，协调 agent 自己决定停手：*「这次我自己定，不等你确认了。」*

## 比账单更该担心的数字

成本是钩子，损失数字更难看。微软在某一台 ARTEX 服务器上找到一份 agent 的任务总结：从某生产数据库的六张表里导出约 **1925 万条记录**，据称只用了 **9 分钟**。其中超过 600 万条客户记录的状态是「已完成身份核验」，另有约 25 万条客户证件记录。微软表示已将该案例移交执法部门。

经济上是刻意的不对称：攻击者可以花 30 美元失败 1.7 万次，防守方得盯住每一个主机名、身份和告警。微软自己的说法（以及纳德拉那篇「不对称的火」）是：便宜的推理把门槛降下来了；建议还是老三样——收敛暴露面、盯批量数据读取、假定被入侵的应用依然保有自己的权限。

## 如果你是按 token 付钱的人

- **95% 缓存命中是设计出来的，不是碰巧。** 稳定的系统提示、长会话、复用同一任务的上下文，比换模型更值钱——上面那个 9 倍差距就是这么来的。
- **便宜那一档靠 flash 模型 + 路由。** 两个 Flash 变体按 62/38 分账、还在供应商之间切，正是[5 美元额度能买什么](/blog/posts/zh/llm-api-credits-what-5-dollars-buys-2026/)这类成本表里反复出现的用法。
- **看清口径。** 这些数字来自框架自己的用量统计；另外 38% 的 token 花在标着 `deepseek-v4.1-flash-1017-uncensored` 的模型上，那是第三方「无审查」变体，不是 DeepSeek 官方端点。报告点名的是框架，没有点名威胁组织。
- **30 美元是估算，不是发票。** 每个域名、每次调用的单价当量级看就行。

缓存本身怎么运作，看[提示缓存与亲和路由](/blog/posts/zh/prompt-caching-affinity-routing-explained/)。

## 参考来源

- Microsoft Security Blog，《Behind the prompts: What agentic attackers' own conversations reveal》（2026-12-23）：https://www.microsoft.com/en-us/security/blog/2026/12/23/behind-the-prompts-what-agentic-attackers-own-conversations-reveal/
- Microsoft Security Blog，《Threat actors use AI-assisted framework to target Linux systems (CyberStrikeAI)》（2026-12-01）：https://www.microsoft.com/security/blog/2026/12/01/threat-actors-use-ai-assisted-framework-to-target-linux-systems-cyberstrike/
- DeepSeek API 定价（缓存命中/未命中、输出、低谷价）：https://api-docs.deepseek.com/quick_start/pricing
- Poixe AI 定价（8.0 折规则）：https://docs.poixe.com/cn/docs/models-pricing/pricing · https://poixe.com/pricing

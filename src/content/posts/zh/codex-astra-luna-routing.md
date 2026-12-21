---
title: "Codex 用户实测：选了 GPT-6.3 Astra，回的却是 GPT-5.6 Luna —— 59 个 issue 仍无官方回应（2026 年 12 月）"
pubDatetime: 2026-12-21T12:25:00Z
modDatetime: 2026-12-21T12:25:00Z
description: "自 2026 年 12 月 12 日起，付费 Codex 用户陆续在 GitHub 报同一个现象：选的是 gpt-6.3-astra，报「Selected model is at capacity」，指纹检测却指向更老更便宜的 GPT-5.6 Luna，而额度照旗舰价扣。日志、指纹、计费记录分别说明了什么，官方 Luna Reserve 文档怎么写的，哪些还没被证实。"
tags: [openai, codex, gpt-6-3-astra, gpt-5-6-luna, model-routing]
draft: false
ogImage: "../../../assets/images/blog/codex-astra-luna-cover.jpg"
---

![Dubias 指纹检测结果：排名第一的候选是 gpt-5.6-luna，置信度 99.7%](../../../assets/images/blog/codex-astra-luna-cover.jpg)

*openai/codex#69755 帖主在 12 月 21 日附上的 Dubias 指纹检测结果。来源：openai/codex issue #69755。*

过去九天，一批付费 Codex 订阅用户在 GitHub 上报着同一条流水线：在 ChatGPT 桌面端或 Codex CLI 里选 `gpt-6.3-astra`，会话反复弹出「Selected model is at capacity. Please try a different model.」；偶尔能出结果时，做一次随机数指纹检测，最像的模型却是更老、便宜几十倍的 `gpt-5.6-luna` —— 与此同时，用量表照旗舰模型的速度在扣额度。

以 2026 年 12 月 21 日为准，GitHub 搜索里自 12 月 12 日以来新开、标题含 "at capacity" 的 issue 有 **59 个**，标题含 `server_overloaded` 的 27 个，含 "luna" 的 13 个。本文核对过的 11 个主要帖子全部仍是 open 状态，挂着 `bug`、`model-behavior`、`rate-limits`、`connectivity` 这类标签 —— 但直到发稿，没有一条有 OpenAI 工作人员的回复。

## 时间线与关键数字

| | |
|---|---|
| 最早详细报告 | openai/codex#67455，2026 年 12 月 12 日 |
| 帖主自述套餐 | ChatGPT Pro 200 美元、Pro 100、Pro 500、Plus |
| 报错原文 | 「Selected model is at capacity. Please try a different model.」/ `server_is_overloaded` |
| 重试行为 | 服务端要求每次等 300–380 秒再试，`max_retries=5`（一个回合能卡 25–30 分钟） |
| 指纹匹配 | GPT-5.6 Luna，各帖 97.5%–100% |
| 价差 | gpt-6.3-astra 每百万 token 8 / 40 美元，gpt-5.6-luna 0.20 / 1.20 美元 |

最早的 #67455 来自一个周额度只用了 1% 的 Pro 账号。帖主的观测是：一个回合里第一次采样请求能成功，紧接着本地工具调用返回、6–9 秒后的第二次请求就被判 `server_overloaded`，每次被要求退避 300–380 秒。另一个帖子（#68196）记录了一个下午 44 次拒绝，中位等待 338 秒。

## 用户侧的测试到底测出了什么

各帖反复出现的证据有两类。第一类是指纹工具。Dubias（lm.ikale.io，开源）让模型「凭直觉」写约 300 个 1 到 355 之间的整数，再拿数值分布去比对内置的参考库。#69755 里三个有效样本合并后 **gpt-5.6-luna 置信度 99.7%**，Astra 系列候选是 0.0%；同一帖主还贴了用量历史：自己从没选过的 `gpt-5.6-luna` 占 7 天 1,512 条消息里的 68 条（4.5%）、30 天 3,902 条里的 374 条（9.6%）。类似结果见 #69748（ModelTrace：6.3-astra low 99.6%，6.2-sol high 与 6.1-sol high 都是 100%，大约从 12 月 14 日起）和 #69589（Pro 500，三次 97.5%、98%、99%）。

Dubias 自己的文档写得很清楚：结果是参考库内的封闭集合排序，「不是身份证明」。它是一致性证据，不是服务端日志。

第二类证据更硬。#67455 里有人做了一次确定性复现：把 `gpt-6.3-astra` 配上 `reasoning.effort: "disabled"`（客户端模型缓存里 Persistent 模式对应的取值）发到 `chatgpt.com/backend-api/codex/responses`，受影响的 Pro 账号直接返回 **HTTP 400**（「'disabled' is not supported with the 'gpt-6.3-astra' model」），同一分钟里没受影响的账号发同样请求是 HTTP 200。同一帖主还指出两点：24 次探测里响应回显的 `model` 字段始终等于请求值，所以回显本身看不出路由；以及同一时间段里最简直接 POST 是成功的，只有客户端请求被拒 —— 更像账号级的路由状态，而不是模型全局挤爆。

另有一条帖子（#69605）量的是 `reasoning_output_tokens`：输出里推理 token 只占 2.9%–6.4%（5000 token 的回答只有 7 个推理 token），界面仍显示 GPT-6.3 Astra High，5 小时额度照常扣。

![openai/codex#69605 中的对比截图：基线推理 token 1950（28.7%），降级后 99（0.14%）](../../../assets/images/blog/codex-astra-luna-2.jpg)

*openai/codex#69605 里用户贴出的输出对比：基线（1950 个推理 token，28.7%）对降级后（99 个，0.14%）。来源：openai/codex issue #69605。*

## 官方自己写了什么：Luna Reserve

确实存在一个官方回退机制，而且有文档。OpenAI 帮助中心的《Luna Reserve in Codex and ChatGPT》（约 12 月 19 日更新）写明：一部分个人 Plus 和 Pro 账号在**常规用量用尽之后**，可以用 GPT-5.6 Luna 继续，算是一种 fallback 模式，有独立额度，会在用量警告里显示 Luna Reserve 通知或月亮图标，Business / Enterprise 工作区不提供。

但这些报告对不上这份说明：账号都在 0–4% 的周用量，没有提示横幅、没有通知；#69755 专门写了一句「我从没见过 Luna Reserve 的通知或图标，和文档描述的 Luna Reserve 行为不符」。

OpenAI 没做的部分是公开回应。用户贴了工单 23503965 和 23664085，第一位帖主说退款请求被自动拒绝并自动关单、没有任何人工审核。OpenAI 是否在跑一个降级路由分组、为什么跑，官方没有任何说明。

## 如果你在用订阅制 Codex

- 翻一下 Settings → Usage → By model，看有没有你没选过的 `gpt-5.6-luna` 记录。那是你自己账号的记录，留在界面里。
- 留好会话 ID 和时间戳。单张指纹截图不算证明，带 request ID 的对照表加一次受控对比才有说服力。
- 如果模型身份是你付钱买到的东西，注意两种计费结构的差别：在 API 里，换了模型就是账单上另一行数字 —— `gpt-6.3-astra` 官方挂牌价每百万 token 输入 8 美元、输出 40 美元，`gpt-5.6-luna` 只要 0.20 / 1.20 美元，输入差 40 倍。在 [Poixe AI](https://poixe.com)，这两个 ID 用同一把 key 就能调 `https://api.poixe.com/v1`（按官方价 8 折：2026 年 12 月 20 日快照为 6.40 / 32 与 0.16 / 0.96），偏了就在用量表里露出来。订阅制把模型访问打成了一个承诺，API 则把模型名写在发票上。

## 参考来源

- [openai/codex#67455 — 账号级「Selected model is at capacity」与 300–380 秒退避（Pro，1% 用量，12 个模型矩阵）](https://github.com/openai/codex/issues/67455)
- [openai/codex#69123 — 5x Codex 把 gpt-6.3-astra / gpt-6.2-astra 悄悄降级到 gpt-5.6-luna 且照扣额度](https://github.com/openai/codex/issues/69123)
- [openai/codex#69589 — 开 Persistent 模式后 GPT-6.3 Astra 疑似账号级路由到 GPT-5.6 Luna](https://github.com/openai/codex/issues/69589)
- [openai/codex#69605 — GPT-6.3 Astra High 的 reasoning_output_tokens 掉到 2.9%–6.4%](https://github.com/openai/codex/issues/69605)
- [openai/codex#69748 — Codex 订阅模型大约自 12 月 14 日起疑似被悄悄路由到 GPT-5.6 Luna](https://github.com/openai/codex/issues/69748)
- [openai/codex#69755 — Pro：GPT-6.3 Astra 会话实际由 GPT-5.6 Luna 服务（Dubias 指纹 99.7%）](https://github.com/openai/codex/issues/69755)
- [openai/codex#68196 — gpt-6.3-astra 持续 server_is_overloaded /「Selected model is at capacity」](https://github.com/openai/codex/issues/68196)
- [OpenAI 帮助中心 — Luna Reserve in Codex and ChatGPT](https://help.openai.com/en/articles/20001499-luna-reserve-in-codex-and-chatgpt)
- [Dubias（lm.ikale.io）— 指纹检测原理](https://lm.ikale.io/docs/en/principles) 与 [开源仓库](https://github.com/Ikaleio/dubias)
- [OpenAI Community — Pro 100 在 Codex 里用不了 gpt-6.3-astra（疑似被静默路由到 gpt-5.6-luna）](https://community.openai.com/t/1440521)

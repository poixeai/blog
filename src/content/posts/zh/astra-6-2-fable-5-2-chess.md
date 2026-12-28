---
title: "人类 2100 分棋手连下十盘：GPT-6.2 Astra 3-2、Claude Fable 5.2 5-0，Fable 每局都走出非法着法"
pubDatetime: 2026-12-28T16:15:00Z
modDatetime: 2026-12-28T16:15:00Z
description: "一位自称 2100 FIDE 的工程师手写 UCI 桥接程序，2026 年 11 月 18 日到 12 月 5 日跟 GPT-6.2 Astra（xhigh）和 Claude Fable 5.2（high）各下五盘 2 小时慢棋。对 Astra 3-2、对 Fable 5-0；Fable 五盘全部出现过非法着法或不按 UCI 格式输出。PGN、AI 自己复盘的原话和 litellm 的坑都在文里。"
tags: [llm-benchmark, chess, gpt-6-2-astra, claude-fable-5-2, model-test]
draft: false
ogImage: "../../../assets/images/blog/astra-6-2-fable-5-2-chess-cover.jpg"
---

![巴黎卢森堡公园里下棋的两个人](../../../assets/images/blog/astra-6-2-fable-5-2-chess-cover.jpg)

*人类这一侧。图片：Jorge Royan，巴黎卢森堡公园，CC BY-SA 3.0，来自 Wikimedia Commons。*

一位自称「手很生，FIDE 古典 ~2100、快棋 ~2300」的软件工程师想搞清楚 LLM 到底算不算智能。他选了国际象棋，因为规则简单、可验证；桥接程序自己手写（Python 写的 UCI「引擎」喂给棋谱 GUI，模型调用用 litellm），然后在 **2026 年 11 月 18 日到 12 月 5 日** 之间下了十盘慢棋：五盘对 **GPT-6.2 Astra**（`xhigh` 推理档），五盘对 **Claude Fable 5.2**（`high`）。

结果：对 Astra 3-2 赢，对 Fable 5-0 全胜。十盘棋和作者自己的注解都公开在一个 lichess study 里，成绩可以逐盘核对，不是发布会 PPT 上的截图。

![作者写给这盘比赛的「人物表」Dramatis Personae](../../../assets/images/blog/astra-6-2-fable-5-2-chess-2.png)

*作者自己列的参赛名单。截图自 alexandershov.github.io，2026-12-28。*

## 十盘棋的结果

| 编号 | 日期 | 白方 | 黑方 | 结果 | 怎么结束的 | 开局 |
| --- | --- | --- | --- | --- | --- | --- |
| A1 | 2026-11-18 | Astra 6.2 xhigh | 作者 | 1–0 | 认输（PGN 无 Termination） | 西班牙开局 反马歇尔 |
| A2 | 2026-11-18 | 作者 | Astra 6.2 xhigh | 1–0 | 将杀 | 伊文斯弃兵 |
| A3 | 2026-11-28 | Astra 6.2 xhigh | 作者 | 1–0 | 将杀 | 西班牙开局 反马歇尔 |
| A4 | 2026-11-28 | 作者 | Astra 6.2 xhigh | 1–0 | 将杀 | 伊文斯弃兵 |
| A5 | 2026-12-05 | Astra 6.2 xhigh | 作者 | 0–1 | 非法着法 | 西班牙开局 反马歇尔 |
| F1 | 2026-11-20 | Fable 5.2 high | 作者 | 0–1 | 非法着法 | 马歇尔攻势 |
| F2 | 2026-11-20 | 作者 | Fable 5.2 high | 1–0 | 非法着法 | 伊文斯弃兵 |
| F3 | 2026-11-21 | Fable 5.2 high | 作者 | 0–1 | 将杀 | 马歇尔攻势 |
| F4 | 2026-11-21 | 作者 | Fable 5.2 high | 1–0 | 将杀 | 双马防御 波莱里奥 |
| F5 | 2026-11-23 | Fable 5.2 high | 作者 | 0–1 | 将杀 | 西西里 坎变例 |

数据来自 lichess study 的 PGN（`lichess.org/api/study/b8kefT7u.pgn`，2026-12-28 读取）。时间限制 `40/7200+1`，等于基本没有时钟压力。提示词明确要求：只返回 UCI 格式的着法（例如 `e2e4`），因为输出要直接喂给 UCI 棋谱界面。

## Astra：五盘只非法一次，但会真的走漏

作者给 Astra 估的等级分大约 **1900 FIDE 古典**——开局 20 步理论很硬（「两个模型在开局阶段都下得非常好」），之后起伏很大。第 3 盘他说自己第 18 步走错之后就「完全没机会」，Astra 干净地赢下来。第 4 盘反过来：Astra 先走漏将杀、作者没看出来；Astra 又把同样的将杀漏了一次，这次被吃掉了。五盘里唯一一次违反规则是第 5 盘的 `69.Kf4`——一个已经必败局面里的非法王步。

他最有意思的评价是那个反差：Astra 下棋比写代码强。「我到现在还没见过一个无人监督的 Astra 做的软件项目能让我说『哇』」，他写道，「但它确实下出了一盘近乎完美的棋。」他还检查了对话记录，没发现工具调用，认为 Astra 没有作弊。

## Fable：每一局都有非法着法或非 UCI 输出

Fable 5.2 被估成 **1000 FIDE 以下**。不是因为它不懂开局——它复现了马歇尔攻势 20 步理论——而是因为它每一盘都以违规或崩盘收场：

- **第一步就开始解释。** 要它只回 UCI，它回了 `e2e4` 再加一段话：「这是初始局面，不存在唯一可证明的最佳着法……」直接把 GUI 弄崩，只好把提示词收紧。
- **格子写错。** 第 1 盘走 `g1` 而不是 `f2g1`；第 2 盘 `Re8+` 之后回 `e8d7`，可它的王在 c8。
- **边想边说。** 第 3 盘：`f4e3 Wait, that is not a legal move for White — correcting: e3f4`。
- **幽灵棋子。** 第 4 盘第 39 步：先 `f8f8`（把棋子走到自己的格子上，f8 什么都没有），再两次 `a8f8`（车从自己的象上面跳过去），最后才走出 `39...Bd7`。
- 作者的观察：「Fable 主要是在不利局面里跟 UCI 格式较劲。」

## AI 复盘比下棋还离谱

赛后作者让两个模型自己复盘，再用 Stockfish 对照。文章的评价很直接：它们「根本分不清什么重要什么不重要」，而且说得极其自信。

- Fable 分析自己 `46...Re8` 之后、自己**有一步将杀**的局面：「你的兵连成通路兵，白方明显占优，大概率赢棋。」
- Fable 分析自己输掉的那盘：「`24...Re2??` 是决定性的失误。」——它在这个局面里马上就要被一步将杀。
- Fable 建议 `18...O-O`「更安全」：这步会让它丢后，因为对方有 `19.Bh7+`。
- Astra 把 `69.Kf4+` 叫成「*闪将*（discovered check）」——那是一步非法着法，不是将。

着法差、解释更差：看不到一步将杀的模型，能一口气把自己的棋说得头头是道，还指出完全错误的败着。

## 中间那层代码的代价

他的 UCI 桥接用 Python 手写，刻意不用 LLM 编程助手（「手写代码其实没那么差！挺好玩！」），模型调用走 **litellm**。他关于 litellm 的记录，放进循环里用之前值得先看：

- 每次 `import litellm` 都会发一次 HTTP 请求去拉托管模型价目表，表现为启动慢大概一秒。有环境变量能关掉，但在 `litellm==1.109.0` 上关掉之后，**Fable 5.2 就没了 `xhigh` 推理档**——这就是 Fable 只跑 `high` 的原因。
- `litellm` 配 Astra 6.2 时，Chat Completions 接口不认 `xhigh`，Responses 接口认；原生 OpenAI API 两边都认。
- 安装会拉进大约 60 个传递依赖（其中一个还是 boto3）；所谓更轻的 `litellm-core` 也有大约 50 个。
- 成本：Fable 开 `max` 档时「六步就花了几个美元」，所以比赛用 `high`。

## 这到底测的是什么

棋是一个带硬校验器的循环：着法要么合法要么不合法，唯一有效的状态就是棋盘本身。Fable 输掉的五盘，多数是输在一个 UCI 解析器执行不了的字符串上——而它大部分时候其实知道开局怎么走。任何把「机器可解析的动作」交给模型、再直接信它返回结果的 Agent，遇到的都是同一个问题，只是校验器没那么显眼。

想复现这套设置的话，这两个模型在 Poixe AI 上分别叫 `gpt-6.2-astra` 和 `claude-fable-5-2`，一个 key 通吃，按厂商官方价 8 折、$5 起充：

| 每百万 Token（厂商官方价） | GPT-6.2 Astra | Claude Fable 5.2 | Poixe 8 折价 |
| --- | --- | --- | --- |
| 输入 | $8.00 | $8.00 | $6.40 |
| 缓存输入 | $0.40 | $0.20 | $0.32 / $0.16 |
| 输出 | $40.00 | $40.00 | $32.00 |

价格取自 Poixe 的价格接口，快照时间 2026-12-28。作者本人用的是 OpenAI 和 Anthropic 官方 API 直连，所以这不是在比中转——只是复现这十盘棋最省钱的做法。

## 参考来源

- 原文：Playing Chess with Astra and Fable — https://alexandershov.github.io/playing-chess-with-astra-and-fable/
- Lichess study「LLMs」（十盘棋 + 作者注解）— https://lichess.org/study/b8kefT7u · PGN：https://lichess.org/api/study/b8kefT7u.pgn
- 配图：Jorge Royan，Playing chess at the Jardins du Luxembourg，CC BY-SA 3.0 — https://commons.wikimedia.org/wiki/File:Paris_-_Playing_chess_at_the_Jardins_du_Luxembourg_-_2955.jpg
- Poixe AI 价格：https://poixe.com/pricing（接口 https://backend.poixe.com/api/tool/price_v2，查询于 2026-12-28）

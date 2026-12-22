---
title: "Claude Opus 5.6 怎么用才不浪费：Anthropic 官方 playbook 的 6 条规则和 6 个 API 设置（2026 年 12 月）"
pubDatetime: 2026-12-22T20:10:00Z
modDatetime: 2026-12-22T20:10:00Z
description: "Anthropic 12 月 21 日发布 Opus 5.6 官方 playbook：Opus 5.6 自检更多、看图纸/3D/鼠标准得多——144 块拼图 5 次全对，5.5 一块没拼完；Python-Markdown 找慢点 5/5 命中，5.5 只有 2/5。附 6 条提示词规则、CLAUDE.md 里的自检封顶写法，以及官方点名的 6 个 API 设置。"
tags: [claude-opus-5-6, prompting, claude-code, workflow, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-5-6-playbook-cover.jpg"
---

![Opus 5.5 与 Opus 5.6 的 3D 恐龙渲染对比，来自 Anthropic 官方 playbook](../../../assets/images/blog/claude-opus-5-6-playbook-cover.jpg)

*Anthropic 官方 playbook 里的同一段提示词对比：左边 Opus 5.5，右边 Opus 5.6。底部字幕：「Visuals made by Claude using 3D software.」*

**Anthropic 在 12 月 21 日发了 Opus 5.6 的使用指南（playbook）**，和模型发布同一天。它比发布公告具体得多：同一段提示词分别给 Opus 5.5 和 Opus 5.6 跑，公开通过率，然后反过来劝你「少做点」——少写步骤、少塞审查、别让它测太多。如果你想判断 Opus 5.6 值不值得在自己任务上多花钱，下面这些数字是 Anthropic 敢署名的。

## 正面对比实测看到了什么

| 任务 | Opus 5.6 | Opus 5.5 |
|---|---|---|
| 屏幕上的 144 块拼图，只能用鼠标 | 5 次全部拼完（上限 900 步） | 0 次，被步数上限卡住 |
| 12 张真实古建筑修缮图纸，核对 31 项数量 | 31/31，5 次全对 | 檐口高度读错（把 25 英尺读成 15） |
| Python-Markdown 性能修复，medium effort | 5/5 找到主因，修后转换耗时 0.03 秒 | 2/5，耗时 3.96 秒 |
| 写国际象棋引擎（各 1 小时），互相对弈 | 100 局赢 98 局 | — |
| 线路板中途改需求（中孔 12→22mm），70 项检查 | 3/5 全过，追加一轮评审后 4/5 | 两轮都是 0/5 |

![Opus 5.5 与 Opus 5.6 的拼图对比：24/144 对 144/144](../../../assets/images/blog/claude-opus-5-6-playbook-2.jpg)

*Playbook 里的拼图演示：Opus 5.5 停在 24/144 块；Opus 5.6 拼完 144/144 块。*

这些都是 Anthropic 自己跑的结果，不是第三方评测；官方也承认 Opus 5.6 自检更多，所以部分任务比 5.5 更慢。整篇 playbook 大半在讲怎么管住这个「多」。

## 值得照抄的 6 条规则

**1. 给完整的问题，再加一个能自检的标准。** 写棋引擎的提示词只有一句：规则在 `RULES.md`，一小时，按工作区结果打分。Opus 5.6 自己先搭了个基础引擎，然后自己和自己下棋、训了个小神经网络来评估局面，全程没人要求。结论是描述目标和评分方式，别写步骤。

**2. 把图纸、截图直接贴进去。** 这是 Anthropic 建议第一个试的用法。修缮报价那段提示词一次喂了 12 张美国国家公园管理局的图纸，要一个交互页面：3D 模型、报价表、再加上「图纸里有哪些对不上的地方」。这个「告诉我哪里对不上」的写法，官方建议用在所有多来源任务里。

**3. 准备好发第二条消息。** 最好的结果都来自具体的追问——「让每种作物看起来好吃」「每个季节有自己的光线」，而不是「再优化一下」。如果只想要个能跑的初版，开头就直说。

**4. 在 CLAUDE.md 里给自检封顶。** 官方给的写法：

```
Run the tests for what you changed, once. Run the full suite once at the end.
Don't benchmark, compare old and new, or re-run passing tests unless I ask.
Do what I asked. If you notice other work worth doing, list it at the end and leave it alone.
For a bug that's hard to reproduce, or a risky change like a migration, check as much as you need to.
```

第三行是管住 Opus 5.6 乱跑的关键。另外，写一句「Aim for about 60 minutes」能明显加快长任务；新版 Claude Code 里的 `/doctor prompt-audit` 能帮你找出过时的写作规则——比如「牺牲语法换简洁」这种会毁掉 5.6 输出可读性的老规定。

**5. 屏幕任务让它跑，但把操作方式写全。** 拼图那次 Opus 5.6 先花了将近 6 分钟规划、转正拼块，然后才动手。用 computer use 时，滚动、拖拽、点击每个动作都要写清楚，否则它试错的账单会变成截图 Token。

**6. 从 medium effort 起步，别沿用旧档位。** 不同模型的 effort 档位不能直接对应，你用 Opus 5.5 调好的档位要重测；自己会逐条看结果的任务，直接用 `low`。

## 官方点名的 6 个 API 设置

不在 Claude Code 里、自己写调用代码的话：

- **`max_tokens` 设 128,000 并开流式**：思考也算在 max_tokens 里，设低了会把长回合截断。
- **压缩留够预算**：至少 16,000 Token，`xhigh` / `max` 档要 64,000——Opus 5.6 的摘要比 5.5 长，预算太紧可能连摘要都拿不到。
- **暂停超过 5 分钟就考虑 1 小时缓存**：缓存写更贵，先在自己任务上对比成本。
- **思考摘要按块返回、不流式**：要做进度条就用 `thinking-token-count-2026-05-13` beta 头拿实时思考 Token 数。
- **回传 thinking 时不要改前面的 messages、tools 或 system prompt**：Opus 5.6 所有账号都会校验，改了直接 400。
- **解析结构化输出前先看 `stop_reason`**：如果是 `schema_enforcement_failed`，JSON 可能不完整，应该重发请求。

## 哪个任务用哪个模型

| 任务 | 建议起步 |
|---|---|
| 图纸、截图、3D、鼠标操作 | Opus 5.6 |
| 有明确打分标准的开放问题 | Opus 5.6 |
| 日常功能和修 bug | Opus 5.6 medium，自检封顶 |
| 自己会逐条读的快速来回 | Opus 5.6 或 Sonnet 5.6，low effort |
| 带大团队 Agent、几天无人值守 | Fable 5.2 |
| 在 Opus 5.5 上已经跑得很好的提示词 | 两个都跑，比时间和成本 |

Opus 5.6 和 Sonnet 5.6 在 Poixe AI 上的 ID 是 `claude-opus-5-6` 和 `claude-sonnet-5-6`，平台 8 折后分别是 $3.20/$16 和 $1.60/$8 每百万输入/输出 Token，缓存读 $0.16/$0.08（官方价 $4/$20 和 $2/$10；2026 年 12 月 22 日核价，模型列表 188 个 ID）。playbook 里这些设置和渠道无关——走 `https://api.poixe.com` 的 Anthropic 兼容端点，`max_tokens`、流式和 `stop_reason` 的行为一样。

## 参考来源

- Anthropic, Getting the most out of Opus 5.6（2026-12-21）：https://claude.dev/blog/getting-the-most-out-of-opus-5-6/
- Anthropic, Claude Opus 5.6 and Claude Sonnet 5.6 发布页：https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- Claude Platform 文档, What's new in Claude Opus 5.6：https://platform.claude.com/docs/en/models/opus-5-6/whats-new-opus-5-6
- Poixe AI 模型列表（2026-12-22 查，188 个 ID）：https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe 文档，Anthropic Messages 协议：https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview

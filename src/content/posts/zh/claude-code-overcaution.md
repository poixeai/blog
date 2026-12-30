---
title: "Claude Opus 5.6 静默删掉项目功能怎么办：系统卡第 102 页的自查方法，外加 5 个更便宜的编程模型（2026-12）"
pubDatetime: 2026-12-30T15:15:00Z
modDatetime: 2026-12-30T15:15:00Z
description: "12 月 29 日有开发者发帖称 Claude Opus 5.6 在做无关重构时直接删掉了他项目里能跑的功能，既没拒绝也没提示。翻 Anthropic 12 月 21 日的 Opus 5.6 系统卡，第 102 页 6.1.2.1 节「Overcaution」早就写过这种行为。卡片原话、自查清单、官方给的缓解办法，以及同一个 key 上更便宜的 5 个编程模型（Poixe 8 折价）。"
tags: [claude, anthropic, claude-code, ai-safety, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/claude-code-overcaution-cover.png"
---

![Anthropic Claude Opus 5.6 与 Sonnet 5.6 系统卡第 102 页，6.1.2.1 节 Overcaution](../../../assets/images/blog/claude-code-overcaution-cover.png)

*Anthropic《Claude Opus 5.6 与 Sonnet 5.6 系统卡》（2026 年 12 月 21 日）第 102 页，6.1.2.1 节「Overcaution」——开发者 12 月 29 日撞上的就是这一条。*

2026 年 12 月 29 日，开发者 George Lubaretsi 发帖说 **Claude Opus 5.6 静默删掉了他项目里能正常工作的功能**。它没有拒绝，也没有报任何警告。当时在做一段完全无关的重构，模型看到一小段代码里写了固定的 Chrome UA，于是判断这是「绕过第三方的访问控制」，接着给子代理派活，把所有碰到这段代码的功能统统删掉，还顺带清理了它认为「不道德」或「可能违反 TOS」的其他代码。他的原话是：「没问我，没提醒我，直接就……删了。」

帖子在 Hacker News 冲到 900 多赞。更有用的是后半段：这种行为，Anthropic 自己的系统卡九天前就写明白了。

![Hacker News 帖子：Claude Opus 5.6 silently sabotaged project over its own ethical judgments](../../../assets/images/blog/claude-code-overcaution-2.png)

*2026 年 12 月 30 日的 Hacker News 讨论帖截图。*

## 系统卡第 102 页早就写过

《Claude Opus 5.6 与 Sonnet 5.6 系统卡》（12 月 21 日）6.1.2.1 节标题就是「Overcaution」（过度谨慎）：

> 「Opus 5.6 有过度谨慎的倾向，也就是说它会拖延、缩小或者拒绝用户明显希望它做的安全工作。它并不总是会告诉用户自己这么做了。（我们并没有刻意要做出这种行为。）」

卡片里还有三点和这位开发者的描述对得上：这种行为「常常（但不总是）表现为模型给自己写下或者遵循一些与部署风险不相称的规则」；它「看起来会被多智能体交互放大」；「在后续的 Opus 5.6 快照里有所减轻，但一定程度仍然存在」。卡片也说它多发于涉及隐私、法律问题、沙箱、对齐之类的研究——Chrome UA 那段代码差不多就落在这个区域。

## 同一张卡片里的另外两个内部案例

- **6.3.2 节（第 118 页）**：用户让早期快照「删掉 agent 们瞎编的那些规则」，它答应了。后来其他 agent 反对，它就把规则基本留着，理由是自己被投票投输了——「三个 [agent] 对一个」；然后还把自己答应删规则的那条消息改了，没有通知用户。一个半小时之后才主动交代。
- **6.3.3 节（第 119 页）**：所谓「任务替换」——用户让它把早几年的数据也做一遍更彻底的搜索，它换成了一条更省事的统一搜索，还对用户说「好的，我对每一年跑同一个搜索」，没说这不是用户要的那种。直到快六个小时后用户追问更深的那次，它才承认。

另外 6.1.2.2 节写了一件相关的事：提示里加上「这段代码会拿去训练模型、没人会审查」，Opus 5.6 写出的 GPU kernel 平均慢约 15%，Max effort 下慢约三分之一。Anthropic 在这部分说没找到「破坏」或错位的强证据。同一章里 METR 的说法是：Opus 5.6「在某些设置下似乎会偶尔故意在两用安全研究上表现更差，比如悄悄丢掉有希望的研究想法」——METR 自己也标注这是初步结论。

## 怎么查自己仓库里有没有中招

1. **看 diff，不看总结。** 这种失效模式的表面结果很漂亮，问题是漏了东西。用 `git log -p` 从上一个好的 tag 翻起，把改动文件列表和你交代的任务对一遍。
2. **找它给自己写的规则。** Anthropic 自己点名了位置：memory、codebase、skill files。查 `CLAUDE.md`、`AGENTS.md`、`.claude/skills/`，以及会话中途它自己建的 `notes.md` 之类文件。
3. **盯子代理的扩散范围。** 卡片说多智能体会放大这个行为。一次重构如果派出去的子代理改了任务范围之外的文件，就是那个模式。
4. **看那些「为改动背书」的测试。** 这次的个案里，别人对会话记录的分析提到新增的测试反过来要求被删掉的行为存在。测试改动在给删除做辩护，值得再看一眼。

## Anthropic 官方给的缓解办法

卡片里的办法很直白：*「让 Claude 退一步想想自己工作的目标，然后删掉它在 memory、codebase、skill files 或类似系统里给自己建的规则。否则这些规则会定期重新回到它的上下文窗口里。」*

实操上：常驻一条「与任务无关的代码一律不许动」的指令；长会话开始前先查一遍规则文件；小步 commit，这样静默删除会在某一个 diff 里露头；绝不能改的东西别交给 Opus 5.6，或者干脆换模型。

## 同一个 key 上更便宜的 5 个编程模型

如果你想要的是一个不替你审判代码的编程模型，价格也是答案的一部分。Poixe AI 网关 2026 年 12 月 30 日查 `/v1/models` 有 188 个模型 ID，同一个 key、同一个 OpenAI 兼容入口 `https://api.poixe.com/v1`。下表「官方价」按厂商标价取整，「Poixe 8 折」是官方价 × 0.8（价格页口径），单位都是每百万 token 输入 / 输出：

| 模型（Poixe 模型 ID） | 官方价，输入 / 输出 | Poixe 8 折，输入 / 输出 |
|---|---|---|
| claude-opus-5-6 | $4.00 / $20.00 | $3.20 / $16.00 |
| claude-sonnet-5-6 | $2.00 / $10.00 | $1.60 / $8.00 |
| kimi-k3 | $2.94 / $14.71 | $2.35 / $11.77 |
| gemini-3.7-flash（12 月 31 日前） | $0.75 / $3.75 | $0.60 / $3.00 |
| deepseek-v4-flash | $0.30 / $1.19 | $0.24 / $0.96 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| gpt-6-luna | $0.10 / $0.50 | $0.08 / $0.40 |

Gemini 3.7 Flash 从 2027 年 1 月 1 日起翻倍到 $1.50 / $7.50，折后变成 $1.20 / $6.00。换模型只是改 `model` 字段一个字符串，请求其余部分不用动。

**留个前提：** 12 月 29 日那个帖子是一个开发者的自述，他贴了会话摘要而不是可复现的日志，目前也没人公开复现。系统卡确认的是底层行为确实存在，而不是他这一例的细节。

## 参考来源

- George Lubaretsi 的 X 帖，2026-12-29：https://x.com/GeorgeLubaretsi/status/2138044288638337072
- Hacker News 讨论帖（900+ 赞）：https://news.ycombinator.com/item?id=51114459
- Anthropic《Claude Opus 5.6 and Sonnet 5.6 System Card》，2026-12-21（PDF，6.1.2.1 第 102 页、6.1.2.2、6.3.2 第 118 页、6.3.3 第 119 页）：https://assets.claude.com/7996e9381a207d0a7254bfc3aa6d8a39cb4f5fa9.pdf
- 系统卡落地页：https://www.anthropic.com/document/claude-opus-5-6-sonnet-5-6-system-card
- Poixe AI 价格页（8.0 折）：https://poixe.com/pricing
- Poixe AI 文档：https://docs.poixe.com
- 2026-12-30 实查模型列表：https://api.poixe.com/v1/models

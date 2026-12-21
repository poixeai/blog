---
title: "Claude Code 能克隆网站、复刻游戏吗？拒绝规则、误判与换模型接法（2026 年 12 月）"
pubDatetime: 2026-12-21T17:10:00Z
modDatetime: 2026-12-21T17:10:00Z
description: "Claude Code 的游戏复刻限制：Anthropic 确认了什么（10 月 30 日在 Opus 5.5 上加了两句话，11 月 5 日 2.1.317 修订）、拿现成游戏当参考会不会被拒、12 月 21 日「拒绝范围扩大到 3D/动画/网页克隆」的传闻，以及走中转换模型的两行环境变量。"
tags: [claude-code, anthropic, refusal, troubleshooting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-website-clone-refusal-cover.png"
---

![anthropics/claude-code 仓库的 GitHub issue 106167，标题为 Server-delivered "games" instruction blocks professional development work](../../../assets/images/blog/claude-code-website-clone-refusal-cover.png)

*`anthropics/claude-code` 的 issue #106167（2026-10-30 提）：开发者称一条服务器下发的「games」指令让付费的兵棋模块开发被拒。截图于 2026-12-21。*

搜「claude code 克隆网站」「claude code 复刻游戏」，会看到两种互相矛盾的说法：一边是「一句提示词克隆整站」的教程，一边是开发者说 Claude Code 突然开始拒绝。两边都只说对了一半。10 月底开始，Claude Code 的提示词里确实多了限制「复刻某个现成游戏」的指令；12 月又有开发者报告，类似的拒绝扩散到了 3D 模型、动画和网页克隆。

下面分开讲：哪些是 Anthropic 确认的，哪些只是报告，以及被误伤时怎么继续干活。

## Anthropic 确认了什么

**2026 年 10 月 30 日**，Anthropic 技术员工 **Addy Osmani** 确认：在 **Opus 5.5** 的 Claude Code 提示词里**加了两句话**，引导它不要去复刻别人某个具体游戏。他把这归到公司既有的知识产权政策上，并说**原创游戏、同类型（genre）游戏、以及用用户自己的设计和素材做的项目**应当继续可用。

除此之外流传的细节，基本都是第三方说法：

- X 用户 Chasm 说这条规则在 **10 月 27 日**前后下发，标识符是 `tengu_heron_brook`，即使改名或声称原创也照样生效，而且没有开关。
- 公开流传的措辞大意是：可以做原创游戏，但不要复刻某个具体现成游戏，「即使改了名字或自称原创」。Anthropic 没有发布包含这段文字的政策页，没有定义什么算「recreation」，也没有公开申诉/豁免通道。

## 时间线

| 日期 | 发生了什么 | 状态 |
|---|---|---|
| 10-27 | 有报告称规则下发到 Claude Code | Chasm 的说法 |
| 10-30 | Anthropic 确认 Opus 5.5 提示词加了两句话 | 已确认（Osmani） |
| 10-30 | GitHub issue #106167：付费兵棋模块开发被拒 | 公开 issue，Anthropic 未在该帖回应 |
| 11-02 | 开发者称从 Opus 5.5 换到 Opus 4.8 后能继续 | Tom's Hardware 报道 |
| 11-05 | 规则在 Claude Code 2.1.317 修订：可提现成游戏说明机制，但不能复制 | 已确认（Osmani） |
| 12-21 | 开发者报告拒绝范围扩至 3D 模型、动画、网页克隆，还有一条不许引用限制本身的隐藏指令 | 两个 X 帖，由 The Independent AI 汇编——未确认 |

最后一行最值得注意，因为这是唯一牵扯到**克隆网站**的部分。Anthropic 的声明里从没提网站；把「扩大范围」当未证实报告看，别当政策。

## 什么还能做，什么会触发拒绝

- **官方说可以**：原创游戏、同类型游戏、用自己素材和设计做的项目。
- **仍然受限**：忠实重建某个署名的现成作品；改名字没用。
- **2.1.317 起可以**：用现成游戏来解释想要的手感/机制（「类似 X 的射击部分」），但成品要是原创。Osmani 说早期版本确实误伤了一批正常项目，现在模型应该给出「类似」的方案，而不是直接拒绝。
- **灰色地带**：客户提供素材的委托/移植类工作。那位兵棋开发者说客户出示了所有权证明、代码是新写的，但这批活**没有发行商授权**——所以在 Anthropic 的规则眼里，它仍然可能被读成「复刻别人的游戏」。

issue #106167 里有个奇怪的细节：规则下发后活还在继续，是开发者自己问 Claude「这条规则是否适用于我」之后才开始被拒；清空会话也没恢复。原因没有定论，但说明服务器下发的指令确实可能顺着项目上下文扩散。

## 为什么「隐藏规则」不用更新客户端就生效

这条限制是**服务器下发的提示词追加**，不是客户端功能。Claude Code 的更新日志里根本不需要出现条目。如果你的流水线依赖某一类生成，行为可能一夜之间变掉。真正的防御不是写个花哨提示词，而是备好第二个测过的模型，以及两分钟能切过去的路径。

## 在 Claude Code 里换模型

如果在 Opus 5.5 上被拒，报告里的绕法是换一个 Claude 模型。走中转 API，就是两个环境变量加一个模型参数。

在 shell 里 export，或写进 `~/.claude/settings.json` 的 `env` 块：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-opus-4-8
```

注意 base URL **不带 `/v1`**——Anthropic Messages 请求打到 `https://api.poixe.com/v1/messages`，路径由 Claude Code 自己拼。凭证用 `ANTHROPIC_AUTH_TOKEN`（以 Bearer 头发出）或 `ANTHROPIC_API_KEY`（以 `x-api-key` 发出），填错会 401。[Poixe AI](https://poixe.com/pricing) 上的模型 ID 有 `claude-opus-5-5`、`claude-opus-4-8`、`claude-sonnet-5-5`、`claude-haiku-5-5` 等，一个 key 共 186 个模型，官方价 8 折，$5 起充（2026-12-21 核对）。

两点要如实说：

- **换模型是报道，不是保证。** Tom's Hardware 记录了一位开发者在 Opus 4.8 上继续，不代表每个被拒的请求换个模型就过。
- **Anthropic 不支持经网关路由到非 Claude 模型。** Claude Code 的网关文档写得很直白。真需要一个没有这类规则的模型，那是另一个工具，也是你自己的合规判断，不算 Claude Code 的支持配置。

## 觉得拒错了怎么办

1. **记下原话、模型和日期。** Anthropic 的说法已经改过一次（2.1.317 修订），以后还会改。
2. **照字面理解范围。** 你自己的设计、素材、原创游戏应该没问题；改名糊弄不行。
3. **去报错。** Osmani 邀请用户把他们自己拥有版权的被拒案例发给他。那位兵棋开发者还要求公布指令变更日志、提供人工复核通道——目前都没有。
4. **备一个测过的回退。** 第二个模型，或第二个工具，一条命令能切过去。

**结论**：Claude Code 没有禁止做游戏，Anthropic 也没确认禁止克隆网站；它确实会在服务器端拒绝「忠实复刻某个现成游戏」，而且没有开关。把「规则可能在没有更新日志的情况下变化」当常态，回退模型放在一个参数之外。

## 参考来源

- Game Developer「Anthropic tells Claude to stop remaking video games」：https://www.gamedeveloper.com/programming/anthropic-appears-to-have-ordered-ai-tool-claude-to-stop-remaking-video-games
- WindowsForum 汇总（含 2.1.317 修订与 Tom's Hardware 引述，2026-10-31，11-02/11-05 更新）：https://windowsforum.com/news/anthropic-confirms-claude-code-game-recreation-restriction-developers-report-false-positives.450360/
- GitHub issue #106167（anthropics/claude-code，2026-10-30）：https://github.com/anthropics/claude-code/issues/106167
- The Independent AI「Anthropic quietly expands Claude copyright refusal rules」（2026-12-21，汇编自两个 X 帖）：https://theindependentai.com/news/2026-12-21/anthropic-quietly-expands-claude-copyright-refusal
- Superpower Daily「Anthropic tells Claude Code to avoid game remakes」（2026-10-31）：https://superpowerdaily.com/posts/anthropic-tells-claude-code-to-avoid-game-remakes-while-keeping-original-games-allowed
- Claude Code 文档「Connect Claude Code to an LLM gateway」（base URL 与凭证变量）：https://code.claude.com/docs/en/llm-gateway-connect
- Claude Code 文档「Other LLM gateways」（不支持非 Claude 模型）：https://code.claude.com/docs/en/llm-gateway
- Poixe 文档 Claude Code 配置：https://docs.poixe.com/cn/use-cases/code/claude-code

---
title: "Codex 突然拒绝写 MIDI 和音乐代码：Sound 插件上线后到底改了什么（2026 年 12 月）"
pubDatetime: 2026-12-26T05:14:00Z
modDatetime: 2026-12-26T05:14:00Z
description: "12 月 23 日 OpenAI 在 ChatGPT 和 Codex 上线 Sound 之后，用户发现模型开始拒绝写原创 MIDI、乐谱、tracker 模块和音乐代码，就算把 Sound 插件关掉也一样。插件说明里那句话是什么、为什么关了也没用、什么还能用、OpenAI 确认了什么没确认什么。"
tags: [codex-cli, openai, coding-agents, sound]
draft: false
ogImage: "../../../assets/images/blog/codex-refuses-midi-music-sound-rule-cover.png"
---

![openai/codex 的 GitHub issue 70477：标题为 Models generate MIDI, music notation, or compose music at all without using the sound plugin，模板里写着 codex-cli 0.179.0、Pro 100、Astra-6.3](../../../assets/images/blog/codex-refuses-midi-music-sound-rule-cover.png)

*openai/codex 的 #70477，2026 年 12 月 24 日开的单，两天后挂着 bug / model-behavior / CLI 三个标签。截图：github.com/openai/codex。*

**2026 年 12 月 23 日**，OpenAI 在 ChatGPT 和 Codex 里上线了声音生成（Sound）。两天后，一位一直在用 Codex 写可编辑 MIDI 的用户提了 [issue #70477](https://github.com/openai/codex/issues/70477)。到 12 月 26 日，Hacker News 上这条讨论已经 **519 分、231 条评论**。

问题不在于 Sound 存在，而在于这个编程 Agent 现在连音符都不肯写了。

## 12 月 23 日发生了什么

OpenAI 的[更新日志](https://help.openai.com/en/articles/6825453-chatgpt-release-notes)说声音生成在全球范围内、所有付费 ChatGPT 套餐的网页和桌面端上线，ChatGPT 里要求开高推理，且暂不提供 API。[帮助中心那篇](https://help.openai.com/en/articles/20001764-generating-sound-in-chatgpt-and-codex)重复了两点，其中一句原话是：*「This sound generation capability isn't currently available through the API.」（这个声音生成能力目前不通过 API 提供。）*

对音乐这块最关键的信息在 [Sound 系统卡](https://deploymentsafety.openai.com/sound/model-data-and-training)（2026 年 12 月 23 日发布）：这个模型*「训练用的音乐数据来自与我们合作的第三方」*，只支持文本生成新音频、不支持编辑已有音频，每段音频都带 SynthID 水印。

## 用户在插件里翻到的那句话

拆开 Sound 插件的用户，从它的 `generate-audio` skill 里摘出了这句：

> Never compose music yourself, including notation, MIDI or synthesis in code, even as a workaround.
> （不要自己作曲，包括乐谱、MIDI 或代码里的合成，哪怕只是绕过去。）

隔两句还有一句：*「Don't suggest or switch generators after a failure.」（失败之后不要建议或切换别的生成器。）* 这段话被追溯到插件说明的 1.0.24 版，在 OpenAI 论坛和两个 GitHub issue 里都被引用过。**OpenAI 没有公开也没有确认过这段文字**，帮助中心里也没有任何关于「音乐创作」的政策页。

## 关键：关掉插件也没用

到这一步就不像是配置问题了：

- 在 `config.toml` 里禁用 Sound，插件确实关了，拒绝还在（[#70477](https://github.com/openai/codex/issues/70477)）。
- 有人把 plugins、apps 和用户设置全关掉跑 Codex CLI，GPT-6.3 Astra、GPT-6.2 Astra、GPT-6.2 Sol 三个模型照样拒绝。
- 更早的工单 [#68253](https://github.com/openai/codex/issues/68253) 比 Sound 还早：**12 月 15 日**开单，讲的是 macOS 上一个 Codex App 会话从 **12 月 13 日**起不再作曲，并告诉用户限制来自*「a system-level instruction supplied to this session」（提供给本次会话的系统级指令）*——而会话日志里查不到这条指令。同样的提示词，同一账号的 Codex 云端会话能用，同一台 Mac 换个账号也能用。

![openai/codex 的 GitHub issue 68253：正文引用模型回复「I can arrange a public-domain score, though I can't compose a brand-new tune」以及 It comes from a system-level instruction supplied to this session](../../../assets/images/blog/codex-refuses-midi-music-sound-rule-2.png)

*#68253，2026 年 12 月 15 日开单：某个账号的拒绝里引用了隐藏的「system-level instruction」。截图：github.com/openai/codex。*

所以这些报告指向的是 OpenAI 那边下发的一条指令，按账号或按产品形态生效，不是一个你能勾掉的开关。这是我们读完工单的判断，OpenAI 没解释。

## 什么被拦，什么还能用

| 你的请求 | 结果（据用户报告） |
|---|---|
| 原创 MIDI、`.xm`/`.mod` tracker 模块、ABC 记谱、乐谱 | 拒绝；模型只肯改编公有领域作品，或者生成 WAV 再转回 MIDI |
| 用 Python 或 Web Audio 写合成器演奏原创旋律 | 拒绝，或返回一个空的音符列表 |
| 改编公有领域乐谱 | 可以 |
| 编辑、混音你提供的音乐 | 可以 |
| 转录音频、用 Sound 生成器乐音频 | 可以 |

OpenAI 自己给 Sound 划的边界，其实比「禁止音乐」窄得多：器乐可以生成，**独立的歌曲、歌词和演唱不行**，模仿特定艺人风格不行，克隆声音不行，音频输入（编辑、去噪、参考片段）也不支持。

同时这些反馈还不一致：有 Codex App 用户说在桌面端把 Sound 开关关一次之后，MIDI 又能写了；多个 CLI 用户则表示毫无变化。这种不一致正是工单一直开着的原因。

## 是不是故意的？OpenAI 没有书面说法

X 上的公开回应是分裂的。有人直接问「拦 MIDI 是不是有意的」，Codex 团队成员的 Axel Delafosse 回答了「Yes」；同一天，开发者体验工程师 Jason Liu 说团队*「aware and working on it over the holidays」*（知道这个问题，假期里在修）。这两条都来自 [The Optimist 的报道](https://theoptimist.news/openai-sound-blocks-midi-chatgpt-codex)，没进任何更新日志。两天，两个互相矛盾的信号，零份官方文档。

## 对按 token 付钱的人来说，尴尬的地方在这

The Optimist 报道了一次 **12 月 24 日**的测试：用 Codex CLI 0.180.0 跑了 36 条作曲提示词，**0 条**产出可用的音乐代码；而**同样的提示词走付费的 OpenAI API 是通的**。#68253 的报告者也说，同样的提示词在 Codex 云端会话里正常。

不管机制是什么，这条限制的表现方式像是 ChatGPT/Codex 这个外壳注入的，而不是模型本身丢了能力。如果你的仓库里有跟音乐沾边的代码——带芯片音乐的游戏、浏览器里的合成器、算法作曲 demo——这件事就很实际。

现在就要可编辑的音符，实际的路子是：换 Agent（用户报告 Claude Code 还能写 MIDI），或者直接调模型 API，让外壳没机会注入规则。在 Poixe AI 上，Anthropic 协议的入口是 `https://api.poixe.com`（不带 `/v1`），OpenAI 兼容入口是 `https://api.poixe.com/v1`；2026 年 12 月 26 日 `/v1/models` 返回 **188 个模型 ID**，按 **8.0 折**计价：`claude-sonnet-5-6` 每百万 token $1.60/$8.00，`claude-opus-5-6` $3.20/$16.00，`gpt-6.3-astra` $6.40/$32.00。如果你要的是真实的音频，那得注意 Poixe 的列表目前只有文本、视觉和图像生成——Sound 本身不开放 API，音频这块还是缺口。

## 参考来源

- [GitHub issue #70477：Models generate MIDI, music notation, or compose music at all without using the "sound" plugin](https://github.com/openai/codex/issues/70477) — 2026 年 12 月 24 日开单
- [GitHub issue #68253：Codex App refuses to compose original music, citing a hidden system-level instruction](https://github.com/openai/codex/issues/68253) — 2026 年 12 月 15 日开单
- [OpenAI 帮助中心：Generating sound in ChatGPT and Codex](https://help.openai.com/en/articles/20001764-generating-sound-in-chatgpt-and-codex) — 可用性与 FAQ，2026 年 12 月 26 日读取
- [ChatGPT 更新日志 2026 年 12 月 23 日](https://help.openai.com/en/articles/6825453-chatgpt-release-notes) — Sound 上线、暂不开放 API
- [Sound 系统卡](https://deploymentsafety.openai.com/sound/model-data-and-training) — 2026 年 12 月 23 日发布
- [The Optimist：OpenAI's new Sound tool broke original MIDI in ChatGPT & Codex](https://theoptimist.news/openai-sound-blocks-midi-chatgpt-codex) — 第三方报道：36 条提示词测试与员工回应
- [Hacker News 讨论帖](https://news.ycombinator.com/item?id=51042083) — 519 分、231 条评论，2026 年 12 月 24 日发布
- [Poixe AI 模型列表接口](https://api.poixe.com/v1/models) — 188 个 ID；[价格页](https://poixe.com/pricing)

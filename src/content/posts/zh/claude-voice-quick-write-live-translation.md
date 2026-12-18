---
title: "Claude 现在能替你打字了：quick write、实时翻译、Claude Code 语音对话，12 月这波语音更新讲了什么"
pubDatetime: 2026-12-18T08:20:00Z
modDatetime: 2026-12-18T08:20:00Z
description: "Anthropic 12 月 17 日把语音能力铺到了聊天框外面：桌面版 quick write 可以在几乎任何 App 里按住快捷键说话变文字，听写语言从 23 种扩到 60 种，实时翻译两个人共用一部手机，语音模式还能边聊边让 Claude 干活，Claude Code 网页版和桌面版也支持语音对话了。附各功能支持的计划和隐私细则。"
tags: [claude, voice, claude-code, product-update]
draft: false
ogImage: "../../../assets/images/blog/claude-voice-quick-write-live-translation-cover.png"
---

![Claude 语音更新主视觉：带声波的对话气泡](../../../assets/images/blog/claude-voice-quick-write-live-translation-cover.png)

*Anthropic 12 月 17 日语音更新的官方主视觉。图片：claude.com。*

过去两年说「和 Claude 说话」，意思是打开聊天框按住按钮。2026 年 12 月 17 日，Anthropic 把语音层搬出了聊天框：quick write 让你在电脑上几乎任何 App 里直接口述，实时翻译把一部手机变成双向同传，Claude Code 网页版和桌面版也上了语音对话。下面说清楚这次到底发了什么、谁能用、有哪些限制。

![Claude Resources 公告页：Talk instead of type with Claude in more apps and languages](../../../assets/images/blog/claude-voice-quick-write-live-translation-2.png)

*claude.com 的官方公告页，日期 2026-12-17。2026-12-18 截图。*

## quick write：在你正在用的 App 里直接口述

这次的主打功能是 **quick write**，Claude 桌面版（Mac、Windows、Linux）beta 上线。用法四步：

1. 在 Claude 桌面版里打开 quick write。
2. 点一下要写字的位置——邮件、聊天窗口、文档、网页表单都行。
3. 按住快捷键开口说，文字直接出现在光标处，不用再从 Claude 复制粘贴。
4. 松手结束。Claude 会顺手整理：比如「Let's meet at 3, actually, make it 4」变成「Let's meet at 4」。

还有第二个快捷键用来帮忙措辞：你告诉 Claude 想说什么（「告诉他周四可以，但能不能约两点」），它先拟好回复让你确认再发；也可以选中一段已有文字，让 Claude 改短一点或语气友好一点。

隐私设计很克制：quick write 只在你按住快捷键时监听，不截屏；如果 Claude 需要读你窗口里没选中的文字，会先询问（你也可以对某个 App 或网站设「始终允许」）。音频不保存，但你的请求和整理后的听写结果会以文字形式保存。Anthropic 说你说的话和提的请求不会用于训练模型，除非被标记为安全审查。

支持范围：Free、Pro、Max、Ultra 计划的 beta 功能，Team 和 Enterprise 暂时没有；在终端和密码框里不能用；公司电脑由 IT 管理的话，管理员可能需要先放行。

## 听写和语音模式的语言数大幅增加

和 quick write 一起放开的还有语言支持，所有计划都有：

| 功能 | 之前 | 现在 |
|---|---|---|
| 听写 | 23 种语言 | 60 种语言 |
| 语音模式 | 15 种语言 | 50 种语言 |

英语以外的语言还是 beta。如果你一直在等中文语音输入，这次更新之后可以正常用了。

## 实时翻译：两个人共用一部手机

实时翻译是这次最有画面感的功能：两个语言不通的人把**一部手机**放在中间，Claude 把每句话按对方的语言显示在屏幕上，并念出来。iPhone（iOS）和 Android 都有，Pro、Max、Ultra 计划的 beta，覆盖语音模式全部 50 种语言。

用法：在 Claude 手机版开一个聊天，说「帮我跟一个说法语的人对话」之类的话；弹出的卡片会显示两种语言（点一下可改）；告诉对方 AI 在翻译、对话会以文字存在聊天记录里，然后点开始。之后双方轮流说就行，中间不用点任何按钮。

帮助中心把限制写得很明白：实时翻译计入你平时的用量额度；即使戴着耳机也用手机扬声器；对话会以两种语言命名存进聊天记录（能分享、重命名、删除，但不能再往里发消息）。语音转成文字后，Anthropic 会删除音频，即使你开过语音记录分享也一样；翻译对话不用于训练。官方也提醒别把它用在医疗、法律或紧急场景，翻译可能出错。

## 语音模式现在能边聊边干活

语音模式以前主要是聊天。现在可以直接派活——做 PPT、写文档、改表格——Claude 在后台干活时你还能继续说话，不用等它做完再开口。

## Claude Code 也有语音对话了

开发者最关心的部分在同一周早些时候上线：**Claude Code 语音对话**，网页版和桌面版 beta，Pro、Max、Ultra、Team 计划可用。在会话里点 **Talk to Claude** 就能说话，Claude Code 保持会话继续执行并回报结果，云端会话和本地会话都支持。

它和 quick write 是两回事：quick write 是给其他 App 用的听写快捷键；Claude Code 语音对话是直接对着编程 Agent 说话——离开键盘时口述改动、或者不敲字也能把任务聊清楚，都更方便。Claude Code 桌面版文档的 Code 标签页有语音通话流程说明。

## 该注意的地方

除了语言种数，这次更新的功能基本都标着 beta，别期待没毛边——尤其是公司管理设备上的 quick write、以及实时翻译受嘈杂环境的影响。另外，Anthropic 没有给这些功能单独定价，它们都算在上面列出的计划里。对基于 Claude 开发的团队来说，实际可用的新能力比消费级看点小一些：Claude Code 多了网页和桌面端的语音入口，quick write 是桌面端便利功能，不是 API 能力。

## 参考来源

- Anthropic《Talk instead of type with Claude in more apps and languages》（2026-12-17）：https://claude.com/resources/articles/talk-instead-of-type
- Claude changelog《Voice conversations in Claude Code》：https://claude.com/changelog/voice-conversations-in-claude-code
- Claude Code 桌面版文档：在语音通话里和 Claude 说话：https://code.claude.com/docs/en/desktop#talk-to-claude-in-a-voice-call
- Claude 帮助中心《Use live translation》：https://support.claude.com/en/articles/19080023-use-live-translation
- Claude 帮助中心听写与语音模式语言列表：https://support.claude.com/en/articles/10065434-use-dictation-on-claude-mobile

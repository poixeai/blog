---
title: "OpenAI dots 能进会议记笔记了：怎么用、谁能用、按什么计费（2026 年 12 月）"
pubDatetime: 2026-12-24T11:15:00Z
modDatetime: 2026-12-24T11:15:00Z
description: "12 月 22 日 ChatGPT 更新：dot 可以在你开会时旁听、转写，会后把会议纪要和待办放进 ChatGPT Space。但只给 Business 和 Enterprise，只有 macOS 桌面端，企业版还要管理员先打开开关。"
tags: [openai-dots, chatgpt, 会议纪要, ai-assistant, openai]
draft: false
ogImage: "../../../assets/images/blog/openai-dots-meeting-notes-cover.png"
---

![OpenAI dots 官方封面：霓虹字样的 dots 和四个毛绒吉祥物](../../../assets/images/blog/openai-dots-meeting-notes-cover.png)

OpenAI 在 12 月 22 日的 ChatGPT 版本说明里加了一条：dot 可以旁听你的会议、做转写，会议结束把纪要和待办交给你。这也是 dots 从 9 月底上线以来最实用的一次更新。

但推送范围比标题看起来窄不少。下面把时间、可用计划、计费和限制一次说清楚。

## 12 月 22 日到底更新了什么

官方版本说明原文很简短：

> “在所有人同意的前提下，你的 dot 现在可以旁听并转写会议，从而帮忙整理待办。dot 用的是你电脑的音频，所以不会以参会者身份加入会议。”

比标题更值得注意的有三点：

- **听的是电脑音频。** 没有会议机器人加入通话，远程参会者看不到一个叫 dot 的成员。反过来，会议必须在你这台 Mac 上播放它才听得到。
- **会中可以私下问它。** 官方给的例子是：“我们答应了把整份 deck 发给客户，还是只发价格那页？”dot 在 ChatGPT 里回你，不会发到会议聊天里。
- **它会盯你答应过的事。** 你说“周五前把更新后的价格审计发过去”，dot 可以主动起草一份给你确认。

停止录音后，你会拿到会议纪要 + 待办清单，两者都存在 **ChatGPT Space** 里——不会自动发邮件，也不会写进 Notion。按官方措辞，开始录音前要先征得在场每个人同意。

## 哪些计划能用

| 计划 | 有 dots | 会议纪要（12 月 22 日这波） |
|---|---|---|
| Free / Go | 没有 | 没有 |
| Plus（$20/月） | 有 | 这波没点名 |
| Pro | 有 | 这波没点名 |
| Business Standard / Premium | 有 | 符合条件的工作区可用，macOS 桌面端 |
| Enterprise | 有 | 可用，macOS 桌面端，**管理员要先开** |

官方写的是“面向全球符合条件的 ChatGPT Business 和 Enterprise 用户，在 macOS 桌面端上线”。Plus 和 Pro 的 dot 在 12 月 14 日刚全球开放，但这次会议功能没带它们。

企业版这边，dots 从 11 月 18 日起在符合条件的工作区默认开启（管理员可关掉）。要打开会议旁听，管理员去 **Workspace settings → Permissions & roles → Permissions → Use dots**。

## 费用怎么算

在 Plus 上 dots 不是单独的一条订阅。OpenAI 帮助中心说 dot 包含在 Plus 里，目前“临时提高”了 dot 每天能干多少活的上限，之后可能下调；用满当日额度后你还能和 dot 对话，但它不能在其他线程里开新任务。

两条计费规则容易被忽略：

1. Plus 上，dot 在 **ChatGPT Work 或 Codex** 里起的任务算进这两个工具自己的用量额度。dot 自己干活不算，委托出去的线程算。
2. 企业版 dot 本身到 **2027 年 1 月 13 日** 免费，**1 月 14 日** 开始对所有启用的 dot 计费；即使还在免费期，dot 另开的 ChatGPT Work / Codex 线程也按正常费率收。

## 几个现实里的坑

- **只有 macOS 桌面端。** Windows、网页、手机都不行。会议若在 Windows 或会议室电话上开，dot 听不到。
- **没有 API。** dots 是 ChatGPT 的产品功能，OpenAI API 里没有“dots API”，纪要也只躺在 ChatGPT Space。
- **同意和留存放你自己。** 官方要求在场每个人都同意；这在录音法规和公司合规上意味着什么，要你自己判断。Business 和 Enterprise 工作区的内容默认不用于训练模型。

![OpenAI dots 官方产品图：dot 在聊天里改标题、改文案并给出展示说明和切片想法](../../../assets/images/blog/openai-dots-meeting-notes-2.png)

*OpenAI 9 月发布页的产品图：dot 按你的要求改标题、写展示说明和切片想法。*

## 想把会议纪要接进自己的流程

因为没有 dots API，需要把转写落到数据库、CRM 或 Slack 的团队还是得自己搭：先用现成的语音识别拿到转写，再把文本丢给对话模型，要求输出结构化纪要。

第二步可以走任何 OpenAI 兼容接口，包括 Poixe AI——全站模型按官方价 8.0 折计费。一场一小时的会按 1 万输入 token、800 输出 token 算，`claude-sonnet-5-6` 在 Poixe AI 上大约两分钱（$1.60/M 输入、$8.00/M 输出）：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-sonnet-5-6","messages":[{"role":"user","content":"把这段转写整理成 JSON：{summary, decisions[], action_items[{owner, task, due}]}：<转写文本>"}]}'
```

Poixe AI $5 起充、没有月费套餐，单场会议花多少一目了然，不会藏在席位月费里。

## 参考来源

- OpenAI，ChatGPT 版本说明，2026 年 12 月 22 日（“Your dot can follow along in meetings”）：https://help.openai.com/en/articles/6825453-chatgpt-release-notes
- OpenAI，Introducing dots（2026 年 9 月 29 日，12 月 14 日更新）：https://openai.com/index/introducing-dots/
- OpenAI，Bringing dots to more people in ChatGPT（2026 年 12 月 2 日）：https://openai.com/index/bringing-dots-to-more-people-in-chatgpt/
- OpenAI Help Center，Getting started with your dot：https://help.openai.com/en/articles/20001530-getting-started-with-your-dot
- OpenAI Help Center，Pricing and billing for dots in ChatGPT Enterprise：https://help.openai.com/en/articles/20001641-pricing-and-billing-for-dots-in-chatgpt-enterprise
- Poixe AI，Claude Code 接入文档：https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI 价格页（8.0 折、$5 起充）：https://poixe.com/pricing

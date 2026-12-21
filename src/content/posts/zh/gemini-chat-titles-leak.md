---
title: "Gemini 聊天标题泄露：不登录也能看到别人的对话标题，Google 修了 70 天"
pubDatetime: 2026-12-21T09:22:00Z
modDatetime: 2026-12-21T09:22:00Z
description: "不用 Google 账号、不用 cookie、不用聊天链接，一个未登录的浏览器就能收到别人的 Gemini 聊天标题，任务还在跑的时候标题就推过来了。Google 11 月 19 日修复，发了 31,337 美元赏金。漏了什么、没漏什么、访问检查为什么没生效，一次讲清。"
tags: [gemini, security, privacy, bug-bounty, google]
draft: false
ogImage: "../../../assets/images/blog/gemini-chat-titles-leak-cover.png"
---

![Gemini 聊天标题泄露事件的文章封面](../../../assets/images/blog/gemini-chat-titles-leak-cover.png)

*封面来自 Paul Koeck 12 月 19 日发布的文章。来源：paul.koeck.dev。*

12 月 19 日，维也纳的安全研究员 Paul Koeck 发了一篇题为《How I Got a Live Feed of Everyone's Gemini Chat Titles》的文章。标题没有夸张：一个没登录、没有 cookie、没有 OAuth token 的浏览器，就能订阅到一条实时数据流，里面是别人的 Gemini 聊天标题，甚至包括任务还在执行中的标题。

Google 在 11 月 19 日标记为已修复，12 月 3 日确认了 31,337 美元赏金。下面把这件事拆开：漏了什么、没漏什么，以及访问检查到底为什么没拦住。

## 一条推送是怎么变成实时订阅的

Gemini 会根据你输入的内容给每个对话起个标题，让你不用点开就知道聊的是什么。有些 Gemini 任务跑得比较久，任务状态变化时，浏览器会收到一条推送——这套推送走的是 Google 内部的变更流服务 Punctual。

浏览器会注册一个 watch，去匹配每个变更对象路径的开头部分（路径是一串带类型的值）。Koeck 看到自己浏览器发出的请求里，路径的开头正好是自己的用户 ID。他当时正在 gemini.google.com 上做常规的 IDOR 检查，所以问题很自然：这个 ID 是访问限制，还是只是一个筛选条件？

他把筛选条件去掉，watch 照样打开：

> The watch opened just fine. Then updates started coming in for chats that weren't mine.

（watch 正常打开了，然后开始收到不属于他的聊天的更新。）

同样的订阅，退出登录后也能用。整个复现只需要四个 HTTP 请求：打开 Punctual 会话、打开 WebChannel、注册 watch、读取事件流。

![Gemini 网页到 Punctual 的 watch 流程示意图](../../../assets/images/blog/gemini-chat-titles-leak-2.png)

*四步 watch 流程和解码后的 watch 内容：owner 为 public，user scope 未指定。截图来自 Koeck 的文章，演示里的标题和 ID 是他编的。来源：paul.koeck.dev。*

## 是筛选条件，不是锁

Punctual 其实有访问检查。Koeck 退出登录后请求标记为 private 的对象，收到的是预期中的报错：`[16] UNAUTHENTICATED`。

问题出在这道检查的上游：Gemini 的按用户任务通知，owner 字段被设成了 `is_public`。路径里的用户 ID 只决定匹配哪些事件，并没有让这些事件变成私有。

| 退出登录时请求的内容 | watch | 返回结果 |
| --- | --- | --- |
| private 对象 | 被拒绝 | 没有数据流 |
| 拼错的主题名 | 接受 | 空 |
| 编造的用户 ID | 接受 | 空 |
| 受影响的 Gemini feed | 接受 | 跨账号的聊天标题和 ID |

## 每条事件里到底有什么

| 字段 | 内容 |
| --- | --- |
| 聊天标题 | Gemini 根据 prompt 生成的标题，任务还在 `in_progress` 时就已经带上了 |
| conversation ID、turn ID | 对话和轮次的标识 |
| 任务状态 | 例如 `in_progress`、`completed` |
| 时间戳 | 包括 `changeTimeMicros`，还有 Spanner 写入和 tailer 扫描的时间 |
| 版本、直接投递/重放标记 | 事件元数据 |
| 路径第一段 | 一个稳定的匿名标识，能把同一账号的多个标题串起来 |

没包含的东西也很明确：完整的 prompt、Gemini 的回答、聊天记录都不在事件里，这条数据流也没法打开别人的对话。Koeck 说他用脚本统计事件数量，没有去读别人的标题。

但标题本身就是对 prompt 的概括。他在文章里编了三个标题挂在同一个匿名 ID 下——"Vienna to Zurich by Train"（坐火车从维也纳去苏黎世）、"Zurich Salary After Tax"（苏黎世税后工资）、"Notice Period in Austria"（奥地利的离职通知期）——三行连起来像极了一次跳槽，连名字都不需要。

## 时间线

| 日期（2026） | 发生了什么 |
| --- | --- |
| 9 月 7 日 | Koeck 向 Google 报告 |
| 9 月 10 日 | Google 接受报告，给产品团队建了 bug |
| 11 月 19 日 | 标记为已修复，距接受报告 70 天 |
| 11 月 28 日 | 退出登录重测：watch 仍然被接受，但不再有对话事件 |
| 12 月 3 日 | Google 漏洞赏金确认 31,337 美元 |
| 12 月 12 日 | Koeck 告知 Google 计划公开文章 |
| 12 月 19 日 | 文章发布 |

Hacker News 上的讨论帖到 12 月 21 日拿到 761 分、188 条评论，争论焦点是赏金：有人觉得按文章标注的 critical 级别，31,337 美元偏低；也有人指出只漏了标题，没带名字。这个数字本身是个程序员梗，31337 读作 "eleet"。

## 修完怎么测，这里最容易测错

Google 内部改了什么，Koeck 不知道。但他给做通知服务的人留了一个很实用的点：怎么验证修复。

11 月 19 日之后，他退出登录重测，watch 依然能注册成功，只是不再收到对话事件。问题在于，从一个未登录的浏览器看，"事件不再发给任何人"和"只发给聊天所有者"长得一模一样。要区分这两种情况，得再开一个以聊天所有者身份登录的浏览器，确认它还能收到更新。

他自己的总结是："I went into this wondering who could open a Gemini chat. Next time, I'm checking who gets told it changed."（这次我研究的是谁能打开别人的 Gemini 对话，下次我会看谁被告知它变了。）

## 这件事值得记住的三点

- 模型生成的元数据也是 prompt 数据。聊天标题概括了你输入的内容，该按 prompt 的级别去保护。
- 订阅路径里的用户 ID 不等于访问控制。真正的检查要落在对象 owner 上，按用户的通知默认值永远不该是 public。
- 如果你是走 API 调 Gemini，这个 bug 在 Gemini 网页端的通知流里，不在模型接口上。像用 [Poixe](https://poixe.com)（`https://api.poixe.com/v1`，兼容 OpenAI 与 Anthropic 协议）这类网关调用 Gemini 模型，走的就是 API 这条路，不涉及浏览器端的 Punctual 订阅。

## 参考来源

- Paul Koeck，《How I Got a Live Feed of Everyone's Gemini Chat Titles》，2026-12-19 — https://paul.koeck.dev/writeups/gemini-chat-titles （一手来源：引文、示意图、对照表、时间线、赏金）
- Hacker News 讨论帖 item 50980867，2026-12-20 — https://news.ycombinator.com/item?id=50980867 （截至 2026-12-21 为 761 分 / 188 条评论）
- Cyber Security News，《Google Gemini Flaw Let Anyone See Other Users' Private Chat Titles Without Login》 — https://cybersecuritynews.com/google-gemini-chat-titles-vulnerability （第三方报道）

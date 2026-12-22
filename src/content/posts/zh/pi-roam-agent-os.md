---
title: "Pi Roam 发布：开源的「Agent 操作系统」，全队共用一个长跑 Agent（公开 alpha 免费，2026 年 12 月）"
pubDatetime: 2026-12-22T14:10:00Z
modDatetime: 2026-12-22T14:10:00Z
description: "2026 年 12 月 21 日，Pi 编码 Agent 背后的维也纳公司 Earendil 放出 Pi Roam 公开 alpha：一个开源工作台，几个人可以在自己控制的机器上一起搭、一起分享、长期运行 Agent，桌面端和浏览器都能进。它建立在 Pi Durable 之上，自带的编码 App 本身就是插件，同一批人还拿到了 USV、Accel、Balderton 领投的 2500 万美元种子轮。这篇讲它到底能干什么、现在缺什么（没有沙箱）、以及 Hacker News 上大家在吵什么。"
tags: [pi, coding-agent, 开源, agent-os, earendil]
draft: false
ogImage: "../../../assets/images/blog/pi-roam-agent-os-cover.webp"
---

![Pi Roam 官方产品拼图：对话窗口里搭出一个邮件 App 和一个儿童游戏，周围是代码、设计画布和手机界面](../../../assets/images/blog/pi-roam-agent-os-cover.webp)

*Pi Roam 发布页（pi.dev/roam）官方配图，2026 年 12 月 21 日。*

**2026 年 12 月 21 日**，维护 Pi 编码 Agent 的维也纳公司 **Earendil** 放出了 **Pi Roam 公开 alpha**，同时宣布完成 **2500 万美元种子轮**，由 USV、Accel 和 Balderton 领投。一句话概括：把 Pi CLI 从终端里拿出来，放进一个跑在你自己机器上的工作台，再拉上别人一起用。

它和 Pi CLI 是两个产品。下面说清楚它到底发了什么、怎么收费、以及发布会当天 HN 上大家在质疑什么。

## Pi Roam 到底是什么

Earendil 叫它「Agent 操作系统」（agentic operating system）。落到官方发布文里是这几条：

- **跑你自己控制的机器。**有桌面 App，但桌面 App 只是同一套网页的薄壳，用手机浏览器也能直接打开。
- **多人协作是底层设计。**发个链接就能进会话，对方甚至不用注册账号。参与者有角色（从 Viewer 到 Admin），权限和界面都能按人定制。
- **一切皆插件，连自带的编码 App 也是插件。**插件可以是一个 issue 追踪器、日历、阅读清单、植物浇水记录。TechCrunch 举的例子：团队要改字体，就让 Roam 现场搭了个字形编辑器，几个人一起在线改完拿走文件；还有工程师搭了个简单的第一人称射击游戏，同事在办公室一起玩，有人临时想到一个新道具，「你只要提一句，大家刷新一下，所有人立刻都有了」。
- **底层是 Pi Durable**——Earendil 今年 10 月开源的、给长跑 Agent 用的「抗崩溃」框架，再加上内部一套叫 Chord 的系统。

Pi 家族现在是四个东西：**Pi AI**（跟各家推理接口打交道的 TypeScript 库）、**Pi Durable**（当库用的 Agent 框架）、**Pi CLI**（终端里的编码 Agent）、**Pi Roam**（这次的平台）。官方明说 Roam 不替代 CLI，而且 Roam 现在还没有终端界面。

![Pi Roam 多人协作拼图：代码 diff、矢量画布、收件箱与手机游戏，每个窗口都带多个协作者头像](../../../assets/images/blog/pi-roam-agent-os-2.webp)

*pi.dev/roam 上「craft anything, with anyone」那一栏的官方图：注意每个窗口右上角都挂着不止一个协作者头像。*

## 哪里免费，哪里要钱

Roam 开源，alpha 期间免费用。远程访问靠 Earendil 的可选服务 **Radius**：公开 alpha 阶段，**Radius Roaming 对所有用户免费**。Radius 之后会卖 Roaming、推理，未来还有存储和算力，alpha 之后怎么定价官方还没说。注意**模型推理费用从一开始就是另外一笔**，Roam 不含 token。

Earendil 是一家公益公司（PBC），CEO Colin Daymond Hanna 在发布信里说得很直白：「Radius 是我们赚钱的方式」，而 Pi「不依赖 Radius 也该一直好用」。

## 上线一天的数字

| 指标 | 数值 | 截止 |
|---|---|---|
| `earendil-works/pi` GitHub 星数 | 128,329（MIT，16,696 fork，v1.11.0） | 2026-12-22 |
| `pi-ai` 下载量 | 11 月中到 12 月中 6400 万次 | Earendil《Looking Ahead》 |
| Pi Durable 下载量 | 每周 240 万次 | CEO 对 TechCrunch |
| 种子轮 | 2500 万美元，USV / Accel / Balderton | 2026-12-21 |
| Hacker News 发布帖 | 871 分、246 条评论 | 2026-12-22 |

Earendil 于 2026 年 4 月从作者 Mario Zechner 手里接过 Pi。官方列出的使用/集成方包括 Cloudflare（Agents SDK）、DeepSeek（harness 适配器）、GitHub Next（Ace，跑在 Pi Durable 上）、Hugging Face、Salesforce、NVIDIA、Adobe 和 Shopify。

## 现在还没做到的（这部分比 demo 重要）

官方 alpha 清单写得相当坦白：

- **没有沙箱。**Agent 对它干活的机器有完整访问权限——「和你熟悉的 CLI yolo mode 一样」。角色管的是 Agent 在 Roam 里能动什么，不是它在 shell 里能动什么。
- **还没有备份、定时任务**；沙箱和调度都在路线图上。
- **Windows 版是实验性的**；没有 Linux 桌面 App（用网页版）。
- **Roam 没有终端界面。**

Hacker News 帖（871 分、246 评论）态度分裂：有人觉得这是协作式软件的好底子，也有人问「Agent 操作系统」到底指什么、Agent 在共享机器上有多大自由。Zeniteq 当天的总结也提到，发布材料讲了角色权限，但对文件系统、命令和凭据的隔离没说清。

## 对按 token 付钱的 API 用户意味着什么

Pi 一直卖的是「极简 + **不绑模型**」：README 说它是 minimal、extensible 的 Agent harness，能接 Anthropic、OpenAI、Google、DeepSeek、OpenRouter、本地模型，也能通过 `models.json` 接任何 OpenAI/Anthropic 兼容端点。TechCrunch 引用的一项研究里，同一个模型做同样的编码任务，Claude Code 的花费大约是 Pi 的两倍，成功率没有统计显著差异。

对 API 用户来说结论很简单：Roam 换的是**交互界面**，不是 token 账单。模型还是要你自己接、自己付。在 Poixe AI 这边是 `https://api.poixe.com/v1` 背后的 188 个模型 ID（2026-12-22 实测）、官方价 8 折、$5 起充——不管你是从 Pi CLI 调，还是在 Roam 的浏览器标签里调，模型 ID 都是同一套。`models.json` 的写法看[这篇 Pi CLI 配置指南](/blog/posts/zh/pi-cli-poixe-api/)。

## 参考来源

- Earendil《Pi Goes Roaming》（2026-12-21）：https://earendil.com/posts/pi-roam/
- Earendil《Announcing Pi Roam & Our Seed Round》：https://earendil.com/posts/announcing-roam-and-seed/
- Earendil《Looking Ahead》：https://earendil.com/posts/looking-ahead/
- Pi Roam 产品页：https://pi.dev/roam
- TechCrunch，Tim Fernholz（2026-12-21）：https://techcrunch.com/2026/12/21/earendil-releases-pi-roam-an-open-source-agentic-operating-system/
- Hacker News 讨论帖：https://news.ycombinator.com/item?id=50993391
- GitHub API `earendil-works/pi`（星数、许可证、pushed_at，2026-12-22 查询）：https://api.github.com/repos/earendil-works/pi
- Zeniteq《Pi Roam's Open-Source Agent OS Sparks Developer Debate》（2026-12-22）：https://www.zeniteq.com/news/pi-roam-s-open-source-agent-os-sparks-developer-debate-kt8tr2
- Poixe AI 模型列表与价格：https://api.poixe.com/v1/models · https://poixe.com/pricing

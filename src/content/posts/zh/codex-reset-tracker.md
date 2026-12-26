---
title: "Codex reset 时间怎么看：额度重置、banked reset 和 tracker 用法（2026 年 12 月）"
pubDatetime: 2026-12-26T08:20:00Z
modDatetime: 2026-12-26T08:20:00Z
description: "Codex 的 reset 不是定时刷新的。这篇讲清 reset 到底重置什么、global 和 banked reset 的区别、banked 的使用门槛、12 月已经发生的 5 次公共重置，以及几个 tracker 站该看哪一行字才算真的落地。"
tags: [codex, codex-cli, openai, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-reset-tracker-cover.png"
---

![Codex Reset Tracker 首页，2026 年 12 月 26 日截图](../../../assets/images/blog/codex-reset-tracker-cover.png)

*codexreset.dev，2026-12-26 16:00（北京时间）截图：今日重置「未确认」，近 30 天 5 次全球重置，平均间隔 7.2 天。*

搜「Codex reset」的人往往在等两件不同的事：自己账号的额度按固定窗口刷新，和 OpenAI 偶尔额外发的重置。前者在你的 Settings 里，后者才是各种 tracker 站统计的东西。2026 年 12 月刚好发得特别勤，所以得先把两件事分开。

## reset 到底重置了什么

OpenAI 帮助中心列了两种免费重置，共同点是：都**不**提高套餐额度，也**不**增加 credits。

| | Global（全局）重置 | Banked（存起来）重置 |
|---|---|---|
| 怎么拿到 | OpenAI 选定账号和额度，自动生效 | 存进账号，到期或你手动用掉为止 |
| 你要做什么 | 什么都不用做 | 自己去兑换 |
| 在哪看到 | 额度直接回满 | Settings → Usage 里出现「1 reset available」或「Full reset」 |
| 是套餐正常刷新吗 | 不是 | 不是 |

三个容易忽略的点：重置可能改变你下一次正常刷新的时间，用之前之后都要回 Settings → Usage 看一眼；一次重置只覆盖部分额度，卡片上会写明覆盖哪些；OpenAI 不公布时间表，帮助中心把免费重置称为「discretionary promotional benefits, with no guaranteed availability or schedule」（PlanYield 于 12 月 24 日引用）。

## 12 月这一波重置

PlanYield 的公开记录从 10 月 7 日至今有 21 条：13 次 global、5 次 banked、3 次未标注类型。其中 14 次来自 10 月 7 日到 11 月 2 日的「28 天计划」。12 月新增 5 次：

| 时间（UTC） | 发生了什么 | 12-26 的状态 |
|---|---|---|
| 12-01 至 12-02 | 12-01 宣布、12-02 落地 | 已落地 |
| 12-02 至 12-03 | 12-02 宣布、12-03 落地 | 已落地 |
| 12-12 | 宣布并当天落地 | 已落地 |
| 12-19 | 12-19 宣布、12-20 落地 | 已落地 |
| 12-25 | Tibo（@thsottiaux）19:39 UTC 说「今天下午 1 点 PST 前落地」；22:49 UTC 又说「大部分已推送，明天 4pm PST 再发一次」 | 已落地 |
| 12-26 | 承诺的第二次，截止 16:00 PST（12-27 00:00 UTC） | 截至 16:00 CST 仍未确认 |

三个站 26 号说法不一致，是因为统计口径不同：codexreset.dev 显示「今日重置未确认」，近 30 天 5 次全球重置；LimitDigest 显示「已宣布、未确认」，注明 4pm PST 截止；ailimit.date 在 05:55 UTC 写着「今日未检测到新的公开重置」。都没错——一个在等确认帖，另两个统计的是公告。

![LimitDigest 的 Codex reset 页面，2026-12-26](../../../assets/images/blog/codex-reset-tracker-2.png)

*LimitDigest，2026-12-26：「已宣布、未确认」，截止 4pm PST，下面是 11 月 24 日以来的历次重置。*

## 你自己的重置时间怎么看

别用 tracker 查个人额度，它只知道公开公告。

- **桌面端 / 网页**：Settings → Usage（网页叫 Usage settings；手机端没有兑换入口）。
- **Codex CLI**：`/status` 显示 5 小时和每周两个窗口及重置时间；`/usage` 打开同一界面，有 banked reset 时会显示 **Redeem reset**。
- **百分比不等于消息数**：OpenAI 明确说剩余百分比「不能换算成固定的图片、报告、消息或 Voice 分钟数」。

12 月起，Plus、Pro、Business 的额度在 ChatGPT 和 Codex 之间**共用**，因此「Codex 额度用完」的含义也变了：

| 套餐 | 限额窗口 |
|---|---|
| Plus | 5 小时 + 每周 |
| Pro 100 / 200 / 500 | 只有每周 |
| Business Standard | 5 小时 + 每周 |
| Business Premium | 只有每周 |

Instant 的纯文字聊天不限量、也不计入额度（联网搜索、传文件、跑 Python 都不计）；高推理/高级模型、Voice、生图和 Codex 活动会计入。Plus 和 Business Standard 必须两个窗口都有剩余——5 小时的刷新不会补满每周额度。

## banked reset 怎么用

- 入口：桌面端 Settings → Usage & billing，网页 Usage settings，或 Codex CLI 的 `/usage` → **Redeem reset**。
- 帮助中心写明：即时重置的**购买通道已暂停**。
- 在 Usage settings 兑换 banked reset，至少要有一个被覆盖的额度剩余 **低于 80%**；到期前最后 48 小时内，只要任一被覆盖额度低于 100% 即可。
- 让助手代你用（桌面端打开「Allow your assistant to use resets」）时，主 5 小时或每周额度必须剩 **10% 以内**。

## 值得开的 tracker

- **codexreset.dev**：距上次公告的倒计时、粘贴 `/status` 在本地算自己的重置时间（标注 local only）、还有公开 API。
- **planyield.dev/limits/codex/resets**：带日期和 X 原帖的 CC BY 4.0 记录，每条标 announced / added / landed。
- **limitdigest.com/resets/codex**：各套餐窗口表 + 近 30 天额外重置次数。
- **ailimit.date/codex-reset**：每小时检查一次的状态页。

看状态词再行动：announced 只是有人说要发，landed 才是有后续帖子确认到账。

## 不想等重置怎么办

订阅额度按 OpenAI 的时间表走，按量计费的 API 没有「每周窗口」，只有余额。Codex CLI 可以指向任意 OpenAI 兼容的 base URL，包括 `https://api.poixe.com/v1`（配置见 [Codex CLI 接 Poixe](/blog/posts/zh/codex-cli-poixe-ai-setup/)）。2026-12-26 查 Poixe 模型列表为 188 个 ID，按官方价 8 折计费，$5 起充。没有 reset 倒计时，只有余额——写码多的那几周更省，用得少就不一定；算账见[费用对比](/blog/posts/zh/claude-code-vs-codex-cli-cost/)。

## 参考来源

- OpenAI 帮助中心 — How resets work in Codex：https://help.openai.com/en/articles/20001498-how-resets-work-in-codex（2026-12-26 读取）
- OpenAI 帮助中心 — ChatGPT 与 Codex 共用额度说明：https://help.openai.com/en/articles/20001625-understanding-chatgpt-and-codex-shared-usage-limits（2026-12-26 读取）
- PlanYield — Codex usage limit resets（21 条，2026-12-26 更新）：https://planyield.dev/limits/codex/resets/
- Codex Reset Tracker：https://codexreset.dev/（2026-12-26 16:00 CST 截图）
- LimitDigest — When does Codex reset?：https://limitdigest.com/resets/codex（2026-12-26 截图）
- AI Limit — Codex Reset：https://ailimit.date/codex-reset（2026-12-26 05:55 UTC 检查）
- Poixe 文档（Codex CLI 与 base URL）：https://docs.poixe.com/

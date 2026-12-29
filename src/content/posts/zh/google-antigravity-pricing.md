---
title: "Google Antigravity 价格 2027：免费版每周配额、AI Pro $19.99、Ultra $99.99 起，席位和 AI 积分怎么算"
pubDatetime: 2026-12-29T22:10:00Z
modDatetime: 2026-12-29T22:10:00Z
description: "Antigravity 没有单独订阅：$0 档每周配额 + 两个 Gemini 模型，Google AI Pro（$19.99）每 5 小时刷新并解锁 Gemini 4 Neon、Carbon 和 Orchestrator，Ultra $99.99 起。席位价、AI 积分、官方不公布的配额数字，以及 $19.99 按 8 折能买多少 Token。"
tags: [antigravity, google, pricing, gemini]
draft: false
ogImage: "../../../assets/images/blog/google-antigravity-pricing-cover.png"
---

![Google Antigravity 定价页个人套餐：$0、Google AI Pro $19.99、Google AI Ultra $99.99 起](../../../assets/images/blog/google-antigravity-pricing-cover.png)

*antigravity.google/pricing 个人标签页，2026 年 12 月 30 日（CST）截图。页面显示的是美国区 USD 价格，其他地区和税费会不同。*

「Antigravity 多少钱」这个问法其实有点偏：Google 没有单独卖 Antigravity 订阅。桌面 App、CLI（`agy`）、IDE 插件和手机端都能免费装，限流跟着登录的个人 Google 账号所持有的 Google AI 套餐走。所以真正要算的是：你已经在付哪一档 Google AI，或者按 Token 计费的 Key 是不是更适合你的用法。

下面把 **2026 年 12 月 30 日**的价目表一次列完，数字取自官方定价页、Plans 文档和 Google 自己的 Antigravity 博客。

## 一表看完所有档位

| 套餐 | 价格（USD） | 配额刷新 | 包含模型 |
|---|---|---|---|
| Individual（免费） | $0 | 每周限流 | Gemini Helium、Gemini Hydrogen |
| Google AI Pro | $19.99/月 | 每 5 小时，另有更高的每周上限 | Gemini Neon、Carbon、Helium、Hydrogen、Orchestrator、Claude Sonnet 5.5 / Opus 5.5（thinking） |
| Google AI Ultra | $99.99/月起 | 每 5 小时，最高的 5 小时和每周上限 | Pro 全部，外加完整第三方合作模型 |
| Gemini Team Standard | 每席位 $20/月起（按年计费，月付 $25） | 每用户限额，最多 200 席位 | 前沿 Gemini 与 Orchestrator；Claude 默认关闭，走预付费积分 |
| Gemini Team Premium | 每席位 $100/月起（按年计费，月付 $125） | 用量是 Standard 的 5 倍 | 同 Standard |
| Pay as you go | $0 席位费 + 预付费积分 | 无席位授权；需要 Workspace 账号并由管理员开通 | Gemini 与 Orchestrator；Claude 用预付费积分 |
| Gemini Enterprise | $30/席位/月起（按年计费），或 $0 席位费纯按量 | 池化配额与消费上限 | Gemini 与 Orchestrator；Claude 需管理员开通后按 Token 计费 |

两个容易踩的点：个人账号的 **Google AI Plus** 在官方文档里和 Free 放在同一行——同样的每周限流、同样两个模型、没有 AI 积分超额。其次免费档并不只是聊天：桌面 App、手机端、CLI、IDE 插件、Python SDK、并行后台代理、子代理、浏览器操作、Remote Control、Remote Agents 和定时任务都包含，独立 IDE 里的 Tab 补全不限量。

## Pro 和 Ultra 多花的钱买到什么

Pro 开始解锁前沿 Gemini 模型：Gemini 4 Neon、Gemini 4 Carbon，以及 **Orchestrator**——同一个任务里先让 Carbon 做规划，再交给 Hydrogen 跑日常执行。此外还有 `/boost` 深度推理、多代理协作、云端定时自动化，以及基础配额用完后可选配 AI 积分超额。

官方脚注里有一条很关键：**Claude Sonnet 5.5、Opus 5.5（thinking）仅在非试用的 Pro 订阅上提供**；普通免费试用和促销试用只有更低的试用权益和部分 Gemini 模型。

Ultra 从 $99.99/月起，模型清单和 Pro 一样，但拿到最高的 5 小时与每周上限，以及第三方合作模型的消费者级访问。符合条件的设备捆绑免费试用会直接拿到付费 Pro 权益，而不是试用限流。

## 多代理功能会加速消耗配额

12 月 16 日 Google Cloud 宣布 `/swarm` 和 Orchestrator 面向 Google Cloud 客户在 Antigravity 上线，同时上线的还有 Gemini 4 Neon。这两个东西都会改变配额消耗速度：

- **Orchestrator** 在 Google 自己的基准里达到接近 Carbon 的成功率，同时平均**少用约 24% 配额**、**快约 19%**。在 Gemini Enterprise 里它固定绑定 Gemini 4 Carbon（High）和 Gemini 4 Hydrogen（High）。
- **`/swarm`** 把任务拆给多个并行 worker，各自在独立的 Git worktree 里干活。官方文档提醒，并行和长任务消耗配额更快；某个 swarm 成员撞上限流后会暂停，不会在配额刷新后自动恢复。管理员可以用 `/teamwork` 在 App 和 CLI 里关掉 `/swarm`。

![Antigravity 文档 Plans and AI credits 页面里的套餐、刷新频率和模型对照表](../../../assets/images/blog/google-antigravity-pricing-2.png)

*antigravity.google/docs/plans，2026 年 12 月 30 日（CST）截图。「每周」「每 5 小时」「最高」是 Google 公布的仅有的配额数字。*

## AI 积分，以及官方不肯公布的配额数字

付费 Pro 和 Ultra 账号可以购买 AI 积分，在基础配额用完后继续调用；积分在所有个人端之间共享，按 Gemini Enterprise 的标准消费价扣费。超额默认是关的：App 里在 **Settings > Usage > Model Credits** 打开 **Enable AI credit overages**，CLI 里用 `/config` 切换。CLI 配置文件是 `~/.gemini/antigravity-cli/settings.json` 里的 `{"useG1Credits": true}`，`/credits` 和 `/usage` 可以看余额——状态栏会显示 `AI Credits: <N>`，低于 1,000 时变成警告。

Google **没有公布**的是「每周」或「5 小时」配额到底等于多少 Token。文档只写了限流主要取决于可用容量、用于防止滥用，跟每次提示的工作量成正比，并且「可能调整」。任何声称免费版或 Pro 每周能跑多少 Token 的博客，基本都是猜的。

## 更省钱的路径：API Key、按量付费、或中转

如果你用量不固定，买 Token 比买席位划算。官方有两条路：

- **自带 Gemini API Key**（个人账号）：在 App 的 **Settings > Models > API Keys** 里添加；CLI 则在 `~/.gemini/antigravity-cli/settings.json` 把 `modelProvider` 设为 `gemini`，再导出 `GEMINI_API_KEY`。CLI 还支持用 `GOOGLE_GEMINI_BASE_URL` 指向 Gemini 兼容端点——**只有 CLI 支持**，而且个人 Key 不能用于 Workspace 或 Enterprise 账号。详细配置见[Antigravity CLI API Key 怎么配](https://poixeai.github.io/blog/posts/zh/antigravity-cli-api-key/)。
- **Google Cloud 按量付费**：$0 席位费，通过 `aiplatform.googleapis.com` 按 Token 计费，适合需要 Cloud 条款与管理员控制的团队。

作为对比，同样这几个 Gemini 模型在 Poixe AI 上每百万 Token 的价格是官方标价的 8.0 折（即 80%、便宜 20%），$5 起充。快照：`api.poixe.com/v1/models`（当时 188 个模型 ID）与价目表，2026 年 12 月 30 日。

| 模型 | Google 官方价（输入 / 输出） | Poixe 8.0 折（输入 / 输出） | $19.99 能买（输入 / 输出） |
|---|---:|---:|---:|
| Gemini 4 Neon | $3.00 / $15.00 | $2.40 / $12.00 | 8.33M / 1.67M Token |
| Gemini Helium | $1.50 / $7.50 | $1.20 / $6.00 | 16.66M / 3.33M Token |
| Gemini 4 Carbon | $4.00 / $20.00 | $3.20 / $16.00 | 6.25M / 1.25M Token |
| Claude Sonnet 5.5 | $2.00 / $10.00 | $1.60 / $8.00 | 12.49M / 2.50M Token |

缓存读取更便宜（8 折后 Gemini 4 Neon $0.12、Helium $0.06 每百万 Token），这点对 Antigravity 这类每轮都重发长上下文的 Agent 很重要。

## 和 Claude Code 席位比一比

Anthropic 的账更简单：Claude Pro 年付 $17/月（一次付 $200）、月付 $20，含 Claude Code；Max $100/月；原来的 Max 20x 现在叫 Ultra，$200/月。Antigravity 的 $19.99 Google AI Pro 是最接近的一档，区别在于捆绑的编程 Agent 是 Gemini 家的，而 Antigravity 里能选到的 Claude 是 5.5 代（Sonnet 5.5 和 Opus 5.5 thinking），不是 Anthropic 自家套餐上的 5.6。

## 值得读两遍的细节

- **试用不等于付费档。** 普通和促销 Pro 试用配额更低、模型更少；Neon、Carbon、Orchestrator 和 Claude 都是付费权益。
- **计费周期让团队价差 25%。** Team Standard 年付每席位 $20、月付 $25；Team Premium 年付 $100、月付 $125。
- **团队里的 Claude 要单独付费。** Team 套餐默认关闭第三方模型，需要在 Gemini Admin Console 里由管理员开通预付费积分，试用期不可用。
- **Antigravity 不单卖。** Google AI Pro 到期后，App 和 CLI 会退回免费每周档。
- **Ultra 是「起」。** 上面还有更高的 20x 档，做预算前先在 Google One 升级页确认。

## 参考来源

- Google Antigravity 定价页：https://antigravity.google/pricing
- Antigravity 文档，Plans and AI credits：https://antigravity.google/docs/plans/
- Antigravity 文档，Authenticate（API Key 模式、`GOOGLE_GEMINI_BASE_URL`）：https://antigravity.google/docs/install/?tab=cli
- Google Cloud 博客，Run Swarm and Orchestrator in Antigravity as a team（2026 年 12 月 16 日）：https://cloud.google.com/blog/topics/developers-practitioners/run-swarm-and-orchestrator-in-antigravity-as-a-team
- Google Antigravity 博客，Gemini 4 Carbon and /swarm：https://antigravity.google/blog/gemini-4-carbon-in-google-antigravity
- Claude 套餐价格：https://www.claude.com/pricing/pro · https://claude.com/changelog/ultra-plan
- Poixe AI 模型与价格（188 个 ID，8.0 折，2026-12-30 核对）：https://api.poixe.com/v1/models · https://poixe.com/pricing

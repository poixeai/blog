---
title: "Google AI Ultra 能接进 OpenCode、Amp、Pi 了：单独月度额度跑 Gemini 4，2027 年 1 月 9 日前是试点（2026）"
pubDatetime: 2026-12-25T11:09:00Z
modDatetime: 2026-12-25T11:09:00Z
description: "2026 年 12 月 9 日起，个人 Google AI Ultra 订阅者在 Amp、fx、Hermes Agent、omp、OpenClaw、OpenCode、Pi 七个编程 Agent 里获得额外月度额度，可跑 Gemini 4 Neon/Carbon/Hydrogen/Helium，且完全不占用 Antigravity 和 Gemini App 的用量。这里写清谁能用、怎么连、有哪些坑，以及试点结束后怎么换 API Key 更划算。"
tags: [google-ai-ultra, gemini, coding-agents, opencode, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/google-ai-ultra-coding-agents-cover.png"
---

![Google AI Ultra 横幅：在合规编程 Agent 中直接使用 Gemini 4（OpenCode、Hermes Agent、OpenClaw、Amp、Pi、omp、fx from Vercel）](../../../assets/images/blog/google-ai-ultra-coding-agents-cover.png)

*Google 的试点公告图（2026 年 12 月 9 日），首批 7 个第三方编程 Agent。*

从 **2026 年 12 月 9 日**起，个人的 Google AI Ultra 订阅第一次可以「登进」第三方编程 Agent：在固定 30 天、**持续到 2027 年 1 月 9 日**的试点期内，Ultra 订阅者获得一份**额外月度额度**，可在 7 个官方白名单应用里调用 Gemini 4——**Amp、fx from Vercel、Hermes Agent、omp、OpenClaw、OpenCode、Pi**，并且**完全不占用** Gemini App、Google AI Studio 和 Google Antigravity 的现有用量。

真正值钱的不是折扣，而是「第二个额度池」：你在 OpenCode 里烧额度，不会动到 Antigravity 那一周的份。

## 谁能用

| 套餐 / 账号 | 试点内可用 | 怎么拿到 |
|---|---|---|
| Google AI Ultra（个人订阅，或家庭组的付费管理员） | 可以 | 在应用的模型提供商设置里连接 |
| Google AI Ultra 家庭组被邀请成员 | 不行 | 只有付费管理员能连；否则单独开一个个人 Ultra，或换 Gemini API Key |
| Google AI Pro / AI Plus | 不行 | 升级 Ultra，或换 Gemini API Key |
| Workspace / Education / Ultra for Business | 不行 | 用带 Cloud Billing 的付费 Gemini API Key |

账号必须是个人 `@gmail.com`、年龄验证 18+，且所在地同时支持 Google AI Ultra 与 Gemini API。没有等候名单，符合条件直接连。

## 能用哪些 Gemini 4 模型

| 模型 | 模型 ID | 官方定位 |
|---|---|---|
| Gemini Helium | `gemini-helium` | 日常交互式写代码、并行子 Agent 的主力 |
| Gemini Neon | `gemini-4-neon` | 深度推理，端到端完成任务 |
| Gemini Carbon | `gemini-4-carbon` | 最强推理，长周期项目与深度调试 |
| Gemini Hydrogen | `gemini-4-hydrogen` | 日常编码和 Agent 循环的速度型 |
| Gemini 3.5 Flash-Lite | `gemini-flash-lite-latest`、`gemini-3.5-flash-lite` | 低延迟搜索与轻量后台任务 |

公告贴列的是 Neon、Carbon、Hydrogen 和 3.5 Flash-Lite，文档页多了 `gemini-helium`。**所有模型、所有 7 个应用共用同一个月度池**，大推理模型掉得更快。官方建议：每个任务开新会话，日常活用 Helium、Hydrogen 或 Flash-Lite。

![Google AI Studio 文档页截图：AI Ultra 编程 Agent 试点，列出 Amp、fx、Hermes Agent、omp、OpenClaw、OpenCode](../../../assets/images/blog/google-ai-ultra-coding-agents-2.png)

*官方文档页（2026-12-25 截图）里的合规编程 Agent 列表。*

## 怎么连（和 7 天要重连的坑）

1. 打开合规 Agent 的模型提供商设置，选 **Google AI Ultra plan**（有的 CLI 写成「Sign in with Google (AI Ultra)」或「Continue with Google」）。
2. 系统浏览器弹出，选绑定了 Ultra 订阅的个人 Google 账号。
3. 确认同意页上是这个应用自己的名字和 logo（不是 Antigravity 的），点 **Connect**。授权范围只有推理。
4. 回到应用，在 Google AI Ultra plan 下挑一个 Gemini 模型。

在服务器上跑有两个必踩的点：

- **连接会话绑定在当前机器上。** 把保存下来的凭据文件拷到别的机器不管用。远程 SSH 或 devbox 上要在那台机器上执行连接命令并转发回调端口（`ssh -L <端口>:127.0.0.1:<端口>`），或者本机打开打印出来的链接，把最后的 `http://127.0.0.1:...` 回调 URL 粘回远程终端。
- **每 7 天要重连一次**（`invalid_grant` / `invalid_dpop_proof`）。机器时钟偏差也会让校验失败，记得开 NTP。

断开方式：应用里选「Sign out on this device」或「Disconnect Google Account」，也可以在 Google 账号的第三方连接页删除。断开后新请求立刻被拒。

## 连上之后「没有」什么

只有推理权限，文档写得很清楚：

- 不会共享 Gmail、Drive、Google Chat、Gemini App 对话、Cloud Billing 或 API Key。
- **不支持搜索接地（`google_search`）、服务端 Deep Research、File Search、生图、TTS。** 用到这些功能会回 `400`、`403` 或零额度的 `429`，要换 Gemini API Key。
- 请求走 Gemini API 的**未付费**条款：提示词、代码上下文、工具调用和回复**可能被记录**用于改进 Google 产品。涉密或受监管的企业代码不要走个人 Ultra，用带 Cloud Billing 的付费 Key。
- 月度额度**没有公开数字**（只写「试点配额限制」），另外还有 1 分钟突发限流，额度没花完也可能短时 429。剩余额度在应用里看（`/usage` 或 `/status`）。

## 什么时候直接买 API Key 更划算

如果你本来就在付 Ultra，这算白送的额度；但它不是买 Ultra 的理由，而且 1 月 9 日试点就结束。试点结束或月度池用完，Google 给的方案就是**接 Gemini API Key**，顺便还能在 AI Studio 领订阅自带的每月 Google Cloud 抵扣额度（Google AI plans 页写的是 Ultra 5x 每月 $40、Ultra 20x 每月 $100）。

按量计费官方价 vs Poixe AI 8 折（美元 / 百万 Token，2026-12-25 核对）：

| 模型 | Google 官方（入 / 缓存 / 出） | Poixe 8 折（入 / 缓存 / 出） |
|---|---|---|
| `gemini-4-carbon` | $4.00 / $0.20 / $20.00 | $3.20 / $0.16 / $16.00 |
| `gemini-4-neon` | $3.00 / $0.15 / $15.00 | $2.40 / $0.12 / $12.00 |
| `gemini-4-hydrogen` | $1.50 / $0.075 / $7.50 | $1.20 / $0.06 / $6.00 |
| `gemini-helium` | $1.50 / $0.075 / $7.50 | $1.20 / $0.06 / $6.00 |

Poixe 上这四个 ID 都在 `/v1/models`（2026-12-25 共 188 个模型），同样是官方价 8 折，OpenAI 兼容入口 `https://api.poixe.com/v1`，Anthropic 风格入口 `https://api.poixe.com`（不带 `/v1`），$5 起充。所以结论很直接：**试点额度用完之前用它，用完就把同一个 Agent 换成 API Key**（Google 官方或聚合平台都行），而不是再买一份订阅。

## 坑

- **不要复用 Antigravity 登录或非官方插件。** 公告和文档都警告：在第三方 Agent 里复用 Antigravity 的 OAuth token、非官方插件或代理，违反 Antigravity 条款，可能**永久失去这个功能**，还可能被暂停 Antigravity 访问。
- **白名单外的应用不行。** 只有 Amp、fx、Hermes Agent、omp、OpenClaw、OpenCode、Pi，其它工具一律用 API Key。
- **家庭组成员连不上**，哪怕自己另外有 Ultra，只要同时是家庭组非付费成员，同意页也可能被拦。
- **报「User location is not supported」(400)** 通常是 VPN/代理出口落到了 Ultra 或 Gemini API 不支持的地区。
- **报「Model isn't supported」(400)** 是应用请求了试点清单之外的模型，先升级应用，再从上表五个里挑。

## 常见问题

**要额外付费吗？** 试点期内除了你已有的个人 Ultra 订阅，Google 不收额外费用；应用自己的托管或付费功能仍可能单独收费。

**会占用 Antigravity 额度吗？** 不会。第三方用量走一份单独的额外月度额度，用完也不会影响 Antigravity、Gemini App 和 AI Studio。

**2027 年 1 月 10 日之后呢？** 固定 30 天试点结束。要继续在这些 Agent 里用 Gemini，就接 Gemini API Key（并可领取套餐附带的每月 API 抵扣额度）。

**远程 devbox / CI 能用吗？** 能连，但连接绑定机器且 7 天过期，CI 里不合适，直接上 API Key。

**Google AI Pro 能用吗？** 不能。试点只针对个人 Google AI Ultra，Pro、Plus、家庭组成员、Workspace 账号都不行。

## 参考来源

- [Google 官方博客 — Try your Google AI Ultra plan in eligible coding agents（2026-12-09）](https://blog.google/innovation-and-ai/technology/developers-tools/google-ai-ultra-eligible-coding-agents/)（试点日期、7 个应用、额外月度额度、连接流程、权限、模型清单）
- [Google AI Studio 文档 — Use your Google AI Ultra plan in eligible coding agents](https://aistudio.google.com/docs/google-ai-plan-in-other-apps)（资费表、模型 ID、远程 SSH 说明、7 天重连、不支持的功能、数据条款、排错），2026-12-25 抓取
- [Google AI Studio 文档 — Google AI plans](https://aistudio.google.com/docs/google-ai-plans)（每月 API 抵扣额度：Ultra 5x $40 / Ultra 20x $100），2026-12-25 抓取
- Poixe AI `price_v2` 接口（`gemini/default/gemini-4-carbon|neon|hydrogen|helium`，`level_config 2000 = 0.8`）与 [`/v1/models`](https://api.poixe.com/v1/models)（188 个），2026-12-25 核对
- [Gemini API 定价页](https://ai.google.dev/gemini-api/docs/pricing)（Gemini Carbon $4.00/$0.20/$20.00、Neon $3.00/$0.15/$15.00、Helium 与 Hydrogen $1.50/$0.075/$7.50 每百万 Token），2026-12-25 抓取
- [Poixe AI 价格页](https://poixe.com/pricing) 与 [文档](https://docs.poixe.com)

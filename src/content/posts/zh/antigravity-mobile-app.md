---
title: "Antigravity 手机端 App 上线：iOS 26 / Android 14 门槛、Remote Control 配对步骤，以及手机上还做不了的事（2026 年 12 月）"
pubDatetime: 2026-12-22T02:30:00Z
modDatetime: 2026-12-22T02:30:00Z
description: "Google 在 2026 年 12 月 21 日发布 Antigravity 的 Android 与 iOS 原生 App：手机上可以跑 Remote Agents、Remote Control 配对、看 diff、批命令；终端、文件树、Git UI 和 Live Voice 仍然只在桌面与 CLI。这里列出系统版本、主机版本门槛、可用套餐与地区（EEA、英国、瑞士除外），以及默认 Turbo 权限这个坑。"
tags: [antigravity, google, mobile-app, ai-agents, remote-control]
draft: false
ogImage: "../../../assets/images/blog/antigravity-mobile-app-cover.jpg"
---

![Antigravity Mobile 在 iOS 与 Android 上运行云端 Agent 和 Review Changes diff 的界面](../../../assets/images/blog/antigravity-mobile-app-cover.jpg)

*Antigravity Mobile 的 iOS 与 Android 界面：左边是跑着的 Agent 任务，右边是语法高亮的 Review Changes diff。图片来源：Antigravity 官方文档。*

Google 在 **2026 年 12 月 21 日**发布了 **Antigravity 的 Android 与 iOS 原生 App**。官方博客的定位写得很直接：这是管理 Agent 的「mission control」——开工、盯着跑、审批，而不是把 IDE 塞进手机。想在地铁上改仓库的人可能要失望，文档里把手机上缺的东西列得很清楚。

下面按官方公告和两页官方文档，把能用的范围、版本门槛和几个坑理一遍。

## 两种跑法，先分清

| | Remote Agents | Remote Control |
|---|---|---|
| 任务跑在哪 | Google 托管的隔离云沙箱 | 你自己开着的 Antigravity 桌面 App、Googlebook 或 Antigravity CLI 主机 |
| 笔记本要不要开着 | 不用 | 要，主机必须在线 |
| 怎么连 | 在 App 里开 run，可选接 GitHub 仓库和分支 | 扫二维码、打开 `antigravity.google.com/r/` 链接，或在设备切换器里选 **Connect a Computer…** |
| 网络 | Google 云端 | 手机到主机的加密 WebRTC |

Remote Control 的配对默认带锁：Android 用生物识别或锁屏密码，iOS 用 Face ID、Touch ID 或设备密码，可以在 **Settings → Connected machines** 里改。

## 安装前的硬门槛

- **Android 14 / API 34 及以上。**
- **iOS 26 / iPadOS 26 及以上。**
- **Remote Control 主机版本：** 桌面 App **2.11.0+**（工作账号 **2.40.0+**），Googlebook **2026.11.30+**，Antigravity CLI **1.1.18+**（工作账号 **1.5.28+**）。低于这些版本连不上。Google Play 上同一个 listing（`com.google.android.apps.antigravity`）也提供 Googlebook 桌面版，商店会按设备形态自动匹配。

## 第一次从手机开跑

1. 装好 App，用个人 Google 账号（`@gmail.com`）或合格的 Google Workspace 账号登录，onboarding 时点 **Turn on notifications**。
2. Home 仪表盘点底部输入框；设备选择器里保持 **Remote** 就是在云端跑，要用 Remote Control 就打开设备切换器配对自己的主机。
3. 选 Remote Agents 时，可以选项目（个人账号在 App 内 OAuth 连 GitHub），也可以不选项目直接开跑；按需选模型、思考档位和权限预设，最多附 10 个文件或照片（每个 ≤ 8 MiB），发送。
4. 然后就可以放下手机：只有 Agent 需要你输入或跑完时才推送。

![Antigravity Mobile 在 iOS 与 Android 上的欢迎页：云端 Agent、实时 diff、由你审批](../../../assets/images/blog/antigravity-mobile-app-2.jpg)

*Antigravity Mobile 的欢迎页：云端 Agent 或远程控制、实时查看步骤与 diff、发布前由你审批。图片来源：Antigravity 官方文档。*

## 手机上能做什么、不能做什么

| 能力 | 手机端 | 桌面 / CLI |
|---|---|---|
| 实时仪表盘，按状态或项目分组，可筛 **Needs you** | 有 | 有 |
| Remote Agents 与 Remote Control、扫码配对、分支与 worktree 选择 | 有 | 有 |
| **Review Changes** diff、HTML/SVG/PDF/视频预览、交互式 HTML 与 `localhost` 预览 | 有 | 有 |
| 逐条批准或拒绝终端命令、回答澄清问题 | 有 | 有 |
| skills 命令、`@` 提及、`/` 命令、语音听写 | 有 | 有 |
| 子 Agent 与 Swarm 看板（只读 transcript、可停止） | 有 | 有 |
| 模型与思考档位（Low 到 Max，视模型支持） | 有 | 有 |
| 文件树、终端、Git UI | **没有** | 有 |
| Live Voice 模式 | **没有**（只有输入框听写） | 有 |
| 改 rules、MCP、hooks、forks | **没有** | 有 |

通知分两条通道：**Needs you**（要提问或要审批）和 **Finished runs**。锁屏上审批摘要和提示内容默认被遮盖，解锁后才看得到代码和仓库名。

## 谁能用，哪里用不了

- **个人套餐全系可用：** Free、Google AI Plus、Google AI Pro、Google AI Ultra 都能用 Remote Agents，Pro 和 Ultra 用量上限更高、可用模型更多。
- **工作账号：** 合格的 Google Workspace 账号在 **Android** 上可用，iOS/iPadOS 官方写的是即将；托管远程 Agent 需要管理员开通。Remote Agents 上的 GitHub 仓库连接和 OAuth Marketplace 插件要个人 Google 账号。
- **不可用：** Gemini Enterprise 账号不能用。
- **地区：** 与 Antigravity 支持范围一致，但 **EEA、英国、瑞士**（含相关属地）除外。

## 几个容易踩的坑

1. **远程运行默认是 Turbo。** 新开的 Remote 运行权限预设是 **Turbo**，Agent 不会停下来问你。想先审批再执行，去 Settings → Permissions 改成 **Request review**。
2. **先升主机端。** 桌面 App 低于 2.11.0、Googlebook 低于 2026.11.30、CLI 低于 1.1.18 时，Remote Control 直接配不上。
3. **系统底线很硬。** Android 13 或 iOS 18 的机器没有回退版本可用。
4. **手机是拿来盯进度和审批的。** 看 diff、批命令、回答问题都顺手；一旦需要终端、文件树或 Git UI，还是得回电脑。

## 只想用模型的话

Antigravity 里的运行走的是 Google 套餐额度。想在自己的脚本或 Agent 里用同档模型，[Poixe AI](https://poixe.com/pricing) 用一个 key 提供 186 个模型 ID（2026 年 12 月 22 日核过），列表价 8 折，$5 起充。调用走 OpenAI 兼容的 `https://api.poixe.com/v1/chat/completions`，或 Gemini 原生的 `https://api.poixe.com/v1beta/models/<model>:generateContent`（带 `x-goog-api-key` 头）。这是按量计费的独立路径，不能拿来给 Antigravity 的套餐额度续命。

**一句话：** 手机端是个称职的审批和盯盘工具——终端、文件树、Git UI 都在桌面；装之前改成 Request review、把主机升到新版、确认地区和套餐合格。

## 参考来源

- Google Antigravity Blog, "Introducing Google Antigravity on Android and iOS"（2026-12-21）：https://antigravity.google/blog/antigravity-mobile/
- Antigravity Docs, "Antigravity Mobile overview"：https://antigravity.google/docs/mobile/overview/
- Antigravity Docs, "Get started with Antigravity Mobile"：https://antigravity.google/docs/mobile/getting-started/
- Poixe AI 定价与模型列表（186 个模型 ID，2026-12-22 核对）：https://poixe.com/pricing

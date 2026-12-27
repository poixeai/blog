---
title: "Claude Code / Codex 装上安卓官方插件：40 多个技能包、Compose 截图、崩溃日志，怎么装怎么用"
pubDatetime: 2026-12-27T22:20:00Z
modDatetime: 2026-12-27T22:20:00Z
description: "Google 12 月 15 日更新 Android CLI，给 Claude Code、Codex、Antigravity 出了官方插件，还加了 android preview、signals、profiler、analyze、input 这些命令和 40 多个技能包。两行安装命令、每个命令返回什么、官方给的 77% 和 5.5 倍是什么口径，以及怎么让它跑在更便宜的 key 上。"
tags: [claude-code, codex, android, agent-tools, skills]
draft: false
ogImage: "../../../assets/images/blog/android-cli-claude-code-plugin-cover.webp"
---

![Android Developers 博客头图：Android CLI 和 skills 的新变化](../../../assets/images/blog/android-cli-claude-code-plugin-cover.webp)

*Android Developers 博客 2026 年 12 月 15 日那篇更新的头图。来源：developer.android.com。*

到 2026 年，写安卓早就不是“聊天窗口加个终端”了。Android CLI 5 月发了 1.0，**12 月 15 日**这次更新直接变成了你让编程 Agent 装的插件：Google 给 **Claude Code、OpenAI Codex 和自家 Antigravity 都做了官方插件**，同时把 Android skills 仓库加到 **40 多个技能、覆盖 20 个安卓领域**。如果你用 Claude Code 写安卓，这次就是两行命令的事。

## 怎么装

```bash
# Claude Code
claude plugin marketplace add android/android-cli-plugin
claude plugin install android-cli@android-cli-plugin

# OpenAI Codex
codex plugin marketplace add android/android-cli-plugin
codex plugin add android-cli@android-cli-plugin
```

在 Claude Code 会话里就写 `/plugin marketplace add android/android-cli-plugin`，再 `/plugin install android-cli@android-cli-plugin`。Antigravity 是 `agy plugin install android-cli-plugin@antigravity-plugins-official`，或者走界面 **Customizations > Build with Google**。三个插件装的东西都一样：一个叫 `android-cli` 的 skill。

![Claude Code 里 Android CLI 插件显示已安装并启用](../../../assets/images/blog/android-cli-claude-code-plugin-2.png)

*Google 自己放的截图：装完以后插件管理器显示「Installed Android CLI. Plugin is now active.」，作者 Google / Android，组件是 Skills: android-cli。来源：developer.android.com。*

## 插件到底把什么交给了 Agent

Android CLI 是 Google 的“给 Agent 用的命令行”：命令语义化、输出结构化，让模型不用猜参数、不用浪费回合。插件把这套工具直接接进 Agent，于是它能建工程、管虚拟设备、看实时 UI 布局、跑 Journeys，还能查官方 Android 知识库。

12 月这次更新加了六个东西，每个官方都配了个数字：

| 命令 | 干什么 | 官方口径 |
| :--- | :--- | :--- |
| `android preview` | 把 Jetpack Compose 的 Preview 渲染成 PNG（`android preview render --fqn <name>`，`--component-tree` 出 JSON），不用模拟器也不用 IDE | 内部评测里 UI 任务**快了 77%** |
| `android signals` | 把 Firebase Crashlytics 拉进 Agent 上下文：`crashes list`、`facets`、`samples`、`describe --include=stack`；`heaps list/describe/download` 把 OOM 堆转储转成 Perfetto trace | — |
| `android device remote` | 通过 Device Streaming 真机预约：`projects`、`models`、`create` | — |
| `android device hub` | 桌面窗口，直接镜像和控制 adb 连接的设备 | — |
| `android input` | 用 `'text=Submit'` 这种语义化无障碍选择器点、滑、输入，不靠坐标猜 | 任务执行**快 25%** |
| `android profiler` / `android analyze` | 录 Perfetto `systemtrace`、抓 JVM 堆转储；一次扫 .apk/.aab/.aar/.jar 报 DEX 体积和 R8 优化 | 比手动多步检查**少 5.5 倍输出 token** |

最后一个数字是按 token 付费的人最该看的：一次构建的报告本来就长，让 Agent 分几十轮去读才是最贵的读法。

## 40 多个技能包里有什么

Skill 就是任务匹配时加载的 Markdown 指令包。官方说现在有 **20 个安卓领域、40 多个技能**，包括：

- `android-permissions-security`、`android-jni-security`、`anr-audit-and-fix`：权限、原生代码、ANR 的排查修复
- `jetpack-compose-performance`：按布局、动画、状态等七类检查多余重组和反向写入；Google 说 Photos 和 Health 团队已经在代码评审里跑它
- `ios-to-android`、`adaptive`、`wear-widgets`、`glance-canonical-layouts`、`glance-appwidget-updates-and-memory`
- `ink-app-builder`、`ink-custom-brush-builder`、`projected-hardware`、`android-for-cars-parked-apps`
- `mlkit-agent-api`、`litert-lm`、`litert-runtime`、`ml-kit-genai-decision`、`ml-kit-genai-embedding`
- `verified-email`、`phone-number-verification`、`credential-issuer`、`credential-holder`、`credential-verifier`

公告里单独点名的两个，可以单独装：

```bash
android skills add play-policy-insights      # 按 Play 政策审代码、清单和 SDK
android skills add jetpack-compose-performance
```

`play-policy-insights` 是被低估的那个。上架被拒一般不是因为代码编不过，而是数据安全声明和你打包进去的 SDK 对不上。上传前让 Agent 帮你对一遍，比再跑一次 lint 值钱。

## 用更便宜的 key 跑它

这些都不改变你为哪个模型付钱——插件是本地工具，token 还是走 Claude Code 或 Codex。想把账单压下来，两个 CLI 都能指到 OpenAI / Anthropic 兼容网关。比如 Poixe AI：2026-12-28 拉 `/v1/models` 共 **188 个模型 ID**，所有模型 **8 折**（价格乘 0.8），**$5 起充**，页面口径约 **106 个免费模型**。

- Claude Code：`ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 端点不加 `/v1`），加 `ANTHROPIC_API_KEY`
- Codex CLI：OpenAI 兼容地址用 `https://api.poixe.com/v1`

多一句提醒：`plugin marketplace add` 要拉 `android/android-cli-plugin` 仓库，人在国内的话这条命令需要代理，哪怕模型端点本身直连能用。

## 几个坑

- **百分比都是 Google 内部评测。** 77%、25%、5.5 倍是它们自己的任务集和硬件，方向是对的，幅度到你的仓库上会变。
- **两个命令要云账号登录。** `android signals` 要先 `android auth login` 并带 `--firebase-app`；`android device remote` 要有 Google Cloud 项目，还会消耗 Device Streaming 的额度，那是付费资源。
- **skill 救不了弱模型。** 它给的是正确的 API 名字和检查清单。把 `android preview` 交给小模型，它照样可能看不出布局有问题。
- **`android preview` 依赖 @Preview。** 页面没写 `@Preview` 函数就没东西可渲染，先给你关心的几个页面补上。
- **插件更新是手动的。** `claude plugin` 不会自动拉新版 `android-cli` skill，Google 再发更新得自己去 marketplace 看一眼。

## 参考来源

- Android Developers 博客，Compose Previews, Crashlytics signals, profiling, and 40+ skills — what's new in Android CLI and skills（2026-12-15）：https://developer.android.com/blog/posts/android-cli-skills-compose-previews-crashlytics-profiling
- Agent plugins 文档（各个 Agent 的安装命令）：https://developer.android.com/tools/agents/android-cli/agent-plugins
- Android CLI：https://developer.android.com/cli · Android skills 浏览：https://developer.android.com/tools/agents/android-skills/browse
- InfoQ 报道（2026-12-27）：https://infoq.com/news/2026/12/android-cli-skills-updates
- Poixe：https://poixe.com/pricing · https://docs.poixe.com · `GET https://api.poixe.com/v1/models`（2026-12-28，188 个 ID）

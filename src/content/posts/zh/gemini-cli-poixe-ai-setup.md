---
title: "Gemini CLI 接入 Poixe AI：改两个环境变量，不用 Google 账号登录"
pubDatetime: 2026-12-16T14:22:00Z
modDatetime: 2026-12-16T14:22:00Z
description: "用 GOOGLE_GEMINI_BASE_URL 和 GEMINI_API_KEY 把 Gemini CLI 指到 Poixe AI：安装、/auth 选 API Key、一次性命令，以及三个最容易卡住的坑。"
tags: [gemini-cli, api-gateway, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/gemini-cli-poixe-cover.png"
---

![Gemini CLI 终端界面](../../../assets/images/blog/gemini-cli-poixe-cover.png)

*Poixe 文档「Gemini CLI」页面的官方配图，2026-12-16 截取。*

Gemini CLI 是 Google 开源的终端编程代理：读代码库、改文件、执行命令，交互式 TUI 和脚本化（headless）两种用法都支持。它通过 HTTP 请求 Gemini 接口，所以只要换掉鉴权方式和请求地址，就能把它接到别的网关上去，其它使用习惯完全不变。

下面是按 Poixe 官方文档核对过的接法（2026-12-16）。

## 先准备这些

| 需要 | 说明 |
|---|---|
| Node.js | 版本以 Gemini CLI 官方文档为准 |
| 终端 | macOS / Linux / WSL，或 Windows PowerShell |
| 一个 Poixe 令牌 | 必须支持 **Google Gemini Content 协议** |
| 一个代码项目 | 建议是 Git 仓库 |

令牌在 Poixe 控制台创建，然后导出成环境变量即可。

## 安装

```bash
npm install -g @google/gemini-cli
gemini -v
gemini --help
```

## 配两个环境变量

macOS / Linux / WSL：

```bash
export GOOGLE_GEMINI_BASE_URL="https://api.poixe.com"
export GEMINI_API_KEY="$POIXE_API_KEY"
```

Windows PowerShell：

```powershell
setx GOOGLE_GEMINI_BASE_URL "https://api.poixe.com"
setx GEMINI_API_KEY "$env:POIXE_API_KEY"
```

想持久化（zsh）：

```bash
echo 'export GOOGLE_GEMINI_BASE_URL="https://api.poixe.com"' >> ~/.zshrc
echo 'export GEMINI_API_KEY="$POIXE_API_KEY"' >> ~/.zshrc
source ~/.zshrc
```

| 变量 | 填什么 | 为什么 |
|---|---|---|
| `GOOGLE_GEMINI_BASE_URL` | `https://api.poixe.com` | 只填域名，**不要带 `/v1beta`**；后面的 `/v1beta/models/<模型>:generateContent` 由 Gemini CLI 自己拼 |
| `GEMINI_API_KEY` | 你的 Poixe 令牌 | 以 `x-goog-api-key` 发出；令牌要开通 Gemini Content 协议 |

## 第一次运行

1. 启动：`gemini`
2. 输入 `/auth`，在「How would you like to authenticate for this project?」里选 **Use Gemini API Key**。
3. 试一句：

```bash
gemini "hi"
```

之后正常用就行：

```bash
cd ~/projects/my-app
gemini "扫一遍这个仓库，先讲清楚它干什么，再给一个最小方案加一个健康检查接口"
```

不去 TUI 也可以直接跑一次性命令，写脚本或者放自动化里都方便。

![Poixe 文档：Gemini CLI 接入页](../../../assets/images/blog/gemini-cli-poixe-docs.png)

*Poixe 文档「Gemini CLI」页（docs.poixe.com/cn/use-cases/code/gemini-cli），2026-12-16 截图。*

## 三个最容易踩的坑

| 症状 | 原因 | 解决 |
|---|---|---|
| 还让你登录，或者说没权限 | 之前走过官方登录流程，登录态还在；或者环境变量没进当前 shell | 确认两个变量都在，重开终端；文档建议直接用 API Key 方式 |
| 请求全 404 | `GOOGLE_GEMINI_BASE_URL` 后面多写了 `/v1beta` 或 `/v1` | 改成纯域名 `https://api.poixe.com` |
| 401 / 协议不支持 | 令牌没开 Gemini Content 协议，或 `$POIXE_API_KEY` 是在别的 shell 里导出的 | 建一个开通该协议的令牌，重新导出 |

## 两点要知道

**权限是真的。** Gemini CLI 能读写、能执行。只在信任的仓库里用，删文件、批量改动、跑脚本这类操作一步步确认。任务有风险就让它先出计划和 diff，再决定要不要执行。

**网关有取舍。** Poixe 是转发层，在稳定性、风控、计费和工具能力上有自己的工程取舍。某个能力不可用或表现不一样时，先翻文档里的「与官方接口的差异」，别急着怀疑自己配错了。

## 适合谁

已经在用多模型中转的话，让 Gemini CLI 也走同一个网关，意味着终端里的 Claude Code、Codex CLI 和它共用一套令牌、一份账单。CLI 你可以照旧用，模型清单也不用绑在单一厂商账号上。

## 参考来源

- [Poixe 文档 — Gemini CLI](https://docs.poixe.com/cn/use-cases/code/gemini-cli)（2026-12-16 核对）
- [Poixe 文档 — Google Gemini Content 协议](https://docs.poixe.com/cn/api-reference/text-api/google-gemini-content/overview)
- [Poixe 文档 — 接口地址](https://docs.poixe.com/cn/api-reference/introduction/base-url)
- [Gemini CLI 官方仓库](https://github.com/google-gemini/gemini-cli)

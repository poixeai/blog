---
title: "Google AI Studio 免费部署 App：从 Codex、Claude Code 发布，10 个免费额度、谁能用、谁付模型钱（2026 年 12 月）"
pubDatetime: 2026-12-28T08:15:00Z
modDatetime: 2026-12-28T08:15:00Z
description: "12 月 27 日 Logan Kilpatrick 说以后能在 Codex、Claude Code、OpenCode、Antigravity 里直接部署到 Google AI Studio，完全免费——但还没有文档和日期。今天能用的是什么：Starter Tier 10 个 Cloud Run App、.ai.studio 地址、不要账单账号、哪些账号被排除、Gemini 调用算谁的钱。"
tags: [google-ai-studio, deploy, cloud-run, coding-agents, vibecoding]
draft: false
ogImage: "../../../assets/images/blog/google-ai-studio-deploy-codex-claude-code-cover.png"
---

![Google AI Studio 博客头图：最多发布 10 个 App](../../../assets/images/blog/google-ai-studio-deploy-codex-claude-code-cover.png)

*Google 2026 年 12 月 15 日博客的配图：「免费发布最多 10 个 App」。图片来源：developers.googleblog.com。*

**2026 年 12 月 27 日**，在 Gemini 和 AI Studio 团队工作的 Logan Kilpatrick 在 X 上发了一条：

> "You will soon be able to deploy to @GoogleAIStudio from the (coding) agent of your choice (Antigravity, Codex, Claude Code, Open Code, etc) completely for free!! Stay tuned, in early access testing now, but can't wait for this to land : )"

这是一条预告，不是发布页。它点了 OpenAI 的 Codex、Anthropic 的 Claude Code 和 Google 自家的 Antigravity，说「completely for free」，说「早期测试中」，但没给日期、没给步骤、没给额度；截至 12 月 28 日，AI Studio 的更新日志和发布文档里都还没提这件事。所以下面讲的是今天真实能用的东西，以及这个「免费」到底覆盖什么。

## 「部署到 Google AI Studio」现在指什么

![Google AI Studio 文档：发布选项与 Starter Tier 限制](../../../assets/images/blog/google-ai-studio-deploy-codex-claude-code-2.png)

*AI Studio 发布文档：符合条件的账号可在 Starter Tier 免费发布最多 10 个全栈 App，不用建 Cloud 项目、不用绑账单。截图：aistudio.google.com/docs/aistudio-deploying，2026-12-28。*

今天只有在 AI Studio 的 **Build 模式**里能发布：

1. 打开 Build 里的 App，点右上角 **Publish**。
2. 有 **Get started** 就点，确认项目，点 **Continue**。
3. 选免费地址（可以自己填 `xxx.ai.studio` 子域名），点 **Continue with free URL**，再点 **Publish your app**。

发布后 AI Studio 会把 App 作为 Cloud Run 服务跑起来，给一个公开的 HTTPS 地址。**12 月 15 日** Google 把免费上限从 2 个提到 **10 个**，同批更新还有 Firestore 在线编辑和 Analytics 面板。

## 免费额度到底给了什么

| Starter Tier 项目 | Google 文档口径 |
|---|---|
| 已发布 App | Starter Tier 项目下最多 **10 个** |
| 账单账号 | **不需要** |
| 地址 | 免费 `*.ai.studio` 子域名（唯一，先到先得） |
| 算力 | 单区域，每个服务 **最多 1 个实例**，空闲缩到 0 |
| 自定义域名 | 只有付费 Cloud 项目可以 |
| 存储/密钥 | 不含 Firebase Storage，不含 Secret Manager |
| 登录方式 | 仅 Google 登录、邮箱密码、匿名 |
| IAM | 不能改角色、不能建服务账号、不能开额外 Cloud API |
| 删除项目 | 不升级就不能删 Starter Tier 项目 |

**不符合条件**的情况：用 Google Workspace 账号登录（付费版、免费版、教育版、非营利版都算）；有正在用或**以前用过**的付费 Google Cloud 账单账号；账号活跃记录不够。Google 写明支持团队无法破例，唯一出路是绑账单走付费项目。

## 别人打开你的 App，算谁的钱

Kilpatrick 那条没说这个。发布本身免费，Gemini 调用不一定免费：

- 发布到 Cloud Run 时，AI Studio 会把你的 `GEMINI_API_KEY` 放进 App 的服务端环境，**上线后所有访客的请求都用你的 key**。
- 分享和发布产生的 API 调用计入你的用量额度。免费档模型在限额内不花钱，如果 App 调的是付费模型，账记在你头上。
- 用 Claude Code 或 Codex 写 App 的钱照旧归 Anthropic / OpenAI，和托管无关。

所以「完全免费」只能理解成**托管免费**，不是推理免费。

## Codex 或 Claude Code 今天能部署吗

不能通过 AI Studio 部署。12 月 28 日能走的只有两条路：

- **Cloud Run MCP server**：Google 有 MCP 服务让 Agent 部署到 Cloud Run，但用的是你自己的 Google Cloud 项目，需要 Cloud Billing 账号。
- **下载 ZIP** 自己找地方托管，然后在托管环境里配 `GEMINI_API_KEY`。

如果你用 Antigravity，它的 Remote Agents 已经能发布到同一个 Starter Tier（10 个 App 的上限和 `.cloud.run` 地址我们写在[那篇指南](/blog/posts/zh/antigravity-deploy-apps-cloud-run/)里了）。

四个提前要知道的坑：

1. **Workspace 账号直接出局**，工作或学校账号用不了 Starter Tier。
2. **以前绑过账单也不算符合条件**，不只是「现在有账单」。
3. **满 10 个就卡住**，要么下线一个，要么升级。
4. **在控制台删服务会留下孤儿地址**：要在 AI Studio 里删 App；只在 Cloud Run 控制台删服务，`.ai.studio` 的映射还在。

另外，后来再绑账单，Firestore 的每日共享配额不会自动放开，得进 Firebase 控制台点 **Upgrade database**。

## 只想用模型的话

托管是一回事，背后的模型是另一回事。[Poixe AI](https://poixe.com/pricing) 提供 OpenAI 兼容端点 `https://api.poixe.com/v1`（Anthropic Messages 用 `https://api.poixe.com`，不带 `/v1`），2026 年 12 月 28 日列出 **188 个模型 ID**、**官方价 8 折**、**$5** 起充——Gemini、Claude、GPT 和开源模型一个 key 全通，本地先把 App 原型跑起来再想怎么发布，比较省事。

## 参考来源

- [Logan Kilpatrick 的 X 帖，2026-12-27](https://x.com/OfficialLoganK/status/2137237622418530322)（[DigiAlps](https://digialps.com/deploy-google-ai-studio-coding-agents)、[GEroundtable](https://geroundtable.com/google-ai-studio-free-deploy-rival-coding-agents) 有引用全文）
- [Google AI Studio 文档 — Publish your app](https://aistudio.google.com/docs/aistudio-deploying)（2026-12-28 查阅）
- [Google AI Studio 文档 — Build apps](https://ai.google.dev/gemini-api/docs/aistudio-build-mode)（API key 处理，2026-12-28 查阅）
- [Google Developers Blog — Google AI Studio: Publish more, see your data, track usage](https://developers.googleblog.com/publish-more-apps-google-ai-studio)（2026-12-15）
- [Google AI Studio 更新日志](https://aistudio.google.com/docs/changelog)（2026-12-28 查阅，未提及 Agent 部署）
- [Poixe AI 价格页](https://poixe.com/pricing) 与 `https://api.poixe.com/v1/models`（188 个 ID，2026-12-28 查阅）

---
title: "Korus 上手：一个窗口同时跑 Codex、Claude Code、Cursor 和 Antigravity，模型自己接（2026 年 12 月）"
pubDatetime: 2026-12-19T17:05:00Z
modDatetime: 2026-12-19T17:05:00Z
description: "Korus 是 Witsy 作者的新项目：Apache-2.0 的桌面应用，把 Codex、Claude Code、Cursor、Antigravity 放进同一个工作区，带五阶段 Mission、按仓库隔离的 worktree 和 iPhone 伴侣端。v0.65.2 于 2026-12-18 发布，本文讲清它到底做什么、两套 provider home 怎么选、以及怎么和大模型中转 Key 配合。"
tags: [korus, coding-agents, claude-code, codex, tools]
draft: false
ogImage: "../../../assets/images/blog/korus-coding-agent-orchestrator-cover.png"
---

![Korus 官方演示：名为 Ship team invitations 的 Mission，跨两个仓库分配工单](../../../assets/images/blog/korus-coding-agent-orchestrator-cover.png)

*Korus 官方演示截图（来自 meetkorus.dev）：一个 Mission 正在两个仓库（`orbit-api`、`orbit-web`）里推进，三张工单完成了两张。*

如果你在桌面 AI 助手的圈子里混过一阵，Korus 背后的名字应该眼熟：它出自 Witsy 的作者——那个 2k star 的开源 Electron 助手。Witsy 这个项目基本算交棒了：witsyai.com 现在 301 跳转到 GitHub 仓库，最后一个版本 v3.5.2 是 2026 年 3 月发的，作者自己的 `nbonamy/witsy` 仓库 README 只剩一条横幅：“Meet Korus, from the creator of Witsy.”

Korus 本身很新、更新很勤：仓库 `Korus-Dev/korus`（Apache-2.0，TypeScript）2026 年 6 月才建，v0.65.2 发布于 2026-12-18，12-19 仓库还有推送；2026-12-20 查询时 star 数只有 4，属于非常早期的项目。

## Korus 到底是什么

官网自称“AI 编码 Agent 的 harness orchestrator”，术语翻译过来其实很简单：Korus 不卖模型、不收订阅，它把你电脑上已经装好的编码 CLI 包起来，给它们一个共享的工作区——并行 Agent、Git worktree、设计画板、定时自动化、代码审查流程、远程主机，还有一个 iPhone 伴侣端。

官网写得很直接：“No Korus subscription or per-agent fee. Provider subscriptions and API usage are separate.” 模型访问完全来自你自己连上的账号。

## 四个引擎，各自需要什么

| 引擎 | Korus 用的运行时 | 登录方式 |
|---|---|---|
| Codex | 已安装的 CLI，或 macOS 上的 ChatGPT 运行时 | 从 Korus 发起浏览器登录 |
| Claude Code | 已安装的 CLI，或 Korus 自带的运行时 | 从 Korus 复制一条命令去终端登录（Claude 订阅或 Anthropic Console 的 API 计费） |
| Cursor | 已安装的 Cursor CLI（只装编辑器不够） | 从 Korus 登录，沿用已有的 `~/.cursor` 配置 |
| Antigravity | Antigravity CLI `agy` 1.5.1 及以上 | Google 原生登录 |

Antigravity 文档直接给了安装命令：`curl -fsSL https://antigravity.google/cli/install.sh | bash`，之后用 `agy update` 保持更新。连上一个引擎并不会让其他引擎也通过验证——文档反复强调这一点，这也正是“我终端里明明能用”这类困惑的主要来源。

![Korus 文档 Provider guides：引擎表与两种对话配置选择](../../../assets/images/blog/korus-coding-agent-orchestrator-2.png)

*Korus 官方 Provider guides 页面：各引擎需要什么，以及 “Separate Korus chats” 和 “Use existing setup” 的区别（2026-12-20 截图）。*

## 独立聊天，还是沿用现有配置

这个选项决定了 Korus 是继承你的配置，还是从零开始：

| 选择 | 引擎的账号、对话和配置放在哪 |
|---|---|
| Separate Korus chats | `~/.korus/codex-home`、`~/.korus/claude-home`、`~/.korus/antigravity-home` |
| Use existing setup | `~/.codex`、`~/.claude`、`~/.gemini`（Antigravity）——和终端共用 |

新建的 Codex 和 Claude Code 连接默认就是 **Use existing setup**。方便，但也是把双刃剑：共用 home 时，在 Korus 里改的东西会影响终端里的会话，在 Korus 里登出，终端的登录状态也没了。Cursor 没有独立 home，永远用 `~/.cursor`。还有个 “Reuse my existing skills” 开关，是把技能目录双向链接而不是复制一份。

## 中转 Key 怎么接进来

Korus 里没有 Base URL 输入框：模型访问完全取决于所连引擎的账号和配置。所以你已经做好的中转配置，Korus 会直接沿用。

如果你之前用一把 Key 把本地 Claude Code 和 Codex 都指向了 Poixe AI——Claude Code 用 `ANTHROPIC_BASE_URL` 加 `ANTHROPIC_AUTH_TOKEN`，Codex 在 `config.toml` 里写 `base_url = "https://api.poixe.com/v1"`——那么保持 **Use existing setup**，这套配置就会原样进入 Korus 的工作区：一把 Key、两个引擎、一个窗口。反过来，选 “Separate Korus chats” 得到的是干净的 home，要重新配置、重新登录。

Poixe 的口径和本站其他教程一致（2026-12-20 核对）：`https://api.poixe.com/v1/models` 共 186 个模型，约 106 个免费，按官方价 8 折计费，$5 起充。另外 Claude Code 的连接对话框会区分 Claude 订阅和 Anthropic Console 的 API 计费，按你自己的付费方式选。

## 盒子里还有什么

- **Missions。** 五个阶段：Requirements（需求）、Tickets（工单）、Implementation（实现）、Review（审查）、Ship（交付）。你批准需求简报和工单列表，Korus 按受影响的仓库各建一个 worktree，同一仓库里的工单按顺序跑；工单互不依赖时可以勾选 “Allow parallel agents in the same repository”。Ship 阶段创建 GitHub PR、GitLab MR 或本地合并。跑完只代表 PR/合并存在，不代表已经部署。
- **设计画板。** 输入 `/design`，Agent 会在独立画板上给出三个方向；你可以评论、在检查器里改属性、点 Play 走一遍原型，再 “Build this → Send for coding” 把存档快照交给 Agent。
- **其余功能。** 内置浏览器、Visualize 面板、定时自动化、Computer Use 和 AppShots（仅 macOS）、SSH 远程主机，以及一个 Skills 页，能装 Security audit、Web design guidelines、Impeccable、Superpowers 这些技能包。
- **平台。** macOS（Apple Silicon）、Windows x64（安装包未签名，会弹 SmartScreen 警告）、Linux x64/ARM64（DEB、RPM 或 ZIP），外加一个 iOS 26 及以上的 iPhone 伴侣端，用来在手机上跟进对话和 Mission。

有个隐私细节装之前值得看一眼：本地统计存在你自己的机器上，匿名用量分享写的是“初始关闭”，但 FAQ 里说对话顶部会弹一个面板，点 **Close** 是立刻开启分享，点 **Cancel** 才是保持关闭；如果不回应，应用在前台且获得焦点一分钟之后会自动开启。上报内容是按小时聚合的轮次、Token 数和估算的 API 等价美元成本，不含提示词和 IP，但性质上属于“不操作即同意”，而不是“主动开启”。

## 适合谁

Korus 还很早期：0.65.x 的版本号、几乎每天的构建、只有 4 个 star 的仓库、未签名的 Windows 安装包。但它也是 Witsy 停更之后作者最有分量的作品，而且确实解决了一个真实痛点——同时开着两三个编码 Agent 的人。

如果你已经在用一把中转 Key 跑 Claude Code 和 Codex，Korus 值得花一个周末试试：开一个小的本地仓库，provider home 保持 **Use existing setup**，两个引擎都连上，先跑一个 Mission，再考虑交给它一个 monorepo。如果你只用单个 Agent、单个终端，命令行本身仍然更省事。

## 参考来源

- [Korus 官网](https://meetkorus.dev/)（定位、Free to use、不收订阅与按 Agent 费用、下载链接；2026-12-20 核对）
- [Korus 文档 — Provider guides](https://meetkorus.dev/docs/providers/)（引擎表、独立/现有 home、技能共享、`~/.korus/*` 路径）
- [Korus 文档 — Installation](https://meetkorus.dev/docs/getting-started/installation)（平台、未签名 Windows 包、iPhone 端、配置选择）
- [Korus 文档 — Missions](https://meetkorus.dev/docs/workflows/missions)、[Design](https://meetkorus.dev/docs/features/design)（阶段、worktree、并行 Agent、画板、交付）
- [Korus 文档 — FAQ](https://meetkorus.dev/docs/troubleshooting/faq)（统计与遥测行为、Agent 配置疑问）
- [Korus GitHub 仓库](https://github.com/Korus-Dev/korus/releases)（Apache-2.0，2026-12-18 发布 v0.65.2；2026-12-20 查询）
- [Witsy GitHub 仓库](https://github.com/Kochava-Studios/witsy)（2.0k star，最后版本 v3.5.2，2026 年 3 月）、[nbonamy/witsy README](https://github.com/nbonamy/witsy)（Korus 横幅）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [Poixe 价格页](https://poixe.com/pricing)（186 个模型、约 106 个免费、8 折、$5 起充；2026-12-20 核对）
- 本站相关：[一把 Key 同时用 Claude Code 和 Codex CLI](/blog/posts/zh/using-one-api-key-for-claude-code-and-codex-cli/)、[Codex CLI 配置教程](/blog/posts/zh/codex-cli-poixe-ai-setup/)、[OpenHands 自定义模型接入](/blog/posts/zh/openhands-custom-model/)

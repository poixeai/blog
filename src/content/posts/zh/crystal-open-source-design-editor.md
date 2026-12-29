---
title: "Crystal 开源设计编辑器：Claude Code 通过 MCP 直接改图层，40 个 Agent 集成、用你自己的 API Key（2026 年 12 月）"
pubDatetime: 2026-12-29T23:15:00Z
modDatetime: 2026-12-29T23:15:00Z
description: "Crystal 是 12 月 28 日发布的开源设计编辑器，Mac 免费下载、AGPL-3.0，内置聊天支持 Claude Code、Codex、Gemini CLI 等 40 个 Agent，还能用本地 MCP 让你自己的 Agent 直接改真实图层。它没有 AI 积分，模型钱花在你自己的订阅或 API Key 上。两天 217 星，附 Poixe 8 折价和一个 .crystal 文件格式的解析。"
tags: [design-tools, mcp, claude-code, byok, open-source]
draft: false
ogImage: "../../../assets/images/blog/crystal-open-source-design-editor-cover.png"
---

![Crystal 官网首屏「An open source agentic design editor」，下面是编辑器窗口里打开的真实图层面板](../../../assets/images/blog/crystal-open-source-design-editor-cover.png)

*[crystal.design](https://crystal.design) 首屏，2026-12-30 截图：An open source agentic design editor。*

**Crystal** 在 2026 年 12 月 28 日发布，自称「开源 agentic 设计编辑器」。一句话卖点：你已经在付钱的那个编程 Agent（Claude Code、Codex、Gemini CLI）通过本地 MCP 服务器，在你正在拖拽的同一张画布上改真实的 frame、文字层和矢量路径，而 Crystal 本身免费。

发布两天后，[GitHub 仓库](https://github.com/crystal-inc/crystal)是 **217 星、24 fork**（2026-12-30 07:00 CST 查询；12 月 28 日刚被报道时只有 3 星）。它到底是什么、怎么接 Agent、现在还不能干什么，下面一条条说。

## 一张表看完 Crystal

| 项目 | 目前实际提供的 |
|---|---|
| 许可证 | GNU AGPL-3.0（`crystal-inc/crystal`） |
| 平台 | 只有 Mac（`.dmg` 拖进 Applications），Windows / Linux 只能进 waitlist |
| 价格 | 免费下载，**没有 AI 积分可买**，模型费用由你的 Agent 结算 |
| Agent | 内置聊天里有 40 个集成，另外任何支持本地 MCP 的 Agent 都能接 |
| 设计文件 | `.crystal`，纯文本，官方说「看起来像 JSX」 |
| 导入 / 导出 | 导入 Figma `.fig` 和网页为可编辑图层；导出 PNG、JPG、SVG、PDF |

## Agent 到底怎么改你的设计稿

内置聊天列出的名字是 **Claude Code、Codex、Gemini CLI、OpenCode、GitHub Copilot 再加 35 个**，合计 40 个：Cursor、Grok Build、Amp、Factory Droid、Junie、GitLab Duo、Kilo，以及国内读者眼熟的那几个——Kimi Code、Qwen Code、GLM Agent、MiniMax Code、Codebuddy Code、Mistral Vibe。用的是你这些 CLI 里已有的订阅或 API Key，没有 Crystal 的代币加价，也没有积分余额。

更有意思的是本地 **MCP 服务器**：同一台 Mac 上任何支持本地 MCP 的 Agent，拿到的设计工具和内置聊天一样，所以你可以待在终端或编辑器里，看着画布上的稿子自己变。README 里的演示就是 Claude Code 通过 MCP 读完、改完再检查一个定价页。

这件事能成立，靠的是文件格式。每份设计同时也是文本，格式是 `.crystal`，长得像 JSX。Agent 读的是精确的布局、间距和组件，而不是从截图里猜，而且能直接表达 HTML 表达不了的东西：variants、矢量路径、GPU 程序。Agent 可以从选区出发干活，也可以接评论线程里的反馈，把几个版本的界面并排铺开，还能用你已有的组件和 design token 生成变体。

![crystal-inc/crystal 的 GitHub 仓库页：217 星、AGPL-3.0、8,078 次提交](../../../assets/images/blog/crystal-open-source-design-editor-2.png)

*`crystal-inc/crystal` 仓库页，2026-12-30 截图：217 星、24 fork、AGPL-3.0、6 位贡献者、8,078 次提交。仓库 2026-05-19 就已创建，12 月 28 日随发布公开。*

## 用自己的 Key 跑一次要多少钱

Crystal 没有积分，所以账单就是你 Agent 的账单。用 Claude Code 或 Codex CLI 接中转，就这一项开销——和别的 Claude Code 项目完全一样：

- Claude Code 设 `ANTHROPIC_BASE_URL` 接中转，或 Codex CLI 在 `config.toml` 里配 provider 都行，Crystal 不关心模型从哪来。配置步骤见 [Claude Code 国内使用教程](https://poixeai.github.io/blog/posts/zh/claude-code-china-usage/) 和 [Codex CLI API Key 配置](https://poixeai.github.io/blog/posts/zh/codex-cli-api-key-setup/)。
- 按 Poixe AI 的 8 折价（`price_v2` 2026-12-30 查询）：`claude-opus-5-6` 每百万 token **$3.20 / $16**，缓存命中 $0.16；`claude-sonnet-5-6` 是 **$1.60 / $8**；`claude-haiku-5-5` 是 **$0.08 / $0.40**。一次小改动几千 token，不是几百万，所以迭代一天也就是几毛钱，而不是一份订阅。

## 现在还不能干什么

- **只有 Mac。** 发布时只有 macOS 版本，Windows 和 Linux 要在 waitlist 里等。团队是 Windows 的话，这在 2026 年 12 月直接出局。
- **它是界面，不是模型。** 没有登录好的 Agent 和可用的 Key，就没有 Agent 干活。Crystal 一个积分都不送：对成本友好，但如果你以为它自带托管 AI 设计助手，就买错了。
- **性能数字是厂商自己的。** 「一次选中并拖动 10,005 个对象」是 Crystal 自家的测试，不是第三方评测。
- **仓库和政策都还新。** 2026-05-19 建库、0 个 release、25 个 open issue、6 位贡献者，维护者明确说新功能自己设计，「有想法开 issue，别提功能 PR」。
- **两个同名坑。** 2026 年 2 月之前有个 stravu 做的 MIT 应用也叫 Crystal，是并行跑 Codex / Claude Code 会话的 Mac 工具，已停止维护并改名 Nimbalyst；同一个周末还有两个同思路的项目——12 月 27 日的 Sheet 和 12 月 28 日的 OpenPencil。所以「Crystal」指的是设计文件格式，不是品牌。

## 谁适合现在试

如果你已经在付 Claude Code 或 Codex CLI，又在做界面，Crystal 是验证「Agent 改设计文档」是否强于「Agent 写截图提示词」的最便宜方式：Figma `.fig` 进，PNG/SVG/PDF 出，可以拿一张真实界面测，不需要团队搬家。如果你的设计系统还住在 Figma 云端、团队跨平台，那就先等 Windows / Linux 支持。

它代表的转变很简单：一份 Agent 能结构化读懂的设计文件，比一个更漂亮的 AI 生图器值钱，因为产出的东西依然是负责这块界面的人能改的。

## 参考来源

- [crystal-inc/crystal — GitHub](https://github.com/crystal-inc/crystal)（README、40 个 Agent 集成、MCP、`.crystal` 格式；217 星 / 24 fork / AGPL-3.0 / 建库 2026-05-19，2026-12-30 读）
- [crystal.design](https://crystal.design)（首页、Mac 下载与 waitlist，2026-12-30 截图）
- [Crystal 的 X 发布帖，2026-12-28](https://x.com/crystal_dsgn/status/2137573535669243945)（40+ provider、免费不限量 MCP）
- [Creative Frontier 日报，2026-12-29](https://thekstate.com/frontier/creative-frontier-daily/creative-frontier-daily-2026-12-29)（发布时点、macOS 13 要求、AGPL-3.0、Windows/Linux 状态）
- [Three open-source design editors just gave your coding agent the canvas — dev.to](https://dev.to/buildbyhammad/three-open-source-design-editors-just-gave-your-coding-agent-the-canvas-figma-is-no-longer-the-lhd)（Sheet、OpenPencil 与起步 3 星）
- [Crystal / Nimbalyst 同名历史 — Treq](https://treq.dev/learn/guides/crystal-pricing)（早期 stravu 的 Crystal，2026 年 2 月停止维护）
- [Poixe AI 价格（`price_v2`）与 `/v1/models`，2026-12-30 查询](https://poixe.com/pricing)

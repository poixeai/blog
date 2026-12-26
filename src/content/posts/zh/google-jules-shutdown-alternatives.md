---
title: "Google Jules 12 月 31 日关停：先导出数据，再选替代方案（2026 年 12 月）"
pubDatetime: 2026-12-26T05:12:00Z
modDatetime: 2026-12-26T05:12:00Z
description: "Google 10 月 29 日公告：Jules 将于 2026 年 12 月 31 日关停，11 月 11 日起只读。还剩 5 天，能导出的东西（记忆、环境变量、定时任务、会话补丁）、为什么没有自动导入器、导出文件怎么对应到 Antigravity Remote Agents、哪些套餐能用云端定时任务，以及不想再押一家厂商时的替代方案。"
tags: [jules, google, antigravity, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/google-jules-shutdown-alternatives-cover.png"
---

![Google Jules 更新日志页面「Jules Turndown」，日期 2026 年 10 月 29 日，写明 Jules 将于 2026 年 12 月 31 日关停、11 月 11 日起转只读](../../../assets/images/blog/google-jules-shutdown-alternatives-cover.png)

*Google 更新日志里的下线公告：11 月 11 日之后只读，12 月 31 日正式关停。截图：jules.google/docs/changelog。*

Jules 是很多人第一次真正用起来的异步编程 Agent：在网页里丢一个工单，它在云端虚拟机里干活，干完发一个 PR 回来。**2026 年 10 月 29 日**，Google 在[更新日志](https://jules.google/docs/changelog/2026-10-29/)里挂出了下线公告：**Jules 于 2026 年 12 月 31 日正式关停**，**11 月 11 日**起已经转为只读，相关经验并入 Google Antigravity。

今天 12 月 26 日，还剩 5 天。提交、分支、PR 和已经进 Git 的 `AGENTS.md` 都在 GitHub 上不会丢，会跟着 Jules 一起消失的是那些只存在 Jules 里的东西。

## 12 月 31 日之后真正会没掉的东西

按公告，导出范围包括：

- 账号设置、环境变量
- 定时任务
- 已连接的仓库，以及每个仓库的 setup 脚本、测试命令和记忆（memories）
- 每一个会话：提示词、计划、完整活动日志和代码补丁

最容易被忽略的是仓库记忆和 setup 脚本。它们才是让 Jules 知道「你这个 monorepo 怎么构建」的东西，而且除了 Jules 之外没有第二份。

## 三步导出

官方给的方式是装 CLI，再把一段提示词粘给一个编程 Agent 跑：

```bash
npm install -g @google/jules
jules login
```

然后从家目录打开一个 CLI Agent（Google 推荐 [Antigravity CLI](https://antigravity.google/product/antigravity-cli)），把更新日志里的导出提示词粘进去，它会跑完导出并告诉你存了什么。数据落在 `~/jules-export`。

[Google 的迁移文档](https://antigravity.google/docs/migration/jules/)明确提醒两件事：

- `env-variables.json` 是**明文**存的环境变量。别把这个目录留在仓库里，把密钥挪走之后删掉这个文件。
- 如果你用 Jules 接了 GitHub，**先确认 GitHub 账号还在连接状态**，否则导出结果里根本没有仓库数据。

如果你在 12 月 31 日之后才看到这篇，导出这步直接跳过——没东西可导了，迁移文档的意思是直接从 Remote Agents 重新开始。

## 没有自动导入器

Antigravity 的 `/migrate-agent-settings` 技能只覆盖 Claude Code、Codex、Cursor、Gemini CLI，**不含 Jules**。所以迁移是手工的：先按官方脚本导出，再自己搬，或者让 Antigravity 里的 Agent 根据导出目录先起草配置文件（记得先把 `env-variables.json` 移出该目录，别让明文密钥进了上下文）。

## 导出的每个文件对应到哪

| 导出文件（`jules-export/`） | Antigravity 里的去处 | 坑 |
|---|---|---|
| `sources.json` | 项目设置 → 资源 → GitHub | 用 GitHub OAuth 重新连；一个远程项目里的私有仓库必须属于同一个 owner |
| `repos/<repo>/setup.sh` | `.agents/environment.json` 或项目设置 → Setup script | 把 `/home/jules` 路径换成 `/home/antigravity` |
| `memories.md`、`test-command.txt` | `AGENTS.md` / `GEMINI.md`、Rules | Antigravity 把约定存在你能看能提 Git 的文件里，不再是隐藏记忆 |
| `scheduled-tasks.json` | antigravity.google.com 上云端的 `/automation`，或本地的 `/automation` | 云端定时任务默认 **Paused**，且要付费套餐 |
| `sessions/<id>/patch-*.diff` | 本地 Git 检出（`git apply`） | 老会话不会变成可继续的对话 |

![Google Antigravity 文档「Migrate from Jules」页面，表格对比 Remote Agents、Antigravity App、Antigravity CLI、IDE 插件和 Gemini API Agent 五种形态](../../../assets/images/blog/google-jules-shutdown-alternatives-2.png)

*Google 迁移文档把每种 Jules 用法对应到一个 Antigravity 形态。截图：antigravity.google/docs/migration/jules。*

## 替代品是什么，要花多少钱

Jules 最接近的替代是 [Remote Agents](https://antigravity.google/docs/remote-agents)：同样是 Google 托管的隔离云环境，合上笔记本也继续跑。

| 账号类型 | Remote Agents | 云端定时任务 |
|---|---|---|
| 个人 Google 账号：Free、AI Plus、Pro、Ultra | 可用 | 仅 Pro / Ultra |
| Gemini Team、Workspace 按量付费 | 可用，需管理员开启 Hosted remote agents | 符合条件的套餐 |
| Gemini Enterprise | 不支持 | 不支持 |

个人套餐按 [Antigravity 定价页](https://antigravity.google/pricing)：Free $0、Google AI Pro $19.99/月、Google AI Ultra 从 $99.99/月起。工作账号还有两个坑：Remote Agents 上的 **GitHub 仓库和 OAuth 市场插件只对个人账号开放**；托管远程 Agent 默认关着，得管理员去 Gemini 管理控制台打开。

## 反方视角：只是换了一个「只此一家」的 Agent

如果你的用法是「把工单丢进后台、等 PR」，那 Antigravity Remote Agents 就是诚实的答案。但如果是「一个能跑我代码、模型我自己付钱的 Agent」，过去两年的经验是不太值得把身家押在任何一家厂商的 Agent 上——Jules 自己就是个例子：Google 一边说这些经验「塑造了 Antigravity」，一边把产品关了。

不走订阅、只吃 API Key 的替代方案：

- **[Claude Code](https://code.claude.com/docs/en/claude-code-on-the-web)**：网页/CLI 都能跑同样的异步流程，三行环境变量就能指向中转。
- **[Codex CLI](https://developers.openai.com/codex/cloud)**：OpenAI 的终端 + 云端 Agent，配置写 `wire_api = "responses"`。
- **[OpenCode](https://opencode.ai/docs/)**：开源 MIT，一份配置文件，自带你的 key。

这三个可以共用同一个 key。在 Poixe AI 上，Claude Code 用 `ANTHROPIC_BASE_URL=https://api.poixe.com`（不带 `/v1`），Codex 和 OpenCode 用 `base_url = "https://api.poixe.com/v1"`。2026 年 12 月 26 日 `/v1/models` 返回 **188 个模型 ID**，价格按平台 **8.0 折**：`claude-sonnet-5-6` 官方 $2/$10 每百万 token，Poixe 上 $1.60/$8.00；`gpt-6.3-astra` 官方 $8/$40，Poixe 上 $6.40/$32.00。最低 $5 起充。

## 迁移完成后的清理清单

导出核对完、仓库在 Antigravity 里跑起来之后：

1. 在个人和组织里卸载 `google-labs-jules` 这个 GitHub App。
2. 删掉 `jules-export/env-variables.json`，不想留在本地备份里的凭据顺手轮换。
3. 从 CI secrets 里去掉 `JULES_API_KEY`，撤销当时给 Jules 建过的第三方 key。
4. 卸载 `@google/jules`、`@google/jules-sdk`、`@google/jules-mcp`，并把 MCP 配置里的 `gemini-cli-extensions/jules` 删掉，免得迁移技能把这些已退役的条目一起带过去。

5 天够跑完导出、也够把结果看一遍，但不够凭记忆重建你的 memories。就算打算以后再说迁移，今晚也把那一步导出来。

## 参考来源

- [Jules 更新日志：Jules Turndown](https://jules.google/docs/changelog/2026-10-29/) — 2026 年 10 月 29 日发布，导出方式与范围
- [Google Antigravity 文档：Migrate from Jules](https://antigravity.google/docs/migration/jules/) — 文件映射、无自动导入器、清理步骤
- [Google Antigravity 文档：Remote Agents](https://antigravity.google/docs/remote-agents/) — 各套餐可用性、工作账号要求、云端定时任务
- [Google Antigravity 定价页](https://antigravity.google/pricing/) — Free、AI Pro $19.99/月、AI Ultra 从 $99.99/月起
- [Poixe AI 模型列表接口](https://api.poixe.com/v1/models) — 2026 年 12 月 26 日 188 个 ID
- [Poixe AI 价格页](https://poixe.com/pricing)、[Claude Code 教程](https://docs.poixe.com/cn/use-cases/code/claude-code.md)、[Codex CLI 教程](https://docs.poixe.com/cn/use-cases/code/codex.md)

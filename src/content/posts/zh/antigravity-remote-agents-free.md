---
title: "Antigravity Remote Agents 对免费用户开放：怎么用、每周免费额度、还有哪些功能要 Pro（2026 年 12 月）"
pubDatetime: 2026-12-21T17:10:00Z
modDatetime: 2026-12-21T17:10:00Z
description: "2026 年 12 月 20 日前后，Google 把 Antigravity Remote Agents 开放给 Free、Google AI Plus 和 Pro 试用账号：网页/App/CLI 怎么开云端会话、每周免费额度覆盖 Gemini Helium 与 Hydrogen、默认 Turbo 权限的风险，以及哪些功能仍然要付费。"
tags: [antigravity, google, remote-agents, cloud-agents, free-tier]
draft: false
ogImage: "../../../assets/images/blog/antigravity-remote-agents-free-cover.png"
---

![Antigravity App 运行时切换器，列出 This Computer、Remote 与 SSH Host 三个选项](../../../assets/images/blog/antigravity-remote-agents-free-cover.png)

*Antigravity App 的运行时切换器：选 Remote，会话就跑在 Google 云端而不是本机。截图：antigravity.google 文档，2026-12-21。*

**2026 年 12 月 20 日前后**，Google 把 **Antigravity Remote Agents** 开放给了更多账号。这个跑在 Google 托管云环境里的编程 agent，以前只给 Google AI Pro 和 Ultra 订阅者用，现在 **Free、Google AI Plus 和 Pro 试用**账号也能用了。文档里写的是「个人 Google 账号（任意套餐）」都能登录启动远程会话——入口放开了，但里面不是每个功能都跟着免费。

如果你搜的是「Antigravity remote agents 怎么用」「Remote Agents 免费吗」，下面讲清楚：启动只要三步，额度规则没那么简单，还有两个默认设置会坑人。

## 变了什么

| 套餐 | 之前 | 现在 | 额度刷新 |
|---|---|---|---|
| Google AI Pro / Ultra | 可用 | 可用 | 每 5 小时刷新，直到触达每周上限 |
| Google AI Plus | 不可用 | 可用 | 每周 |
| Free | 不可用 | 可用 | 每周 |
| Pro 试用（免费/促销） | 不可用 | 可用 | 额度更低、模型更少，看容量 |

Google AI Pro 标价 **$19.99/月**，Ultra 从 **$99.99/月** 起，个人 Free 是 **$0**。Remote Agents 是一种执行模式，不是单独的产品：agent、skills、插件跟本地跑的是同一套。

时间点不是巧合。Google 的异步编程 agent **Jules** 自 **2026 年 11 月 11 日**起只读，**12 月 31 日**彻底关停；官方迁移文档让人搬到 Antigravity，而 Remote Agents 正是最接近的替代——任务挂在 GitHub 上，笔记本合上也能继续跑。

## 怎么开一个远程会话

- **网页（免安装）**：登录 `antigravity.google.com`，直接发提示词就能开一个临时会话，或者新建项目、挂上仓库和文件。
- **Antigravity App**：在输入框把运行时从 **This Computer** 切到 **Remote**。个人账号需要 App **2.28.3+**，工作账号要 **2.40.0+**。
- **CLI**：执行 `agy --remote-agent`。CLI 的远程会话必须用 Google 账号登录，目前不接受 `GEMINI_API_KEY`。

![Create Project 对话框，选中 Remote 标签并显示 + Add Resource 按钮](../../../assets/images/blog/antigravity-remote-agents-free-2.png)

*远程项目挂的是 Resources，不是本地文件夹。截图：antigravity.google 文档，2026-12-21。*

远程项目用 **Resources** 代替本地目录：GitHub 仓库（OAuth 授权）、Google Drive 文件，以及上传文件（单文件 8 MiB，每项目 50 个、100 MiB，账号总计 2 GiB）。每次新会话都是全新环境，所以要把安装命令写进 `.agents/environment.json` 的 `install`，或者保存项目 setup 脚本；`/env-setup` 可以让 agent 帮你生成。API Key 建议放 **Network secrets**——只在你允许的域名出站时注入，环境里看不到明文。

云环境里有终端、Git 审查与推送、预览、内置浏览器 agent，还有 **`/swarm`** 可以把任务拆给多个并行 agent。仓库里的 `AGENTS.md`、`GEMINI.md` 和 `.agents/skills` 会自动加载。

## 免费额度到底有多少

Google 没有公布 Free 或 AI Plus 的具体 token 数或提示次数。Plans 页的说法是「有意义的额度，每周刷新」外加每周速率上限，并且额度按 agent 实际干的活计，所以简单任务能多跑几轮，复杂任务消耗得快。Free 和 AI Plus 能用 **Gemini Helium 和 Gemini Hydrogen**；Gemini Neon、Gemini Carbon 这类前沿模型和付费第三方模型仍然留给 Pro/Ultra。Pro 试用账号的上限比付费 Pro 低、模型也更少，还受容量影响。

## 哪些功能仍然要钱

- **定时自动化（Scheduled automations）**：云端定时任务需要 Google AI Pro、Ultra、合规的 Gemini Team 套餐或 Workspace 按量付费。Free 和 AI Plus 只能查看、暂停、删除已有的自动化。
- **超额 AI credits、更高上限、第三方模型**：Pro/Ultra 可以打开 AI credits 继续用；Free 和 AI Plus 没有。
- **工作账号**：Google Workspace 的「Hosted remote agents」**默认关闭**，得管理员在 Gemini Admin Console 里开。

## 交接仓库前要注意的四个坑

1. **远程权限默认是「Always proceed (Turbo)」**，也就是命令不问直接跑。文档专门写出来，是因为远程权限和本地权限分开存；指向重要仓库前先切到 **Request Review**。另外 **Auto** 权限预设目前远程会话还用不了。
2. **你自己的 Gemini API Key 不管云端会话。** 在 Settings → Models → API Keys 里加的个人 key 只作用于本地会话和提交信息生成；远程会话和其他云端功能还是扣套餐额度。自定义 Gemini 兼容端点按 Plans 页的说明只有 CLI 支持。
3. **CLI 在 `--remote-agent` 模式下少一些功能。** `--print`、`/diff`、`/fork`、`/rewind`、`/btw`、实时语音、以及只装在本地机器的 MCP 服务器/插件/skills 都不可用；仓库规则、仓库 skills 和上传的个人 skills 可以用。
4. **免费是「每周」不是「无限」。** 周一就把一周额度跑完，通常只能等刷新。文档也写明额度会随容量调整。

## 每周额度用完之后

Antigravity 的免费层适合把云端 agent 试明白，但真干一周活还是会撞额度。同样的模型在按量 API 上也能用：**Gemini Helium** 在 [Poixe AI](https://poixe.com/pricing) 的模型 ID 是 `gemini-helium`，价格 **$1.20 / $6.00 每百万输入/输出 Token**（Google 官方价 $1.50 / $7.50 的 8 折），一个 key 能调 186 个模型，$5 起充。调用走 OpenAI 兼容端点 `https://api.poixe.com/v1/chat/completions`，或 Gemini 原生 `https://api.poixe.com/v1beta/models/gemini-helium:generateContent`（请求头 `x-goog-api-key`）。这是自己脚本和 agent 走的另一条路，不是往免费 agent 额度里「充值」。

**结论**：Remote Agents 现在确实是免费的云端编程 agent 入口，前提是关掉 Turbo、一个项目只挂一个仓库、把每周额度当试用预算用。定时自动化、前沿模型和更高上限，还是得付费套餐。

## 参考来源

- Antigravity 文档「Remote Agents」：https://antigravity.google/docs/remote-agents/
- Antigravity 文档「Plans」（基础额度与 BYOK 限制）：https://antigravity.google/docs/plans
- Antigravity 定价页：https://antigravity.google/pricing/
- Antigravity 文档「Migrate from Jules」（Jules 11-11 只读、12-31 关停）：https://antigravity.google/docs/migration/jules/
- Digital Trends「Google makes cloud-based vibe coding free」（2026-12-21）：https://www.digitaltrends.com/computing/google-antigravity-free-remote-agents/
- Emergent「Google Antigravity Remote Agents Now Open to Free Tier」（转引 9to5Google）：https://emergent.sh/news/google-antigravity-remote-agents-open-free-tier
- Poixe AI Gemini Helium API（模型 ID 与 8 折价，2026-12-19）：https://poixe.com/pricing

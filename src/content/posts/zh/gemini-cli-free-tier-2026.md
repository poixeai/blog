---
title: "Gemini CLI 免费额度没了？2026 年 12 月还能怎么用：Antigravity CLI、API Key 250 次/天与中转配置"
pubDatetime: 2026-12-18T19:15:00Z
modDatetime: 2026-12-18T19:15:00Z
description: "Gemini CLI 面向个人 Google 账号的免费额度已于 2026 年 6 月 18 日停止服务。现在还能免费用的是 Antigravity CLI 的每周额度、Gemini API Key 的 250 次/天（仅 Flash）以及企业版 Code Assist；附用量查询、429 报错处理和用中转 Key 继续跑 Gemini CLI 的配置。"
tags: [gemini-cli, antigravity, free-tier, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-cli-free-tier-2026-cover.png"
---

![Google Antigravity 价格页上的 $0 Individual 免费套餐](../../../assets/images/blog/gemini-cli-free-tier-2026-cover.png)

*2026 年 12 月 19 日截图的 Google Antigravity 价格页：Individual 套餐 $0/月，包含 CLI，额度是「基础 agent 配额，每周刷新」。*

现在搜「Gemini CLI 免费额度」，还能翻到一张表：个人 Google 账号每天 1,000 次请求。这张表还挂在 Google 文档站上，但它描述的东西已经不能用了。**2026 年 6 月 18 日**起，Gemini CLI 停止为免费个人账号和 Google AI Pro / Ultra 订阅者提供服务，GitHub README 顶部写得很直接：「No free tier or Google AI plans（没有免费层，也没有 Google AI 套餐）」。

那 2026 年 12 月到底还能白嫖什么？只剩三条路，而且和旧教程写的都不一样。

## 以前的免费额度长什么样

Gemini CLI 的「Quotas and pricing」页面（2026-12-19 查阅时仍在线）列着这些每日上限：

| 登录方式 | 档位 | 每用户每天请求数 |
|---|---|---|
| Google 账号 | Gemini Code Assist（个人） | 1,000 |
| Google 账号 | Google AI Pro | 1,500 |
| Google 账号 | Google AI Ultra | 2,000 |
| Gemini API Key | 免费层（未付费） | 250，仅限 Flash 模型 |
| Vertex AI | Express 模式（免费） | 视账号而定 |
| Google Workspace | Code Assist Standard / Enterprise | 1,500 / 2,000 |

![Gemini CLI 官方文档的额度表格](../../../assets/images/blog/gemini-cli-free-tier-2026-2.png)

*Gemini CLI 官方「Quotas and pricing」页面，2026-12-19 截图。Google 账号那几行已是历史记录，API Key 相关行仍然有效。*

文档还提醒两件事：一次提问可能消耗多次模型请求；请求除了每日上限，还有每分钟限制，并且「高峰期取决于服务可用性」。API Key 免费层一直是最小的那一档：每天 250 次，只能用 Flash。

## 现在还能免费用什么

**1. Antigravity CLI 的 Individual 套餐，$0/月。** 6 月 18 日之后，免费用户、Pro 和 Ultra 用户被整体迁移到 Antigravity CLI（命令名 `agy`）。Antigravity 价格页（2026-12-19）写明免费套餐包含：Antigravity App、CLI、IDE 插件和 Python SDK；并行后台 agent、子 agent、浏览器操作和定时任务；以及**每周刷新的基础 agent 配额**，可用模型是 Gemini Helium 和 Gemini Hydrogen。Google 没有公布这个每周配额的具体数字，只提示「免费试用可能因容量获得更低的配额和更少的模型」。

安装：macOS / Linux 执行 `curl -fsSL https://antigravity.google/cli/install.sh | bash`，Windows 用对应的 PowerShell 或 cmd 脚本。装的时候它会自动检测本机已有的 Gemini CLI 目录，把 Skills、MCP 服务器、Agent 配置和 `GEMINI.md` 记忆一起搬过去。

**2. Gemini CLI + Gemini API Key。** Google 说 API Key 认证「完全不受影响」。文档仍列着未付费 API Key 的 250 次/天上限（仅 Flash），付费 Key 按量计费。README 还有一句要注意：Gemini CLI 没有针对 Gemini 4 系列优化，别拿它给 Gemini 4 模型跑分。

**3. Vertex AI Express 模式**：90 天内不用开账单，额度和模型视账号而定。

企业用户不受影响：Code Assist Standard（1,500 次/天）、Enterprise（2,000 次/天）、Workspace AI Ultra（2,000 次/天）继续按每日请求数计。Google AI Plus 和 Workspace AI Standard/Plus 明确不在支持范围。

## 超限、查用量和两个容易忽略的机制

报错通常长这样：`API error: 429 - Resource exhausted`。官方 FAQ 给的办法很朴素：去 Google AI Studio 或 Cloud 控制台看用量，把请求批量发或加间隔，长期需要就申请提额。会话里输入 `/stats model` 能看当前 token 用量和当前额度对应的限制，退出时也会打印汇总。另外，OAuth 登录用户看不到缓存 token 统计（Code Assist API 不支持），只有 API Key 或 Vertex AI 用户能看到。

两个机制容易踩坑：模型路由默认开启——所选模型因配额或服务端错误失败时，CLI 会提示切换到备用模型（默认先询问）；模型选择优先级是 `--model` 参数 > `GEMINI_MODEL` 环境变量 > `settings.json` 的 `model.name` > 可选的本地 Gemma 路由 > 默认 `auto`。

还有一条红线：不要拿 Google 登录态去喂别的工具。FAQ 明确写了，把 Claude Code、OpenClaw、OpenCode 这类第三方软件接到 Gemini CLI 的 OAuth 上属于违反条款，可能直接封号；想在别的 agent 里用 Gemini，请用 API Key。

## 额度用完以后：用中转 API Key 继续跑 Gemini CLI

如果你只是想要一把不会在 250 次就停掉的 Key，Gemini CLI 接中转依然可用，两个环境变量：

```bash
export GOOGLE_GEMINI_BASE_URL="https://api.poixe.com"
export GEMINI_API_KEY="$POIXE_API_KEY"
```

然后运行 `gemini`，在 `/auth` 里选 **Use Gemini API Key**；Token 需要开启 Gemini Content 协议。Base URL 只写到域名，不要带 `/v1beta`。这两行也可以写进 `~/.gemini/.env`，每个项目自动加载。

Poixe 的 `/v1/models` 在 2026-12-18 实测为 185 个模型，约 106 个免费，按官方价 8 折计费，$5 起充。当天核对到的 Gemini 价格（每百万 Token）：

| 模型 | 官方价 输入 / 输出 | Poixe 8 折 |
|---|---|---|
| gemini-4-hydrogen | $1.50 / $7.50 | $1.20 / $6.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| gemini-3.8-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| gemini-3.5-flash-lite | $0.30 / $2.50 | $0.24 / $2.00 |

Antigravity 免费套餐里列出的 Gemini Helium，截至 2026-12-18 还没出现在 Poixe 的 `/v1/models` 里，Hydrogen 和 Neon 都有。如果你继续用 Antigravity 本身，它的价格页还有一个 API key 标签页，可以自带 Gemini API Key 按量付费。

一句话总结：Google 账号每天 1,000 次的免费时代已经结束，现在的免费路线是「Antigravity CLI + 每周配额」，API Key 的 250 次/天还在；两者都不合适，就用中转 Key，两行环境变量搞定。

## 参考来源

- [google-gemini/gemini-cli README](https://github.com/google-gemini/gemini-cli)（2026-12-19 查阅）
- [Gemini CLI — Quotas and pricing](https://geminicli.com/docs/resources/quota-and-pricing/)（2026-12-19 查阅）
- [Gemini CLI — FAQ](https://geminicli.com/docs/resources/faq)（429 报错、`/stats`、OAuth 外接政策）
- [Gemini CLI — Model routing](https://geminicli.com/docs/cli/model-routing)（回退逻辑、模型优先级）
- [Google Developers Blog — Transitioning Gemini CLI to Antigravity CLI](https://developers.googleblog.com/en/an-important-update-transitioning-gemini-cli-to-antigravity-cli/)（2026-05-19 发布，过渡日期 2026-06-18）
- [GitHub Discussion #28017 — Gemini CLI 停止服务个人账号](https://github.com/google-gemini/gemini-cli/discussions/28017)（2026-06-18，安装命令与迁移说明）
- [Google Antigravity — Pricing](https://antigravity.google/pricing)（2026-12-19 查阅）
- [Poixe 文档 — Gemini CLI](https://docs.poixe.com/en/use-cases/code/gemini-cli)、[Poixe 模型列表](https://api.poixe.com/v1/models)、[Poixe 价格页](https://poixe.com/pricing)（2026-12-18/19 查阅）
- 本站相关：[Gemini CLI 接入 Poixe AI 教程](/blog/posts/zh/gemini-cli-poixe-ai-setup/)、[Gemini API 免费层 2026](/blog/posts/zh/gemini-api-free-tier-2026/)

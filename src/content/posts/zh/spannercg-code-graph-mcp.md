---
title: "SpannerCG 怎么用：Google 开源的代码图 MCP，给 Claude Code / Codex 省最多 50% token，第三方实测却多花 8–24%（2026）"
pubDatetime: 2026-12-20T12:35:00Z
modDatetime: 2026-12-20T12:35:00Z
description: "2026 年 12 月 19 日 Google Cloud 开源 SpannerCG：把仓库索引成代码图，通过 MCP 给 Claude Code、Codex、Antigravity 提供符号、调用链和影响范围。Google 称内部 A/B 测试最多省 50% token、少 65% 工具调用；第三方用 Claude Sonnet 5.5 实测中位数反而多花 8%–24% token。附安装命令、Spanner 成本，以及省 50% 在 Poixe 8 折价上值多少钱。"
tags: [mcp, code-graph, claude-code, codex, 谷歌]
draft: false
ogImage: "../../../assets/images/blog/spannercg-code-graph-mcp-cover.png"
---

![SpannerCG GitHub 仓库页](../../../assets/images/blog/spannercg-code-graph-mcp-cover.png)

*GitHub 上的 SpannerCG 仓库（2026-12-20 查看）：143 star、MIT 许可、31 次提交。截自 github.com/cloudspannerecosystem/spannercg。*

Google Cloud 在 2026 年 12 月 19 日开源了 **SpannerCG**（Spanner code graph）：一个 MIT 许可的代码图索引器，加一个 MCP 服务。它做的事很直接——不让 coding agent 一轮轮跑 grep、整文件读取，而是先把仓库解析成符号、调用链和跨仓库依赖组成的图，存进 Cloud Spanner；agent 问一句「一笔支付请求是怎么走到数据库的」，一次工具调用就能拿到相关源码和路径。Google 的说法是：在开源仓库上的内部 A/B 测试里，agent 用的 token 最多少 50%，工具调用最多少 65%。

![Google Cloud 博客文章页](../../../assets/images/blog/spannercg-code-graph-mcp-2.png)

*Google Cloud 博客原文（2026-12-19）。50% / 65% 两个数字出现在第一段，后面紧跟一句「节省幅度取决于代码结构、语言、模型推理档位和 harness 输出上限」。*

## 一张表看懂它是什么

| 项目 | 内容 |
|---|---|
| 许可 | MIT |
| 包 | `@google-cloud/spannercg` 0.1.19，2026-12-16 发布 |
| 运行环境 | Node.js 22.16 以上 |
| MCP 工具 | `spannercg_explore`；共享实例上另有 `spannercg_list_repos` |
| 语言支持 | 30 多种语言可做结构索引；`--scip` 编译级精确支持 TS/JS、Python、Java、Kotlin、C#、Go、Rust、Ruby、C/C++ |
| 来源 | 基于 Colby Mchenry 的 CodeGraph（MIT）派生，两份版权声明都保留 |

2026-12-20 查 GitHub：`cloudspannerecosystem/spannercg` 143 star、6 fork、31 次提交，没有打 tag 的 GitHub Release；npm 上 12 月 2 日才出现第一个版本。用之前心里有数：这是刚起步的软件。

## 两种跑法

**共享版，跑在 Cloud Spanner 上。** 平台团队开一个 Enterprise 版实例（自动在 1–3 个节点之间伸缩），在 CI 里跑 `spannercg census`、`index --scip`、`sync`，给工程师发 `roles/spanner.databaseReader` 权限。工程师这边只需要 `spannercg connect`，之后在任何已收录的仓库里开 agent 就会自动挂上代码图——连本地没 clone 的仓库也能问。源码留在开发者机器上，进 Spanner 的只有结构元数据。README 还带了 Terraform 模板，实例、IAM 和可选的定时同步一次配好。

**本地版，不碰 Spanner。** Google 给个人开发者指的路是 Spanner Omni Developer edition，官方说可用 90 天。12 月 20 日一篇上手文章发现，CLI 还带一个本地 `node:sqlite` 后端，不需要 Spanner、Docker 或 Google 账号：把 2,873 个文件索引成 57,957 个符号、188,112 条关系用了 2.7 秒，本地库 145 MB。这一半本地能力继承自 CodeGraph。

## 安装命令

```bash
# Claude Code
claude plugin marketplace add cloudspannerecosystem/spannercg
claude plugin install spannercg@spannercg

# Codex
codex plugin marketplace add cloudspannerecosystem/spannercg
codex plugin add spannercg@spannercg

# 其它支持 MCP 的 agent（Cursor、opencode、Gemini CLI、Kiro 等）
npm i -g @google-cloud/spannercg
spannercg connect
```

装完在 agent 里说一句 **「Set up SpannerCG」**（Claude Code 里是 `/spannercg:spannercg-setup`），校验 Google Cloud 凭证并连到团队的实例。`~/.config/spannercg/config.json` 会热加载，不用重启 agent。

## 50% 这个数字怎么来的

Google 的论据是：在大型多文件代码库里，agent 会把 **40% 到 60%** 的对话轮次和 token 预算花在找代码上，而早期读进来的每个文件在后续每一轮都会被重新发送。SpannerCG 用一次图查询替掉这串扫描。但 50% 和 65% 出自 Google 在**开源仓库上的内部 A/B 测试**，博文自己也写了「节省幅度因代码结构、语言、模型推理档位和 harness 输出上限而异」。把它当最好情况，不是基准。

## 第三方反例：反而多花 8%–24% token

12 月 20 日一位开发者用 Claude Sonnet 5.5，在两个仓库上跑了 5 个问题，对比装不装代码图。结果是：装了图的运行**中位数多用 8% 到 24% 的 token**，只有在问调用链的问题上工具调用更少。作者的结论是：一个人干活的就别装，共享版只有在很多人要查大仓库时才划算。这篇还给了共享版的价钱——Spanner Enterprise 单节点大约 **$898 / 月**（这是作者估算，不是 Google 报价）——并提到一次 `explore` 的返回按仓库大小限制在 13,000 到 24,000 字符，agent 仍可能要问好几次。

两个数字要放在一起读，因为它们是两个相反的场景：Google 测的是 CI 里维护着代码图的大型多文件仓库；单人开发者用本地索引跑了两个不太大的仓库，结果相反。真正决定结果的是：你的 agent 现在有多少轮是在找代码，而不是改代码。

## 省 50% 在账单上值多少钱

| 模型 id | 官方价 输入 / 输出（每百万） | Poixe 输入 / 输出（每百万） | 缓存输入（每百万） |
|---|---|---|---|
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 | $0.16 |
| `gemini-helium` | $1.5 / $7.5 | $1.20 / $6.00 | $0.06 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 | $0.16 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 | $0.32 |

2026-12-20 实测：Poixe 的 `/v1/models` 有 186 个模型 id，平台折扣 8.0 折（× 0.8），充值 $5 起。把一次 Sonnet 5.5 会话的输入 token 砍掉一半，每百万从 $1.60 变成 $0.80。但 coding agent 反复读的文件大多是缓存命中，缓存输入价本来就只有输入价的十分之一（Poixe 上 $0.16），所以总账单里真正的省钱上限远不到 50%。SpannerCG 得先赢过你的 harness 自带的上下文压缩。

Poixe 是 OpenAI 兼容网关：一把 key 打通这 186 个模型 id，Claude Code、Codex 或别的 agent 把 base URL 指到 `https://api.poixe.com/v1` 即可。SpannerCG 这类工具在 agent 这一侧，不管账单走哪个网关。细节在 [docs.poixe.com](https://docs.poixe.com/cn/)。

## 什么时候值得试

- 团队本来就在用 Spanner，仓库多，有平台团队能在 CI 里保持代码图更新。
- agent 在大型 monorepo 里把大量轮次耗在 grep、find、整文件读取上——上线前先量一下这个占比。
- 单仓库、单开发者基本不值，除非先数清楚你的 agent 有多少轮在找代码。

## 参考来源

- [Cut AI coding agent token costs with code graphs on Spanner](https://cloud.google.com/blog/products/databases/cut-ai-coding-agent-token-costs-with-code-graphs-on-spanner) — Google Cloud Blog，Charlie Qian、Piyush Mathur，2026-12-19
- [cloudspannerecosystem/spannercg](https://github.com/cloudspannerecosystem/spannercg) — README、[using-spannercg.md](https://github.com/cloudspannerecosystem/spannercg/blob/main/using-spannercg.md)、`terraform/README.md`；GitHub API 2026-12-20 查询：143 star、6 fork、31 commit、MIT、创建于 2026-11-30
- [@google-cloud/spannercg（npm）](https://www.npmjs.com/package/@google-cloud/spannercg) — 最新 0.1.19，发布于 2026-12-16
- [Accelerate AI coding agents with Spanner Code Graphs](https://codelabs.developers.google.com/spannercg-code-graphs-ai-agents) — Google Codelabs
- [SpannerCG promises up to 50% fewer tokens. My agent used more](https://tadadakcode.com/posts/google-spannercg-coding-agent-tokens) — TadadakCode，2026-12-20（第三方实测与 $898/月 估算）
- [Poixe 文档 — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)（三步计费与 8.0 折）
- Poixe 实测（2026-12-20）：`GET https://api.poixe.com/v1/models` 返回 186 个 id；价格接口 `claude/default/claude-sonnet-5-5` 2 / 0.2 / 10、`gemini/default/gemini-helium` 1.5 / 0.075 / 7.5、`claude/default/claude-opus-5-5` 4 / 0.2 / 20、`chatgpt/default/gpt-6.3-astra` 8 / 0.4 / 40，折扣均为 0.8

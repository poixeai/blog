---
title: "Claude Code 安全审查怎么用：/security-review、Claude Security 插件安装与费用（2026 年 12 月）"
pubDatetime: 2026-12-23T01:10:00Z
modDatetime: 2026-12-23T01:10:00Z
description: "Claude Code 现在有三层安全审查：/security-review 命令、security-guidance 插件、Claude Security 插件（v0.13.1，12 月 18 日）。安装命令、Python/Git 要求、origin/HEAD 报错修法、模型与网关配置，以及用 API Key 跑一次扫描大概花多少钱。"
tags: [claude-code, security, plugins, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-code-security-review-plugin-cover.png"
---

![Claude Marketplace 上的 Claude Security 插件：Verified、安装到 Claude Code、v0.13.1（2026 年 12 月 18 日）、8,580 次安装](../../../assets/images/blog/claude-code-security-review-plugin-cover.png)

*Claude Marketplace 上的 Claude Security 插件页：Verified、安装到 Claude Code、版本 v0.13.1（2026-12-18）、8,580 次安装。截图于 2026-12-23。*

在 Claude Code 里搜「安全审查」，你会撞上三个名字差不多、功能不一样的东西：内置的 `/security-review` 命令、在 Claude 写代码时顺手审查的 `security-guidance` 插件，以及跑多 Agent 全仓扫描、还能出补丁的 `claude-security` 插件。它们不能互相替代，而且只有最后一个能扫 Claude 没写过的旧代码。

下面按官方文档把三层的分工、安装命令、常见报错，以及用 API Key 跑扫描的真实花费讲清楚。

## 三层安全审查，各管哪一段

Anthropic 官方文档的原表大致是这样：

| 阶段 | 工具 | 覆盖什么 |
|---|---|---|
| 写代码时 | security-guidance 插件 | 每次改文件做模式匹配，每轮结束做模型审查，Claude 提交时再深查 |
| 按需，分支 diff | `/security-review` | 对当前分支改动做一遍安全检查 |
| 按需，深度扫描 | Claude Security 插件 | 多 Agent 扫仓库或 diff，发现经独立复核，产出补丁文件 |
| Pull Request | Code Review（Team / Enterprise） | 多 Agent 正确性与安全审查，带全仓上下文 |
| 托管服务 | Claude Security（Enterprise） | 托管扫描，持续监控连接的仓库 |
| CI | 你现有的扫描器 | 确定性静态分析与依赖检查 |

## `/security-review`：内置那条命令

它检查当前分支与 `origin/HEAD` 之间的 diff，覆盖 SQL 注入、XSS、认证与授权缺陷、不安全数据处理和依赖问题。官方帮助中心写明，它对个人付费套餐（Pro / Max / Ultra）和按量付费的 API Console 账号开放。

两个限制要注意。第一，它只看分支改了什么，不扫仓库里的存量代码。第二，它最常见的报错就在搜索框里：

```text
fatal: ambiguous argument 'origin/HEAD...': unknown revision or path not in the working tree.
```

单分支 clone、CI checkout 这类没生成 `origin/HEAD` 的仓库都会中招。不用重新 clone，补一下引用即可：

```bash
git remote set-head origin main
# 或者让 git 问远端默认分支：
git fetch origin && git remote set-head origin --auto
```

## 安装 Claude Security 插件

深度扫描插件就是 12 月 18 日更新到 v0.13.1 的那个。在 Claude Code 会话里从官方市场安装：

```text
/plugin install claude-security@claude-plugins-official
```

官方列的前置条件：需要付费套餐、Anthropic API 或第三方 Provider（扫描依赖 dynamic workflows，Pro 用户要在 `/config` 的 Dynamic workflows 一行打开）；`PATH` 里有 `python3` 3.9 以上（只用标准库）；Git（变更扫描与补丁需要）；Linux、macOS 或 Windows。

装失败时，报错会直接告诉你怎么办：

- `Marketplace "claude-plugins-official" not found` → 先跑 `/plugin marketplace add anthropics/claude-plugins-official`
- `Plugin "claude-security" not found in marketplace "claude-plugins-official"` → 跑 `/plugin marketplace update claude-plugins-official` 刷新目录

装好后输入 `/claude-security` 弹出菜单：Scan codebase、Scan changes、Vulnerability Triage、Suggest patches。扫描强度分 `low`、`medium`（默认）、`high`；加 `--change-scan-effort high` 会更彻底，但官方说费用是「数倍」。报告写到 `CLAUDE-SECURITY-<时间戳>/` 目录，含 Markdown、JSONL 和 SARIF 2.1.0（带 CWE 分类），目录自带 `.gitignore`。补丁生成在 `patches/F1.patch` 并附说明，由独立 Agent 复核，最后要你自己 `git apply`——不会自动打补丁。

![Anthropic 文档对照表：Claude Security 插件与 security guidance、Code Review、托管版和现有扫描器如何分工](../../../assets/images/blog/claude-code-security-review-plugin-2.png)

*官方文档把 Claude Security 插件定位成按需深度扫描层，和写码时的 guidance、PR 时的 Code Review、CI 里的扫描器叠在一起用。截图于 2026-12-23。*

## 模型、Provider 与 Poixe 网关配置

插件本身不发起模型调用。负责找漏洞、复核发现和写补丁的 Agent 用的是你当前会话的模型，少数辅助步骤走 `sonnet` 别名。扫描前先 `/model` 换模型。Provider 支持付费套餐、Anthropic API，或 Amazon Bedrock、Google Cloud Agent Platform、Microsoft Foundry 之类的第三方。

如果你把 Claude Code 接到中转站，按 Poixe 文档的三行环境变量配置（Anthropic 入口是 `https://api.poixe.com`，不带 `/v1`）：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
```

第三方 Provider 上 `sonnet` 别名可能解析到和 Anthropic API 不同的版本，必要时用 `ANTHROPIC_DEFAULT_SONNET_MODEL` 钉死版本。

Windows 和 macOS 用户有个坑：独立的 `claude-security` 命令行工具只在 Linux 沙箱里跑（内核 5.19+、Python 3.10+、非 root）。macOS 和 WSL 2 明确不支持，只能回到 Claude Code 会话里用 `/claude-security`。另外如果传了 `--model-base-url`，要 export 那个主机签发的凭证（`ANTHROPIC_AUTH_TOKEN` 或 `ANTHROPIC_API_KEY`）。

## 用 API Key 跑一次扫描要花多少钱

官方文档说得很直白：全仓扫描「可能消耗大量 token，成本随仓库大小、扫描强度和模型上涨」。用 API Key（或中转站 Key）就是按量计费。以 Poixe 官方价 8 折估算，一次扫描读 200 万输入（150 万缓存读 + 50 万新读）、输出 15 万 token：

| 模型（Poixe 8 折） | 输入 / 缓存 / 输出（每百万） | 单次约合 |
|---|---|---|
| Claude Sonnet 5.6 | $1.60 / $0.08 / $8 | 约 $2.12 |
| Claude Opus 5.6 | $3.20 / $0.16 / $16 | 约 $4.24 |
| Claude Fable 5.2 | $6.40 / $0.16 / $32 | 约 $8.24 |
| Claude Haiku 5.5 | $0.08 / $0.008 / $0.40 | 约 $0.11（未跨 100K 长上下文档） |

价格来自 2026-12-23 Poixe 价格快照（官方价 × 0.8）。Haiku 5.5 一旦单次请求超过 10 万 token 价格跳 5 倍，所以 200 万 token 的全仓扫描别指望 Haiku 价。想控预算：只扫一个目录、先 `low`/`medium`、复核用 Sonnet，别一上来 Opus 全仓 `high`。

## 五个容易踩的坑

1. **`/security-review` 报 `origin/HEAD` 错**——用 `git remote set-head origin <分支>` 补引用。
2. **WSL 2 / macOS 用不了 `claude-security` 命令行**——改在会话里 `/claude-security`。
3. **GitHub Actions 任务不能拿付费套餐登录**——要有 API 访问或第三方 Provider；fork 来的 PR 默认直接失败；公开仓库的审查结果可能把漏洞公开。
4. **Fable 模型可能弹「safeguards flagged this message」**——Claude Code 会自动回退到 Opus 重试，扫描一般能跑完。
5. **扫描结果不确定、不全面**——同一份代码两次跑可能发现不同问题；插件不能替代静态分析和依赖扫描。

插件在市场上仍标着 beta，命令和参数还会变，文档当前按 v0.13.1 以上校验。

## 参考来源

- [Claude Code 文档：Scan your codebase for vulnerabilities](https://code.claude.com/docs/en/claude-security)
- [Claude Code 文档：Catch security issues as Claude writes code](https://code.claude.com/docs/en/security-guidance)
- [Claude Code 文档：/security-review fails without origin/HEAD](https://code.claude.com/docs/en/errors#security-review-fails-without-origin-head)
- [Claude Marketplace：Claude Security plugin](https://claude.com/marketplace/plugins/claude-security)
- [Claude Help Center：Automated security reviews in Claude Code](https://support.claude.com/en/articles/11932705-automated-security-reviews-in-claude-code)
- [Poixe 文档：Claude Code](https://docs.poixe.com/cn/use-cases/code/claude-code) 与 [Poixe 价格](https://poixe.com/pricing)

---
title: "Codex CLI 怎么更新到最新版：三种升级方式、自带 update 命令与版本没变时的排查（2026）"
pubDatetime: 2026-12-27T11:15:00Z
modDatetime: 2026-12-27T11:15:00Z
description: "Codex CLI 更新实操：官方三条升级路径、自带的 codex update 命令、怎么读 codex --version，以及更新完版本号没变时按什么顺序排查。2026-12-27 在 codex-cli 0.180.0 上实测。"
tags: [codex-cli, codex, cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-update-cover.png"
---

![Codex CLI 官方文档：Get started with Codex CLI，第 1 步 Install Codex](../../../assets/images/blog/codex-cli-update-cover.png)

*OpenAI 的 Codex CLI 文档页，2026-12-27 截图。macOS/Linux 标签里「Install Codex」和「Update Codex」是同一条命令。*

Codex CLI 发版很快。到 2026 年 12 月 27 日，稳定版还是 **0.180.0**（tag `rust-v0.180.0`，12 月 23 日 01:47 UTC 发布），而 alpha 通道已经到 `0.181.0-alpha.29`，就在当天上午发布。所以「codex cli 更新」其实要回答两个问题：我现在在哪个通道上，以及我当初是用什么方式装的。

## 先看现在是什么版本

```bash
codex --version
# codex-cli 0.180.0

npm view @openai/codex dist-tags
# latest: 0.180.0
# alpha: 0.181.0-alpha.29
```

两条命令都是 2026-12-27 跑的。各数字的含义：

| 看哪里 | 表示什么 | 2026-12-27 的值 |
|---|---|---|
| `codex --version` | 你实际在跑的二进制 | `codex-cli 0.180.0` |
| GitHub 最新 release | 最新非 alpha tag | `rust-v0.180.0`，2026-12-23T01:47:07Z 发布 |
| npm `latest` 标签 | `npm install -g @openai/codex` 拉到的版本 | `0.180.0` |
| npm `alpha` 标签 | 预发布通道 | `0.181.0-alpha.29`（GitHub tag `rust-v0.181.0-alpha.29`，2026-12-27T09:53Z） |

`codex --version` 比 `latest` 旧，不代表装坏了，只是你还没为当初那种安装方式执行更新。

## 官方三种更新方式

OpenAI 文档里列了四种安装方式，其中三种是「安装和更新用同一条命令」：

| 安装方式 | 更新命令 | 说明 |
|---|---|---|
| 独立安装脚本（macOS/Linux） | `curl -fsSL https://chatgpt.com/codex/install.sh \| sh` | 与安装命令完全相同 |
| 独立安装脚本（Windows） | `powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 \| iex"` | 文档要求开一个新的 PowerShell 窗口 |
| npm | `npm install -g @openai/codex` | 重新跑一遍安装，见下文实测 |
| Homebrew | `brew upgrade --cask codex` | Codex 是 cask，要带 `--cask`（安装是 `brew install --cask codex`） |

用哪种装的就用哪种更新。最常见的「更新完还是旧版本」就是混着用：新二进制装进了另一个目录，而 shell 先找到的还是旧的那份。

## 自带的 `codex update` 命令

0.180.0 里有一个自更新子命令，如果在正常 release 版上，这是最短的路：

```bash
codex update --help
# Update Codex to the latest version.
# If automatic updates are enabled, this also updates the managed background server.
# Restarting the server may interrupt active or queued work.
```

命令参考里的原话是：当已安装的 release 支持 self-update 时，检查并应用 Codex CLI 更新；debug 构建会打印提示，让你改裝 release 版。也就是说自己编译的、或者在 debug 构建上跑 `codex update`，它不会升级，只会让你去装 release 版——那还是回到安装脚本 / npm / Homebrew。帮助文本还提醒：开了自动更新时，后台托管服务会一起重启，正在跑或排队的工作可能被打断。

![Codex CLI 命令参考页里的 codex update 条目](../../../assets/images/blog/codex-cli-update-2.png)

*OpenAI 的 Codex CLI 命令参考里 `codex update` 这一条，2026-12-27 截图。*

## Linux 上一次 npm 更新的样子

这台机器 2026-12-27 实测：

```bash
npm install -g @openai/codex
# changed 2 packages in 2s
codex --version
# codex-cli 0.180.0
```

两个细节：npm 包会拉平台相关的二进制包，所以版本号没变时重装也会报 `changed 2 packages`；它也不会「已经是最新就跳过」，而是老老实实重装一遍——已经是最新时，比 `codex update` 慢一点，但结果一样。

## 更新完版本没变，按这个顺序查

1. **是不是装了两份。** `which -a codex` 会把 `PATH` 里所有副本列出来。npm 全局安装和独立安装脚本写的不是同一个目录，谁在前面谁生效。
2. **是不是换了 Node 版本管理器。** npm 全局目录属于某一个 Node，如果你在另一个 Node 环境下装的，那份更新就不在当前 `PATH` 里。
3. **Windows 上老窗口的 PATH 缓存。** 文档明确要求安装脚本走完后开新的 PowerShell 窗口。
4. **跑 `codex doctor`。** 它会生成一份本地诊断报告，覆盖安装、配置、认证、运行时、Git、终端、app-server 和会话线程清单。常用参数：`--summary` 只看分组结果行，`--json` 出机器可读报告，`--network-only` 只跑配置、网络环境、provider HTTP 和 Responses WebSocket 检查。

如果版本已经是最新、只是感觉不到变化，去看 release notes：0.180.0 给 `codex exec` 和 `codex review` 加了 `--effort`，还有 `--verbosity`、`--reasoning-summary`，以及长耗时 MCP 任务的实时进度。细节在我们那篇 [Codex CLI 0.180.0 更新说明](/blog/zh/codex-cli-0-180-0/) 里。

## 接了中转的 Codex CLI 怎么更新

更新只会替换 CLI 本体，不会碰 `~/.codex/config.toml`（设了 `CODEX_HOME` 就是 `$CODEX_HOME/config.toml`），所以自定义 provider 那段配置升级后还在：

```toml
model_provider = "codex"
model = "gpt-6.3-astra"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

2026-12-27 查 `GET https://api.poixe.com/v1/models` 有 188 个模型 ID。Poixe AI 按 token 计费，官方价 8.0 折，充值从 $5 起（$5 口径见我们 12 月 25 日的核对）。有个坑值得提前记住：`/v1/responses` 对裸模型名有白名单——我们 12 月 27 日早上给 188 个 ID 各发一条请求，46 个 200、98 个因为「provider 与协议格式」被 400、44 个 503；`deepseek/` 这类带厂商前缀的模型反而能解锁几个。所以更新后 Codex 突然 400，先查这张表：[Responses 白名单实测](/blog/zh/responses-api-model-allowlist-test/)。

更新完用 `codex doctor --network-only --summary` 跑一遍，能同时确认新二进制通过 HTTP 和 Responses WebSocket 还能连上你的 provider。

## 参考来源

- Codex CLI 文档（安装与更新命令）：https://learn.chatgpt.com/docs/cli （2026-12-27 抓取）
- Codex CLI 命令参考（`codex update`、`codex doctor`）：https://learn.chatgpt.com/docs/developer-commands?surface=cli
- GitHub releases API：https://api.github.com/repos/openai/codex/releases/latest 与 `/releases`（2026-12-27 查询）
- npm registry 上 `@openai/codex` 的 dist-tags：https://www.npmjs.com/package/@openai/codex （2026-12-27 查询）
- Poixe AI：模型列表 `https://api.poixe.com/v1/models`，计费文档 https://docs.poixe.com/cn/docs/models-pricing/pricing.md ，价格页 https://poixe.com/pricing （2026-12-27 查询）

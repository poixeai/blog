---
title: "Claude Code 国内使用教程：安装、配置中转 API Key 与常见报错（2026）"
pubDatetime: 2026-12-16T22:10:00Z
modDatetime: 2026-12-16T22:10:00Z
description: "Claude Code 国内怎么装、怎么接中转 API：三行环境变量、ANTHROPIC_BASE_URL 不带 /v1、换第三方 API Key 与模型，以及 Invalid API Key、404、120 秒超时这些报错怎么修。"
tags: [claude-code, api-gateway, china, setup]
draft: false
ogImage: "../../../assets/images/blog/claude-code-china-usage-cover.png"
---

![Poixe 文档 Claude Code 页面与终端演示](../../../assets/images/blog/claude-code-china-usage-cover.png)

*截图：Poixe 文档的 Claude Code 使用场景页（2026-12-17 抓取），环境变量配置就在这张终端演示下方。*

Claude Code 是 Anthropic 出的终端编程 Agent。官方安装文档里，系统要求那一栏除了操作系统和内存，还写着「位于 Anthropic 支持的国家/地区」；用 claude.ai 账号登录的话，免费版还用不了，得订阅。国内用户更常见的走法是：先把 CLI 装上，再用一个 API Key 把它指到兼容 Anthropic Messages 的接口上。工具本身什么都不变——还是那个终端界面，还是那些斜杠命令，改文件、跑 git 都一样。

下面是从装到跑通的完整流程，以及前十分钟最可能遇到的那几个报错。

## 1. 安装 Claude Code

官方推荐原生安装脚本，装完会在后台自动更新：

```bash
# macOS / Linux / WSL
curl -fsSL https://claude.ai/install.sh | bash
```

```powershell
# Windows PowerShell
irm https://claude.ai/install.ps1 | iex
```

Windows CMD 用 `curl -fsSL https://claude.ai/install.cmd -o install.cmd && install.cmd && del install.cmd`。Homebrew（`brew install --cask claude-code`）和 WinGet（`winget install Anthropic.ClaudeCode`）也能装，但这两种方式不会自动升级。官方给的最低要求是 macOS 13+、Windows 10 1809+、Ubuntu 20.04+、Debian 10+、4 GB 内存。装完验证一下：

```bash
claude --version
```

## 2. 拿一个不用海外卡的 API Key

在 Poixe AI 控制台建一个令牌，然后充值，**$5 起充**。按 token 计费，**官方价 8.0 折**；同一个 Key 能调 `/v1/models` 里当前返回的 **186 个模型**，Claude 系列都在里面。

接 Claude Code 时，Base URL 填 `https://api.poixe.com`，**结尾不带 `/v1`**。这是最常见的配置错误：Anthropic Messages 的请求会发到 `{base}/v1/messages`，你要是把 Base URL 写成了带 `/v1` 的，拼出来就是 `/v1/v1/messages`，请求全 404。

如果主域名在你的网络下不稳定，Poixe 文档还列了两个 `api-px.com` 的备用域名：`https://de-fsn-std.api-px.com`（偏吞吐）和 `https://nl-ams-cn.api-px.com`（偏线路质量）。令牌和协议完全一致，而且这两条不经过 CDN，120 秒强制超时也一起没了。

## 3. 配置三行环境变量（第三方 API Key 与模型）

```bash
# macOS / Linux / WSL
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

想长期生效，就把同样三行 `export` 追加到 `~/.bashrc` 或 `~/.zshrc`，然后**重开一个终端**——已经在跑的 shell 读不到新配置。Windows 用：

```powershell
setx ANTHROPIC_BASE_URL "https://api.poixe.com"
setx ANTHROPIC_API_KEY "sk-..."
setx ANTHROPIC_MODEL "claude-sonnet-5-5"
```

然后在项目目录里启动：

```bash
cd /path/to/your/project
claude
```

Claude Code 是在进程启动时读这几个变量的。你在 A 标签页 export 了，B 标签页里已经开着的 `claude` 不会跟着变。

**模型怎么选。** Poixe 不改官方模型名，Claude 系列都是连字符写法：`claude-sonnet-5-5`、`claude-sonnet-5`、`claude-sonnet-4-6`、`claude-opus-5-5`。别凭记忆敲，直接拉实时列表：

```bash
curl -s https://api.poixe.com/v1/models \
  -H "Authorization: Bearer $ANTHROPIC_API_KEY" | grep -o '"id":"[^"]*"' | grep claude
```

## 4. 常见报错，按你遇到的顺序排

| 你看到的报错 | 原因 | 怎么修 |
|---|---|---|
| `Invalid API Key · Please run /login` | 启动 `claude` 的那个 shell 里没导出 `ANTHROPIC_API_KEY` 或 `ANTHROPIC_BASE_URL` | 在同一个 shell 里 `echo $ANTHROPIC_API_KEY` 看有没有值；改完 profile 要重开终端 |
| 所有请求 404，或报 model not found | Base URL 多了 `/v1` 或尾部路径 | 就填 `https://api.poixe.com` |
| `400 context_management: Extra inputs are not permitted` | Claude Code 版本较新，带了接口 schema 不认的字段 | 升级到 2.1.27+，或者 `export CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` |
| 请求跑到 120 秒左右断掉，偶尔返回一页 HTML | 主接口走了 Cloudflare，有强制超时 | 换成直连副接口 `https://api-eu-central-1-dc8.poixe.com`（不经 CDN，约 600 秒上限），或换备用域名；长输出尽量用流式 |
| 状态栏显示 `offline` | Claude Code 靠连 Google 判断在线状态 | Poixe 文档说只是显示问题，不影响调用 |
| Web Fetch 抓网页失败 | 抓取前要回调 Claude 服务做安全检查 | 需要稳定国际连接或全局代理；本地改代码不受影响 |

## 5. 跑一个会话大概花多少钱

折扣是统一的：先按官方 token 单价算官方费用，再打 8.0 折。12 月价格表里的 Claude 模型（美元 / 百万 token）：

| 模型 | 官方 输入 / 输出 | Poixe 输入 / 输出 |
|---|---|---|
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-sonnet-5 | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-sonnet-4-6 | $3.00 / $15.00 | $2.40 / $12.00 |

充值之前还有免费的 **CLI2API** 桶：10 次/分钟、**200 次/天**、每天 200 万 token，免费号和付费号额度一样，可用的模型是 `claude-sonnet-4-6` 和 `claude-haiku-4-5-20251001`。平台把免费资源定位成测试联调用，不保证生产可用——但验证「装没装好、Key 通没通」足够了。

默认没有消费上限，跑长任务时留意控制台用量。想比较这条路线和订阅谁划算、或者充值前想先看看怎么挑中转站，可以接着看[不订阅也能用 Claude Code](https://poixeai.github.io/blog/posts/zh/claude-code-without-subscription/)和 [Claude Code 中转站怎么选](https://poixeai.github.io/blog/posts/zh/claude-code-china-relay-guide/)。

## 一句话总结

| 你要干嘛 | 照着做 |
|---|---|
| 全新安装 | `curl -fsSL https://claude.ai/install.sh \| bash`，再 `claude --version` |
| 不想订阅也要用 | `ANTHROPIC_BASE_URL=https://api.poixe.com` + Poixe 令牌，不带 `/v1` |
| 先免费试 | CLI2API 的 Claude Code 桶，200 次/天 |
| 请求太慢或超时 | 换直连副接口 `api-eu-central-1-dc8.poixe.com`，或备用域名 |

## 参考来源

- Claude Code 安装、系统要求与安装命令：https://code.claude.com/docs/en/setup
- Anthropic 支持的国家/地区：https://www.anthropic.com/supported-countries
- Poixe AI 的 Claude Code 使用指南（环境变量、FAQ、offline 与 Web Fetch 说明）：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 接口地址、备用域名与 120 秒超时：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 计费逻辑（先算官方费用再打折）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI 价格页（2026-12-16 快照）：https://poixe.com/pricing
- Poixe AI 免费模型与 CLI2API 额度：https://poixe.com/products/free
- Poixe AI 模型命名规则：https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe AI 实时模型列表（2026-12-17 抓取，186 个）：https://api.poixe.com/v1/models

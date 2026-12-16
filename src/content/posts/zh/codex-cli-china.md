---
title: "Codex CLI 国内使用教程：安装、config.toml 与国内模型配置（2026）"
pubDatetime: 2026-12-16T23:05:00Z
modDatetime: 2026-12-16T23:05:00Z
description: "Codex CLI 国内怎么用：npm 安装换镜像、config.toml 接 OpenAI 兼容网关、不登录 ChatGPT 只走 API Key，以及换国内模型（DeepSeek、Kimi、Qwen）前要确认的事。"
tags: [codex, api-gateway, china, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-china-cover.png"
---

![Poixe 文档 Codex CLI 中文页面](../../../assets/images/blog/codex-cli-china-cover.png)

*Poixe 文档里的 Codex CLI 页面（简体中文）——安装、config.toml 与环境变量。截图 2026-12-17。*

Codex CLI 是 OpenAI 开源的终端编程代理，Rust 重写，在 GitHub 上有 13.8 万+ star（Apache-2.0）。在国外上手很简单：装好、用 ChatGPT 账号登录、开跑。国内卡住的往往是前两步——默认 npm 源装得慢甚至超时，登录又需要 ChatGPT 账号和稳定的海外网络。这两步都不是必须的：Codex CLI 支持用 API Key 直连兼容 OpenAI Responses 协议的网关，接国内模型也可以，前提是模型别选错。

下面这套配置在我们这边是对着 Poixe AI 跑通的，附上国内网络环境下的几个修法。

![openai/codex GitHub 仓库页](../../../assets/images/blog/codex-cli-china-2.png)

*openai/codex 仓库页——截图时 13.88 万 star，最新 release 0.178.0。截图 2026-12-17。*

## 开始前准备什么

| 项目 | 值 |
|---|---|
| Node.js 与 git | `node -v`、`git --version` 都能输出版本号 |
| API 令牌 | 在 [Poixe 控制台](https://poixe.com/dashboard) 创建，需要支持 OpenAI Responses 协议 |
| Base URL | `https://api.poixe.com/v1`（带 `/v1`） |
| 配置文件 | `~/.codex/config.toml`（Windows 是 `C:\Users\你的用户名\.codex\config.toml`） |
| 密钥变量名 | `K_CODEX`（名字自定，密钥本身放在环境变量里） |

这条路线不需要 ChatGPT 订阅。Poixe 令牌 $5 起充，平台按「官方价 × 8 折」计费，`/v1/models` 实测 2026-12-17 共 186 个模型（[价格页](https://poixe.com/pricing)）。

## 国内安装：四种方式怎么选

OpenAI [官方 CLI 文档](https://learn.chatgpt.com/docs/codex/cli)给了四种安装方式，国内网络下体感差别不小：

| 方式 | 命令 | 国内注意点 |
|---|---|---|
| npm | `npm install -g @openai/codex` | 最常见；默认源卡住就先换国内镜像 |
| 独立安装脚本（macOS/Linux） | `curl -fsSL https://chatgpt.com/codex/install.sh \| sh` | 走 chatgpt.com，这个域名能通就很快 |
| 独立安装脚本（Windows） | `powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 \| iex"` | 新开一个 PowerShell 窗口执行 |
| Homebrew | `brew install --cask codex` | 先得装好 Homebrew 本体 |

npm 装得慢或一直转圈，就给这一条命令指定镜像，装完不用改你平时的 npm 配置：

```bash
npm install -g @openai/codex --registry=https://registry.npmmirror.com
```

2026-12-17 实测 `https://registry.npmmirror.com/@openai/codex` 返回 200，能取到包元数据。装完用 `codex --version` 确认。

## config.toml 怎么写

先建目录（macOS/Linux 执行 `mkdir -p ~/.codex`），然后写入：

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

在你启动 Codex 的那个 shell 里导出 Key：

```bash
echo 'export K_CODEX="你的 Poixe 令牌"' >> ~/.bashrc
source ~/.bashrc
echo $K_CODEX
```

第一次跑失败的人，九成栽在三个细节上：`base_url` 必须带 `/v1`（Claude Code 相反，不带 `/v1`）；`wire_api = "responses"` 不能省，Codex 只说 OpenAI Responses 协议，不是老的 Chat Completions；`env_key` 填的是环境变量**名字**，不是密钥本身。

## 不登录 ChatGPT，只走 API Key

用了自定义 provider + `env_key` 之后，Codex 直接读环境变量，不需要 `codex login`。如果你之前用 ChatGPT 账号登录过，`~/.codex/auth.json` 里缓存的凭据会盖住真实走的是哪条路：先 `codex login status` 看一眼，`codex logout` 清掉，再在配置里加一行 `forced_login_method = "api"`，让这台机器固定走 API Key。

## 换国内模型：先看 Responses 支持

Poixe 的 `/v1/models` 里能看到 `deepseek-flash`、`deepseek-v4-pro`、`kimi-k2.7-code`、`kimi-k2.6`、`qwen3-235b-a22b-instruct-2507` 等国产模型 ID，改 `model =` 那一行就能试。但有两个坑要先说清楚：

- **Codex 只发 Responses 请求。** Poixe 支持的协议里有 OpenAI Responses，但具体到某一个模型、网关侧是否提供 Responses 端点并没有逐个承诺。只支持 Chat Completions 的模型不会自动降级，会直接返回 400 或 404。
- **稳的默认项仍然是 Codex 系列。** Poixe 文档的推荐是 `gpt-5.2-codex`（默认，综合最强）、`gpt-5.1-codex-mini`（最省）、`gpt-5.1-codex-max`（长重构）、`gpt-5-codex`（保守）。想用国产模型，先用一句话的小请求验证通，再放进真实仓库。

平台另外提供 106 个免费模型（模型名加 `:free` 后缀），拿来冒烟测试可以，同样受 Responses 那条限制。

## 网络本身出问题时

主域名 `api.poixe.com` 走 Cloudflare，单请求有 120 秒硬上限。Codex 跑长任务时可能正好撞上，返回的是一张 HTML 超时页而不是 JSON。按 [Base URL 文档](https://docs.poixe.com/cn/api-reference/introduction/base-url)有两种换法：

| 现象 | 怎么改 |
|---|---|
| 请求总在 120 秒左右断掉 | 换直连节点：`https://api-eu-central-1-dc8.poixe.com/v1`（或 `dc15`） |
| 运营商把主域名拦了 | 换备用域名：`https://de-fsn-std.api-px.com/v1` 或 `https://nl-ams-cn.api-px.com/v1` |

换域名时保留 `/v1` 和同一个令牌。直连节点没有 120 秒上限，但每个节点是单点，客户端最好在 dc8 和 dc15 之间做失败切换。

## 报错速查

| 报错 | 多半是 |
|---|---|
| 401 | `echo $K_CODEX` 输出是空行，或令牌没有该模型的权限 |
| 404 / 模型不存在 | 模型 ID 拼错，或网关侧该模型没有 Responses 端点 |
| 400 | `wire_api` 写成了 `"chat"`，或 base URL 拼成 `/v1/v1` |
| 返回 HTML 而不是 JSON | 撞了 Cloudflare 的 120 秒上限，换直连节点 |
| npm 安装卡住 | 默认源不通，改用 `--registry=https://registry.npmmirror.com` |

## 参考来源

- Poixe 文档 — Codex CLI（安装、config.toml、环境变量、模型建议）：https://docs.poixe.com/cn/use-cases/code/codex
- Poixe 文档 — Base URL（主域名 / 直连 / 备用与 120 秒上限）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 计费逻辑（官方价 × 平台折扣）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- OpenAI Codex CLI 官方文档 — 安装方式：https://learn.chatgpt.com/docs/codex/cli
- openai/codex GitHub 仓库（star、协议、版本）：https://github.com/openai/codex
- Poixe 模型列表（186 个，含 `deepseek-flash` / `kimi-k2.7-code` / `qwen3-235b-a22b-instruct-2507`）：https://api.poixe.com/v1/models（2026-12-17 实测）
- Poixe 价格页：https://poixe.com/pricing

---
title: "Codex CLI API Key 配置：config.toml、env_key 与 not working 排查（2026）"
pubDatetime: 2026-12-16T19:05:00Z
modDatetime: 2026-12-16T19:05:00Z
description: "Codex CLI 用 API Key 连中转网关：config.toml 怎么写、env_key 为什么不是 OPENAI_API_KEY，以及 401、400 鉴权头冲突、模型找不到这些 not working 报错怎么修。"
tags: [codex, api-gateway, troubleshooting, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-api-key-cover.png"
---

![OpenAI 官方 Authentication 文档页：ChatGPT 与 Codex 客户端的登录方式](../../../assets/images/blog/codex-cli-api-key-cover.png)

*截图：OpenAI 官方 Authentication 文档（2026-12-17 抓取），Codex CLI 支持 ChatGPT 登录或 API Key 两种方式。*

Codex CLI 完全可以用 API Key 跑，不用买 ChatGPT 订阅。麻烦的是官方文档把「读哪个环境变量」「config.toml 写什么」「为什么 Key 没错却返回 401」分散在好几页里。下面这份配置按 Poixe AI 这类 OpenAI 兼容网关实测整理，后面附上搜得最多的 `codex cli api key not working` 对照表。

## 两种登录方式，共用一份凭据缓存

OpenAI 的 Authentication 文档写了两种登录：**Sign in with ChatGPT**（走订阅）和 **Sign in with an API key**（按量计费）。用 API Key 时，建议把 Key 通过管道交给登录命令，而不是直接写进配置文件：

```bash
printenv OPENAI_API_KEY | codex login --with-api-key
codex login status
```

不管走哪条路，凭据都会缓存到 `~/.codex/auth.json` 或系统钥匙串（由 `cli_auth_credentials_store` 决定）。`auth.json` 里是 token，按密码对待。要从 ChatGPT 登录切到 API Key，先 `codex logout`；不想让人误用 ChatGPT 登录，可以在配置里写 `forced_login_method = "api"`。

有个细节：`codex login --with-api-key` 是拿 OpenAI 官方鉴权。如果你用的是下面这种带 `env_key` 的自定义 Provider（中转场景），Codex 读的是那个环境变量，根本不需要 `codex login`；而 `auth.json` 里残留的 ChatGPT 登录状态，反而会让你搞不清到底在用哪条路，所以先 `codex login status` 看一眼。

## 连中转网关的 config.toml

新建 `~/.codex/config.toml`（Windows 是 `C:\Users\你的用户名\.codex\config.toml`）：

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

然后在**启动 Codex 的那个 shell** 里导入 Key：

```bash
echo 'export K_CODEX="你的-poixe-key"' >> ~/.bashrc
source ~/.bashrc
echo $K_CODEX          # 应该打印出 Key，而不是空行
```

每一行各干一件事，每一行也都是经典踩坑点：

| 配置项 | 作用 | 常见错误 |
|---|---|---|
| `base_url` | 网关地址，要带 `/v1` | 漏掉 `/v1`，或者写成 `/v1/v1` |
| `wire_api = "responses"` | Codex 说的是 OpenAI Responses 协议 | 填成 `"chat"`；网关必须支持 Responses |
| `env_key` | **变量名**，不是 Key 本身 | 把 Key 直接粘贴到这个字段 |
| `model` | 必须是网关上有的模型 | 照抄博客里的模型名不核对 |

模型名在 Poixe AI 上保持上游原名（可选的 `provider/` 前缀和 `:free` 后缀见文档的[模型命名](https://docs.poixe.com/cn/api-reference/introduction/model-naming)页）。2026-12-17 用 `GET https://api.poixe.com/v1/models` 核对，Codex 系列有这些：

| 模型 | 适合干嘛 |
|---|---|
| `gpt-5.3-codex` | 列表里最新，重构和多步改动 |
| `gpt-5.2-codex` | 文档默认首选 |
| `gpt-5.1-codex` | 稳定日常主力 |
| `gpt-5.1-codex-max` | 长任务、迁移、长时间 Agent 循环 |
| `gpt-5.1-codex-mini` | 最省钱，小修小补、生成脚手架 |
| `gpt-5-codex` | 需要旧行为时的保守选择 |

![Poixe 文档的模型命名页](../../../assets/images/blog/codex-cli-api-key-2.png)

*截图：Poixe 文档「模型命名」页——上游原名、可选厂商前缀、`:free` 后缀。*

## env_key 不是 OPENAI_API_KEY

最典型的「API Key 不生效」是这样的：`OPENAI_API_KEY` 导出了，`config.toml` 里写 `env_key = "K_CODEX"`，然后所有请求 401。Codex 不会猜，`env_key` 指定的就是唯一一个变量名。两种自洽的写法：

- 写 `env_key = "K_CODEX"` 并导出 `K_CODEX`（Poixe 文档的示例）；
- 或者改成 `env_key = "OPENAI_API_KEY"`，别再多导一个变量。

「导出一个、写另一个」怎么都不行。还有 shell 的坑：`export` 写进 `~/.bashrc`，对 zsh 终端、IDE 任务、systemd 服务都不生效。在启动 Codex 的同一个终端里 `echo $K_CODEX` 确认。

如果你只想改**内置** OpenAI Provider 的地址，而不是新建 Provider，官方文档给了个更短的写法：在 `config.toml` 顶部写 `openai_base_url = "https://api.poixe.com/v1"`。这条走的是 OpenAI 登录态（ChatGPT 或 `codex login --with-api-key` 存的 Key），不走 `env_key`。两种方案选一种，混着用就会变成同时发两个鉴权头。

## not working：报错 → 原因 → 修法

| 现象 | 大概率原因 | 怎么修 |
|---|---|---|
| 401 / invalid API key | 变量在启动 shell 里看不到，或缓存了 ChatGPT 登录 | `echo $K_CODEX`；`codex login status`；`codex logout` |
| 400 "Conflicting API keys found across multiple auth headers" | 同时发了两个不同 Key 的鉴权头 | 只发一个；取消多余的 `OPENAI_API_KEY` 或重复的 `x-api-key` |
| 404 / model not found | 模型 ID 网关上没有 | 对照 `GET https://api.poixe.com/v1/models` |
| 流中断、工具调用异常 | `wire_api` 写成 `"chat"`，网关的 Codex 模型只走 Responses | 改回 `wire_api = "responses"` |
| 改了 `model_provider` 不生效 | 配置写在项目级 `.codex/config.toml` | 仓库级配置里的 Provider 键会被忽略并打印警告，挪回 `~/.codex/config.toml` |
| 返回 HTML 页面而不是 JSON | 撞上主节点的 120 秒 CDN 超时 | 换 Base URL 页里的备用节点 |
| `reasoning.encrypted_content` 缺失 | 网关主动过滤 | 设计如此，不是报错 |

有两个命令能省掉大半排查：`codex doctor` 会输出安装、配置、鉴权、运行时和 Git 的诊断报告；TUI 里 `/debug-config` 能看到加载了哪些配置层。如果配置好像没被读到，再看一下 `CODEX_HOME`——默认是 `~/.codex`。

## 多少钱：pricing 与免费额度

Poixe 的计费是按官方价算一次，再扣平台折扣：每次请求按厂商官方单价算官方成本，然后**8.0 折（便宜 20%）**扣余额，**$5 起充**。2026-12-17 上架的 186 个模型里有 106 个免费可调，适合拿来试通链路，不过 Codex 系列本身是付费模型。如果想把 Claude Code 也放在同一份余额里，它的 Base URL 是 `https://api.poixe.com`（不带 `/v1`），同一个 token 通用。

## 参考来源

- OpenAI — Codex CLI 认证文档：https://learn.chatgpt.com/docs/auth（2026-12-17 核对）
- OpenAI — Codex CLI 介绍：https://developers.openai.com/codex/cli/
- OpenAI — Codex CLI 命令参考：https://developers.openai.com/codex/cli/reference
- OpenAI — 高级配置（自定义 Model Provider）：https://learn.chatgpt.com/docs/config-file/config-advanced
- Poixe 文档 — Codex CLI：https://docs.poixe.com/cn/use-cases/code/codex
- Poixe 文档 — 模型命名：https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe 文档 — 错误类型概览：https://docs.poixe.com/cn/api-reference/introduction/errors/overview
- Poixe 文档 — 接口地址（Base URL）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 价格：https://poixe.com/pricing
- Poixe AI 免费模型：https://poixe.com/products/free
- 模型列表：https://api.poixe.com/v1/models（186 个模型，2026-12-17 核对）

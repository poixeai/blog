---
title: "Crush 配置自定义 Provider：用 OpenAI 兼容接口接 Poixe AI，一把 Key 用 186 个模型（2026）"
pubDatetime: 2026-12-20T00:12:00Z
modDatetime: 2026-12-20T00:12:00Z
description: "Charm 的终端编程 Agent Crush 添加自定义模型服务：provider add --type completions + https://api.poixe.com/v1，model add 登记 Claude Sonnet 5.5、自动发现 186 个模型、large/small 双模型槽位、会话亲和 Header，以及类型填错或少了 /v1 对应的报错。"
tags: [crush, charm, terminal, coding-agent, custom-provider, openai-compatible, tutorial]
draft: false
ogImage: "../../../assets/images/blog/crush-custom-provider-cover.png"
---

![Charm Crush 的 GitHub 仓库页面](../../../assets/images/blog/crush-custom-provider-cover.png)

*Charm 的 Crush 仓库，2026-12-20 查：29,778 star、2,435 fork。来源：github.com/charmbracelet/crush。*

Crush 是 Charm 出的终端编程 Agent：单个 Go 二进制，带模型选择器、LSP 上下文和 MCP 支持，就是给「自带模型端点」的人准备的。官方文档说得很直接：任何 OpenAI 兼容或 Anthropic 兼容的 API，都能用几条命令加成**自定义 Provider**。

拿中转 Key 来配正合适。一把 Poixe AI Key 能调用 `https://api.poixe.com/v1` 上的 186 个模型 ID（`/v1/models`，2026-12-20 实测），官方价 8 折，而且能在同一个会话里从 Claude 切到 GPT、Gemini、DeepSeek，不用重启。

## 安装 Crush

```bash
brew install charmbracelet/tap/crush        # macOS / Linux
npm install -g @charmland/crush             # 任意系统
winget install charmbracelet.crush          # Windows
go install github.com/charmbracelet/crush@latest
```

配置放在 `~/.config/crush/crushrc`（Windows 是 `%USERPROFILE%\.config\crush\crushrc`）——对，就是 Bash 脚本。旧的 `crush.json` 仍能加载，但文档已标为弃用，新配置建议直接用 `crushrc`。优先级数字越小越优先：

| 优先级 | 文件 |
|---|---|
| 1 | `./.crushrc` |
| 2 | `./crushrc` |
| 3 | `~/.config/crush/crushrc` |

项目级配置会从当前目录一路查到 Git 根目录；`crush --clean` 会跳过所有配置启动，用来判断「是本地覆盖还是真出问题」最快。

## 把 Poixe 加成自定义 Provider

Provider 的**类型**不是装饰，它决定 Crush 用哪种协议格式说话：

| 类型 | 适用场景 | Poixe 地址 |
|---|---|---|
| `completions` | 非 OpenAI 厂商的 OpenAI 兼容 Chat Completions | `https://api.poixe.com/v1` |
| `responses` | OpenAI Responses API（一般是代理 OpenAI 请求时） | `https://api.poixe.com/v1` |
| `messages` | Anthropic Messages API | `https://api.poixe.com/v1` |

Poixe 上多数模型选 `completions` 就对了。写进 `~/.config/crush/crushrc`：

```bash
provider add poixe \
  --name "Poixe AI" \
  --type completions \
  --base-url "https://api.poixe.com/v1" \
  --api-key "$POIXE_API_KEY"
```

`base_url` 保留 `/v1`——Crush 自己会拼 `/chat/completions`。旧值（`openai`、`openai-compat`、`anthropic`）加载时会自动迁移，老配置不用改。

![Crush 官方文档：Custom Providers 页面](../../../assets/images/blog/crush-custom-provider-2.png)

*Crush 文档的「Custom Providers」页，三种 Provider 类型和会话亲和 Header 都写在这里。来源：crush.charm.land，2026-12-20 截图。*

## 登记要用的模型

声明模型后，Crush 才能显示友好名称、上下文窗口，以及用于费用显示的单价。价格单位是「美元 / 百万 token」，Poixe 的价是官方标价 × 0.8：

| 模型 ID | 输入 | 输出 | 缓存命中 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.008 |
| gemini-helium | $1.20 | $6.00 | $0.06 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.16 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.32 |

（Poixe 价格接口，2026-12-20。）然后在 `crushrc` 里：

```bash
model add poixe/claude-sonnet-5-5 \
  --name "Claude Sonnet 5.5" \
  --context-window 200000 \
  --default-max-tokens 64000 \
  --price-input 1.6 \
  --price-output 8 \
  --price-cache-hit 0.16

model add poixe/claude-haiku-5-5 \
  --name "Claude Haiku 5.5" \
  --context-window 200000 \
  --default-max-tokens 32000 \
  --price-input 0.08 \
  --price-output 0.4 \
  --price-cache-hit 0.008
```

`context_window` 请按你实际选的模型改——Poixe 的 `/v1/models` 只返回 ID，窗口数值去模型页看。几个值得用的模型参数：`--thinking toggleable` 打开思考开关，`--supports-images true` 开视觉，`--reasoning-level` 可以列出多档推理强度，让一个模型在选择器里只占一行。

## 也可以让 Crush 自己去发现模型

自定义 Provider 只填了 base URL、没写模型列表时，**会自动发现**：读对方的 `/models` 接口。指向 Poixe 就是 186 个 ID。在 `provider add` 上加 `--discover-models true`，发现的模型会和你手写的合并，冲突时以你写的为准。省心的做法是：全量发现 + 只手动登记常用的两三个，费用和上下文窗口在关键模型上才不会写错。

## 固定 large / small 两个槽位

Crush 有两个模型槽位：`large` 是主力编程模型，`small` 负责起会话名之类的轻量任务。

```bash
model large poixe/claude-sonnet-5-5 --think
model small poixe/claude-haiku-5-5
```

之后在 `crushrc` 里用 `$(model large)` 就能打印当前选择；运行中按 `ctrl+l` 仍可随时打开模型选择器切换。

## 会话亲和 Header

Crush 每个请求都带一个会话 ID 的哈希，放在 `x-session-id` 和 `x-session-affinity` 里，方便前面的网关把同一会话钉在一个上游，让 prompt cache 保持热着。如果网关读自己的 Header，可以指定：

```bash
provider add poixe --session-affinity-header x-your-gateway-session
```

值必须是合法的 HTTP Header 名，否则配置加载失败。自定义 Provider 尤其要留意这一点：内置 Provider 通常在 Catwalk 条目里已经配好对应的路由 Header。

## 想走 Anthropic Messages 也可以

Poixe 同时暴露 `/v1/messages`，所以 Anthropic 兼容类型也能用：

```bash
provider add poixe-anthropic \
  --name "Poixe (Anthropic)" \
  --type messages \
  --base-url "https://api.poixe.com/v1" \
  --api-key "$POIXE_API_KEY" \
  --extra-header anthropic-version 2023-06-01

model add poixe-anthropic/claude-sonnet-5-5 \
  --name "Claude Sonnet 5.5 (Messages)" \
  --context-window 200000 \
  --default-max-tokens 64000 \
  --thinking toggleable \
  --supports-images true
```

这跟 Crush 文档里的 Anthropic 示例一致：base URL 到 `/v1` 为止，并显式加上 `anthropic-version`。两条路选一条就好——把 Chat Completions 的地址填进 `messages` 类型的 Provider，是最常见的配错方式。

## 出问题时对照

| 现象 | 先查什么 |
|---|---|
| 每个请求都 400 | Provider 类型和端点不匹配（比如 `messages` 指着 Chat Completions 地址） |
| `/chat/completions` 404 | `base_url` 少了 `/v1`，或已经以 `/chat/completions` 结尾 |
| 提示模型不存在 | ID 写了点号（`claude-sonnet-5.5`），Poixe 里是连字符 `claude-sonnet-5-5` |
| 改了配置没反应 | 项目里的 `./crushrc` / `./.crushrc` 覆盖了全局配置，用 `crush --clean` 验证 |
| 认证 Header 没带上 | `$POIXE_API_KEY` 没设；值为空的 Header 会被直接丢掉 |
| Provider 加载失败 | `--session-affinity-header` 不是合法的 HTTP Header 名 |

## 参考来源

- [Crush 文档 — Custom Providers](https://crush.charm.land/providers/custom)（Provider 类型、OpenAI 兼容与 Anthropic 兼容示例、会话亲和 Header；2026-12-20 核对）
- [Crush 文档 — Provider and Model Commands](https://crush.charm.land/providers/reference)（`provider add` / `model add` / `model large` 参数、发现规则、空值 Header 丢弃；2026-12-20 核对）
- [Crush 文档 — Configuration](https://crush.charm.land/configuration)（`crushrc` 路径与优先级、旧版 `crush.json`、`--clean`；2026-12-20 核对）
- [Crush 文档 — Local Models](https://crush.charm.land/providers/local)（OpenAI 兼容 Provider 的自动发现规则；2026-12-20 核对）
- [GitHub — charmbracelet/crush](https://github.com/charmbracelet/crush)（29,778 star、2,435 fork，GitHub API，2026-12-20 查）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格](https://poixe.com/pricing)（186 个模型 ID、8 折、$5 起充；2026-12-20 核对）；[免费模型](https://poixe.com/products/free)（约 106 个）
- 本站相关：[Goose 自定义 Provider](/blog/posts/zh/goose-custom-provider/)、[OpenCode 自定义 Provider](/blog/posts/zh/opencode-custom-provider-poixe/)、[Poixe Base URL 说明](/blog/posts/zh/poixe-base-url-guide/)

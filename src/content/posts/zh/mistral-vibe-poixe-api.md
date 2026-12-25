---
title: "Mistral Vibe 接 Poixe：config.toml 配一个 OpenAI 兼容 provider，两个必踩的坑（2026）"
pubDatetime: 2026-12-25T06:40:00Z
modDatetime: 2026-12-25T06:40:00Z
description: "Mistral Vibe 是 Mistral 开源的终端编程 Agent（Apache 2.0）。默认用 Mistral 账号登录，但 ~/.vibe/config.toml 里的 [[providers]] 能让它连任何 OpenAI 兼容网关。下面是接 Poixe AI 的可用配置、折后单价，以及会让自定义模型翻车（失败）的两件事：流式回复里的 token usage，和 max_context_length。"
tags: [mistral-vibe, poixe, coding-agent, api-gateway, config]
draft: false
ogImage: "../../../assets/images/blog/mistral-vibe-poixe-api-cover.png"
---

![github.com/mistralai/mistral-vibe 仓库页，2026-12-25 截图](../../../assets/images/blog/mistral-vibe-poixe-api-cover.png)

*`github.com/mistralai/mistral-vibe`，2026-12-25 截图：Apache-2.0、5.8k star、最新 release v3.2.9。*

Mistral 的 [Vibe](https://github.com/mistralai/mistral-vibe) 是开源的终端编程 Agent，README 一句话自我介绍是「Minimal CLI coding agent by Mistral」，Apache 2.0 协议。截至 2026-12-25 有 5,754 star、114 个 release，最新版本 v3.2.9（12 月 23 日）。Mistral 这周刚给它换了新 harness、重测了分数，那部分[单独写了一篇](/blog/posts/zh/mistral-vibe-harness-upgrade/)。对不在 Mistral 生态里的人来说，Vibe 更实际的价值是它的配置**能接任何 OpenAI 兼容服务商**，不只是 Mistral 自家 API。

这篇讲怎么把 Vibe 接到 Poixe AI。先说清两件事：Poixe 目前货架上没有 Mistral 5 Nano / Flash（2026-12-25 查 `api.poixe.com/v1/models` 共 188 个模型，无 `mistral` 条目），所以你是在用 Vibe 的 harness 跑别家的模型；而 Vibe 的 harness 是照 Mistral 自家模型调的，后面的分数能看出差别。

## 安装

macOS / Linux 一行脚本。它会检查 `uv`，没有就装，然后用 `uv tool` 安装或升级 `mistral-vibe`：

```bash
curl -LsSf https://mistral.ai/vibe/install.sh | bash
vibe --version
```

已经在用 `uv` 的话，`uv tool install --python 3.14 mistral-vibe` 在哪个平台都一样。Windows 要先装 `uv`，再跑同一条命令。Vibe 需要带 GIL 的 Python 3.12+；README 特意钉 `--python 3.14`，因为有些依赖还没出 3.15 的 wheel。新开终端提示找不到 `vibe`，跑一下 `uv tool update-shell`。

## 配置文件在哪

Vibe 会合并两处 `config.toml`：

- **项目级**：从当前目录往上找最近的 `.vibe/config.toml`（到 home 为止），只有你信任这个目录之后才会加载。
- **用户级**：`~/.vibe/config.toml`，外加可选的只读分片 `~/.vibe/config.d/*.toml`。

`VIBE_HOME` 可以整体挪走配置目录（`config.toml`、`.env`、agents、skills、logs 都在里面）。启动时 Vibe 会警告写了不认识的 key 并提示正确拼法；`vibe config schema` 能打全量 JSON schema，`strict_config = true`（或 `VIBE_STRICT_CONFIG=1`）会让未知 key 直接拒绝启动，放在 CI 里挺合适。

## 接 Poixe 的 provider 块

往 `~/.vibe/config.toml` 加一个 provider 预设和几个模型预设。下面就是官方文档里的写法，换成 Poixe 的值：

```toml
active_model = "poixe-kimi"

[[providers]]
name = "poixe"
api_base = "https://api.poixe.com/v1"
api_key_env_var = "POIXE_API_KEY"
api_style = "openai"
backend = "generic"

[[models]]
name = "kimi-k2.7-code"
provider = "poixe"
alias = "poixe-kimi"
max_context_length = 128000
input_price = 0.768
output_price = 3.176

[[models]]
name = "deepseek-v4-flash"
provider = "poixe"
alias = "poixe-ds"
max_context_length = 128000
input_price = 0.2388
output_price = 0.9552

[[models]]
name = "claude-sonnet-5-6"
provider = "poixe"
alias = "poixe-sonnet"
max_context_length = 128000
input_price = 1.6
output_price = 8.0
```

```bash
export POIXE_API_KEY=sk-...      # 或者写进 ~/.vibe/.env
cd /path/to/project
vibe
```

会话里 `/model` 切模型，`/status` 看当前模型、provider 和凭据来源（shell 环境变量 → `.env` → 系统 keyring，按这个优先级）。`active_model` 要填 **alias**，不是上游模型 id。`input_price` / `output_price` 是可选的预设字段，上面填的是这三个模型在 Poixe 的折后（8 折）每百万 token 单价，快照时间 2026-12-25：

| Poixe 上的模型 id | 输入 | 缓存读取 | 输出 |
|---|---|---|---|
| `kimi-k2.7-code` | $0.768 | $0.152 | $3.176 |
| `deepseek-v4-flash` | $0.2388 | $0.0048 | $0.9552 |
| `claude-sonnet-5-6` | $1.60 | $0.08 | $8.00 |

## 两个必踩的坑

**1. 第三方服务商必须在流式回复里返回 token usage。** 官方文档原话是服务端要支持 `stream_options.include_usage`，否则 Vibe 没法对一轮对话记账。Poixe 这一条是过的——2026-12-25 我们向 `https://api.poixe.com/v1/chat/completions` 发了一条真实流式请求，带 `"stream": true` 和 `"stream_options": {"include_usage": true}`，返回 200，`[DONE]` 之前最后一个 `data:` chunk 里有 `usage` 对象（prompt、completion、缓存 token 数都在）。一个小怪异点：请求写的是 `deepseek-v4-flash`，返回里的 `model` 字段写的是 `deepseek-flash`，Vibe 认的是你自己的 alias，不受影响。自定义模型跑到一半突然失败，先去查是不是网关把流里的 usage 剥掉了。

**2. Vibe 从没见过的模型，要自己填 `max_context_length`。** 内置预设只认识 Mistral 自己的模型目录；查不到的模型 id，就得在模型预设里给上下文窗口。数值请用模型厂商官方文档写的那个——上面的 `128000` 只是占位，按你选的模型改。`config.d/` 里的分片是只读的、按文件名顺序合并，所以给某个 provider 单独放一个 drop-in 文件也行，不用动主配置。

文档示例里没写、但第三个可选写法：如果服务商发的是短期 token，把 `api_key_env_var` 换成 `credential_command = ["your-token-helper", "--profile", "work"]`，Vibe 会执行它读打印出来的 token，被拒了就重跑刷新。Poixe 的 key 是静态的，这里用不上。

## 混搭 harness 和模型，值不值？

先知道你在买什么。Mistral 的 harness 是照自家模型调的，Artificial Analysis 那张指数上 Vibe 也只跑过少数几个模型。2026-12-25 的实时榜单里，Mistral Vibe 跑 **Mistral 5 Flash（Max）是 47.5**、**Mistral 5 Nano（Max）是 41.7**，但同一个 harness、同样最高档，跑 **GPT-6 Luna（Max）只有 21.4**、**GLM-5.3-Flash（Max）36.8**。把强模型塞进别家的 harness，拿不到那个模型的招牌分数。

真要跑，挑为工具调用和写码调的模型，顺带看价格：Poixe 上 `kimi-k2.7-code`（$0.768 / $3.176 每百万 token）和 `deepseek-v4-flash`（$0.2388 / $0.9552）是明确定位写码的两个。Poixe 5 美元起充、按官方价 8 折计费，OpenAI 兼容端点是 `https://api.poixe.com/v1`，实时的模型清单和价格看 [docs.poixe.com](https://docs.poixe.com) 与[价格页](https://poixe.com/pricing)。Vibe 默认开遥测（`enable_telemetry = true`）；当 `api_base` 不在 `mistral.ai` 域下时它按文档不再向 Mistral 发崩溃报告，想全关在 `config.toml` 里改。

## 参考来源

- [docs.mistral.ai — Vibe CLI：安装与设置](https://docs.mistral.ai/vibe/code/cli)：安装脚本、uv、`vibe --setup`、更新与重置
- [docs.mistral.ai — API keys and profiles](https://docs.mistral.ai/vibe/code/cli/api-keys-profiles)：`[[providers]]` / `[[models]]` 示例、环境变量优先级、`credential_command`、`/model`、`/status`
- [docs.mistral.ai — Configuration](https://docs.mistral.ai/vibe/code/cli/configuration)：`config.toml` 位置、`config.d/`、`VIBE_HOME`、`stream_options.include_usage` 要求、`max_context_length`、遥测开关
- [github.com/mistralai/mistral-vibe](https://github.com/mistralai/mistral-vibe)：README、Apache-2.0、release（5,754 star；最新 v3.2.9，2026-12-25）
- [Artificial Analysis — Coding Agent Benchmarks](https://artificialanalysis.ai/agents/coding-agents)：2026-12-25 各模型跑 Mistral Vibe 的 index 分数
- Poixe AI：[模型列表](https://api.poixe.com/v1/models) · [价格](https://poixe.com/pricing) · [文档](https://docs.poixe.com)：188 个模型与 8 折价格，2026-12-25 核对
- 本站相关：[Mistral Vibe 换 harness 后分数怎么变了](/blog/posts/zh/mistral-vibe-harness-upgrade/)

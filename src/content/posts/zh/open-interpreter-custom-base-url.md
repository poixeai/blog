---
title: "Open Interpreter 接入第三方 API：config.toml 的 model_providers、wire_api 与 /v1 规则（2026）"
pubDatetime: 2026-12-21T13:18:00Z
modDatetime: 2026-12-21T13:18:00Z
description: "重写后的 Open Interpreter（Rust 版，OpenAI Codex 的分支）怎么接第三方 API：~/.openinterpreter/config.toml 里的 model_providers、responses/chat/messages 三种 wire_api、为什么 Anthropic 协议不能带 /v1，以及桌面端「Use Chat Completions」开关。以 Poixe AI 为例。"
tags: [open-interpreter, coding-agent, openai-compatible, config, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/open-interpreter-custom-base-url-cover.png"
---

![openinterpreter/openinterpreter 在 GitHub 上的社交预览图：69k star、6k fork](../../../assets/images/blog/open-interpreter-custom-base-url-cover.png)

*GitHub 给 `openinterpreter/openinterpreter` 生成的预览图，2026-12-21 下载：69k star、6k fork，Apache-2.0 协议。*

老教程里那个 Python 版的 Open Interpreter 已经变了。仓库从 `OpenInterpreter/open-interpreter` 搬到了 `openinterpreter/openinterpreter`，现在有 **69,111** star（2026-12-21 查询），用 Rust 重写，README 的原话是「OpenAI Codex 的一个分支，专注模拟最能发挥便宜模型性能的 agent harness」。最新版本 **0.0.71**（2026-12-07）。

改写的连带结果是：自定义端点不再是以前那套设置，改成了 TOML 里的 provider 块，再加一个只有三个取值的 `wire_api` 字段——它决定客户端到底去请求 `/responses`、`/chat/completions` 还是 `/v1/messages`。这两样填错，第一次请求就会报一个看起来像「Key 不对」的 404。

## 安装与配置文件位置

macOS / Linux 用 `curl -fsSL https://www.openinterpreter.com/install | sh`，Windows 用 `irm https://www.openinterpreter.com/install.ps1 | iex`。脚本会装一个 `interpreter` 到 `~/.local/bin`，外加短别名 `i`。

配置按下面的顺序读取，后面的覆盖前面的：

| 层级 | 位置 / 写法 |
|---|---|
| 用户配置 | `~/.openinterpreter/config.toml` |
| 项目配置 | 受信任项目里的 `.openinterpreter/config.toml` |
| 单次覆盖 | `interpreter -c key=value`、`--profile <名字>` |

项目配置只在受信任的项目里生效；TUI 里输入 `/debug-config` 会打印当前生效值和来源，排查「为什么请求打到了别的地址」最快。

## 接中转站的 provider 块

以 Poixe AI 为例，四行加一个表头：

```toml
model_provider = "poixe"
model = "deepseek-v4-flash"

[model_providers.poixe]
name = "Poixe"
base_url = "https://api.poixe.com/v1"
env_key = "POIXE_API_KEY"
wire_api = "responses"
```

然后 `export POIXE_API_KEY=...`。密钥从 `env_key` 指定的环境变量读取，官方文档明确不建议写进配置文件。`model` 要填厂商的模型 ID 原样，不是显示名。

![Open Interpreter 官方文档 Model Providers 一节的截图：model_providers.acme 的 TOML 示例](../../../assets/images/blog/open-interpreter-custom-base-url-2.png)

*官方文档里的自定义 provider 示例，2026-12-21 截取：`base_url`、`env_key`、`wire_api` 三个字段决定能不能接通。*

## wire_api 决定请求哪个路径

这个值不是摆设。0.0.71 源码（`codex-rs/core/src/client.rs`）里每个取值对应固定路径，客户端把 `base_url` 去掉末尾斜杠后直接拼接：

| `wire_api` | 拼上的路径 | 用 `https://api.poixe.com/v1` 的结果 |
|---|---|---|
| `responses`（文档示例默认） | `/responses` | `https://api.poixe.com/v1/responses` |
| `chat` | `/chat/completions` | `https://api.poixe.com/v1/chat/completions` |
| `messages` | `/v1/messages` | `https://api.poixe.com/v1/v1/messages`——错了 |

最后一行是坑：Anthropic 路径本身已经带了 `/v1`，所以走 Messages 协议时 base URL 只能写到域名，跟 Poixe 文档给 Claude Code 的写法一致：

```toml
[model_providers.poixe_anthropic]
name = "Poixe (Messages)"
base_url = "https://api.poixe.com"
env_key = "POIXE_API_KEY"
wire_api = "messages"
```

Messages 模式下客户端会自动把 `Authorization: Bearer` 换成 `x-api-key`，并补上 `anthropic-version: 2023-06-01`（源码 `codex-rs/model-provider/src/auth.rs`）。

## 404 和「不支持」怎么排

- **每个请求都 404。** 先检查 `/v1` 写没写对：`responses`、`chat` 要带，`messages` 不能带。把模型名填进 `base_url` 也会 404，桌面端文档把它列为头号常见错误。
- **模型不支持 `/responses`。** Poixe 不做协议转换：Responses 请求只会发给原生支持 Responses 的厂商。模型只支持 Chat Completions 时，把 `wire_api` 改成 `chat`，或者单次运行加 `interpreter --chat-completions`（非交互用 `interpreter exec --chat-completions "..."`）。
- **密钥为空。** `env_key` 只是变量名，变量没导出就没有凭据；用 `/debug-config` 看 provider 是否解析到。

## 桌面端：另一套模型选择器

桌面版（Interpreter: The Desktop Agent）按模型单独保存：**Settings → Models → New Model → Custom endpoint**，填 Base URL、API Key、Model ID。**Use Chat Completions** 默认关闭；保存时会探测端点是否支持 Responses，只有在不支持时才需要打开。内置预设包括 OpenAI、OpenRouter、Ollama、LM Studio、NVIDIA NIM。

## 值得知道的 harness 模式

`/harness` 用来切换提示词和工具面，底层还是同一个运行时：`native`、`claude-code`、`claude-code-bare`、`zcode`、`kimi-code`、`kimi-cli`、`qwen-code`、`deepseek-tui`、`swe-agent`、`minimal`。不设置时按 provider 或模型自动挑：Claude 模型和 `messages` 走 `claude-code`，`deepseek` 走 `claude-code-bare`，Qwen 走 `qwen-code`，Kimi 走 `kimi-code`。`harness_guidance = false` 可以去掉额外的可靠性提示块。

## Poixe AI 的数字（2026-12-20 核对）

Poixe AI 共 **186 个模型 ID**，2,000 档按官方价 0.8 倍计费，约 106 个免费，$5 起充。OpenAI 系接口 base URL 为 `https://api.poixe.com/v1`；Anthropic Messages 用 `https://api.poixe.com`，不带 `/v1`。本轮检查时 Poixe 接口不可达，以上数字沿用前一天核对结果。

## 参考来源

- Open Interpreter 仓库源码（tag `rust-v0.0.71`）：https://github.com/openinterpreter/openinterpreter — `codex-rs/core/src/client.rs`、`codex-rs/codex-client/src/provider.rs`、`codex-rs/model-provider/src/auth.rs`
- Open Interpreter 文档 — 配置：https://www.openinterpreter.com/docs/terminal/config
- Open Interpreter 文档 — Model Providers：https://www.openinterpreter.com/docs/terminal/providers
- Open Interpreter 文档 — 桌面端 Connect a model：https://www.openinterpreter.com/docs/desktop/models
- 0.0.71 发布说明（2026-12-07）：https://github.com/openinterpreter/openinterpreter/releases/tag/rust-v0.0.71
- Poixe AI 价格与协议文档：https://poixe.com/pricing ，https://docs.poixe.com

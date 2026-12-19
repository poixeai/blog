---
title: "Codex CLI 配置 DeepSeek 教程：官方 config.toml、模型名与真实费用（2026）"
pubDatetime: 2026-12-19T02:15:00Z
modDatetime: 2026-12-19T02:15:00Z
description: "DeepSeek 官方文档已经给出 Codex 接入页：一键脚本，或者手写 models.json + config.toml，把 Codex CLI 指向 deepseek-flash / deepseek-v4-pro。本文列出两个文件的写法、中转平台上真实存在的模型 ID，以及高峰/空闲时段的 8 折价格。"
tags: [codex, deepseek, api-gateway, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-deepseek-cover.png"
---

![DeepSeek API 文档 Integrate with Codex 页面](../../../assets/images/blog/codex-cli-deepseek-cover.png)

*DeepSeek API 文档「Integrate with Codex」页（2026-12-19 截取）：一键脚本是选项 1，手动 models.json + config.toml 在下面。*

Codex CLI 是 OpenAI 的终端编程代理。以前想让它跑别家模型，基本靠社区折腾；现在 DeepSeek 官方文档直接写了「Integrate with Codex」——因为 DeepSeek API 原生支持 OpenAI Responses 协议。同一份配置同时覆盖 Codex CLI、ChatGPT 桌面端和 VS Code 的 Codex IDE 扩展。下面说清官方的两种配法、模型名怎么选，以及实际费用。

## DeepSeek 提供了哪些模型

| | deepseek-flash | deepseek-v4-pro |
|---|---|---|
| 实际版本 | DeepSeek-V4.1-Flash-1214 | DeepSeek-V4-Pro-0813 |
| 上下文 / 最大输出 | 1M / 384K Token | 1M / 384K Token |
| 视觉输入 | 支持 | 不支持 |
| Responses API、工具调用 | 支持 | 支持 |
| 并发上限（DeepSeek 官方） | 2,500 | 500 |

今天要用的模型 ID 是 `deepseek-flash`。旧名 `deepseek-v4-flash` 仍然被接受，但请求同样由 V4.1-Flash-1214 处理、按 Flash 价格计费。Poixe 的 `/v1/models` 里能看到 `deepseek-flash`、`deepseek-v4-flash`、`deepseek-v4-pro` 三个 ID。

## 方式一：一键脚本

DeepSeek 的安装脚本会同时处理两个文件：

```bash
bash <(curl -fsSL https://cdn.deepseek.com/api-docs/codex-deepseek-setup-en.sh)
```

Windows 在 PowerShell 里跑 `irm https://cdn.deepseek.com/api-docs/codex-deepseek-setup-en.ps1 | iex`。运行前先启动过一次 Codex，确保 `~/.codex` 目录存在。菜单里三个选项最常用：**1** 配置 `deepseek-flash`（支持图片输入），**2** 配置 `deepseek-v4-pro`，**9** 清除所有 DeepSeek 设置、恢复 Codex 默认配置。首次运行会要求输入 DeepSeek 平台的 `sk-` 开头 API Key。

脚本会把你现有的 `config.toml` 备份到 `~/.codex/backup-deepseek/`，写入模型目录 `~/.codex/models.json`，再修改 `config.toml`。它要求 Codex **0.164 及以上**，并默认开启 Alpha Search 联网搜索；对 `deepseek-flash` 还会把工具调用走 Code Mode，同时启用 Computer Use 和 Browser Use。

## 方式二：两个文件，以及怎么接到中转

先写 `models.json`。这个文件把 OpenAI 内置模型通常自带的元数据告诉 Codex：`context_window` 1048576、推理档位（low / high / max）、`tool_mode: "code_mode_only"`、`minimal_client_version` 0.164.0，以及 `deepseek-flash` 的 `input_modalities` 含 `image`。

再改 `~/.codex/config.toml`：

```toml
model = "deepseek-flash"
model_provider = "deepseek"
preferred_auth_method = "apikey"
forced_login_method = "api"
model_reasoning_effort = "high"
model_catalog_json = "~/.codex/models.json"

[model_providers.deepseek]
name = "deepseek"
base_url = "https://api.deepseek.com/"
wire_api = "responses"
experimental_bearer_token = "<your DeepSeek API Key>"
supports_standalone_web_search = true
```

改两处就能接到中转平台：把 `base_url` 换成 `https://api.poixe.com/v1`（必须带 `/v1`），把明文 Token 换成环境变量，避免密钥躺在配置文件里：

```toml
[model_providers.poixe]
name = "poixe"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

在启动 `codex` 的同一个 shell 里导出 `K_CODEX`，`model = "deepseek-flash"` 和 `model_catalog_json` 保持不变。Poixe 文档的 Codex 页面用的也是 `env_key = "K_CODEX"` 这个写法。

| 字段 | 作用 | 常见坑 |
|---|---|---|
| `model` | 默认模型 | 写了 `/v1/models` 里没有的名字 |
| `model_provider` | 对应 `[model_providers.<id>]` 段 | 两处 id 拼写不一致 |
| `forced_login_method = "api"` | 跳过 ChatGPT 登录 | `auth.json` 里的旧登录态可能接管请求 |
| `wire_api = "responses"` | Codex 走 Responses，DeepSeek 原生支持 | 写成 `"chat"` 会导致工具调用失败 |
| `model_catalog_json` | 声明 1M 上下文和推理档位 | 缺这个文件，Codex 用默认元数据 |
| `env_key` vs `experimental_bearer_token` | 从环境变量读密钥 vs 写死在文件里 | 变量没导出就 401 |

## 高峰 / 空闲：一次对话到底多少钱

DeepSeek 对这些模型分时段计价。高峰是**UTC 周一至周五 01:00–04:00 和 06:00–10:00**（北京时间 9:00–12:00、14:00–18:00），中国法定节假日除外；其余时间都是空闲时段，包括周末全天，价格正好是高峰的一半。Poixe 按同一份官方价格计算，再叠加平台的 **8 折**折扣。

| 模型 | 时段 | 输入 / 百万 | 输出 / 百万 | 8 折后 |
|---|---|---|---|---|
| deepseek-flash | 高峰 | $0.30 | $1.20 | $0.24 / $0.96 |
| deepseek-flash | 空闲 | $0.15 | $0.60 | $0.12 / $0.48 |
| deepseek-v4-pro | 高峰 | $1.32 | $3.96 | $1.06 / $3.17 |
| deepseek-v4-pro | 空闲 | $0.66 | $1.98 | $0.53 / $1.58 |

缓存命中是另一个变量：高峰时 Flash 每百万 $0.006、V4-Pro $0.044。Codex 长会话每一轮都会重发整段对话，大部分输入会走缓存命中；但缓存是按模型和供应商隔离的，切换任一个就会重新冷启动。Poixe 最低 $5 起充。

![DeepSeek Models & Pricing 页面](../../../assets/images/blog/codex-cli-deepseek-2.png)

*DeepSeek 的 Models & Pricing 表（2026-12-19 截取），脚注里写明了高峰时段定义。*

## 切换后容易遇到的报错

- **模型不存在。** 用 `deepseek-flash` 或 `deepseek-v4-pro`，别猜 `-1214` 这类带日期的 ID，先查 `GET /v1/models`。
- **新装完就 401。** 可能是 `~/.codex/auth.json` 里缓存了 ChatGPT 登录态，或 `env_key` 指向的变量没导出。跑 `codex login status`，并在同一个 shell 里 `echo` 一下变量。
- **路径出现 `/v1/v1`。** `base_url` 写到 `/v1` 为止，后面由客户端拼接。
- **旧会话不见了。** 没删除。DeepSeek 文档说明 Codex 按登录方式分组保存历史：ChatGPT 订阅创建的会话和第三方 API Key 创建的会话分开存放，只显示当前配置对应的那一组。
- **联网搜索被关了。** 在 `config.toml` 顶层、第一个 `[section]` 之前写 `web_search = "disabled"` 后重启。在 DeepSeek 官方 API 上，Alpha Search 的 Search 和 Fetch 按每 1,000 次成功请求 $0.75 计费；走中转时是否可用取决于网关。
- **长任务两分钟左右断掉。** Poixe 主接口经过 Cloudflare，有 120 秒强制超时，可能返回 HTML 页面而不是 JSON。文档里给了不经 CDN 的副接口（约 600 秒），长流式任务可以换过去。

## 参考来源

- DeepSeek API 文档，Integrate with Codex — https://api-docs.deepseek.com/quick_start/agent_integrations/codex/
- DeepSeek API 文档，Models & Pricing（分时价格与脚注）— https://api-docs.deepseek.com/quick_start/pricing
- Poixe AI 文档，Codex CLI — https://docs.poixe.com/cn/use-cases/code/codex
- Poixe AI 文档，接口地址（120 秒 CDN 超时）— https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 文档，模型价格（平台折扣）— https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI 模型列表 — https://api.poixe.com/v1/models
- Poixe AI 定价页 — https://poixe.com/pricing

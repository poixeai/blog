---
title: "vLLM 0.36.0 支持 Anthropic /v1/messages：让 Claude Code 接本地 vLLM 的配置、报错与取舍（2026）"
pubDatetime: 2026-12-25T21:05:00Z
modDatetime: 2026-12-25T21:05:00Z
description: "vLLM 0.36.0（2026-12-25）在 Rust 前端补齐 Anthropic Messages API：/v1/messages、/v1/messages/count_tokens、tool_addition，还会自动剥掉 Claude Code 的账单头。本文给可复制的环境变量、--served-model-name 斜杠坑、max_tokens:0 400、WebSearch 400，以及自建和用网关的成本对比。"
tags: [vllm, claude-code, anthropic-api, self-hosting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/vllm-anthropic-messages-claude-code-cover.jpg"
---

![vLLM v0.36.0 发布说明页面，2026 年 12 月 25 日](../../../assets/images/blog/vllm-anthropic-messages-claude-code-cover.jpg)

*vLLM v0.36.0 的 GitHub 发布页（2026-12-25）：1,055 个提交，第 5 条「Rust frontend & API」里的 Anthropic `/v1/messages`。*

想让 Claude Code 跑在自己机器上的模型，卡点从来不是模型，而是协议。Claude Code 说的是 Anthropic 的 Messages API（`/v1/messages`），不是 OpenAI 的 `/v1/chat/completions`。**vLLM 0.36.0**（12 月 25 日发布）把这层补进了 Rust 前端——比自己在代理里改 header 省事得多。

下面讲清改了什么、怎么配、会踩哪 5 个报错。

## vLLM 0.36.0 到底加了什么

这个版本有 1,055 个提交、427 位贡献者，相关的是 **Rust frontend & API** 这一段：

- **Anthropic Messages API**：`vllm-rs` 现在提供 `/v1/messages`、`/v1/messages/render`、`/v1/messages/count_tokens`（PR #64998），并支持分离式 prefill/decode 的参数转发（#71279、#71286）。
- **会话中途新增工具 `tool_addition`**（#73833）：Claude Code 会在会话里动态声明新工具，过去这些工具被塞到 prompt 顶部的工具表里，导致整段前缀 KV 缓存失效；现在挂到对应的 developer turn 上，前面的缓存还能用。
- **剥掉 Claude Code 的账单头**（#71828）：Claude Code 会在 system prompt 里注入每请求变化的 `x-anthropic-billing-header`（`cch=...`），等于每次前缀都不一样；vLLM 现在在 chat 和 response 路由上都会剔掉它。
- **`VLLM_USE_RUST_FRONTEND=auto`**（#72401），背后是 `vllm-rs frontend --dry-run`（#72400）：配置支持就用 Rust，不支持回退 Python。

要注意一点：Rust 前端仍然是可选项，`VLLM_USE_RUST_FRONTEND` 默认 `0`（Python 前端）。Python 前端其实早就支持 Anthropic Messages API，这版只是让 Rust 前端追上，并顺手修了几个 Claude Code 专属的缓存问题。

![vLLM 官方文档的 Claude Code 集成页：六个环境变量和前缀缓存警告，2026-12-26 截图](../../../assets/images/blog/vllm-anthropic-messages-claude-code-2.jpg)

*vLLM 官方 Claude Code 集成页：六个环境变量，以及那段关于前缀缓存被拖慢 90% 的 Warning。*

## 启动服务

```bash
# 开 Rust 前端；工具解析器按你的模型选
VLLM_USE_RUST_FRONTEND=1 vllm serve openai/gpt-oss-120b \
  --served-model-name my-model \
  --enable-auto-tool-choice --tool-call-parser openai
```

工具调用不是可选功能——Claude Code 整个循环都是工具调用，所以 `--enable-auto-tool-choice` 和正确的 `--tool-call-parser` 必须有。官方文档的例子用的就是 `openai/gpt-oss-120b`。

## Claude Code 的六个环境变量

来自 [vLLM 官方 Claude Code 集成页](https://docs.vllm.ai/en/stable/serving/integrations/claude_code)：

| 变量 | 取值 |
|---|---|
| `ANTHROPIC_BASE_URL` | 指向你的 vLLM，默认端口 8000 |
| `ANTHROPIC_API_KEY` | 随便填，vLLM 默认不校验 |
| `ANTHROPIC_AUTH_TOKEN` | 必填，随便填 |
| `ANTHROPIC_DEFAULT_OPUS_MODEL` | Opus 档请求用的模型名 |
| `ANTHROPIC_DEFAULT_SONNET_MODEL` | Sonnet 档请求用的模型名 |
| `ANTHROPIC_DEFAULT_HAIKU_MODEL` | Haiku 档请求用的模型名 |

```bash
ANTHROPIC_BASE_URL=http://localhost:8000 \
ANTHROPIC_API_KEY=dummy \
ANTHROPIC_AUTH_TOKEN=dummy \
ANTHROPIC_DEFAULT_OPUS_MODEL=my-model \
ANTHROPIC_DEFAULT_SONNET_MODEL=my-model \
ANTHROPIC_DEFAULT_HAIKU_MODEL=my-model \
claude
```

## 会踩的 5 个报错

**1. 模型明明加载了却报「Model not found」。** Claude Code 不接受带斜杠的模型名。你要是没加 `--served-model-name`，Hugging Face 上的 `openai/gpt-oss-120b` 这种 id 是对不上的，必须用平铺的别名起服务。

**2. `max_tokens: 0` 直接 400。** Anthropic 官方允许用 `max_tokens: 0` 预热 prompt 缓存、不生成内容。vLLM 每个请求至少采样一个 token，所以会拒绝：*"max_tokens=0 (prompt-cache pre-warming) is not supported"*。改成 `max_tokens: 1`。

**3. WebSearch 报 `tool type 'web_search_...' is not supported`。** Claude Code 的 WebSearch 是 Anthropic 服务端工具，vLLM 不跑服务端工具，带它的请求会 400。改用提供搜索的 MCP server。

**4. 工具调用一直不触发。** 基本是 `--tool-call-parser` 填错或漏了，对照 vLLM 的 Tool Calling 文档确认你那个模型的解析器，别先怀疑 Claude Code。

**5. Rust 和 Python 前端对「关闭思考」处理不一样。** Rust 前端把 `thinking: {"type": "disabled"}` 降成 `reasoning_effort="none"`；Python 前端可能根据模型 prompt 的渲染方式选 `"low"`。如果你的模型压根关不掉推理，请求就会在这里挂。两个前端不能当成完全等价，换之前把模型、renderer、reasoning parser 都跑一遍。另外老版本 vLLM（0.17.1 之前）还得在 `~/.claude/settings.json` 里加 `"CLAUDE_CODE_ATTRIBUTION_HEADER": "0"`，否则每请求变化的哈希会把前缀缓存打废，推理慢 90%（Unsloth 那篇博客测过）。

## 自建还是用现成网关？

只有两种情况值得自建：卡已经在手，或者数据不能出内网。其余场景（220B 级 MoE、天天跑的 Agent 循环）走 API 往往更便宜。

| | 自建 vLLM 0.36.0 | Poixe AI 网关 |
|---|---|---|
| 协议 | Anthropic `/v1/messages`（Rust/Python 前端） | Anthropic 入口 `https://api.poixe.com`（无 `/v1`）、OpenAI 兼容 `https://api.poixe.com/v1` |
| 接 Claude Code | `ANTHROPIC_BASE_URL` 指自己服务器 | `ANTHROPIC_BASE_URL=https://api.poixe.com` |
| 可选模型 | 显存能给多少算多少 | 188 个模型 ID（12-26 核对），约 106 个免费 |
| 价格举例 | 硬件 + 运维 | `gpt-oss-120b` 标价 $0.15 / $0.60 每百万 token，8 折后 $0.12 / $0.48 |
| 计费 | 电费 + 空闲 GPU | 按量充值，$5 起 |

上面 5 个报错里有好几个（账单头剥离、前缀缓存处理、Anthropic 原生档位映射）在托管网关那边是别人替你做的。只想要 Claude Code 跑 `gpt-oss-120b` 或 `claude-sonnet-5-6`，填个 base URL 加 token 就完事；自建留给「主机本身才是目的」的场景。

## 参考来源

- [vLLM v0.36.0 发布说明（2026-12-25）](https://github.com/vllm-project/vllm/releases/tag/v0.36.0)
- [vLLM 文档：Claude Code 集成](https://docs.vllm.ai/en/stable/serving/integrations/claude_code)
- [v0.36.0 标签下的 docs 原文 claude_code.md](https://raw.githubusercontent.com/vllm-project/vllm/v0.36.0/docs/serving/integrations/claude_code.md)
- [vLLM PR #64998 — Rust 前端 `/v1/messages`](https://github.com/vllm-project/vllm/pull/64998)
- [vLLM `rust/README.md` — `VLLM_USE_RUST_FRONTEND`](https://github.com/vllm-project/vllm/blob/main/rust/README.md)
- [Poixe AI 价格页](https://poixe.com/pricing) · [Poixe 文档](https://docs.poixe.com) · 模型列表 `https://api.poixe.com/v1/models`（2026-12-26 查询）

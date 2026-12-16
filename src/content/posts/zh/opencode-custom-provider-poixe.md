---
title: "OpenCode 接入 Poixe AI：一段 opencode.jsonc 配置跑 186 个模型"
pubDatetime: 2026-12-16T13:55:53Z
modDatetime: 2026-12-16T13:55:53Z
description: "可复制的 opencode.jsonc 配置：把 Poixe AI 加为 OpenCode 自定义 provider（baseURL、环境变量、模型 ID），以及最容易踩的三个坑。"
tags: [opencode, api-gateway, claude-code]
draft: false
ogImage: "../../../assets/images/blog/opencode-poixe-cover.png"
---

![OpenCode 官网首页：开源编程 Agent](../../../assets/images/blog/opencode-poixe-cover.png)

*截图：opencode.ai 首页，2026-12-16 抓取。*

OpenCode 的 provider 清单来自 [models.dev](https://models.dev)，主流厂商基本都在里面，但像 Poixe AI 这种 OpenAI 兼容网关不在目录中。官方文档的 **Custom** 一节就是为这种情况准备的，下面这份配置已对照文档和实时模型列表核对过。

## 配置长这样

在 `opencode.jsonc` 里加上这段（结构照官方文档的 `Custom` 示例）：

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "providers": {
    "poixe": {
      "name": "Poixe AI",
      "env": ["POIXE_API_KEY"],
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": {
        "baseURL": "https://api.poixe.com/v1"
      },
      "models": {
        "gpt-5.2-codex": { "name": "GPT-5.2 Codex" },
        "claude-sonnet-5-5": { "name": "Claude Sonnet 5.5" }
      }
    }
  }
}
```

然后导出 Key、选模型：

```bash
export POIXE_API_KEY="sk-..."
# OpenCode 里：
# /models  → 选择 poixe/gpt-5.2-codex
```

## 每个字段什么意思

| 字段 | 作用 |
|---|---|
| `providers.poixe` | Provider ID；模型引用写成 `poixe/<模型ID>` |
| `env` | 按顺序查找凭证的环境变量名（这里用 `POIXE_API_KEY`） |
| `package` | 运行时包；`@opencode/ai/providers/openai-compatible` 走 OpenAI Chat Completions 协议 |
| `settings.baseURL` | 网关地址，**要带 `/v1`** |
| `models` | 模型 ID（必须与网关返回的完全一致）→ 显示名 |

![OpenCode Providers 文档页](../../../assets/images/blog/opencode-poixe-docs.png)

*截图：opencode.ai/docs/providers，2026-12-16 抓取。*

## 三个最容易踩的坑

1. **`baseURL` 漏掉 `/v1`**：openai-compatible 运行时会在后面拼 `/chat/completions`，所以地址必须是 `https://api.poixe.com/v1`。少了 `/v1` 全部 404。
2. **模型 ID 写错**：`models` 里的 key 必须和 `api.poixe.com/v1/models` 返回的完全一致（`gpt-5.2-codex`、`claude-sonnet-5-5` 等）。改配置前先看一眼列表——目前返回 186 个模型，名字会随版本变化。
3. **启动 OpenCode 的 shell 里没导出 `POIXE_API_KEY`**：`env` 只是告诉它去哪找，变量本身要真的存在。

## 为什么把 OpenCode 指到 Poixe

- 一个 Key 覆盖 186 个模型（GPT、Claude、Gemini、Grok、DeepSeek、Qwen、Kimi、GLM），支持 OpenAI 兼容、Anthropic Messages 和 OpenAI Responses 三种协议。
- 所有上架模型平台价 8.0 折（官方美元价 8 折），$5 起充。
- 约 106 个模型可以先免费调用（`:free` 后缀 / CLI2API 配额），够在花钱前把这份配置验证通。

如果你同时用 Claude Code 或 Codex CLI，同一把 Key 也能用——Anthropic Messages 的地址是 `https://api.poixe.com`（不带 `/v1`），Responses 的接法见文档。

## 参考来源

- OpenCode Providers 文档（Custom 一节）：https://opencode.ai/docs/providers/
- OpenCode 官网：https://opencode.ai/
- Poixe AI 模型列表：https://api.poixe.com/v1/models
- Poixe AI 价格：https://poixe.com/pricing
- Poixe AI 免费模型与配额：https://poixe.com/products/free

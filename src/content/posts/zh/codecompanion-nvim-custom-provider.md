---
title: "CodeCompanion.nvim 自定义 provider：Neovim 接入 Poixe AI 的 OpenAI 兼容接口（2026）"
pubDatetime: 2026-12-25T14:10:00Z
modDatetime: 2026-12-25T14:10:00Z
description: "Neovim 用 CodeCompanion 接第三方 API 的完整配置：扩展 openai_compatible 适配器，base_url 填 https://api.poixe.com 且不能带 /v1，模型 ID 要手写，附 Lua 配置、价格表和两个必踩的报错。"
tags: [neovim, codecompanion, openai-compatible, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codecompanion-nvim-custom-provider-cover.png"
---

![CodeCompanion.nvim 的 GitHub 仓库页](../../../assets/images/blog/codecompanion-nvim-custom-provider-cover.png)

*CodeCompanion.nvim 的 GitHub 仓库页，2026-12-25 查看时为 6,998 star。*

想在 Neovim 里用 AI 聊天、行内改写和 agent，CodeCompanion（`olimorris/codecompanion.nvim`，Apache-2.0，约 7k star）大概是用户最多的插件。它内置 Anthropic、OpenAI、Gemini、DeepSeek、Kimi、Mistral、OpenRouter、xAI 等适配器；凡是走 OpenAI Chat Completions 协议的服务——公司网关、LM Studio、vLLM，或者 Poixe AI 这样的聚合站——都用 `openai_compatible` 适配器扩展。官方文档有通用写法，这篇是把 base_url 换成 Poixe 的可复制版本，顺带讲清第一次配置最容易翻车的两个地方。

![CodeCompanion 官方文档：Connecting an OpenAI-Compatible Provider](../../../assets/images/blog/codecompanion-nvim-custom-provider-2.png)

*CodeCompanion 官方文档（v20.7.0）：`openai_compatible` 只要一个地址、一个 key 和一个名字。*

## 配置代码

塞进 `setup()`（用 lazy.nvim 就放在 `opts` 里）：

```lua
require("codecompanion").setup({
  adapters = {
    http = {
      poixe = function()
        return require("codecompanion.adapters").extend("openai_compatible", {
          formatted_name = "Poixe AI",
          env = {
            url = "https://api.poixe.com",   -- 这里不要带 /v1
            api_key = "POIXE_API_KEY",       -- 写环境变量的名字，不是 key 本身
          },
          schema = {
            model = {
              default = "claude-sonnet-5-6",
              choices = {
                "claude-sonnet-5-6",
                "claude-opus-5-6",
                "gpt-5.6-luna",
                "gemini-helium",
                "kimi-k2.7-code",
              },
            },
          },
        })
      end,
    },
  },
})
```

四个细节决定能不能跑起来：

- **`url` 不能以 `/v1` 结尾。** 适配器会自动拼上 `chat_url`（默认 `/v1/chat/completions`）和 `models_endpoint`（默认 `/v1/models`）。写成 `https://api.poixe.com/v1`，实际请求就成了 `/v1/v1/chat/completions`，返回一个很像“网关挂了”的 404。
- **`api_key` 填的是环境变量名。** CodeCompanion 在发请求时才解析它，所以 key 留在 shell 里（`export POIXE_API_KEY=...`），不用写进 `init.lua`；也支持 `cmd:` 和 `file:` 前缀，比如 `file:~/.config/poixe/key`。
- **不写 `api_key` 就会发 `OPENAI_API_KEY`。** 官方文档专门提醒过这点：如果你本机同时导出了 OpenAI 的 key，中转会收到错的 token，然后 401。
- **`formatted_name` 只是显示名，但建议写上。** 不写的话，所有基于 `openai_compatible` 的适配器都会显示成 "OpenAI Compatible"。

## 模型要手写，别信 /v1/models 的顺序

没配模型时，适配器会去调 `models_endpoint` 然后拿第一个 ID。2026-12-25 实测 `GET https://api.poixe.com/v1/models` 返回 **188 个 ID**，第一个是 `grok-3-mini`——这只是接口返回顺序，不是拿来写代码的模型。另外两条规则来自官方文档：模型列表缓存 1,800 秒（`adapters.http.opts.cache_models_for`），而且所有基于 `openai_compatible` 的适配器共用这份缓存，定义第二个网关时可能拿到第一个网关的模型列表。所以每个适配器都老老实实写 `default` 和 `choices`。

## 设成 chat 和 inline 的默认适配器

```lua
interactions = {
  chat = { adapter = "poixe" },
  inline = { adapter = { name = "poixe", model = "claude-sonnet-5-6" } },
},
```

聊天缓冲区里按 `ga` 会列出 `adapters.http` 下的所有适配器以及内置预设；加 `adapters.http.opts.show_presets = false` 就只显示自己的。inline 可以单独指定模型，用一个便宜快的模型做单行改写、把贵的留给聊天，比较省钱。

## 同一把 key 能买到什么

Poixe 的计费是三步：先按厂商官方价算出官方成本，再乘平台折扣，最后从美元余额里扣。2026-12-25 它的价格接口在付费路由上 `level_config` 是 `0.8`（即 8 折），各模型 `price_config` 如下：

| 模型 ID | 官方价 输入 / 输出（每百万 token） | Poixe 折后 |
|---|---|---|
| `claude-sonnet-5-6` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-6` | $4.00 / $20.00 | $3.20 / $16.00 |
| `gpt-5.6-luna` | $0.20 / $1.20 | $0.16 / $0.96 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `kimi-k2.7-code` | $0.96 / $3.97 | $0.77 / $3.18 |

同一把 key 在同一个 host 上说三种协议，以后想换适配器不用再开账号：OpenAI 兼容在 `https://api.poixe.com/v1/chat/completions`（就是上面配的这条），Gemini Content 在 `https://api.poixe.com/v1beta/models/<id>:generateContent`（用 `x-goog-api-key` 头），Anthropic Messages 的 base 是 `https://api.poixe.com`。

## 报错对照

- **401** — Neovim 进程里那个环境变量是空的，或者适配器回退用了 `OPENAI_API_KEY`。先在启动 nvim 的那个 shell 里 `echo $POIXE_API_KEY` 确认有值。
- **每次聊天都 404** — `url` 里带了 `/v1`，或者把完整的 `chat_url` 误填进了 `url`。
- **Model not found** — ID 必须从 `/v1/models` 原样抄；各平台写法不一样（`gemini-helium` 不带代际号，Claude 用连字符不用点）。
- **便宜模型回复为空或工具报错** — `openai_compatible` 默认假定支持流式、工具调用和图片，缺哪个就关哪个：`opts = { stream = false, tools = false, vision = false }`。
- **要用 Responses API** — 提供 `/v1/responses` 的网关要扩展 `openai` 适配器并写完整 URL，不是 `openai_compatible`。
- **调试** — 设 `opts.log_level = "DEBUG"`，发一条消息，再跑 `:checkhealth codecompanion` 找日志文件。

## 参考来源

- [CodeCompanion 文档 — Connecting an OpenAI-Compatible Provider](https://codecompanion.olimorris.dev/guides/openai-compatible-providers.html)，2026-12-25 查看（文档版本 v20.7.0）
- [CodeCompanion 文档 — Configuring HTTP Adapters](https://codecompanion.olimorris.dev/configuration/adapters-http.html)：适配器默认值、`env` 写法、模型缓存
- [olimorris/codecompanion.nvim](https://github.com/olimorris/codecompanion.nvim)：README；2026-12-25 通过 GitHub API 查得 6,998 star
- [Poixe 文档 — 模型计费](https://docs.poixe.com/en/docs/models-pricing/pricing)、[OpenAI Chat Completions 协议](https://docs.poixe.com/cn/api-reference/text-api/openai-completions/overview)
- 2026-12-25 实测：`GET https://api.poixe.com/v1/models` 返回 188 个 id，第一个为 `grok-3-mini`；价格接口 `gemini/default/*`、`claude/anthropic/*`、`chatgpt/default/*`、`kimi/default/*` 的 `level_config` 为 0.8

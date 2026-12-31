---
title: "Page Assist 自定义 OpenAI 兼容 API 怎么配：Base URL、模型列表与「No model found」报错（接 Poixe AI，2026-12）"
pubDatetime: 2026-12-31T07:20:00Z
modDatetime: 2026-12-31T07:20:00Z
description: "Page Assist 在 Chrome 有 30 万用户、GitHub 8.4k 星、最新版 v1.5.98，自带 37 个 OpenAI 兼容预设里没有 Poixe AI。选 Custom，Base URL 填 https://api.poixe.com/v1，粘贴令牌后勾选模型即可。本文给出完整步骤、为什么 /v1 不能少、「No model found」到底是谁的错，以及 Poixe 目前喂不了的两个功能（知识库向量模型、TTS）。"
tags: [page-assist, openai-compatible, api-gateway, browser-extension]
draft: false
ogImage: "../../../assets/images/blog/page-assist-custom-openai-provider-cover.png"
---

![Page Assist 的 GitHub 仓库页，2026 年 12 月 31 日：8.4k 星、MIT 许可、最新版 v1.5.98](../../../assets/images/blog/page-assist-custom-openai-provider-cover.png)

*2026-12-31 截的 Page Assist 仓库页：8,413 星、MIT 许可、最新版 v1.5.98 发布于 12 月 27 日。图：github.com/n4ze3m/page-assist 截图。*

Page Assist 是个浏览器扩展：任意标签页右侧开一个侧边栏聊天（Ctrl+Shift+Y），还有一个独立的全页 Web UI（Ctrl+Shift+L）。它最早是 Ollama 的前端，现在 Chrome 应用商店显示 **30 万用户**、4.4 分（248 个评分），GitHub **8,413 星**，12 月 27 日刚发 v1.5.98——但那个设置页其实接受任何 OpenAI 兼容端点。

问题在于它的文档里列了 **37 个预设服务商**（Ollama、LM Studio、llama.cpp、OpenAI、DeepSeek、OpenRouter、Moonshot、BigModel、MiniMax、TencentCloud、AlibabaCloud、Anthropic (Claude) 等），里面**没有 Poixe AI**。所以整套配置就落在一个下拉框上：选 **Custom**。

![Page Assist 文档里的 OpenAI 兼容服务商列表：AIHubMix、LM Studio、Ollama、OpenAI、OpenRouter……Moonshot、Anthropic (Claude)、BigModel](../../../assets/images/blog/page-assist-custom-openai-provider-2.png)

*2026-12-31 打开的 Page Assist 文档页。列表从 AIHubMix 到 Protoface 共 37 个预设，不含 Poixe AI；下文用的是同一个下拉框最后面的 Custom 选项。图：仓库 docs/providers/openai.md 截图。*

## 一步步填

| 步骤 | 位置 | 填什么 |
|---|---|---|
| 1 | 工具栏图标 → Settings | — |
| 2 | **OpenAI Compatible API** 标签 | 点 **Add Provider** |
| 3 | 服务商下拉框 | **Custom** |
| 4 | Provider Name | `Poixe AI`（随便起名） |
| 5 | Base URL | `https://api.poixe.com/v1` |
| 6 | API Key | Poixe 的令牌 |
| 7 | Save | 弹出模型列表，勾选要用的 ID |

这个输入框自带的提示原文是 *"The base URL of the OpenAI API provider. eg (http://localhost:1234/v1)"*——扩展会自己在后面拼 `/chat/completions`，所以 Base URL 要保留 `/v1`，又不能把后面那段一起写进去。三种写法差别很大：

| 你填的 Base URL | 扩展实际请求 | 结果 |
|---|---|---|
| `https://api.poixe.com/v1` | `/v1/chat/completions` | 正确 |
| `https://api.poixe.com` | `/chat/completions` | 404 |
| `https://api.poixe.com/v1/chat/completions` | `/v1/chat/completions/chat/completions` | 404 |

（2026-12-31 实测：`GET https://api.poixe.com/models` 不带 `/v1` 返回 `404 page not found`。）

## 模型 ID：188 个，等你勾

`GET https://api.poixe.com/v1/models` 在 2026-12-31 返回 **188 个模型 ID**。常见的写法长这样：`gpt-6.3-astra`、`claude-opus-5-6`、`claude-sonnet-5-6`、`gemini-4-carbon`、`gemini-helium`、`deepseek-v4-flash`、`qwen-plus`。注意 Claude、Gemini 这类模型在 Poixe 上用连字符而不是厂商的点号（是 `claude-sonnet-5-6`，不是 `claude-sonnet-5.6`）。

保存服务商后 Page Assist 会自动拉一遍模型列表弹出来。建议只勾两三个常用的——它会把 188 个 ID 全列出来，每次聊天都要在 188 行复选框里翻页并不好受。拉取失败时，用 **Add Custom Model** 手填 Model ID 再选服务商也行。

## 「No model found」到底是谁的错

Page Assist 的报错原文是：

> No model found. Make sure you have added correct provider with base URL and API key.

它把锅甩给 key，但在 Poixe 上基本不是 key 的问题。2026-12-31 实测：完全不带头、以及带一个随意编造的 key 请求 `GET https://api.poixe.com/v1/models`，**都返回 HTTP 200**——模型列表是公开的。也就是说哪怕 key 是错的，Page Assist 的模型列表照样能刷出来；这个报错真正指向的是**地址**那一半：

| 现象 | 真正原因 | 解决 |
|---|---|---|
| 报「No model found」，列表为空 | Base URL 少了 `/v1`，或者把 `/chat/completions` 整段贴进去了 | 改成 `https://api.poixe.com/v1` |
| 列表能刷出来，第一条消息回 `400 Incorrect API key provided.` | 令牌带了空格、已删除、或者不是 Poixe 的令牌 | 回控制台重新复制 |
| 以前能用的令牌现在一直 401 | 触发 Poixe 的 `403 Token locked due to a potential leak` | 新建一个令牌 |

想在浏览器外先排掉地址问题，跑一条和扩展一样的请求：

```bash
curl -sS https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_KEY" -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"hi"}],"max_tokens":5}'
```

返回 HTTP 400 + `Incorrect API key provided.` 说明地址对了、令牌错了；返回 404 就是路径错了。

## CORS：扩展直接连 Poixe

浏览器的请求不走服务器，所以能不能用取决于 CORS。2026-12-31 实测：给 `https://api.poixe.com/v1/models` 带上 `Origin: chrome-extension://jfgfiigpkhlkbnfnbobbkinehhfdhndo`（Page Assist 的 Chrome 扩展 ID），响应头里有 `access-control-allow-origin: chrome-extension://jfgfiigpkhlkbnfnbobbkinehhfdhndo` 和 `access-control-allow-methods: POST, OPTIONS, GET, PUT, DELETE`。源被原样回显，说明扩展可以直接请求，中间不需要本地代理或 LiteLLM。

## 两个 Poixe 目前喂不了的功能

Page Assist 有两个附加功能需要 Poixe 列表里没有的模型类型：

- **知识库（RAG）。** 官方文档写得很明白：必须在 RAG Settings 里设一个 embedding 模型，推荐 `nomic-embed-text`，"Do not use text to text model for this"。12 月 31 日的 188 个 ID 里没有向量模型，所以把 embedding 交给本地 Ollama，聊天模型继续用 Poixe。
- **朗读（TTS）。** Page Assist 的 TTS 是单独一组 OpenAI TTS 设置，要填自己的 key、Base URL 和模型名。Poixe 的列表里没有语音类 ID（它是文本 + 图像网关），这一步得换别家。

## 一条消息多少钱

Poixe 按厂商官方价的 8 折（80%）收费，$5 起充。一条「把网页喂给它」的消息，假设输入 40,000 token、输出 500 token：

| 模型 | 官方价 / 百万 in·out | Poixe 8 折 | 40k 输入 + 500 输出 |
|---|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32 | $0.27 |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8 | $0.07 |

真正的成本大头是网页正文：一篇长文档每发一条消息就是 2 万到 4 万 token，除非上下文命中了缓存。具体价格看 poixe.com/pricing 上你选的模型。

## 容易踩的坑

- **Firefox 隐私窗口存不下服务商配置**——扩展会报 *"Page Assist can't save data … Firefox Private Mode does not support saving data to IndexedDB."*，换普通窗口再配。
- 模型列表能显示 188 个，并不代表你的 key 能用（原因见上）。
- 你发出去的网页正文和问题都会送到所选模型；聊天记录和设置只存在浏览器本地。
- 想固定版本，就用列表里的日期版 ID（如 `qwen-plus-2025-04-28`、`gpt-5.4-pro-2026-03-05`），别用浮动别名。

## 参考来源

- Page Assist [仓库](https://github.com/n4ze3m/page-assist) 与 [docs/providers/openai.md](https://github.com/n4ze3m/page-assist/blob/main/docs/providers/openai.md)（2026-12-31 访问；37 个预设、Add Provider 流程）
- Page Assist [docs/features/knowledge-base.md](https://github.com/n4ze3m/page-assist/blob/main/docs/features/knowledge-base.md)（embedding 模型要求、nomic-embed-text）
- Page Assist [英文界面文案](https://github.com/n4ze3m/page-assist/blob/main/src/assets/locale/en/openai.json)（Base URL 提示、"No model found" 原文）
- [Chrome 应用商店](https://chromewebstore.google.com/detail/page-assist/jfgfiigpkhlkbnfnbobbkinehhfdhndo)（30 万用户、4.4 分、248 个评分，2026-12-31 访问）
- GitHub API [`repos/n4ze3m/page-assist`](https://api.github.com/repos/n4ze3m/page-assist) 与[最新 release](https://api.github.com/repos/n4ze3m/page-assist/releases/latest)（8,413 星、MIT、v1.5.98 发布于 2026-12-27）
- Poixe AI [`GET /v1/models`](https://api.poixe.com/v1/models)（2026-12-31，188 个 ID）、[价格页](https://poixe.com/pricing)，以及 2026-12-31 实测的 CORS 头与 `Incorrect API key provided.` 响应

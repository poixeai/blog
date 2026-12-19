---
title: "Poixe 上线 Gemini Helium：模型 ID、8 折后多少钱、curl 怎么调（2026 年 12 月）"
pubDatetime: 2026-12-19T08:40:00Z
modDatetime: 2026-12-19T08:40:00Z
description: "Poixe AI 于 2026 年 12 月 19 日新增 Gemini Helium（模型 ID：gemini-helium）。官网价 $1.50/$7.50 每百万 Token，Poixe 8 折后 $1.20/$6.00，缓存 $0.06。附可直接用的 OpenAI 兼容 curl、Gemini 原生接口、五档 thinking_level 与迁移注意事项。"
tags: [gemini-helium, poixe, api网关, google-gemini, openai兼容]
draft: false
ogImage: "../../../assets/images/blog/gemini-helium-cost-cover.jpg"
---

![Gemini Helium 发布题图](../../../assets/images/blog/gemini-helium-cost-cover.jpg)

*Gemini Helium：Google 12 月 18 日发布，Poixe 12 月 19 日上线。*

**[Poixe AI](https://poixe.com/pricing) 于 2026 年 12 月 19 日上线 `gemini-helium`**，距 Google 发布只隔一天。不想开 Google Cloud 项目的话，要用的信息就这些：模型 ID、8 折后的实际价格，以及一条现在就能跑的请求。

## 模型 ID 与价格

- **模型 ID**：`gemini-helium`
- **Google 官网价**：输入 $1.50 / 百万 Token，输出 $7.50 / 百万 Token（思考 Token 按输出计费），缓存读取 $0.075 / 百万 Token
- **Poixe 8 折价**：**输入 $1.20 / 百万，输出 $6.00 / 百万，缓存 $0.06 / 百万**
- **起充 $5**；同一个 key 可调 186 个模型（2026-12-19 实测）

它替换的是 Gemini 4 Hydrogen，官网单价没变；卖点是「少写」：Google 说默认思考档（HIGH）就能达到 Hydrogen 的最高智能分、输出 Token 少 40% 以上；独立的 6 任务小测试则发现 `low` 档 Helium 少用 12% 输出 Token、但默认档反而多用 39%。到底省不省，还是按自己的提示词实测每个任务成本。

## OpenAI 兼容方式调用

```
POST https://api.poixe.com/v1/chat/completions
Authorization: Bearer $POIXE_API_KEY
Content-Type: application/json
```

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gemini-helium",
    "messages": [
      {"role": "system", "content": "用一句短话回答。"},
      {"role": "user", "content": "Gemini Helium 是什么？"}
    ]
  }'
```

2026-12-19 用这条请求实测返回 HTTP 200，响应里的 `model` 为 `gemini-helium`。任何 OpenAI SDK 把 `base_url` 设为 `https://api.poixe.com/v1`、填入 Poixe 的 key 即可。

## 或走 Gemini 原生协议

需要 `thinkingConfig` / `thinkingLevel` 这类 Gemini 专属字段时，用 Poixe 文档里的 Gemini Content 接口：

```bash
curl "https://api.poixe.com/v1beta/models/gemini-helium:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -X POST \
  -d '{"contents":[{"parts":[{"text":"你好"}]}]}'
```

Anthropic 兼容客户端的 base URL 是 `https://api.poixe.com`（不带 `/v1`）。具体参数映射以 [Poixe 文档](https://docs.poixe.com) 为准。

## 迁移前要知道的几件事

- **五档思考**：`MINIMAL`（仅 API）、`LOW`、`MEDIUM`、`HIGH`（默认）、`XHIGH`；旧的 `thinking_budget` 参数在 Helium 上会报 **HTTP 400**，要改用 `thinking_level`。
- **只有隐式缓存**（最低 4,096 Token，95% 读折扣）：固定不变的 system prompt 和上下文放前面；不支持显式缓存。
- **没有 `eu` 区域**：Google 文档建议 EU 场景继续用 `gemini-4-hydrogen` 或 `gemini-4-neon`。
- **长输出**：超过 65,536 Token 需要原生 SDK `google-genai` ≥ 2.34.0。
- **PDF**：Helium 默认只发页面图像，不再自动提取隐藏文字层，需要显式请求。
- **时间窗**：Gemini 3.8 Flash 还是促销价 $0.75 / $3.75（每百万输入/输出），到 2026-12-31 截止，2027-01-01 起涨到 $1.50 / $7.50，与 Helium 持平。

## 参考来源

- Poixe AI 模型列表（2026-12-19 核对，含 `gemini-helium`）：https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe 文档，Google Gemini Content 协议：https://docs.poixe.com/cn/api-reference/text-api/google-gemini-content/overview
- Google Cloud, "Developer's guide to Gemini Helium"：https://docs.cloud.google.com/gemini/platform/models/guides/gemini-helium
- Google AI Studio, Gemini 3.8 Flash 促销定价：https://ai.google.dev/gemini-api/docs/models/gemini-3.8-flash

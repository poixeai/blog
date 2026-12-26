---
title: "PDF API 实测：同一个 key 把 PDF 发给 Claude、Gemini 和 GPT，三种写法、三种页数上限（2026 年 12 月）"
pubDatetime: 2026-12-26T12:30:00Z
modDatetime: 2026-12-26T12:30:00Z
description: "一份 23 KB 的一页 PDF，九个模型，三种请求格式，一个接口。Claude 只能走 Anthropic 的 document block，Gemini 只能走原生 v1beta 的 inline_data（OpenAI 兼容端直接 400），GPT 用 file 内容块，DeepSeek 直接说读不了 PDF。附每页实测 token、100 页成本和各家官方页数上限。"
tags: [pdf, api-relay, claude, gemini, openai, multimodal]
draft: false
ogImage: "../../../assets/images/blog/pdf-api-claude-gemini-openai-cover.png"
---

![Claude 官方文档 PDF support：请求上限 128 MB、每次 600 页](../../../assets/images/blog/pdf-api-claude-gemini-openai-cover.png)

*Claude Platform Docs 的「Check PDF requirements」，2026-12-26 截图：单次请求 128 MB，最多 600 页（上下文窗口不到 1M 的模型是 100 页），必须是未加密的标准 PDF。*

给模型发图片已经是常识，发 **PDF** 还不是：每家都自己发明了一种内容块，经过中转站时，这个块要么原样过去，要么直接 400。我做了一份 23 KB 的单页 PDF（无头 Chromium 打印生成），里面埋了两个事实——项目代号和预算数字——然后用同一个 `api.poixe.com` 的 key 问了九个模型同一个问题。

结论先说：只有一家厂商的文档格式到处都能用，就是它自己文档里写的那个。下面是实测结果、各家真正的限制，以及一页 PDF 到底花多少钱。

## 单页 PDF 实测结果

PDF 内容：项目代号 BLUE-HERON-7741、批准预算 4,820,000 元、交付日期 2027-03-15、负责人 Meiping Zhou、Q4 新增 7 个仓。问题是「PDF 里的项目代号和批准预算是什么？」

| 模型 | 走法 | HTTP | 回答 | prompt tokens |
|---|---|---|---|---|
| gpt-6.3-astra | chat，`file` 内容块 | 200 | 正确 | 31 |
| gpt-6.3-astra | responses，`input_file` | 200 | 正确 | 31 |
| gpt-6.2-sol | chat，`file` 内容块 | 200 | 正确 | 114 |
| gpt-5.4-mini | chat，`file` 内容块 | 200 | 正确 | 308 |
| claude-opus-5-6 | messages，`document` 块 | 200 | 正确 | 2,129 |
| claude-sonnet-5-6 | messages，`document` 块 | 200 | 正确 | 2,129 |
| claude-haiku-5-5 | messages，`document` 块 | 200 | 正确 | 1,725 |
| gemini-4-neon | `v1beta` `inline_data` | 200 | 正确 | 694 |
| gemini-3.8-flash | `v1beta` `inline_data` | 200 | 正确 | 541 |
| gemini-2.5-flash | `v1beta` `inline_data` | 200 | 正确 | 541 |
| gemini-4-neon | chat，`file` 内容块 | **400** | `Invalid content part type: file` | — |
| gemini-3.8-flash | chat，`file` 内容块 | **400** | 同上 | — |
| deepseek-v4-pro | chat，`file` 内容块 | 200 | 「I can't read the PDF/image provided.」 | 109 |
| deepseek-v4-flash | chat，`file` 内容块 | **400** | `file must have a file_id or file_data` | — |
| qwen3-32b、kimi-k2.6 | chat，`file` 内容块 | **503** | 整段时间都是 heavy load | — |

Claude 走 OpenAI 兼容端点在 20:05–20:35 CST 全程返回 **503 model_overloaded**，所以今天能验证的 Claude 路线只有 `document` 块。

## 三种格式，三段代码

**Claude —— Anthropic Messages。** base 是 `https://api.poixe.com`（不带 `/v1`），头用 `x-api-key` + `anthropic-version`，PDF 放进 `document` 内容块：

```bash
curl -s https://api.poixe.com/v1/messages \
  -H "x-api-key: $POIXE_KEY" -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{"model":"claude-sonnet-5-6","max_tokens":300,"messages":[{"role":"user","content":[
        {"type":"document","source":{"type":"base64","media_type":"application/pdf","data":"'$B64'"},"title":"q4.pdf"},
        {"type":"text","text":"PDF 里的项目代号和预算是什么？"}]}]}'
```

**Gemini —— 原生端点。** base `https://api.poixe.com/v1beta/models/<id>:generateContent`，头 `x-goog-api-key`，PDF 用 `inline_data`：

```bash
curl -s "https://api.poixe.com/v1beta/models/gemini-4-neon:generateContent" \
  -H "x-goog-api-key: $POIXE_KEY" -H "content-type: application/json" \
  -d '{"contents":[{"parts":[
        {"inline_data":{"mime_type":"application/pdf","data":"'$B64'"}},
        {"text":"PDF 里的项目代号和预算是什么？"}]}]}'
```

给 Gemini 的 OpenAI 兼容端点发 `{"type":"file","file":{...}}`，报错是 Google 自己返回的 `400 Invalid content part type: file`，不是中转站丢的。

**GPT —— OpenAI 文件输入。** Chat Completions 收 `file` 内容块，只要 base64，而且**只支持 PDF**；Responses API 用 `input_file`，还支持 txt、Office、表格：

```json
{"model":"gpt-6.3-astra","messages":[{"role":"user","content":[
  {"type":"file","file":{"filename":"q4.pdf","file_data":"data:application/pdf;base64,<...>"}},
  {"type":"text","text":"PDF 里的项目代号和预算是什么？"}]}]}
```

![OpenAI 官方文档 File inputs：Chat Completions 只接受 PDF 作为 file 内容块](../../../assets/images/blog/pdf-api-claude-gemini-openai-2.png)

*OpenAI 的 File inputs 指南，2026-12-26 截图：`file_data` 和 `file_id` 在 Chat Completions 上只支持 PDF，`file_url` 干脆不支持。*

## 各家官方公布的上限

| | 单次请求 / 单文件 | 每次请求页数 | 备注 |
|---|---|---|---|
| Claude（document 块） | 官方 API 请求体 128 MB | 600 页；上下文窗口不足 1M 的模型 100 页 | 标准 PDF，不能有密码或加密；每页按图片处理；大文件或重复文件用 Files API 拿 `file_id` |
| Gemini（inline / Files API） | 单文件 50 MB | PDF 1,000 页；Office/OpenDocument 2,000 页 | Files API 单文件 2 GB、单项目 20 GB、存 48 小时、免费；每页渲染成 200 万像素图（288 DPI） |
| GPT（Chat Completions `file`、Responses `input_file`） | 单文件 <50 MB，单次请求合计 50 MB | 官方未给页数 | Chat Completions 只吃 PDF；Responses 额外支持 docx/xlsx/txt/代码等；`detail` 只在 Responses 上（auto/low/high，GPT-5.6 起 auto=high，更早模型 auto=low） |

## 一页 PDF 的成本

用这次实测每个模型自己报的 prompt tokens，配上 Poixe 12 月 26 日折后（×0.8）价格：

| 模型 | 一页报的 token | 输入 $/1M（8 折） | 一页 | 100 页 |
|---|---|---|---|---|
| claude-opus-5-6 | 2,129 | $3.20 | $0.0072 | $0.72 |
| claude-sonnet-5-6 | 2,129 | $1.60 | $0.0040 | $0.40 |
| claude-haiku-5-5 | 1,725 | $0.08 | $0.00015 | $0.015 |
| gemini-4-neon | 694 | $2.40 | $0.0019 | $0.19 |
| gemini-3.8-flash | 541 | $0.60 | $0.00041 | $0.041 |
| gemini-2.5-flash | 541 | $0.24 | $0.00017 | $0.017 |
| gpt-5.4-mini | 308 | $0.60 | $0.00025 | $0.025 |
| gpt-6.2-sol | 114 | $1.60 | $0.00033 | $0.033 |
| gpt-6.3-astra | 31 | $6.40 | $0.00049 | $0.049 |

输出只有 9–71 个 token，基本不影响总价。Claude 的数字和 Anthropic 自己的示例对得上（官方示例里一页 PDF 的 `input_tokens` 是 4,500，因为每页都是一张图），记「一页约 2,000 token」即可。Google 文档写的是 Gemini 3/4 每页 `low` 约 280 token、`medium`（默认）560、`high` 1,120，Gemini 2.5 固定 258；我这边 gemini-2.5-flash 一页报了 541，差不多是官方 258 的两倍，估计是中转或渲染层用了更高分辨率。

## 一个坑：GPT 的 token 计量没把 PDF 算进去

三个 GPT 模型对一次明显带着 PDF 的请求，只报了 31、114、308 个输入 token——而它们都答对了。Responses 那次甚至返回了成本明细：`input_tokens: 31`、`upstream_inference_cost: $0.000608`，按输入 $8/百万、输出 $40/百万算，正好就是 31 个文本 token 加 9 个输出 token 的钱。也就是说，计量表看起来像是这页纸不要钱。

别拿这个数字做预算。要么 OpenAI 上游还没对这类文件输入计费，要么中转没把这块 token 透出来——两种情况都可能随时变。如果你一天要跑几千份 PDF，按 Poixe 后台的请求日志（只保留 3 天）对账，别信响应里的 `usage`。

## 实际怎么选

- **一个 key，三种语法。** PDF 流水线在中转上要写三条代码路径：Claude 走 `/v1/messages` 的 `document`；Gemini 走 `/v1beta/...:generateContent` 的 `inline_data`；GPT 走 `/v1/chat/completions` 的 `file`（或 `/v1/responses` 的 `input_file`）。
- **DeepSeek 不支持 PDF。** deepseek-v4-pro 收了块但回「读不了 PDF/图片」，deepseek-v4-flash 直接 400。文档类任务别路由到 DeepSeek。
- **算钱看页数，不要看文件大小。** 100 页在 Sonnet 5.6 上是 $0.40，在 Gemini 4 Neon 上 $0.19，在 Haiku 5.5 上 $0.015——便宜到「整份报告都塞进去」往往才划算。
- **留一个兜底模型。** 这一小时里 Claude 的 OpenAI 兼容通道完全不可用；如果代码里 Claude 只有一条 PDF 路径，那一刻就是零条。

12 月 26 日 Poixe AI 在架 **188 个 model ID**，多数通道 8 折，$5 起充；上面三种协议都写在 docs.poixe.com 里，价格取自同一天的 `price_v2` 公开接口。

## 参考来源

- Claude Platform Docs，PDF support（2026-12-26 查）：https://platform.claude.com/docs/en/build-with-claude/pdf-support
- Gemini API 文档，Document understanding：页数、每页 token、Files API：https://ai.google.dev/gemini-api/docs/document-processing
- Gemini API 文档，Files API（单项目 20 GB、单文件 2 GB、存 48 小时）：https://ai.google.dev/gemini-api/docs/files
- OpenAI API 文档，File inputs（Chat Completions 仅 PDF、50 MB 上限、detail 档位）：https://developers.openai.com/api/docs/guides/file-inputs
- OpenAI Chat Completions 参考，`file` 内容块：https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- DeepSeek API 参考，Chat Completions：https://api-docs.deepseek.com/api/create-chat-completion
- Poixe AI 价格与文档（188 个模型、8 折、$5 起充）：https://poixe.com/pricing · https://docs.poixe.com

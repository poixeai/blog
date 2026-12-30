---
title: "DeepSeek API 的 safety_check 怎么用：默认就审核输入和输出，400 Content Exists Risk 与拒答信号怎么处理（2026 年 12 月）"
pubDatetime: 2026-12-30T09:15:00Z
modDatetime: 2026-12-30T09:15:00Z
description: "DeepSeek 文档新增「Model Content Safety」页：safety_check.level 只有 low 和 high，省略等于 low（默认就审输入和输出），high 面向对公众提供服务的场景。输入被拦返回 400 Content Exists Risk，回答生成完后仍可能以 refusal 结束，三种协议的字段各不相同，safety_tokens 按输出价计费。"
tags: [deepseek, api, content-moderation, api-gateway, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/deepseek-api-safety-check-cover.png"
---

![DeepSeek API 文档「Model Content Safety」页，表格列出 low 和 high 两档](../../../assets/images/blog/deepseek-api-safety-check-cover.png)

*DeepSeek API 文档的 Model Content Safety 页，左侧目录带 NEW 标记（2026-12-30 截图）。*

DeepSeek 的 API 文档在 API Guides 下多了一页 **Model Content Safety**，左侧目录打了 NEW。Change Log 最新一条还是 2026-12-25 的图片搜索，没有提到它——不点进这一页基本发现不了。

最要紧的是第一句：「The API includes built-in content moderation for model input and output, and you can adjust the moderation level with `safety_check`」。也就是说，你从来没传过 `safety_check` 的代码，输入和输出都已经在默认审核之下。

## safety_check 只有两档，`low` 就是默认

| `level` | 文档原文 |
|---|---|
| `low` | "The default content moderation of the API for input and output" |
| `high` | "Stricter content moderation for input and output, for scenarios where you offer a product or service to the public" |

整个对象不传，效果等于 `low`。没有关闭档，也没有只审输入或只审输出的开关。

```bash
curl https://api.deepseek.com/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${DEEPSEEK_API_KEY}" \
  -d '{
    "model": "deepseek-flash",
    "safety_check": {"level": "high"},
    "messages": [{"role": "user", "content": "Hello"}]
  }'
```

三种协议都支持这个参数：`/chat/completions`、`/responses`、`/anthropic/v1/messages`，示例里的模型名统一是 `deepseek-flash`。

## 两种失败方式：400，或者答完再拒

**生成前就被拦。** 文档写的是 "The request is blocked and returns `400 Content Exists Risk`"。这句话不在 Error Codes 表里（2026-12-30 查：400 只列了 "Invalid Format"），所以按官方错误码做映射的代码认不出来，务必把原始响应体打进日志。

**答完再审。** 请求正常返回、模型也生成完了，DeepSeek 仍可能复核完整输出；复核期间连接保持打开，不通过就以拒答结束。文档对流式的提醒很直白：「Thinking, text or tool calls that have already been streamed cannot be withdrawn, so when a response ends with a refusal, remove the displayed answer and show your refusal message.」——已经推给用户的内容撤不回，只能自己撤掉已显示的答案再给拒绝提示。

![DeepSeek API 文档 Handle Refusals 一节，含 400 Content Exists Risk 和 Messages 协议示例](../../../assets/images/blog/deepseek-api-safety-check-2.png)

*同一页的 Handle Refusals 一节：一条拦截路径、一条生成后拒答路径（2026-12-30 截图）。*

三种协议的拒答信号不一样：

| 协议 | 你会看到什么 |
|---|---|
| Chat Completions | `finish_reason` 是 `content_filter`，`message.content` 是空字符串 |
| Responses | `status` 是 `incomplete`，`incomplete_details.reason` 是 `content_filter`，`output` 为空 |
| Anthropic Messages | `stop_reason` 是 `refusal`，`stop_details.type` 是 `refusal`；非流式 `content` 只有一个空 text block，流式时这些字段在结束响应的 `message_delta` 的 `delta` 里 |

只判断 `stop_reason == "end_turn"` 的客户端会撞上没处理过的枚举值；把空字符串当正常答案的客户端会把它写进文件。

## 计费：safety_tokens 按输出价算

安全审查自己产生的 token 按输出 token 计费，计入输出 token，同时单独列出来：Chat Completions 是 `usage.completion_tokens_details.safety_tokens`，Messages 和 Responses 是 `usage.output_tokens_details.safety_tokens`。拒答之前已经生成的 token 照常计费。不要把 `safety_tokens` 再加到输出 token 上，它是其中一部分。

## 走中转调用 DeepSeek 时要注意什么

Poixe AI 的 `/v1/models` 里有 `deepseek-flash`、`deepseek-v4-flash`、`deepseek-v4-pro`（2026-12-30 共 188 个 ID）。它的文档索引（`docs.poixe.com/llms.txt`）里搜不到 `safety_check`，所以在实测确认之前，请把这个参数当作 DeepSeek 原生参数：没写进文档的字段有时会被静默丢弃。拒答信号则无论如何都值得处理——中转加上游审核，完全可能给你一个 200 但内容为空。

价格上，Poixe 的 `deepseek-v4-flash` 是输入 $0.2388 / 输出 $0.9552 每百万 token（目录价 $0.2985 / $1.194 打 8 折，缓存命中 $0.0048），全天同价；DeepSeek 直连是高峰 $0.30 / $1.20，低谷减半。

## 有一句话值得读两遍

合规章节说，内置审核 "does not relieve you of your obligations as a service provider, including content safety review, large model registration and AI labeling"，指向 DeepSeek 开放平台服务条款。如果你把模型包装成面向公众的产品，`high` 就是为这种场景准备的——但 DeepSeek 同时明说：责任还在你自己这边。

## 参考来源

- DeepSeek — Model Content Safety：https://api-docs.deepseek.com/guides/safety/
- DeepSeek — Models & Pricing：https://api-docs.deepseek.com/quick_start/pricing/
- DeepSeek — Error Codes：https://api-docs.deepseek.com/quick_start/error_codes/
- DeepSeek — Change Log：https://api-docs.deepseek.com/updates/
- Poixe AI — 文档索引：https://docs.poixe.com/llms.txt · 价格：https://poixe.com/pricing
- 模型列表：https://api.poixe.com/v1/models（2026-12-30，188 个 ID）

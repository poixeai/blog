---
title: "Claude 报错 400 Invalid signature in thinking block 怎么修：thinking 签名、流式与中转（2026）"
pubDatetime: 2026-12-25T20:15:00Z
modDatetime: 2026-12-25T20:15:00Z
description: "400 Invalid signature in thinking block 的意思是：thinking block 回传给 Anthropic 时被截断、改过或签名是空的。Anthropic 在这页文档里列清了每一种 thinking 相关 400 的原文和修法；LiteLLM 在 2026 年 12 月 25 日连发 v1.114.3、v1.115.1，修掉了工具调用版本的这个报错。"
tags: [claude, api-errors, thinking, litellm, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-invalid-signature-thinking-block-400-cover.png"
---

![Anthropic 的 Thinking troubleshooting 文档：Invalid signature 与 Missing signature 两个 400 报错块](../../../assets/images/blog/claude-invalid-signature-thinking-block-400-cover.png)

*Anthropic 的 Thinking troubleshooting 页，2026 年 12 月 26 日截图：两个与签名有关的 400。*

Claude 请求挂掉，400，报错只有一行：

```text
messages.2.content.0: Invalid `signature` in `thinking` block
```

它是 400 `invalid_request_error`，只在对话里带 thinking block 时出现，而且几乎从来不是模型拒绝了你。Anthropic 文档给出的原因只有三个：「签名被截断、被改动，或者传了空值」。

## 这个签名到底是什么

Claude 5 及之后的自适应思考下，响应里的 `thinking` block 通常没有可读文字，只有一段加密签名：

```json
{ "type": "thinking", "thinking": "", "signature": "EosnCkYICxIMMb3LzNrMu..." }
```

文档的说法是：`signature` 保存了完整的 thinking（加密后），API 用它确认这个 block 是 Claude 写的，并在下一次请求时恢复推理。三个实际影响：它是不透明的（别解析、别依赖长度）；无论 `display` 设成什么签名的值都一样；它跨平台通用——但开了 preserved thinking 的模型上，block 可能只在生成它的账号里有效。

回传工具结果时，把该轮的 thinking block 原样带回是必须的，`redacted_thinking` 也一样——它没有文字字段，只有加密数据，而只保留 `type == "thinking"` 的代码会悄悄把它丢掉，整轮就断了。

## Anthropic 列的六种 thinking 类 400

| 报错原文 | 发生了什么 | 修法 |
|---|---|---|
| `Invalid signature in thinking block` | 签名被截断、修改或为空 | 存完整签名；流式时保留 `signature_delta` |
| `thinking.signature: Field required` | 重建 block 时没带签名 | 原样回传响应里的 block，不能手写 |
| `thinking`/`redacted_thinking` blocks cannot be modified | block 被编辑、调序或删除 | 把整条 assistant 消息原样发回 |
| thinking blocks may only be in `assistant` messages | block 放进了 user 消息 | 移回它原本的 assistant 轮 |
| `thinking.cache_control: Extra inputs are not permitted` | 给 thinking block 加了缓存断点 | 把 `cache_control` 放到后面的 block |
| The final block in an assistant message cannot be `thinking` | 请求以被截断的 thinking 结尾 | 补一条 user 消息，或调大 `max_tokens` 重发 |

## 为什么 12 月突然很多人撞上

原因不在用户的代码。LiteLLM 在 2026 年 12 月 25 日发布的 v1.114.3 和 v1.115.1 里，有三条修复都是针对这个 400：Anthropic 与 Bedrock Converse 上「Claude 写了文字、再思考、然后调用工具」的场景（#60994、#61090、#61320 与 #61118、#61365），以及 `/v1/responses` 上 Claude 5.6 的多步工具调用（#60872）。

这个场景是自适应思考特有的：先出 text block，再思考一次，然后发起工具调用。代理层如果在这一轮里重组内容——合并 block、重新拼 `content` 数组、在 Anthropic 与 OpenAI 格式之间来回转换——thinking block 的签名就可能对不上。API 卡得很死，修的是中间层，不是你的 prompt。

![LiteLLM v1.115.1 发布说明：三处 Invalid signature in thinking block 修复](../../../assets/images/blog/claude-invalid-signature-thinking-block-400-2.png)

*LiteLLM v1.115.1（2026-12-25）里 Anthropic、Bedrock、Responses API 三条修复指向同一个报错。*

## 六个稳的修法

1. **assistant 轮原样回传。** 把 `response.content` 作为一整条 assistant 消息 append 回 `messages`。不要逐字段重建，不要按类型过滤，不要丢掉空 block——带签名的空 thinking 是合法的，也必须发回。
2. **流式用 SDK 的 helper。** thinking block 以空字符串开头，流式发 `thinking_delta`，发一次 `signature_delta`，然后结束。自己拼最终消息却忽略 `signature_delta`，签名就是空的，下一轮必 400。
3. **一轮之内别改 thinking 设置。** 在工具调用和结果之间改 `thinking` 不会报错：API 直接按关闭思考处理这一条，还可能把 block 剥掉，同时缓存也 miss。要改 effort 就下一轮改，或用 per-message effort。
4. **三条结构规矩。** user 消息里不能有 thinking block；thinking block 上不能挂 `cache_control`；请求不能以 thinking block 结尾的 assistant 消息收尾。
5. **用 LiteLLM 就升级。** v1.114.3 / v1.115.1（均为 2026-12-25）都带了补丁。代理上跑思考、流式又容易超时的话，Anthropic 文档建议在 `litellm_settings` 里设 `sse_keepalive_ping_interval_seconds: 15`。
6. **在中转后面只打一行日志。** 统计 `content` 里各 `type` 的数量、看 `thinking` block 的 `signature` 是否非空，就能判断你的网关是透传还是重写了 block。跑长 agent 会话前先测一次。

已有响应可以这样自查：

```bash
curl -s https://api.poixe.com/v1/messages \
  -H "x-api-key: $KEY" -H "anthropic-version: 2026-10-21" \
  -H "content-type: application/json" \
  -d '{"model":"claude-sonnet-5-6","max_tokens":2048,"thinking":{"type":"adaptive"},"messages":[{"role":"user","content":"27*13 等于多少？"}]}' \
  | jq '[.content[] | select(.type=="thinking") | (.signature | length)]'
```

输出非 0 说明签名完整；输出 `0` 就说明你回传回去的任何东西都会被拒。

## 在 Poixe 上

Poixe 的 Anthropic Messages 入口是 `https://api.poixe.com`（不带 `/v1`），OpenAI 兼容入口是 `https://api.poixe.com/v1`。`claude-opus-5-6`、`claude-sonnet-5-6` 都在 `/v1/models` 里（2026-12-26 查询共 188 个 id），价格按官方价的 8 折（0.8 倍率），$5 起充。thinking 按输出计费，从 Claude 5.5 切到 5.6 时盯 `usage.output_tokens_details.thinking_tokens` 这个字段。如果你的客户端正好是上面那些网关，切生产前先带 thinking 跑一轮工具调用测一下。

## 参考来源

- Anthropic，"Thinking troubleshooting"，2026-12-26 取：https://platform.claude.com/docs/en/build-with-claude/thinking-troubleshooting
- Anthropic，"Thinking blocks"（签名、回传规则、流式、超时）：https://platform.claude.com/docs/en/build-with-claude/thinking/reference/blocks
- Anthropic，"Thinking with tool use"：https://platform.claude.com/docs/en/build-with-claude/thinking/reference/tool-use
- LiteLLM v1.115.1 发布说明，2026-12-25：https://github.com/BerriAI/litellm/releases/tag/v1.115.1
- LiteLLM v1.114.3 发布说明，2026-12-25：https://github.com/BerriAI/litellm/releases/tag/v1.114.3
- Poixe AI 模型列表：https://api.poixe.com/v1/models
- Poixe AI 价格：https://poixe.com/pricing

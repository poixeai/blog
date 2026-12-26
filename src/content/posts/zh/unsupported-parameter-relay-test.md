---
title: "Unsupported parameter 实测：n、stop、frequency_penalty 在 15 个模型上的三种结局——400、照做、悄悄忽略（2026-12）"
pubDatetime: 2026-12-26T22:25:00Z
modDatetime: 2026-12-26T22:25:00Z
description: "2026-12-27 往 api.poixe.com 发 45 次请求测 n=2、stop:[\"END\"]、frequency_penalty/presence_penalty=1.5：n=2 有 6 个模型真给两条，DeepSeek、4 个 Gemini 和 gpt-oss 回 400；stop 在 8 个模型生效、GPT-5.2/5.4-mini/5.5 回 400，GPT-5.6 Sol 与 GPT-6.3 Astra 收下却完全不理；Gemini 对 frequency_penalty 回 Google 的 Unknown name 400。"
tags: [api-parameters, chat-completions, api-gateway, openai-api]
draft: false
ogImage: "../../../assets/images/blog/unsupported-parameter-relay-test-cover.png"
---

![Google Cloud 文档：generationConfig 参数表与采样参数警告](../../../assets/images/blog/unsupported-parameter-relay-test-cover.png)

*Google Cloud 的 GenerationConfig 参考页（2026-12-27 截图）。temperature 那一行的红色提示写着：Gemini 3.6 Flash 及之后忽略 temperature/topP/topK 的自定义值，frequencyPenalty/presencePenalty 则直接报错——和中转站实测吻合。*

`Unsupported parameter: 'stop' is not supported with this model` 这个报错有个很具体的盲区：只有模型真的检查时才看得到。两个最新的 GPT 模型不检查，这比 400 更麻烦。

**2026-12-27 06:00–06:20 CST**，我们往 `https://api.poixe.com/v1/chat/completions` 的 15 个非 Claude 模型各发了三种附加参数：`n: 2`、`stop: ["END"]`、`frequency_penalty: 1.5` + `presence_penalty: 1.5`。四个 Claude 模型 06:03 复测仍全部 503「heavy load」，排除在外。45 次请求里 44 次有确定结果，1 次（`gemini-helium` 配 `stop`）是 503。

## 先说结论

| 参数 | 收下并生效 | 400 拒绝 | 收下但没效果 |
|---|---|---|---|
| `n: 2` | 6 个（gpt-4o-mini、gpt-4.1-mini、gpt-5.2、gpt-5.4-mini、gpt-5.5、qwen-plus） | DeepSeek v4 Flash/Pro、4 个 Gemini、gpt-oss-120b | **gpt-5.6-sol、gpt-6.3-astra**——只回 1 条 |
| `stop: ["END"]` | 8 个（含 DeepSeek、Qwen、3 个 Gemini） | gpt-5.2、gpt-5.4-mini、gpt-5.5 | **gpt-5.6-sol、gpt-6.3-astra**——「ALPHA END BETA」原样输出 |
| `frequency_penalty` + `presence_penalty` = 1.5 | 10 个 | gpt-5.5、4 个 Gemini | — |

## n = 2

提示词：「Name one color. Reply with just the word.」

- **真给两条（6 个）**：`gpt-4o-mini`、`gpt-4.1-mini`、`gpt-5.2`、`gpt-5.4-mini`、`gpt-5.5`、`qwen-plus`。（`gpt-4o-mini` 返回 "Azure." 和 "Azure"，两条采样。）
- **只给一条、HTTP 200（2 个）**：`gpt-5.6-sol`、`gpt-6.3-astra`。无报错、无第二条。代码里若写死访问 `choices[1]`，这就是生产环境的 IndexError。
- **DeepSeek（2 个）**：400，`Invalid n value (currently only n = 1 is supported)`，带 `request_id`。
- **Gemini（4 个）**：400，body 是 JSON 数组：`[{"error": {"code": 400, "message": "Multiple candidates is not enabled for this model", "status": "INVALID_ARGUMENT"}}]`。
- **gpt-oss-120b**：400，`'n' : number must be at most 1`。

Google 文档说 `candidateCount` 是 Preview 功能、只在 `generateContent` 上可用；兼容层在这四个 ID 上直接报未开启。无论哪种，`n > 1` 不可移植。

## stop = ["END"]

提示词：「Write exactly: ALPHA END BETA」

- **停词生效（8 个）**：`gpt-4o-mini`、`gpt-4.1-mini`、`deepseek-v4-flash`、`deepseek-v4-pro`、`qwen-plus`、`gemini-3.8-flash`、`gemini-4-neon`、`gemini-3.1-pro-preview` 全部返回 `"ALPHA "`，`finish_reason: "stop"`。
- **400（3 个）**：`gpt-5.2`、`gpt-5.4-mini`、`gpt-5.5` → `Unsupported parameter: 'stop' is not supported with this model.`，`param: "stop"`，`code: "unsupported_parameter"`。
- **悄悄忽略（2 个）**：`gpt-5.6-sol`、`gpt-6.3-astra` 返回 200，内容完整的 `"ALPHA END BETA"`。停词没触发，也没警告。
- **空内容（1 个）**：`gpt-oss-120b` 返回 200，`content: ""`，`finish_reason: "stop"`，69 completion token（含 11 reasoning token）。停词像是在思考阶段把输出截断了；只读 `content` 的客户端拿到空字符串。
- `gemini-helium`：503（heavy load），排除。

5.2、5.4-mini、5.5 拒绝 `stop`，而 5.6、6.3 收下却不执行——这是表里最容易误导人的一处：检查在换代时消失了。

## frequency_penalty 和 presence_penalty

提示词：「Write one short sentence about the sea.」

- **200（10 个）**：除 5.5 外的所有 GPT（含 5.6/6.3）、两个 DeepSeek、`qwen-plus`、`gpt-oss-120b`（收下；单次采样看不出采样实际是否变化）。
- **gpt-5.5（1 个）**：400，`param: "presence_penalty"`，`code: "unsupported_parameter"`，原文：`With this reasoning effort, omit the listed fields to keep the model's defaults or use {"presence_penalty": 0, "frequency_penalty": 0}.` 即默认推理档位只允许填 0。
- **4 个 Gemini 全部**：400，JSON 数组 body：`Invalid JSON payload received. Unknown name "frequency_penalty": Cannot find field.` 与 Google 文档中 GenerationConfig 的提示一致：Gemini 3.6 Flash 及之后，惩罚类参数「return an error. Remove these parameters from your requests.」

## 客户端要改的五件事

1. **不要用 HTTP 200 推断参数被支持。** GPT-5.6 Sol 和 GPT-6.3 Astra 收下 `n`、`stop`（以及单独测试里的 `response_format: json_object`）却全都不执行。检查 `len(choices) == n`、断言停词没出现在内容里，或者直接用你上线要用的那个模型 ID 先测。
2. **停词不是安全边界。** 15 个模型里 8 个生效、3 个 400、2 个完全无效。想靠哨兵字符串结束结构化输出，改成解析+校验。
3. **Gemini 要原生字段名、不要惩罚参数。** 走这个端点传 OpenAI 命名的 `frequency_penalty` 直接被拒；Google 文档也说 3.6 Flash 起自定义采样值被忽略、惩罚参数报错。
4. **`gpt-oss-120b` 会 200 + 空字符串。** 空内容要当失败处理，不要当有效答案。
5. **Claude 这轮没测到。** 四个模型在 06:00–06:20 整段 503，本文不对 Anthropic 模型经此路径的 n / stop / 惩罚参数下结论。

顺带核对：2026-12-27 `GET https://api.poixe.com/v1/models` 返回 **188 个模型 ID**；Poixe 官方价 **8.0 折**、**$5 起充**，免费模型页口径 57%+ 覆盖。Poixe 文档写明网关不做协议转换，所以上面每个 400 都是上游厂商自己的校验器在回话。

## 参考来源

- OpenAI Chat Completions API 参考（`n`、`stop`、`frequency_penalty`、`presence_penalty`）：https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- OpenAI Reasoning models 指南：https://developers.openai.com/api/docs/guides/reasoning
- Google Cloud Generate content with the Gemini API — GenerationConfig（`candidateCount`、`stopSequences`、惩罚参数警告）：https://docs.cloud.google.com/gemini-enterprise-agent-platform/reference/models/inference
- Poixe Docs 兼容性与差异：https://docs.poixe.com/en/api-reference/introduction/differences/overview
- Poixe AI 价格与免费模型：https://poixe.com/pricing · https://poixe.com/products/free
- 实测：2026-12-27 06:00–06:20 CST 向 `POST https://api.poixe.com/v1/chat/completions` 发 45 次请求（15 模型 × 3 变体；1 次 503；Claude 排除）

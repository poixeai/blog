---
title: "temperature 设成 0 也不可复现：30 次请求 30 个不同答案（2026 年 12 月实测）"
pubDatetime: 2026-12-26T13:30:00Z
modDatetime: 2026-12-26T13:30:00Z
description: "temperature 0 为什么每次输出都不一样？同一个提示词发给 6 个模型、每个跑 5 次，走同一个中转 API，结果是 30 次请求 30 段不同文案。短答案（算术题）倒是每次都回 391，但 token 数照样乱跳；加 seed=42 也没用，Gemini 直接 400 拒绝 seed，GPT-6.x 连 system_fingerprint 都不返回了。"
tags: [api-reference, api-relay, testing, temperature, 实测]
draft: false
ogImage: "../../../assets/images/blog/temperature-0-determinism-test-cover.png"
---

![Google Cloud Gemini API 文档：generationConfig 的 temperature 参数，写明 temperature 为 0 时「mostly deterministic, but a small amount of variation is still possible」](../../../assets/images/blog/temperature-0-determinism-test-cover.png)

*Google 的 GenerationConfig 文档，2026-12-26 截图：temperature 写 0 也只是「mostly deterministic」，而且 Gemini 3.6 Flash 及之后的模型会直接忽略 temperature。*

设 `temperature: 0` 是想要「同一句问两遍，答案一样」。这个常识在两个最常用的 API 上都不成立。

2026 年 12 月 26 日，我把同一句提示词发给六个模型，走 `https://api.poixe.com/v1/chat/completions`，每个模型跑 5 次，`temperature: 0`、`max_completion_tokens: 500`：

> Write a 3-sentence product description for a stainless steel thermos. No markdown.

结果是 **30 次请求，30 段不一样的文案**，没有任意两次完全一致。同一把 key、同一份 JSON、同一分钟。随后我又补了两组：`seed: 42` + `temperature: 0` 跑 3 次，`seed: 42` + `temperature: 1` 跑 2 次。

## 每个模型 5 次，跑出多少种答案

| 模型 | temperature 0（5 次） | seed 42 + temperature 0（3 次） | seed 42 + temperature 1（2 次） | 输出 token 区间 |
|---|---|---|---|---|
| gpt-6.3-astra | 5 / 5 各不相同 | 3 / 3 | 2 / 2 | 60–83 |
| gpt-6.2-sol | 5 / 5 | 3 / 3 | 2 / 2 | 55–86 |
| gpt-5.6-luna | 5 / 5 | 3 / 3 | 2 / 2 | 67–87 |
| deepseek-v4-flash | 5 / 5 | 3 / 3 | 2 / 2 | 119–219 |
| deepseek-v4-pro | 5 / 5 | 3 / 3 | 2 / 2 | 93–179 |
| gemini-4-neon | 5 / 5 | seed 被 400 拒绝 | seed 被 400 拒绝 | 437–500 |
| qwen3-32b | 3 / 3（另 7 次 503） | — | — | 326–357 |
| kimi-k2.6 | 10 次请求全 503 | — | — | — |

差异不是乱码，是文案层面的改写：astra 两次输出的字符相似度只有 0.64，「Keep your drinks hot for hours」变成「Keep drinks hot for hours」，卖点一样、措辞和顺序不同。

两个边角：`kimi-k2.6` 十次全是 503 heavy load；`qwen3-32b` 十次里只成功了三次。`gemini-4-neon` 更直接——它连 `seed` 都不认：

```
400 Invalid JSON payload received. Unknown name "seed": Cannot find field.
```

这句报错来自 Google，不是中转站：OpenAI 兼容的转换没有把 `seed` 映射进 Gemini 的 `generationConfig`。改走原生端点（`/v1beta/models/gemini-4-neon:generateContent`，带 `x-goog-api-key`）时这个字段是能用的。

## 短答案确实会重复，但账单不会

在下结论「什么都不复现」之前，我换了第二个提示词：`What is 17 * 23? Reply with just the number, nothing else.`，每个模型 `temperature: 0` 跑 3 次，不带 seed。

18 次回答全是 `391`，文本完全稳定。

但 token 消耗一点也不稳定：gemini-4-neon 同一个算式花了 47、171、158 个 completion token；gpt-6.3-astra 是 20、20、24；deepseek-v4-pro 是 27、33、30。答案一样，成本相差 3.6 倍。按一次调用去估预算，等于在估一个随机变量。

## 厂商文档其实没承诺过

OpenAI 的 Chat Completions 参考里，`temperature` 低值的描述是「more focused and deterministic」，是比较级，不是保证；它的 `seed` 写得很直白：

> Determinism is not guaranteed, and you should refer to the `system_fingerprint` response parameter to monitor changes in the backend.

Google 的 Gemini 参考更直白：

> A temperature of `0` means that the highest probability tokens are always selected. In this case, responses for a given prompt are mostly deterministic, but a small amount of variation is still possible.

同一页还有一条更狠的：

> For Gemini 3.6 Flash and later models, custom values for sampling parameters (`temperature`, `topP`, and `topK`) aren't supported and are ignored if set.

也就是说，我在 `gemini-4-neon` 上传的 `temperature: 0` 很可能根本没生效。数据也对得上：它是这次测试里最不稳定的模型，token 数波动也最大。

![Google Cloud Gemini 文档：seed 参数说明「makes a best effort」「Deterministic output isn't guaranteed」](../../../assets/images/blog/temperature-0-determinism-test-2.png)

*`seed` 的官方定义，2026-12-26 截图：best effort、不保证确定，而且改 temperature 这类参数会让同一个 seed 也出不同结果。*

## seed 救不了，system_fingerprint 也不见了

`seed: 42` + `temperature: 0` 跑三轮，astra、sol、luna、deepseek-v4-flash、deepseek-v4-pro 都是 3 轮 3 种。Gemini 原生端点上，短算术题加 `seed: 42` 能稳定重复（3 次都是 `2, 3, 5`），换成写文案的提示词就 3 次出 2 种。best effort 就是 best effort。

如果你本来想靠 `system_fingerprint` 监控后端变化（OpenAI 文档建议这么干），还有第二个坑：`gpt-4o-mini` 依然返回了这个字段（`fp_12d3b0b987`），但 GPT-6.x 和 GPT-5.6-luna 的响应里没有——响应对象的顶层字段是 `choices, created, id, model, object, service_tier, usage`，没有 fingerprint，而且 `id` 以 `resp_` 开头，看起来上游走的是 Responses API 而不是 Chat Completions。

## 不靠 temperature 0 的写法

1. **测你真正需要的性质**：校验结构（JSON schema、枚举、正则），比较归一化后的字段，而不是整段字符串。
2. **要求「必须一致」的答案就写到足够短**：单个数字/单词，六个模型全都能重复；整段文案不行。
3. **用数值兜底，而不是用期望**：能用 `logprobs` 的模型（同一天实测 13 个里只有 4 个返回）就按 logprob 阈值过滤，别假设 `temperature 0` 就等于可靠。
4. **别把 `seed` 当幂等键**：测试需要精确复现就录 fixture（存下响应、回放），或者自建部署固定 kernel；托管 API 本质是采样系统。
5. **预算留波动余量**：同一道 20 token 的题，gemini-4-neon 三次相差 3.6 倍。

## 测试环境

所有请求走 `https://api.poixe.com/v1/chat/completions`，时间 2026-12-26 21:05–21:25（CST）；Gemini 原生数据来自 `/v1beta/models/<id>:generateContent`。上表是 88 次调用（8 个模型 × 11 次），另加 18 次短答案调用和 8 次 Gemini 原生调用。当天 Poixe AI 在架 188 个 model ID（Anthropic 风格的 Messages 端点在裸域名 `https://api.poixe.com`，不带 `/v1`），充值按官方价 8 折、$5 起。结论与折扣无关：原价也一样不可复现。

## 参考来源

- OpenAI Chat Completions 参考：`temperature`、`seed`（best effort）、`system_fingerprint`（2026-12-26 核对）：https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- Google Cloud《Generate content with the Gemini API》：`temperature`（mostly deterministic）、Gemini 3.6+ 忽略采样参数、`seed`（2026-12-26 核对）：https://docs.cloud.google.com/gemini-enterprise-agent-platform/reference/models/inference
- Poixe AI 文档（协议与端点）：https://docs.poixe.com
- Poixe AI 价格页（188 个模型、8 折、$5 起充）：https://poixe.com/pricing

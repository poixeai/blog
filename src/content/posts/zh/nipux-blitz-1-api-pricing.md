---
title: "Nipux Blitz-1 API 价格与接入：$0.10/$0.50 每百万 token、约 700 tok/s，模型 ID blitz-1（2026-12）"
pubDatetime: 2026-12-30T15:15:00Z
modDatetime: 2026-12-30T15:15:00Z
description: "Blitz-1 是 Nipux 的第一个模型：把 Qwen 模型转成块级扩散（block diffusion）后并行写整块 token，官方自测约 700 tokens/秒，价格 $0.10 输入 / $0.50 输出每百万 token，262K 上下文，支持 reasoning_effort、工具和 JSON。本文给 base URL、curl 示例、限流与报错、官方自测基准、$5 额度值多少，以及 2026-12-30 时哪里能用到它。"
tags: [nipux, blitz-1, api-pricing, diffusion-llm, api]
draft: false
ogImage: "../../../assets/images/blog/nipux-blitz-1-api-pricing-cover.png"
---

![Nipux 文档 Models 页：Blitz-1 输入 $0.10/百万 token、输出 $0.50，速度约 700 tokens/秒，上下文 262,144 token](../../../assets/images/blog/nipux-blitz-1-api-pricing-cover.png)

*Nipux 文档的 Models 页（2026 年 12 月 30 日截取）：只有一个模型、两个价格、262,144 token 上下文。*

**Nipux** 这周把第一个模型 **Blitz-1** 放上了自己的 API。卖点是速度：它是一个块级扩散（block diffusion）语言模型——按发布文说法，是把一个 Qwen 模型做扩散改造——整块并行出 token，而不是一个接一个。Nipux 报的是自家发布前实测的 **约 700 tokens/秒**，X 帖子里写的是「最高 1,000 tokens/秒」。标价 **每百万输入 token $0.10、每百万输出 token $0.50**。

下面把实用的部分说清楚：模型 ID、base URL、价格表、限制，以及那个基准表能信几分。

## 价格与包含什么

| 项目 | Blitz-1 |
|---|---|
| 模型 ID | `blitz-1`（只有一个模型） |
| 输入 | $0.10 / 百万 token |
| 输出（含思考 token） | $0.50 / 百万 token |
| 缓存命中 | $0.10 / 百万 token——读得更快，价格不变 |
| 上下文 | 262,144 token，输入加输出一起算 |
| 图片 | 每 32×32 像素 1 token，单图上限约 4,100 token |
| 速度 | 约 700 tokens/秒（官方自测）；X 帖称「最高 1,000」 |
| 新账号额度 | $5，约等于 1,000 万输出 token |
| 月费 | 无 |

两点要注意。**没有缓存折扣**：文档说命中的提示词 token 读得更快但「价格相同」，所以一条很长、每次都重复的系统提示，每次都要按 $0.10/百万计费。**输出上限就是上下文上限**：262,144 token 是输入和输出共享的，思考 token 也算在里面。

## 怎么调用

接口说 OpenAI 格式。Base URL：`https://api.nipux.com/v1`。

```bash
curl https://api.nipux.com/v1/chat/completions \
  -H "Authorization: Bearer $NIPUX_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "blitz-1",
    "messages": [{"role": "user", "content": "Say hello in three languages."}]
  }'
```

Python 版就是发布文里说的「换三行」：

```python
client = OpenAI(
    base_url="https://api.nipux.com/v1",
    api_key=os.environ["NIPUX_API_KEY"],
)

reply = client.chat.completions.create(model="blitz-1", messages=messages)
```

**Responses API** 也支持，但有个坑：它是无状态的——引用上一条 response 会收到 `previous_response_not_found`（400），文档原话是「早前的响应不保留」。每一轮都要把完整对话再发一次。

## 思考强度、图片、工具、JSON

`reasoning_effort` 可选 `none`（默认）、`low`、`high`、`xhigh`。`none` 直接出答案；`xhigh` 时文档提醒思考可能「几万 token」——这部分按输出计费，以 `reasoning_content` 返回，`usage` 里记作 `reasoning_tokens`。有人等着看的话就用流式。

它能读文本和图片、能返回 JSON、能调工具；不能读音频和其他文件（得先转成文本），也不会自己查资料。

## 给编程 Agent 的现成配置

文档里给了几个 agent 的复制粘贴配置，都指向同一个 base URL 和 `NIPUX_API_KEY`。其中 **Codex** 要求版本较新（0.174 以上），走的是 Responses API：

```toml
# ~/.codex/config.toml
model = "blitz-1"
model_provider = "nipux"

[model_providers.nipux]
name = "nipux"
base_url = "https://api.nipux.com/v1"
env_key = "NIPUX_API_KEY"
wire_api = "responses"
```

另外还有 **OpenCode**（`~/.config/opencode/opencode.json`，模型写 `nipux/blitz-1`）、**Cline**、**Aider**（`aider --model openai/blitz-1`）、**Continue**、**Crush** 和 **Pi** 的写法。Codex 的 `wire_api = "responses"` 要记一下：这里的 Responses API 不保存状态，每轮都要发全量对话。

## 限流与报错

- **每个项目每分钟 1,000 次请求。** 没有每分钟 token 上限，也没有并发上限；同一个项目的 key 共用这个 RPM，多建一个 key 不会变多。响应头带 `x-ratelimit-limit-requests`、`-remaining-requests`、`-reset-requests`。
- 429 的 code 是 `rate_limit_exceeded`，配 `retry-after` 头。
- `context_length_exceeded`（400）表示光消息就塞不下了，报错会说多长、能放多少；失败请求不扣费。
- `model_not_found`（404）——文档写「use blitz-1」；`insufficient_credits`（402）——余额不足。

## 基准：Nipux 自己的数字

![Nipux Blitz-1 基准表：Terminal-Bench 2.1 68.3%、LiveCodeBench 80.5%、GPQA Diamond 87.1%、HMMT 89.4%、AIME 2026 97.5%、SWE-Bench Pro V2 97.7%](../../../assets/images/blog/nipux-blitz-1-api-pricing-2.png)

*Nipux 发布文里的基准表（博客，2026 年 12 月 28 日）。Blitz-1 那一列是官方自测、xhigh effort；对比列是 12 月 28 日从 Vals AI、MathArena、Scale AI 读的数。*

| 测试 | Blitz-1（官方自测，xhigh） | GPT-5.5 | Claude Opus 4.8 | Gemini 3.1 Pro |
|---|---|---|---|---|
| Terminal-Bench 2.1 | 68.3% | 76.4% | 71.9% | 70.8% |
| LiveCodeBench | 80.5% | 85.3% | 87.8% | 88.5% |
| GPQA Diamond | 87.1% | 93.2% | 92.4% | 95.5% |
| HMMT Feb 2026 | 89.4% | 98.5% | 95.5% | 94.7% |
| AIME 2026 | 97.5% | 100% | 100% | 98.3% |
| SWE-Bench Pro V2 | 97.7% | 96.9%（GPT-6 Astra） | 99.4%（Claude Opus 5） | 99.2%（Gemini 4 Argon） |

左边那一列在第三方独立跑之前，就当厂商标称看。Nipux 自己的说法是「和今年早些时候的旗舰差在 10 个点内，速度约快 10 倍」。速度对比——700 对 187（DeepSeek V4.1 Flash）、176（Gemini 3.5 Flash-Lite）、156（Claude Haiku 5.5）、106（GPT-6 Luna）——来自 OpenRouter 12 月 20–26 日的中位数，Blitz-1 那个数是官方自测。

## 哪里能用，以及更便宜的替代

2026 年 12 月 30 日，Blitz-1 在 Nipux 自家 API 上，第三方路由也已经接进来：**NanoGPT** 上架 `nipux/blitz-1`，标价 $0.106 输入 / $0.53 输出（比官价加点），上架日期 12 月 30 日。

**Poixe AI 上暂时还没有**——12 月 30 日查 `/v1/models` 是 188 个模型 ID，里面没有 `blitz-1`。做预算前值得知道：Nipux 拿来比价的 **GPT-6 Luna** 和 **Claude Haiku 5.5**，官方标价都是 $0.10 / $0.50，在 Poixe 上按 8.0 折算，是 **$0.08 输入 / $0.40 输出**。所以 Blitz-1 的卖点是「同价更快」，不是「最便宜的 token」。

**老实说几个坑：** 速度取决于文本（并行解码更适合可预测的代码，诗词就慢），「1,000 tokens/秒」是峰值不是中位数，权重闭源，而且没有提示缓存折扣。如果你的负载是反复发送长提示，按 $0.006/百万计费的缓存模型可能比一个更快的 $0.10 模型更划算。

## 参考来源

- Nipux《Introducing Blitz-1》（2026-12-28）：https://www.nipux.com/blog/blitz-1
- Nipux 文档 Models：https://app.nipux.com/docs/models
- Nipux 文档 Tokens and costs：https://app.nipux.com/docs#costs
- Nipux 文档 Rate limits：https://app.nipux.com/docs#limits
- Nipux 文档 Errors and retries：https://app.nipux.com/docs#errors
- Nipux 文档 Coding agents：https://app.nipux.com/docs#agents
- Nipux 的 X 帖（2026-12-29）：https://x.com/nipuxx/status/2138103526446231882
- Nipux 首页（价格与速度对比）：https://www.nipux.com/
- NanoGPT 模型页：https://nano-gpt.com/models/text/nipux/blitz-1
- Poixe AI 价格页（8.0 折）：https://poixe.com/pricing
- Poixe AI 文档：https://docs.poixe.com

---
title: "大模型 API 一个月多少钱：13 个模型 × 3 种用量，按 8 折算出月账单（2027 年 1 月）"
pubDatetime: 2026-12-29T13:20:00Z
modDatetime: 2026-12-29T13:20:00Z
description: "一个能直接用的 LLM API 价格计算器：13 个模型每百万 token 的原价与 Poixe 8 折价、三种真实用量（客服机器人、编程 Agent、批量摘要）、各自对应的月账单，再附 30 行 Python 脚本按你自己的 token 统计来算。"
tags: [大模型api价格, api中转, 成本, claude, deepseek]
draft: false
ogImage: "../../../assets/images/blog/llm-api-price-calculator-2027-cover.png"
---

![Poixe 文档：一次请求三步计费，以及 $1 变 $0.8 的示例](../../../assets/images/blog/llm-api-price-calculator-2027-cover.png)

*Poixe 的计费文档：先算官方费用，再乘平台折扣，最后扣余额。作者 2026-12-29 截图。*

价目表答不了真问题。「输入 $0.30 / 输出 $1.20」看不出你这个副业项目一个月花 5 块还是 400 块。所以这篇是个计算器：13 个模型的真实单价、三种写明 token 数的用量，以及算出来的月账单——统一按 Poixe 的 8 折，价格取自 2026 年 12 月 29 日的 `price_v2`。

## 计算方式

每个模型都是这个式子：

```
月成本 = (新输入 × 输入价 + 缓存输入 × 缓存价 + 输出 × 输出价) / 1,000,000
        × 0.8   （Poixe 平台折扣）
```

Poixe 的顺序是：先按厂商官方逐 token 价格算官方费用，再乘平台折扣，最后从余额里扣——这是它[价格文档](https://docs.poixe.com/cn/docs/models-pricing/pricing)里明写的。所以下表「Poixe」列 = 原价 × 0.8，「原价」列是同样流量按官方价要花的钱。

## 每百万 token 单价

![Poixe 价格页：8.0 折徽章、划掉的原价和折后价](../../../assets/images/blog/llm-api-price-calculator-2027-2.png)

*8 折的出处：Poixe 价格页的 Claude 标签，原价被划掉，旁边「8.0 折」徽章给出折后价。作者 2026-12-29 截图。*

| 模型 | 原价 输入/输出 | Poixe 输入/输出 | Poixe 缓存输入 |
| :--- | ---: | ---: | ---: |
| `claude-opus-5-6` | $4.00 / $20.00 | $3.20 / $16.00 | $0.16 |
| `claude-sonnet-5-6` | $2.00 / $10.00 | $1.60 / $8.00 | $0.08 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 | $0.32 |
| `gpt-6-sol` | $2.00 / $10.00 | $1.60 / $8.00 | $0.16 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `gemini-4-neon` | $3.00 / $15.00 | $2.40 / $12.00 | $0.12 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 | $0.06 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 | $0.06 |
| `deepseek-v4-flash` | $0.2985 / $1.1940 | $0.2388 / $0.9552 | $0.0048 |
| `kimi-k3` | $2.94 / $14.71 | $2.352 / $11.768 | $0.232 |
| `grok-4.7` | $2.00 / $6.00 | $1.60 / $4.80 | $0.40 |
| `kimi-k2.7-code` | $0.96 / $3.97 | $0.768 / $3.176 | $0.152 |

## 三种用量假设

| 用量场景 | 每月规模 | 输入 | 其中缓存 | 输出 |
| :--- | :--- | ---: | ---: | ---: |
| 客服机器人 | 25,000 次请求（每次 1,200 进 / 320 出） | 30M | 3M（10%） | 8M |
| 一个编程 Agent | 6,000 次请求（每次 26.7K 进 / 1K 出） | 160M | 120M（75%） | 6M |
| 批量摘要 | 1,600 篇文档（每篇 12.5K 进 / 1.25K 出） | 20M | — | 2M |

最容易被低估的是编程 Agent 那一行：一天 200 次请求、75% 命中缓存，一个月照样要付 40M 新输入 token，因为每次工具调用都会把系统提示和文件上下文重新发一遍。

## 月账单

按 Poixe 8 折价：

| 模型 | 客服机器人 | 编程 Agent | 批量摘要 |
| :--- | ---: | ---: | ---: |
| `claude-opus-5-6` | $214.88 | $243.20 | $96.00 |
| `claude-sonnet-5-6` | $107.44 | $121.60 | $48.00 |
| `claude-haiku-5-5` | $5.38 | $6.56 | $2.40 |
| `gpt-6.3-astra` | $429.76 | $486.40 | $192.00 |
| `gpt-6-sol` | $107.68 | $131.20 | $48.00 |
| `gpt-6-luna` | $5.38 | $6.56 | $2.40 |
| `gemini-4-neon` | $161.16 | $182.40 | $72.00 |
| `gemini-helium` | $80.58 | $91.20 | $36.00 |
| `gemini-3.8-flash` | $40.38 | $49.20 | $18.00 |
| `deepseek-v4-flash` | $14.10 | $15.86 | $6.69 |
| `kimi-k3` | $158.34 | $192.53 | $70.58 |
| `grok-4.7` | $82.80 | $140.80 | $41.60 |
| `kimi-k2.7-code` | $46.60 | $68.02 | $21.71 |

按原价算，这三种用量一律贵 25%——客服机器人跑 Astra 从 $429.76 变成 $537.20，编程 Agent 跑 Opus 5.6 从 $243.20 变成 $304。

## 数字说明什么

- **编程 Agent 真正决定账单的是模型选择。** 同样 6,000 次请求，`gpt-6.3-astra` 要 $486.40，`claude-sonnet-5-6` 要 $121.60，`deepseek-v4-flash` 只要 $15.86——token 数完全相同，差 30 倍。
- **便宜档是真的便宜。** `gpt-6-luna` 和 `claude-haiku-5-5` 跑 25,000 次客服请求是 $5.38，跑编程 Agent 是 $6.56。记住单次价更直观：$0.0011，对比 Sonnet 的 $0.0203、Astra 的 $0.0811。
- **缓存命中对编程 Agent 很值钱。** 以 `claude-sonnet-5-6` 为例，120M 缓存 token 花 $9.60，40M 新输入花 $64.00。要是完全没命中缓存，同样的量是 $304 而不是 $121.60。
- **批量任务是线性的，没什么惊喜**——从 $2.40 到 $192 全看模型。批量摘要没必要跑在 $8/$40 的模型上。

## 脚本

存成 `cost.py`，把自己的 `usage` 传进去：

```python
PRICES = {  # 每百万 token：输入、缓存输入、输出（Poixe，已含 8 折）
  "claude-sonnet-5-6": (1.60, 0.08, 8.00),
  "gpt-6.3-astra":     (6.40, 0.32, 32.00),
  "deepseek-v4-flash": (0.2388, 0.0048, 0.9552),
  "gemini-3.8-flash":  (0.60, 0.06, 3.00),
}

def cost(model, usage):
    pin, pcache, pout = PRICES[model]
    fresh = usage["prompt_tokens"] - usage.get("cached_tokens", 0)
    return (fresh * pin
            + usage.get("cached_tokens", 0) * pcache
            + usage["completion_tokens"] * pout) / 1_000_000

# usage 直接来自响应：
# r = resp.json()["usage"]
# cost("claude-sonnet-5-6", {"prompt_tokens": r["prompt_tokens"],
#      "completion_tokens": r["completion_tokens"],
#      "cached_tokens": r.get("prompt_tokens_details", {}).get("cached_tokens", 0)})
```

把每条响应的 `usage` 记下来求和，真实流量一进来，上面那张表就不再是估算。

## 这张表下个月会失灵的三个地方

**Gemini 3.8 Flash 1 月 1 日翻倍。** Google 的付费标价从 $0.75/$3.75 变成 $1.50/$7.50，Standard、Batch、Flex、Priority 全档都涨。Poixe 的 `price_v2` 在 12 月 29 日还是旧价 $0.75/$3.75，所以表里 $40.38 / $49.20 是 12 月的数字；如果 8 折跟着新原价走，同样的客服流量就是 $80.76。按 1 月做预算前先复查这一行。

**DeepSeek 的错峰价比统一折扣更狠。** DeepSeek 官方是错峰 $0.15/$0.60、高峰 $0.30/$1.20，而 Poixe 给 `deepseek-v4-flash` 的原价就是高峰价（$0.2985/$1.1940）。所以错峰时段直连比 Poixe 的 $0.2388/$0.9552 还便宜——8 折在高峰赢，在错峰输。

**缓存价不一定是缓存价。** 只有前缀逐字节相同、长度够长，命中部分才会按缓存价计费；系统提示里塞个时间戳或随机 ID，所谓「缓存 token」就全变成新输入。另外目录里有些模型根本没有缓存价（比如 Qwen），这种情况我们按输入价计缓存部分。

## 参考来源

- Poixe 文档：模型价格 — https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 价格页（8.0 折徽章）— https://poixe.com/pricing
- `GET https://backend.poixe.com/api/tool/price_v2`（各模型 `price_config`、`level_config`），2026-12-29 查询
- `GET https://api.poixe.com/v1/models`（188 个 ID），2026-12-29 查询
- Google Gemini API 价格（Gemini 3.8 Flash 2027-01-01 翻倍）— https://ai.google.dev/gemini-api/docs/pricing
- DeepSeek 模型与价格（错峰半价）— https://api-docs.deepseek.com/quick_start/pricing

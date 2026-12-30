---
title: "OpenRouter 的 /models 里有 87 个价格 overrides：84 个超长上下文加价、3 个按小时计价（2026-12-30 实测）"
pubDatetime: 2026-12-30T09:20:00Z
modDatetime: 2026-12-30T09:20:00Z
description: "2026 年 12 月 30 日拉取 openrouter.ai/api/v1/models：491 个模型里 87 个带 pricing.overrides。84 个是超长上下文加价——输入超过 272,000 token，GPT-6.3 Astra 从 $8/$40 变 $16/$60；3 个按 UTC 时段计价——DeepSeek V4.1 Flash 1214 高峰 $0.30/$1.20、低谷 $0.15/$0.60。字段长什么样、怎么套用，以及和 Poixe 全天 8 折价怎么比。"
tags: [openrouter, api-pricing, deepseek, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openrouter-pricing-overrides-cover.png"
---

![OpenRouter 的 DeepSeek V4.1 Flash 1214 模型页，显示价格卡片和供应商路由表](../../../assets/images/blog/openrouter-pricing-overrides-cover.png)

*OpenRouter 的 DeepSeek V4.1 Flash 1214 页面，2026-12-30 截图：摘要卡上的 $0.03 / $0.15 是最便宜的那个供应商端点，不是模型自己的基础价。*

如果你拿 `https://openrouter.ai/api/v1/models` 做成本表，只读 `pricing.prompt` 和 `pricing.completion` 已经不够了。我们在 **2026 年 12 月 30 日 09:10 UTC** 拉了这份文件：**491 个模型，其中 87 个带 `pricing.overrides` 数组**——84 个是超长上下文加价，3 个是按小时变的时段价。

## 这个字段长什么样

`deepseek/deepseek-v4.1-flash-1214` 的条目，删节后如下（价格都是每 token 的字符串）：

```json
{
  "pricing": {
    "prompt": "0.0000003",
    "completion": "0.0000012",
    "input_cache_read": "0.000000006",
    "overrides": [
      { "utc_days": ["saturday","sunday"],
        "prompt": "0.00000015", "completion": "0.0000006", "input_cache_read": "0.000000003" },
      { "utc_days": ["monday","tuesday","wednesday","thursday","friday"],
        "utc_start": 100, "utc_end": 400, "prompt": "0.0000003", "completion": "0.0000012" },
      { "utc_days": ["monday","tuesday","wednesday","thursday","friday"],
        "utc_start": 1000, "utc_end": 0, "prompt": "0.00000015", "completion": "0.0000006" }
    ]
  }
}
```

乘 1,000,000 就是每百万 token 的价格：基础价输入 $0.30 / 输出 $1.20，低谷 override 是 $0.15 / $0.60。时间写成 `100`、`400`、`1000` 这种 HHMM 形式（没有冒号），`100` 就是 01:00 UTC，`1000 → 0` 表示到 24:00。

## 87 个里有 84 个是超长上下文档位

这类只用 `min_prompt_tokens`，没有别的时间或日期条件。全部 87 条的阈值分布（含 `:batch` 变体）：

| `min_prompt_tokens` | 条数 |
|---|---|
| 272,000 | 58 |
| 200,000 | 13 |
| 256,000 | 7 |
| 100,000 | 3 |
| 128,000 | 3 |
| 32,000 | 2 |

| 模型 | 阈值 | 标价 输入 / 输出 | 超过阈值后 |
|---|---|---|---|
| openai/gpt-6.3-astra | 272,000 | $8 / $40 | $16 / $60（2 倍） |
| anthropic/claude-haiku-5.5 | 100,000 | $0.10 / $0.50 | $0.50 / $2.50（5 倍） |
| x-ai/grok-4.7 | 200,000 | $2 / $4 | $4 / $8（2 倍） |
| qwen/qwen3.7-flash | 32,000 和 256,000 | $0.03 | $0.10 和 $0.20 |

几乎所有旗舰模型都在 272,000 输入 token 处翻倍。这正是价格卡片不会写的那一半：一次 300K token 的 GPT-6.3 Astra 请求按 $16 / $60 计费，而不是 $8 / $40。Haiku 5.5 是 5 倍的异类，Qwen 的 flash 有两级台阶。

## 只有 3 个按时段计价

按钟点变价的 ID 只有三个：`deepseek/deepseek-v4.1-flash-1214`、它的镜像 `~deepseek/deepseek-flash-latest`，以及 `minimax/minimax-m3.1-flash`。

DeepSeek V4.1 Flash 1214 的 JSON 把一周写全了：

| UTC 时段 | 输入 / 1M | 输出 / 1M |
|---|---|---|
| 周六、周日全天 | $0.15 | $0.60 |
| 周一至周五 00:00–01:00 | $0.15 | $0.60 |
| 周一至周五 01:00–04:00 | $0.30 | $1.20 |
| 周一至周五 04:00–06:00 | $0.15 | $0.60 |
| 周一至周五 06:00–10:00 | $0.30 | $1.20 |
| 周一至周五 10:00–24:00 | $0.15 | $0.60 |

这些窗口和 DeepSeek 自己 API 公布的峰谷规则一致——高峰 01:00–04:00 与 06:00–10:00 UTC、周一到周五，其余时间半价——所以 JSON 里的基础价就是高峰价，override 是把它减半。`minimax/minimax-m3.1-flash` 反过来：基础 $0.15 / $0.60，高峰 $0.075 / $0.30 落在 15:00 到次日 01:00 UTC，而且它的 override 根本没有日期条件，每天都算。

![DeepSeek 的 Models & Pricing 页面，deepseek-flash 与 deepseek-v4-pro 的 PEAK / OFF-PEAK 两列](../../../assets/images/blog/openrouter-pricing-overrides-2.png)

*DeepSeek 自己的 Models & Pricing 页，2026-12-30 截图：同样两个高峰窗口，低谷正好半价。*

两个坑。第一，JSON 没有节假日规则，而 DeepSeek 把中国法定节假日整段算作低谷，`utc_days` 表达不了——照 JSON 写的估算脚本会在这些工作日按高峰算。第二，模型页的摘要卡又是第三个数字：路由均价 $0.0261/1M，最便宜端点 $0.03 / $0.15，而模型自己的基础价是 $0.30 / $1.20。

## 怎么把 overrides 套进去

```js
const DAYS = ["sunday","monday","tuesday","wednesday","thursday","friday","saturday"];

function modelPrice(model, promptTokens, completionTokens, when = new Date()) {
  const p = model.pricing;
  let rate = { prompt: +p.prompt, completion: +p.completion };
  for (const o of p.overrides ?? []) {
    const dayOk = !o.utc_days || o.utc_days.includes(DAYS[when.getUTCDay()]);
    const hhmm = when.getUTCHours() * 100 + when.getUTCMinutes();
    const timeOk = o.utc_start == null ||
      (o.utc_start <= o.utc_end
        ? hhmm >= o.utc_start && hhmm < o.utc_end
        : hhmm >= o.utc_start || hhmm < o.utc_end);
    const sizeOk = o.min_prompt_tokens == null || promptTokens >= o.min_prompt_tokens;
    if (dayOk && timeOk && sizeOk) rate = { prompt: +o.prompt, completion: +o.completion };
  }
  return promptTokens * rate.prompt + completionTokens * rate.completion; // 美元
}
```

后匹配到的 override 生效，所以 DeepSeek 的工作日列表最后一条是 `1000 → 0` 的兜底窗口。

## 相比之下，全天同价的方案

Poixe AI 把同一个模型列成 `deepseek-v4-flash`，输入 $0.2388 / 输出 $0.9552 每百万 token（目录价 $0.2985 / $1.194 乘 0.8 折，缓存命中 $0.0048），全天一个价、没有峰谷表要算（2026-12-30 核）。比 DeepSeek 高峰低约 20%，比低谷高约 59%。

| 渠道 | 输入 / 1M | 输出 / 1M |
|---|---|---|
| DeepSeek 直连，低谷 | $0.15 | $0.60 |
| DeepSeek 直连，高峰 | $0.30 | $1.20 |
| OpenRouter 标价（= 高峰） | $0.30 | $1.20 |
| OpenRouter 低谷 override | $0.15 | $0.60 |
| Poixe（8 折，全天同价） | $0.2388 | $0.9552 |

峰谷账和 99 个 OpenRouter 端点的价差写在 [DeepSeek V4.1 Flash API 价格](/blog/posts/zh/deepseek-v4-1-flash-api-price/) 里；同一个 API 的内容审核那面见 [DeepSeek API safety_check](/blog/posts/zh/deepseek-api-safety-check/)。

## 参考来源

- OpenRouter — 模型列表：https://openrouter.ai/api/v1/models（491 个模型，2026-12-30 09:10 UTC 下载）
- OpenRouter — DeepSeek V4.1 Flash 1214：https://openrouter.ai/deepseek/deepseek-v4.1-flash-1214
- DeepSeek — Models & Pricing（峰谷规则）：https://api-docs.deepseek.com/quick_start/pricing/
- Poixe AI — 价格数据：https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing

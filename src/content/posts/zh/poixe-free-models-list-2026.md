---
title: "Poixe 免费模型清单 2026：106 个名字里只有 80 个能用，26 个已下线（还有一个拼错）"
pubDatetime: 2026-12-26T19:20:00Z
modDatetime: 2026-12-26T19:20:00Z
description: "Poixe 免费页写 188 个模型里 106 个免费，但能调用的只有 80 个 :free ID，26 个已退役——连页面自己的示例模型都在里面。附完整 ID 清单、四个配额、实测 rpm 和报错原文，核对时间 2026-12-27。"
tags: [poixe, free-models, api-gateway, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/poixe-free-models-list-2026-cover.png"
---

![Poixe 免费模型页面](../../../assets/images/blog/poixe-free-models-list-2026-cover.png)

*Poixe 免费模型页：大杯、小杯两组聊天免费额度，下面还有 CLI2API 两组；页面底部的调用示例用的还是一个已下线的模型。截图 2026-12-27。*

Poixe 的免费额度是一个数字：**平台共提供 188 个 AI 模型，其中 106 个可免费调用，覆盖率超 56%**。页面底部这么写，后台数据也认这个数——`GET https://backend.poixe.com/api/tool/model_statistics` 返回的就是 `{"free_models":106,"total_models":188}`。

数字不假。它没说出口的是：这 106 个是**名字**，而真正要传的 ID 是「`<名字>:free`」。截至 2026 年 12 月 27 日，106 个名字里只有 **80 个**有可用的 `:free` ID，另外 26 个要么已下线、要么拼错了——其中一个就写在 Poixe 自己的示例里。

## 这些数字从哪来

免费页是 SPA，直接读它调的后台接口更快（不需要任何 key）：

| 来源 | 返回内容（2026-12-27 03:00 CST） |
| :--- | :--- |
| `poixe.com/products/free` | 页面文案：188 个模型、106 个免费、覆盖率 56%+；四张配额卡 |
| `/api/tool/model_statistics` | `{"free_models":106,"total_models":188}` |
| `/api/tool/free_models` | 106 个裸名字，**不带** `:free` |
| `/api/tool/free_paid_models` | 268 个 ID = 当前 188 个 + 80 个 `:free` 变体 |
| `/api/tool/free_model_summaries` | 四组配额，JSON 形式 |
| `api.poixe.com/v1/models` | 188 个 ID，**一个带 `:free` 的都没有** |

最后一行是坑：模型列表接口完全不展示免费模型。只看 `/v1/models` 的话，免费额度像是根本不存在。

## 今天能调通的 80 个 ID

所有可调用的免费 ID 都是 `<基础名>:free`，按家族分布如下：

| 家族 | 可用的 `:free` ID 数 | 例子 |
| :--- | ---: | :--- |
| GPT（含 `gpt-oss`） | 26 | `gpt-4o-mini:free`、`gpt-5.2:free`、`gpt-oss-120b:free` |
| 豆包 Doubao | 12 | `doubao-seed-1-6-250615:free` |
| Qwen | 12 | `qwen-max:free`、`qwen-plus:free` |
| Qwen3 | 10 | `qwen3-8b:free`、`qwen3-coder-480b-a35b-instruct:free` |
| Grok | 5 | `grok-4:free`、`grok-3-mini:free` |
| Gemini | 4 | `gemini-2.5-flash:free`、`gemini-3-flash-preview:free` |
| QwQ | 3 | `qwq-plus:free` |
| Claude | 2 | `claude-sonnet-4-5-20250929:free`、`claude-sonnet-4-20250514:free` |
| o1 / o3 / o4 | 6 | `o4-mini:free`、`o3-mini:free` |

同一轮测试里实测 200 的调用：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" -H "Content-Type: application/json" \
  -d '{"model":"gpt-4o-mini:free","messages":[{"role":"user","content":"Reply with one word: OK"}],"max_tokens":8}'
# → 200，返回的 model 是 gpt-4o-mini-2024-07-18
```

`gemini-2.5-flash:free`、`qwen3-8b:free` 同样返回 200（Qwen 那句「一个词的回复」还带了 230 个 reasoning token）。

## 调不通的 26 个

106 个名字里剩下的那些根本没有 `:free` 变体，直接传裸名字会拿到 400：

| 已退役 / 写错的名字 | 数量 | 抽样实测的报错 |
| :--- | ---: | :--- |
| Claude 3 / 3.5 / 3.7 | 5 | 400「deprecated」（`claude-3-5-haiku-20241022`） |
| DeepSeek chat / R1 / V3 / reasoner | 7 | 400「unknown」（`deepseek-r1`） |
| Gemini 1.5、2.0、2.5 各 preview、3 Pro preview | 11 | 400「deprecated」（`gemini-1.5-flash`） |
| Kimi K2 | 2 | 400「unknown」（`kimi-k2`） |
| `laude-haiku-4-5-2025100` | 1 | 400「unknown」 |

最后那个是 Poixe 自己名单里的笔误——`claude` 少了个 `c`、日期少一位。更尴尬的是免费页的 Node.js 调用示例，默认选中的模型就是 `claude-3-5-haiku-20241022:free`，这个请求现在稳定返回 **400「The model you requested has been deprecated.」**

## 免费额度到底是多少

后台暴露的配额和页面上的四张卡一致：

| 组 | 每分钟 | 每天（未充值 → 充值后） | 单次上限 |
| :--- | ---: | :--- | :---: |
| 大杯 | 2 | 5 → 20 | 4,000 输入 / 2,000 输出 |
| 小杯 | 20 | 50 → 1,000 | 4,000 输入 / 4,000 输出 |
| CLI2API · Claude Code（Anthropic Messages） | 10 | 200 → 200 | 10 万 token/分、200 万 token/天 |
| CLI2API · Codex（OpenAI Responses） | 20 | 1,000 → 1,000 | 20 万 token/分、1,000 万 token/天 |

两组聊天免费额度**没有任何地方标注哪些模型属于大杯、哪些属于小杯**——页面上三个「查看模型」按钮全都跳到通用的 `/pricing`。唯一的判断方法是实测：我们对 `gemini-2.5-flash:free` 同时发 22 个请求，**20 个成功、2 个 429 `rpm_limit_exceeded`**（小杯，20 rpm）；`gpt-5.2:free` 前两个 200、第三个同样 429（大杯，2 rpm）。

其他实测到的硬限制：

- **4,000 输入 token 是硬上限。** 约 5 千 token 的提示直接 400「The number of input tokens exceeds the maximum allowed for the free model.」
- **没有任何限流响应头。** 429 只带 `poixe-request-id` 和 `poixe-error-source: system`，没有 `retry-after`、没有 `x-ratelimit-remaining`，退避只能盲猜。
- **503 很常见。** 试了 11 个不同的 `:free` ID：4 个 200、2 个被限流（大杯）、**5 个返回 503 `model_overloaded`**——包括 `claude-sonnet-4-5-20250929:free`、`grok-4:free`、`doubao-1-5-lite-32k-250115:free`、`qwen3-coder-480b-a35b-instruct:free`。

## 得读两遍的小字

![Poixe 价格页上的 free 徽章](../../../assets/images/blog/poixe-free-models-list-2026-2.png)

*同一些模型在 `/pricing` 上：粉色 `free` 徽章旁边照样是一条 8.0 折价格。「免费」是运行时标记，不是零价。截图 2026-12-27。*

- **免费和价格写在一起。** `gpt-4o` 一行既有 `free` 徽章，后面又写着 $2.50 → $2.00 的输入价。Chat Completions 的响应里没有 cost 字段，所以从响应层面无法证明这次调用真的记了 $0，能看到的只有 `free` 标记和另一套配额计数。
- **是额度，不是承诺。** 页面自己的免责声明写着：免费模型仅用于测试与集成验证，非付费保障服务，平台保留对规则的解释权并可随时调整。
- **发现方式是内部接口。** `/api/tool/free_models` 是网页应用自己的接口，今天不带 key 也能访问；把它当作核对清单的便利手段，别写进生产依赖。

## 参考来源

- [poixe.com/products/free](https://poixe.com/products/free) — 配额、免责声明、调用示例（采集于 2026-12-27 03:00 CST）
- `https://backend.poixe.com/api/tool/free_models`、`/free_paid_models`、`/free_model_summaries`、`/model_statistics` — 免鉴权，2026-12-27 03:00 CST
- [Poixe 文档 — 模型命名（`:free` 后缀规则）](https://docs.poixe.com/cn/api-reference/introduction/model-naming)
- `https://api.poixe.com/v1/models` — 188 个 ID、0 个带 `:free`，2026-12-27 03:10 CST
- 自测请求 `https://api.poixe.com/v1/chat/completions`，2026-12-27 03:05–03:15 CST（正常 200、并发 429、已退役与超长输入的 400）
- [poixe.com/pricing](https://poixe.com/pricing) — 带 `free` 徽章的 8.0 折价格行

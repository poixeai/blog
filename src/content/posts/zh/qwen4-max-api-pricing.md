---
title: "Qwen4-Max API 价格与调用：2.4 万亿参数、100 万上下文，多少钱、哪里更便宜（2026）"
pubDatetime: 2026-12-27T21:05:00Z
modDatetime: 2026-12-27T21:05:00Z
description: "阿里云百炼把 qwen4-max 定在每百万 token 输入 $1.50、输出 $4.50（国际区），Global 档 $1.413/$4.24，缓存命中 $0.075，上下文 100 万。算一遍缓存账、免费额度、调用代码，以及 Poixe 上通义旧款 8 折后的实价。"
tags: [qwen, api-pricing, alibaba, model-pricing, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/qwen4-max-api-pricing-cover.png"
---

![Alibaba Cloud 官方博客的 Qwen4 发布海报](../../../assets/images/blog/qwen4-max-api-pricing-cover.png)

*Qwen4 发布海报，来自阿里云官方博客（2026-11-16）。*

Qwen4-Max 是 2026 年 11 月 16 日发布的阿里旗舰：2.4 万亿总参数、每 token 激活 710 亿，原生支持图片和视频输入，上下文 100 万 token。但真正要掏钱的只有四个数字：模型 ID 叫 `qwen4-max`，输入 **每百万 token $1.50**，输出 **$4.50**，而且**思考模式默认是开的**。下面这些全部来自阿里云百炼的 qwen4-max 文档（页面更新于 2026-12-11）、Qwen4 显式缓存页、官方发布博客，以及 2026-12-28 当天查的 OpenRouter、DeepInfra 模型接口。

## 一张表看清 qwen4-max

| 项目 | qwen4-max |
| :--- | :--- |
| 调用 ID | `qwen4-max`（`qwen4-max-preview` 已下线，自动按标准价转到新 ID） |
| 参数 | 2.4T 总 / 71B 激活，稀疏 MoE |
| 上下文 | 1,000,000 token；最大输入 991,808（思考模式 983,616） |
| 最大输出 | 131,072（非思考）/ 262,144（思考） |
| 输入 | 文本、图片、视频 |
| 思考 | 默认开（`enable_thinking: true`），`reasoning_effort` 取 low/high/xhigh，默认 high，`thinking_budget` 131,072 |
| 协议 | OpenAI Chat Completions、OpenAI Responses、Anthropic Messages、DashScope |
| 缓存 | 显式断点（5m / 1h TTL）+ 隐式缓存 |
| 权重 | 闭源 |

## 按部署范围看价格

| 范围 | 输入 / 百万 | 输出 / 百万 | 备注 |
| :--- | ---: | ---: | :--- |
| International（新加坡标签页） | $1.50 | $4.50 | 新用户送 100 万 token，90 天有效 |
| Global | $1.413 | $4.24 | 比国际区牌价低约 6% |
| Batch File | $0.707 | $2.12 | 半价，仅文件批处理接口 |

![Qwen4-Max 与 Qwen3.8-Max 在 Work360 上的对比图](../../../assets/images/blog/qwen4-max-api-pricing-2.webp)

*阿里官方 Work360 图：Qwen4-Max 总分 52.69，Qwen3.8-Max 47.74（厂商自报）。*

两个容易踩的点：一是整个 0–1M 输入区间**只有一个价**，没有长上下文加价；二是思考 token 按输出价计费，一句「思考：high」的账单可能比问题本身贵。对比上一代 Qwen3.8-Max（国际区 $2.00/$6.00，Global $1.65/$4.951），牌价降了 25%；官方还称 Work360 任务少用 35% token、单任务成本降约 60%。

## 缓存这笔账

百炼的显式缓存页只给系数不给美元：Qwen4 系列**5 分钟缓存写入约为输入价的 125%**（按牌价约 $1.875/百万）、**1 小时约 200%**（约 $3.00/百万）；缓存读取按上下文缓存价走，官方发布博客写的隐式缓存命中价是 **$0.075/百万**。前缀至少 1,024 token 才能建缓存，单次请求最多保留 4 个断点，每个断点往回看 20 个内容块，TTL 只对显式缓存生效。

所以复用一次就回本：写入 $1.875 + 命中 $0.075 = $1.95，而同样 1M 前缀发两次要 $3.00。只发一次的话，写入反而比不缓存多花 $0.375。

## 调用长这样

```bash
curl https://<workspace>.ap-southeast-1.maas.aliyuncs.com/compatible-mode/v1/chat/completions \
  -H "Authorization: Bearer $DASHSCOPE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"qwen4-max","messages":[{"role":"user","content":"两句话解释 MoE 路由"}],
       "enable_thinking":false,"max_completion_tokens":512}'
```

也支持 Anthropic Messages，那边推理档位写在 `output_config.effort`（low/high/xhigh），传 `medium`/`max` 会被映射成 `high`/`xhigh`。

## 同一个模型，哪条路更便宜

| 渠道 | 输入 / 百万 | 输出 / 百万 | 查询日 |
| :--- | ---: | ---: | :--- |
| 阿里官价 International | $1.50 | $4.50 | 2026-12-28 |
| 阿里 Global 档 | $1.413 | $4.24 | 2026-12-28 |
| OpenRouter `qwen/qwen4-max` | $1.425 | $4.275 | 2026-12-28 |
| DeepInfra | $1.413 | $4.24（缓存 $0.071） | 2026-12-28 |

OpenRouter 那条的上下文写 1,000,000、最大输出封顶 131,072，缓存读 $0.07125/百万、5 分钟写入 $1.78125/百万。

一个要说实话的地方：**Poixe 没有 qwen4-max**。2026-12-28 拉 `/v1/models` 是 188 个 ID，带 `qwen4` 的一个都没有。Poixe 上有的通义旧款走 8 折、$5 起充，价格是另一个量级：

| 模型 ID | 牌价 输入/输出 | Poixe 8 折后 |
| :--- | ---: | ---: |
| `qwen-max` | $0.33 / $1.32 | $0.264 / $1.056 |
| `qwen-plus` | $0.11 / $0.27 | $0.088 / $0.216 |
| `qwen-turbo` | $0.04 / $0.08 | $0.032 / $0.064 |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | $0.656 / $2.624 |

需求只是「中文行文够用」，`qwen-max` 接 `https://api.poixe.com/v1` 的输出价只有 Qwen4-Max 的十分之一；真要 100 万上下文 + 多模态旗舰，就只能按阿里牌的价付。

## 坑

- **Preview 没了。** `qwen4-max-preview` 不再享受预览折扣，ID 会悄悄按 `qwen4-max` 标准价计费。
- **思考默认开。** 思考模式下不设 `max_completion_tokens`，默认留 262,144 token 的输出额度，按 $4.50/百万算；不需要思考就显式 `enable_thinking: false` 或压低上限。
- **「100 万上下文」是三个数。** 上下文 1,000,000，最大输入 991,808（思考 983,616），最大输出 131,072 / 262,144。
- **限流分范围。** Global 是 30,000 RPM / 500 万 TPM，弗吉尼亚范围 15,000 / 300 万。
- **权重不开。** 官方说 Qwen4 系列小尺寸开源「即将发布」，目前只有 API 版。

## 参考来源

- 阿里云百炼 qwen4-max（价格、限制、默认参数，更新于 2026-12-11）：https://www.alibabacloud.com/help/en/model-studio/qwen4-max
- Qwen4 系列显式缓存（计费系数、1,024 token 门槛）：https://www.alibabacloud.com/help/en/model-studio/explicit-cache-qwen4
- 阿里云百炼 qwen3.8-max 价格页：https://www.alibabacloud.com/help/en/model-studio/qwen3-8-max
- 阿里云博客《Alibaba Unveils Qwen4-Max》（2026-11-16，$0.075 缓存命中、Work360 口径）：https://www.alibabacloud.com/blog/alibaba-unveils-qwen4-max-new-ai-teammate-for-work-creativity-and-discovery_603783
- OpenRouter 模型列表：https://openrouter.ai/api/v1/models
- DeepInfra Qwen4-Max：https://deepinfra.com/Qwen/Qwen4-Max
- Poixe：https://poixe.com/pricing · https://docs.poixe.com · `GET https://api.poixe.com/v1/models`（188 个 ID，2026-12-28）

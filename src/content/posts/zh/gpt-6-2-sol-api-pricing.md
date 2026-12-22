---
title: "GPT-6.2 Sol API 价格：官方 $2/$10，Poixe 8 折 $1.60/$8，一个任务实测 $4.28（2026 年 12 月）"
pubDatetime: 2026-12-22T21:10:00Z
modDatetime: 2026-12-22T21:10:00Z
description: "GPT-6.2 Sol API 价格：输入 $2 / 缓存输入 $0.10 / 输出 $10（每百万 token），上下文 105 万，最大输出 128K。提示超过 272K token，整单按 $4/$15 计费。单任务成本、容易搞混的模型 ID，以及 Poixe 8 折后的 $1.60/$8.00。"
tags: [openai, gpt-6-2-sol, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-2-sol-api-pricing-cover.png"
---

![GPT-6.2 Sol 在 OpenAI 开发者文档里的模型页](../../../assets/images/blog/gpt-6-2-sol-api-pricing-cover.png)

*OpenAI 开发者文档的 GPT-6.2 Sol 模型页，模型 ID 为 `gpt-6.2-sol`，2026-12-23 截取。*

GPT-6.2 Sol 是 OpenAI 自己定位的「日常主力」：模型 ID 是 `gpt-6.2-sol`，上下文 1,050,000 token，官方价 **每百万输入 $2.00、输出 $10.00**。12 月 23 日 ChatGPT 和 Codex 里下线 GPT-5.6 Sol 后，用户迁过去的就是它。

所以搜「GPT-6.2 Sol API 价格」的人其实只关心两件事：每个 token 多少钱，跑一个任务到底花多少钱。答案分别是 **$2/$10，Poixe AI 当前平台 8 折后 $1.60/$8.00**，以及 Modal 公开榜单上的 **$4.28/任务**。

## GPT-6.2 Sol 官方价格（每百万 token）

| 项目 | 价格 | 说明 |
|---|---:|---|
| 输入（提示 ≤272K） | $2.00 | 文字和图片输入同价 |
| 缓存输入 | $0.10 | 是输入价的 5% |
| 缓存写入，保留 30 分钟 | $2.50 | 输入价的 1.25 倍 |
| 缓存写入，保留 12 小时 | $5.00 | 输入价的 2.5 倍 |
| 输出 | $10.00 | 思考 token 记在这里 |
| 长上下文输入（提示 >272K） | $4.00 | 2 倍，作用于整个请求 |
| 长上下文缓存输入 | $0.20 | 2 倍 |
| 长上下文输出（提示 >272K） | $15.00 | 1.5 倍，作用于整个请求 |

速度和服务的分档是另一张表：

| 档位 | 输入 | 输出 | 缓存输入 |
|---|---:|---:|---:|
| Batch | $1.00 | $5.00 | $0.05 |
| Standard | $2.00 | $10.00 | $0.10 |
| Fast（原 Priority） | $4.00 | $20.00 | $0.20 |
| Ultrafast | $6.00 | $30.00 | $0.30 |

Ultrafast 的 3 倍价是促销价，到 2027 年 2 月 28 日结束，3 月 1 日起按 Standard 的 6 倍收。GPT-6.2 Sol 还支持 OpenAI 给 GPT-6 系列列出的后台完成窗口折扣：2 小时窗口 7 折、8 小时窗口 6 折（需符合条件的后台请求）。另外它只有 Batch，不支持 Flex。

![OpenAI 定价页，Flagship 模型表格里的 gpt-6.2-sol 一行](../../../assets/images/blog/gpt-6-2-sol-api-pricing-2.png)

*OpenAI 定价页的 Standard / Short 视图，2026-12-23 截取：`gpt-6.2-sol` 输入 $2.00、输出 $10.00、缓存输入 $0.10。*

## 在 Poixe 上多少钱

Poixe 的计费顺序是「先算官方价，再乘平台折扣」，当前平台折扣是 8 折，所以上面每个数字都乘 0.8：

| 项目 | OpenAI | Poixe（8 折） |
|---|---:|---:|
| 输入 | $2.00 | $1.60 |
| 缓存输入 | $0.10 | $0.08 |
| 缓存写入 30m | $2.50 | $2.00 |
| 缓存写入 12h | $5.00 | $4.00 |
| 输出 | $10.00 | $8.00 |
| 长上下文输入（>272K） | $4.00 | $3.20 |
| 长上下文输出（>272K） | $15.00 | $12.00 |

2026-12-23 查 Poixe 的 `/v1/models` 共 188 个模型 ID，`gpt-6.2-sol` 在列；同日 `backend.poixe.com/api/tool/price_v2` 里这个模型的 price_config 是 input 2 / cache 0.1 / cache_write 2.5 / cache_write_12h 5 / output 10，折扣系数 0.8，就是上表的数字。Poixe 文档另外注明：充值金额会锁定充值时的折扣，下次充值时平台保留调整折扣的权利。

## 一个任务到底花多少钱

光看单价没感觉，套进真实 token 才算得清。三个典型编码 Agent 请求，按官方 Standard 价和 Poixe 8 折算：

| 场景 | token 用量 | 官方价 | Poixe |
|---|---|---:|---:|
| 一次带缓存的编码回合 | 输入 100K（其中 80K 命中缓存）+ 输出 3K | $0.078 | $0.0624 |
| 读整个仓库、跨过 272K | 输入 300K + 输出 5K | $1.275 | $1.02 |
| 长 Agent 任务 | 输入 1M + 输出 10K | $4.15 | $3.32 |

最后一行和目前唯一的公开实测很接近：Modal 的 Agent 榜单（Modal-Bench）里，**GPT-6.2 Sol 得分 83.6 ± 6.6，单任务成本 $4.28**，用时 15 分钟，跑法是 Codex harness、medium 思考强度。所以有人问「GPT-6.2 Sol 一个任务多少钱」，答案就是 $4.28：比 GPT-6 Astra（$9.64，得分 74.7）便宜 2.25 倍，也比自己的上一代 GPT-6.1 Sol（$4.93，得分 77.4）便宜还得分更高。有意思的是 GPT-6.3 Astra 单价是它 2.5 倍，却因为 low 档 8 分钟跑完，单任务只花了 $3.75——单价排名和单任务成本排名不是一回事。

## 怎么调

模型 ID 就是 `gpt-6.2-sol`，没有别名也没有日期后缀。OpenAI 侧支持 `v1/chat/completions`、`v1/responses` 和 Batch，不支持 fine-tuning。在 Poixe 上 base URL 用 `https://api.poixe.com/v1`：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-6.2-sol",
    "messages": [{"role": "user", "content": "把这段更新日志压缩成 3 条要点：..."}],
    "max_tokens": 500
  }'
```

硬限制：上下文 1,050,000，最大输入 922,000，最大输出 128,000，知识截止 2026 年 6 月 1 日，文字 + 图片输入，支持思考 token。走 Responses API 时支持网页搜索、文件搜索、代码解释器、电脑操作、MCP、工具搜索等托管工具。

## 四个容易踩的坑

**1. 272K 那道坎是整单回算。** OpenAI 定价页原话是「超过 272,000 输入 token 后，整单所有输入与输出 token 都按 Long 价计费」。上面 300K 输入 + 5K 输出那一单，按短价算是 $0.65，实际 $1.275——前面那 272K 也跟着翻倍，不是只算超出的部分。

**2. `reasoning effort: none` 会直接报错。** 模型页写明 API 拒绝把思考强度设为 none 的请求。从别的模型抄来「关思考」的脚本，到这里就会 hard error。

**3. 模型 ID 是个坑。** Poixe 列表里 `gpt-6-sol`、`gpt-6.1-sol`、`gpt-6.2-sol`、`gpt-5.6-sol` 并排摆着，输入输出都是 $2/$10，但缓存价不同（旧的 `gpt-6-sol` 是 $0.20，6.1 和 6.2 是 $0.10）。配置里随手写个「最便宜的 GPT-6 Sol」，跑的可能就是上个季度的模型。

**4. Fast 和 Ultrafast 是倍数，不是默认档。** Fast 全项 2 倍，Ultrafast 现在 3 倍、2027 年 2 月 28 日后变 6 倍。放到 1M token 的长任务上，就是 $4 和 $15 的差别。

## 一句话 FAQ

- **GPT-6.2 Sol 免费吗？** 不免费。OpenAI API 没有它的免费档，它也不在 Poixe 的免费模型里，按 $2/$10（或 $1.60/$8.00）计费。
- **和 GPT-5.6 Sol 同价吗？** 不同。GPT-5.6 Sol 是 $5/$30，GPT-6.2 Sol 是 $2/$10，输入便宜 2.5 倍、输出便宜 3 倍。
- **GPT-5.6 Sol 下线后 API 会停吗？** ChatGPT/Codex 侧是 2026 年 12 月 23 日切换受影响会话；API 不会自动停，`gpt-5.6-sol` 现在仍在 Poixe 列表里。
- **能在 Claude Code 或 Codex CLI 里用吗？** 只要工具支持自定义 base URL 就可以，把 `https://api.poixe.com/v1` 和模型 ID 填进去即可。

## 参考来源

- [OpenAI API 文档 — GPT-6.2 Sol 模型页](https://developers.openai.com/api/docs/models/gpt-6.2-sol)（价格、上下文限制、端点、速率限制；2026-12-23 读取）
- [OpenAI API 文档 — Pricing](https://developers.openai.com/api/docs/pricing)（Standard / Fast / Ultrafast / Batch 价表、272K 长上下文说明、后台折扣）
- [Modal-Bench 榜单](https://modal.com/benchmark)（GPT-6.2 Sol：得分 83.6 ± 6.6，成本 $4.28，15 分钟，2026-12-23 读取）
- [Poixe AI 价格页](https://poixe.com/pricing) 与 [Poixe 文档 — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)（平台折扣、计费顺序）
- [Poixe API 模型列表](https://api.poixe.com/v1/models) 与 `backend.poixe.com/api/tool/price_v2`（2026-12-23 快照）
- [OpenAI 模型发布说明](https://learn.chatgpt.com/docs/changelog)（GPT-5.6 Sol 在 ChatGPT/Codex 的下线，2026-12-23 生效）

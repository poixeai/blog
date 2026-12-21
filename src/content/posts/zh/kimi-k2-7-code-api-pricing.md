---
title: "Kimi K2.7 Code API 多少钱？Poixe 8 折后约 $0.77/$3.18，K2 全系 12 月底下线（2026 年 12 月）"
pubDatetime: 2026-12-21T19:20:00Z
modDatetime: 2026-12-21T19:20:00Z
description: "Kimi K2.7 Code 官方标价 $0.95/$4.00 每百万 Token（缓存命中 $0.19，256K 上下文），Poixe AI 按 8 折约 $0.77/$3.18。Moonshot 定价页写明 K2 系列已对新用户关闭、2026 年 12 月底全部下线。附价格表、模型 ID、curl 示例、三个会把请求打挂的参数坑，以及迁移到 K3.1 Pro 要注意的事。"
tags: [kimi, kimi-k2-7-code, api-pricing, moonshot, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/kimi-k2-7-code-api-pricing-cover.png"
---

![Kimi API 平台 Model Inference Pricing 页面：K2 与 K3 价格表及 K2 下线通知](../../../assets/images/blog/kimi-k2-7-code-api-pricing-cover.png)

*Moonshot 官方 Model Inference Pricing 页面（platform.kimi.ai/docs/pricing/chat），2026-12-22 截图：K2 表格里 `kimi-k2.7-code` 标价 $0.95/$4.00，上方蓝框写着 K2 全系即将下线。*

如果你正在搜「Kimi K2.7 Code API 多少钱」，先注意一件事：这是一个有保质期的模型。Moonshot 定价页原话是：**2026 年 10 月 31 日起 K2 系列不再向新注册用户开放**，并且**计划在 2026 年 12 月底退役全部 K2 系列模型**。也就是说，这款 6 月开源出来的便宜编程模型，剩下的售卖时间是按天算的。

下面把 **2026 年 12 月 22 日**核实到的官方价、Poixe 8 折后的实价、模型 ID、调用方式和迁移坑一次讲完。

## Kimi K2.7 Code 官方价 vs Poixe 8 折

Moonshot 官方对 `kimi-k2.7-code` 的标价是 **每百万输入 $0.95、每百万输出 $4.00、缓存命中输入 $0.19**，上下文 **262,144 Token（256K）**。高速版每个数字翻倍；上一代 `kimi-k2.6` 基础价相同，缓存略便宜。

Poixe AI 的 `GET https://api.poixe.com/v1/models`（2026-12-22 实测 186 个模型）里有 K2.7 Code 两个 ID，计费按官方价乘平台折扣：价格表的档位是 `2000: 0.8`，基础价统一乘 0.8，缓存价同样打折。

| 模型 | 官方标价（输入 / 输出，每百万 Token） | 官方缓存命中 | Poixe 折前价 | Poixe 8 折后 | 上下文 |
|---|---|---|---|---|---|
| `kimi-k2.7-code` | $0.95 / $4.00 | $0.19 | $0.96 / $3.97 | **$0.77 / $3.18**，缓存 $0.15 | 256K |
| `kimi-k2.7-code-highspeed` | $1.90 / $8.00 | $0.38 | $1.91 / $7.94 | **$1.53 / $6.35**，缓存 $0.30 | 256K |
| `kimi-k2.6` | $0.95 / $4.00 | $0.16 | $0.96 / $3.97 | $0.77 / $3.18，缓存 $0.15 | 256K |
| `kimi-k3`（上一代旗舰） | $3.00 / $15.00 | $0.30 | $2.94 / $14.71 | $2.35 / $11.77，缓存 $0.23 | 1M |

对比 Moonshot 现在主推的接替者 `kimi-k3.1-pro`（2026 年 12 月发布，3T 级、1M 上下文）：官方 **$2.00 / $10.00**，缓存命中 $0.20，另收缓存写入费（5 分钟 $2.00、1 小时 $4.00）。也就是说 K3.1 Pro 的输入价是 K2.7 Code 的 **2.1 倍**、输出价 **2.5 倍**。截至 2026-12-22，Poixe 的模型列表里**还没有 `kimi-k3.1-pro`**，只有 `kimi-k3`、`kimi-k2.7-code`、`kimi-k2.7-code-highspeed`、`kimi-k2.6`、`kimi-k2.5`。

## K2.7 Code 是什么

Kimi K2.7 Code 是 Moonshot 在 2026 年 6 月发布并开源的编程向 Agent 模型，基于 K2.6 构建。Hugging Face 模型卡写得很清楚：相比 K2.6，它在长程编程任务上提升了端到端完成率，**思考 Token 用量减少约 30%**。Moonshot 发布帖给出的成绩是 Kimi Code Bench v2 +21.8%、Program Bench +11.0%、MLS Bench Lite +31.5%，并预告了 6 倍速模式——就是现在在售的 `kimi-k2.7-code-highspeed`。

Hugging Face 仓库 `moonshotai/Kimi-K2.7-Code` 的 Safetensors 面板显示 **1T 参数**（BF16/F32 权重），许可为修改版 MIT。定价页写它上下文 262,144 Token，**不支持 Batch 折扣**；打 6 折的 Batch 推理只适用于 `kimi-k3.1-pro` 和 `kimi-k3`。

![moonshotai/Kimi-K2.7-Code 的 Hugging Face 模型页，显示 1T 参数、修改版 MIT 许可与模型介绍](../../../assets/images/blog/kimi-k2-7-code-api-pricing-2.png)

*Hugging Face 官方仓库 `moonshotai/Kimi-K2.7-Code`，2026-12-22 截图：修改版 MIT 许可、1T 参数，模型介绍写着「思考 Token 用量比 Kimi K2.6 减少约 30%」。*

## 三个会把请求打挂的参数坑

Moonshot 的参数参考页对 K2.7 Code 的限制比一般 OpenAI 兼容客户端以为的严，填错会直接报错或被悄悄覆盖：

- **思考常开，但不支持 `reasoning_effort`。** 文档写 K2.7 Code「Thinking 和 Preserved Thinking 始终开启」，而 K3 系列才支持 `reasoning_effort`（`low` / `high` / `max`）。给 K2.7 Code 传 `reasoning_effort` 没有意义，别传。
- **采样参数是锁死的。** `temperature` 固定 1.0，`top_p` 固定 0.95，`n` 固定 1，两个 penalty 固定 0。为低温确定性调过的 prompt 行为会不一样。
- **`tool_choice: "required"` 会报错。** K2.7 Code 和 K2.6 都只接受 `auto` / `none`。

另外 Moonshot 对非流式请求强制 **900 秒超时**，而且超时请求照常计费；建议永远用 `stream: true`。注意 Poixe 网关自己的超时是 120 秒（见 [Poixe Base URL 与超时说明](https://poixeai.github.io/blog/posts/zh/poixe-base-url-guide/)），两者是不同层的限制。

## 在 Poixe 上怎么调用

OpenAI 兼容入口（`https://api.poixe.com/v1/chat/completions`）：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "kimi-k2.7-code",
    "messages": [{"role": "user", "content": "把这个 Go HTTP handler 改成支持 context 取消。"}],
    "stream": true
  }'
```

Claude Code 这类走 Anthropic Messages 协议的客户端，Base URL **不带 `/v1`**：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model kimi-k2.7-code
```

Codex CLI、OpenCode 用 Responses / OpenAI 兼容入口 `https://api.poixe.com/v1` 即可。Poixe 充值 **$5 起**，186 个模型统一 8 折，免费页口径约 **106 个免费模型**（每天会变，以页面为准）。

## 跨年之前要做的决定

现在还在用 K2.7 Code 的理由很简单：Poixe 上 **$0.77 / $3.18 每百万**，大约是 `kimi-k3.1-pro` 标价的三分之一，在编程类模型里仍然非常便宜。但 Moonshot 定价页顶部那行通知同样简单：**K2 全系 2026 年 12 月底退役**，新账号已经买不到。

两个实际建议：

1. **现在就开始迁移。** 在下线前把 Agent 配置从 `kimi-k2.7-code` 换成 `kimi-k3.1-pro`（或先用还在的 `kimi-k3`），并重测 prompt：K3.1 Pro 支持 `reasoning_effort`、上下文 1M、缓存写入按 TTL 单独计费，成本结构不一样。
2. **看 Poixe 的列表，别只看 Moonshot 的公告。** 12 月 18 日 Moonshot 已在自家 App 和 Kimi Code Plan 下线 K3，但 Poixe `/v1/models` 里 `kimi-k3` 还在——中转列表跟随的是上游渠道，不是厂商的消费者产品；反过来 K3.1 Pro 今天又还没上。写死模型名之前先查 `/v1/models`。

如果你的任务确实依赖 K2.7 Code 的现有行为，这个月继续经 Poixe 跑是成本最低的做法；如果是新项目，请按 K3.1 Pro 的官方价做预算，把 K2.7 Code 当成 12 月限定折扣。

## 参考来源

- Moonshot / Kimi API 平台 — Model Inference Pricing（K2 退役通知与价格，2026-12-22 获取）：https://platform.kimi.ai/docs/pricing/chat
- Kimi API 平台 — Model Parameter Reference（K3 / K2.7 Code / K2.6 参数对比）：https://platform.kimi.ai/docs/api/models-overview
- Kimi API 平台 — Model List：https://platform.kimi.ai/docs/models
- Hugging Face — `moonshotai/Kimi-K2.7-Code` 模型卡：https://huggingface.co/moonshotai/Kimi-K2.7-Code
- Kimi.ai 官方 X 发布帖（K2.7 Code 与基准成绩）：https://x.com/Kimi_Moonshot/status/2065377579130142937
- Poixe AI — 模型列表（`GET https://api.poixe.com/v1/models`，186 个 ID）与价格表，2026-12-22 核查：https://poixe.com/pricing
- Poixe AI 文档 — 协议与入口：https://docs.poixe.com/

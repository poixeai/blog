---
title: "Claude Fable 5.2 API 价格：每百万 $8/$40，缓存命中只收 2.5%，Poixe 8 折后 $6.40/$32（2026 年 12 月）"
pubDatetime: 2026-12-22T08:26:00Z
modDatetime: 2026-12-22T08:26:00Z
description: "Claude Fable 5.2 是 Anthropic 最贵的标准模型：输入每百万 Token $8、输出 $40，1M 上下文 / 128K 输出，缓存命中按输入价的 2.5% 计费（$0.20），不是 Opus 5.6 的 5%。fast mode $16/$80、Batch $4/$20；Poixe AI 列在架、官方价 8 折后 $6.40/$32。附五款 Claude 价格对比表、什么活值得付 2 倍价钱、四个破坏性变更和 30 天数据保留要求。"
tags: [claude, claude-fable-5-2, api-pricing, anthropic, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-fable-5-2-api-pricing-cover.jpg"
---

![Anthropic 的 Claude Fable 5.2 与 Mythos 5.2 发布卡片](../../../assets/images/blog/claude-fable-5-2-api-pricing-cover.jpg)

*Anthropic 的 Claude Fable 5.2 / Mythos 5.2 发布卡片，2026 年 11 月 9 日上线。*

搜 **Claude Fable 5.2 API 价格**的话，短答案：**输入每百万 Token $8，输出每百万 Token $40**，1M 上下文、128K 最大输出，模型 ID `claude-fable-5-2`。它是 Claude Opus 5.6 的整两倍，比 Claude Fable 5.1（$10/$50）便宜 20%；缓存命中按输入价的 **2.5%** 计费，即 $0.20/百万 Token，而 Opus 5.6、Sonnet 5.6 都是 5%。

Anthropic 官方文档写得很直白：「大多数工作负载先用最新的 Claude Opus 模型，只有当你在 Opus 上把 effort 调高、评测还是不达标时，再换 Claude Fable 5.2。」这篇文章就是给通过这道测试的工作负载算账的。

## Claude Fable 5.2 官方价目表（2026-12-22 核对）

数字全部来自 Claude Fable 5.2 模型页与 Anthropic 定价文档。

| 计费项 | 每百万 Token |
|---|---|
| 输入 | **$8.00** |
| 输出 | **$40.00** |
| 5 分钟缓存写入 | $10.00 |
| 1 小时缓存写入 | $16.00 |
| 缓存读取 | **$0.20**（输入价的 2.5%） |
| Batch API（5 折） | $4.00 / $20.00 |
| fast mode | $16.00 / $80.00 |

**2026 年 11 月 9 日**发布，最早 **2027 年 11 月 9 日**退役；知识截止 2026 年 6 月，自适应思考常开，默认 effort 为 `high`（五档：`low`、`medium`、`high`、`xhigh`、`max`）。

## 在 Claude 产品线里的位置

![Claude Platform Docs 模型页：Claude Fable 5.2 与 Opus 5.6、Sonnet 5.6、Haiku 5.5 的对比表](../../../assets/images/blog/claude-fable-5-2-api-pricing-2.png)

*Claude Platform Docs 模型页截图（2026-12-22）：$8/$40 的 Fable 5.2 对比 Opus 5.6、Sonnet 5.6、Haiku 5.5。*

| 模型 | 模型 ID | 官方价（入 / 出） | 缓存读 | 默认 effort | Poixe 8 折 |
|---|---|---|---|---|---|
| Claude Fable 5.2 | `claude-fable-5-2` | $8 / $40 | $0.20 | `high` | **$6.40 / $32.00** |
| Claude Fable 5.1 | `claude-fable-5-1` | $10 / $50 | $0.25 | — | $8.00 / $40.00 |
| Claude Opus 5.6 | `claude-opus-5-6` | $4 / $20 | $0.20 | `medium` | $3.20 / $16.00 |
| Claude Sonnet 5.6 | `claude-sonnet-5-6` | $2 / $10 | $0.10 | `medium` | $1.60 / $8.00 |
| Claude Haiku 5.5 | `claude-haiku-5-5` | 起 $0.10 / $0.50 | $0.01 | `medium` | $0.08 / $0.40 |

也就是 Fable 5.2 的输入、输出都正好是 **Opus 5.6 的 2 倍**、Sonnet 5.6 的 4 倍。Claude Mythos 5.2 规格与价格完全一样，但 Anthropic 只卖给通过 Cyber Verification Program 一类项目审核的机构。

## Poixe AI 上卖多少钱（2026-12-22 实测数据）

Poixe 按各厂商官方美元价 × **0.8** 计费（`level_config` 的 `2000: 0.8`），**$5 起充**，支持 OpenAI Chat Completions、OpenAI Responses、Anthropic Messages 和 Gemini Content 四种协议。

- 2026-12-22 16:00（CST）`GET https://api.poixe.com/v1/models` 返回 **188 个模型 ID**，其中包含 `claude-fable-5`、`claude-fable-5-1`、`claude-fable-5-2`。
- `price_v2` 里 `claude/default/claude-fable-5-2` 一行是输入 8、缓存 0.2、输出 40，折后 **$6.40 / $32.00**，缓存命中 **$0.16**/百万 Token。
- 同一次核对发现 `claude-opus-5-6` 与 `claude-sonnet-5-6` 也已上架，折后 **$3.20/$16.00** 和 **$1.60/$8.00**；Mythos 5.2 仍然没有（Anthropic 走审核）。
- 中转不暴露 Batch 与 fast mode 档位，价格页只有输入、缓存、输出三项。

算几笔账（官方价 → Poixe）：20 万输入 + 2 万输出一次调用是 **$2.40 → $1.92**；满 1M 输入 + 1M 输出的任务 **$48 → $38.40**；读 10 万缓存 Token **$0.02 → $0.016**。

## 什么时候值得付 2 倍价钱

- **榜单**：独立榜单 BenchLeader（数据截至 2026-12-21）把 Claude Fable 5.2 排在全站 **第 1 / 380 个模型，指数 86.3**，领先 GPT-6.3 Astra（82.9）和 Gemini 4 Neon（82.3），Claude Opus 5.5 是 78.6。最强一栏是 agents & tools（100），最弱是长上下文（66）；测速约 110 Token/s，`xhigh` 下首次出字要 72 秒。
- **按任务算，不是按 Token**：3:1 的输入输出混合价是每百万 $16，Poixe 折后 **$12.80**。如果 Fable 5.2 一遍做完的长 Agent 任务，Opus 5.6 要重试两次，那 2 倍的单价反而更便宜。
- **长程 Agent 任务**——几小时的会话、多步调研一路做到成品文档——是 Anthropic 自己点名的场景。

## 从 Fable 5.1 迁过来的四个坑

1. **改历史轮次直接 400。** Fable 5.2 对 `system`、`tools` 和每一条历史消息做前缀校验，不通过就报 *The block is bound to a different conversation*。有 beta 兜底（`thinking-binding-controls-2026-08-01` 头 + `drop_block`），但会推高输出 Token。
2. **多数模型读不懂 Fable 5.2 的思考块。** 切回 Fable 5.1 会静默丢掉这些推理；其余模型里只有 Claude Opus 5.6 能接住。
3. **`computer_20251124` 返回 400**（除 Amazon Bedrock 外全平台），要改用 `computer_toolset_20260801`。
4. **advisor 工具只能用 Fable 5.2 / Mythos 5.2 当顾问**，挂 Fable 5.1 或 Mythos 5.1 会 400。

另外还有两条对所有请求生效的规矩：`thinking: {"type": "disabled"}` 和 `budget_tokens` 都报 400（自适应思考常开）；强制 `tool_choice` 的 `any` / `tool` 报 400；官方建议干脆别传 `temperature`、`top_p`、`top_k`。Fable 5.2 还**强制 30 天数据保留**，除非 Anthropic 明确授权，legacy ZDR 组织用不了——和 Opus 5.6 是同一道门槛。

## 在 Poixe 上调 claude-fable-5-2

OpenAI 兼容：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-fable-5-2","messages":[{"role":"user","content":"重构这个模块并解释改动。"}]}'
```

Anthropic Messages / Claude Code（base URL **不带** `/v1`）：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-fable-5-2
```

如果评测只有在 `xhigh` 或 `max` 才过线，先把 effort 这一档的钱算进去：Fable 5.2 贵在输出，$40/百万在 Poixe 折后是 $32。

## 参考来源

- [Anthropic：Introducing Claude Fable 5.2 and Claude Mythos 5.2](https://www.anthropic.com/claude-fable-and-mythos-5-2)
- [Claude Fable 5.2 模型页（规格、价格、模型 ID、可用平台）](https://platform.claude.com/docs/en/models/fable-5-2/overview)
- [What's new in Claude Fable 5.2（破坏性变更、价格、数据保留）](https://platform.claude.com/docs/en/models/fable-5-2/whats-new-fable-5-2)
- [Claude Platform 定价文档](https://platform.claude.com/docs/en/about-claude/pricing)
- [BenchLeader 指数，数据截至 2026-12-21](https://www.benchleader.com/models/claude-fable-5-2)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)、`https://backend.poixe.com/api/tool/price_v2` 与 [Poixe 价格页](https://poixe.com/pricing)（2026-12-22 核对）
- 本站：[Claude Opus 5.6 API 价格](https://poixeai.github.io/blog/posts/zh/claude-opus-5-6-api-pricing/)、[Claude Mythos API 价格](https://poixeai.github.io/blog/posts/zh/claude-mythos-api-pricing/)

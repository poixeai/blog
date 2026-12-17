---
title: "Claude Code 和 Codex CLI 哪个便宜：同一个中转 Key 下的真实费用对比（2026）"
pubDatetime: 2026-12-17T05:40:00Z
modDatetime: 2026-12-17T05:40:00Z
description: "两套编程 Agent 共用一个 Poixe AI Key、一套 8.0 折价目表：同档位 token 单价完全一样，真正的差别在 CLI2API 免费额度（200 vs 1000 次/天）和谁更费 token。"
tags: [claude-code, codex, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-vs-codex-cli-cost-cover.png"
---

![Anthropic Claude 官方价格页中的 Sonnet 5.5 与 Haiku 5.5 价格行](../../../assets/images/blog/claude-code-vs-codex-cli-cost-cover.png)

*Anthropic 官方价格页（2026-12-17 核对）：Claude Sonnet 5.5 为 $2 / $10 每百万 token，Claude Haiku 5.5 在 10 万 token 以内的提示下为 $0.10 / $0.50。来源：platform.claude.com。*

「Claude Code 和 Codex CLI 哪个更省钱」，大部分回答靠感觉。但只要两个 Agent 都跑在同一个网关 Key 上——同一笔 Poixe AI 预付余额——就能放在一张账单里算。下面是 2026 年 12 月 17 日按两家官方价格页与 Poixe AI 计费规则算出来的结果。

## 单价这一项：打平

Poixe AI 对所有模型按 **官方美元价 × 0.8**（8.0 折）扣费。Anthropic 和 OpenAI 的对应档位标价本来就是同一组数字，所以折后还是同一组：

| 档位 | Claude Code 模型 | Poixe 输入 / 输出（每百万） | Codex CLI 模型 | Poixe 输入 / 输出（每百万） |
|---|---|---|---|---|
| 旗舰 | `claude-fable-5-2` | $6.40 / $32.00 | `gpt-6.3-astra` | $6.40 / $32.00 |
| 中档 | `claude-sonnet-5-5` | $1.60 / $8.00 | `gpt-6.2-sol` | $1.60 / $8.00 |
| 便宜档 | `claude-haiku-5-5`（提示 ≤10 万 token） | $0.08 / $0.40 | `gpt-6-luna` | $0.08 / $0.40 |

缓存命中率这一项在中档也打平：Claude Sonnet 5.5 的缓存命中是 $0.10/百万，gpt-6.2-sol 的缓存输入也是 $0.10/百万，折后同为 $0.08。剩下的差异出现在个别模型行，而不是哪一家：

- `gpt-6.1-terra` 卡在档位之间：官方 $1.00 / $5.00，折后 $0.80 / $4.00。
- `gpt-6-sol` 和 gpt-6.2-sol 同为 $2.00 / $10.00，但缓存输入是 $0.20 而不是 $0.10。
- Codex CLI 有一批自己的模型 ID：新建 `config.toml` 默认写的是 `gpt-5.2-codex`，旁边还有 `gpt-5.1-codex`、`gpt-5.1-codex-mini`、`gpt-5.1-codex-max`。这几行的价格要单独看价格页，不能直接套用上面的中档价。

![OpenAI API 价格页中的 gpt-6.3-astra、gpt-6.2-sol、gpt-6.1-terra、gpt-6-luna 价格行](../../../assets/images/blog/claude-code-vs-codex-cli-cost-2.png)

*OpenAI API 价格页（2026-12-17 核对）：gpt-6.3-astra $8.00 / $40.00，gpt-6.2-sol $2.00 / $10.00，gpt-6.1-terra $1.00 / $5.00，gpt-6-luna $0.10 / $0.50。来源：developers.openai.com。*

## 免费额度这一项：差 5 倍

充值之前，两个 Agent 各有一份 CLI2API 每日免费资源，大小并不一样：

| 免费 CLI 资源 | 每分钟请求 | 每天请求 | Token 限制 |
|---|---|---|---|
| Claude Code（Anthropic Messages） | 10 | 200 | 100k tpm / 2M tpd |
| Codex CLI（OpenAI Responses） | 20 | 1,000 | 200k tpm / 10M tpd |

Codex 那边的每日请求数和 token 上限都是 Claude Code 的 5 倍。按 12 月 16 日免费页的快照，Claude Code 桶只提供 `claude-sonnet-4-6` 和 `claude-haiku-4-5-20251001`，Codex 桶提供 `gpt-5.4` 和 `gpt-5.4-mini`。一天十来个任务是 200 次请求够用的水平；1,000 次这个天花板只有在写脚本批量重构时才明显。

## 一个任务到底花多少钱

取一个中等规模的编码任务：**输入 20 万 token，缓存命中率 80%，输出 1 万 token**，也就是新输入 5 万、命中缓存 15 万、输出 1 万。放在任意一个中档模型上：

| 项目 | 算式 | 费用 |
|---|---|---|
| 新输入 | 0.05M × $1.60 | $0.080 |
| 缓存输入 | 0.15M × $0.08 | $0.012 |
| 输出 | 0.01M × $8.00 | $0.080 |
| **单任务合计** | | **$0.172** |

同样一个任务按官方原价是 $0.215。按每月 300 个任务放大（新输入 15M、缓存输入 45M、输出 3M）：

| 配置 | 月账单 | 说明 |
|---|---|---|
| `claude-sonnet-5-5` | $51.60 | 中档，80% 缓存命中 |
| `gpt-6.2-sol` | $51.60 | 算式完全相同 |
| `claude-haiku-5-5` | $2.76 | 同样 token，降到便宜档 |
| `gpt-6-luna` | $2.76 | 算式完全相同 |
| `claude-sonnet-5-5`，不开缓存 | $120.00 | 客户端每轮重发全部上下文 |
| `claude-fable-5-2` / `gpt-6.3-astra` | $199.20 | 旗舰档 |

表里能看出两件事：**档位**在便宜档和旗舰档之间能把账单拉开约 18 倍；同等档位下**换 Agent** 对账单的影响是 0。所以「哪个 Agent 更便宜」的诚实答案是：都不便宜也不都贵，先选能干完活的档位，再看行为差异。

## 账单真正分叉的地方

- **缓存命中率。** 编程 Agent 每一轮都会重发系统提示和仓库上下文。命中率 80% 时上面的工作量是每月 $51.60，完全不开缓存是 $120。中转站能不能把重复请求路由到同一个上游（缓存亲和），比模型挂着谁家的 logo 更影响账单，机制见[提示词缓存与亲和路由](https://poixeai.github.io/blog/posts/zh/prompt-caching-affinity-routing-explained/)。
- **推理强度。** Codex 的 `model_reasoning_effort = "high"` 用输出 token 换深度，这些 token 按输出价计费（中档 $8.00/百万）。日常小改动用 medium 通常更划算。
- **默认模型。** Codex CLI 默认是 `gpt-5.2-codex`，不是 `gpt-6.2-sol`。如果你从不 `/model` 切换，账单落在 codex 那一行，不落在上面的中档行。

## 同一个 Key 跑两个 Agent

Claude Code 用裸域名（不带 `/v1`）：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

Codex CLI 在 `~/.codex/config.toml` 里要带 `/v1`，并且走 Responses 协议：

```toml
model_provider = "codex"
model = "gpt-6.2-sol"
model_reasoning_effort = "medium"

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

两者共用同一笔预付余额，按 8.0 折计费，$5 起充。2026 年 12 月 17 日模型列表返回 186 个模型，其中约 106 个带每日免费额度。

## 一句话总结

- Poixe AI 8.0 折之后，中档的 Claude Code（`claude-sonnet-5-5`）和 Codex CLI（`gpt-6.2-sol`）单价一样：**输入 $1.60 / 输出 $8.00 每百万 token**，缓存命中都是 $0.08。
- 便宜档也打平：`claude-haiku-5-5` 和 `gpt-6-luna` 都是 $0.08 / $0.40。
- 免费额度不平：**Claude Code 每天 200 次，Codex CLI 每天 1,000 次**，token 上限 2M 对 10M。
- 一个 20 万输入 / 1 万输出、80% 缓存命中的任务约 **$0.17**；每月 300 个任务，任一档中档模型都是 **$51.60**。

## 参考来源

- Anthropic 官方价格页（2026-12-17 核对）：https://platform.claude.com/docs/en/about-claude/pricing
- OpenAI API 价格页（2026-12-17 核对）：https://developers.openai.com/api/docs/pricing
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe AI 免费模型与 CLI2API 配额（2026-12-16 快照）：https://poixe.com/products/free
- Poixe AI 计费规则（官方价 × 平台折扣）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI 模型列表（`/v1/models`，186 个）：https://api.poixe.com/v1/models

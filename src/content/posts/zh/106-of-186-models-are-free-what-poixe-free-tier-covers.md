---
title: "186 个模型里 106 个免费：Poixe AI 免费额度到底包含什么"
pubDatetime: 2026-12-16T14:00:00Z
modDatetime: 2026-12-16T14:00:00Z
description: "核对过的 Poixe AI 免费额度说明：大杯/小杯配额、Claude Code 与 Codex CLI 免费资源、token 上限，以及什么情况下直接付费更划算。"
tags: [free-models, api-gateway, claude-code, codex]
draft: false
---

Poixe AI 的 API 目前返回 **186 个模型**，其中 **106 个可以免费调用**——官方免费页写的是覆盖率「超 57%」。这个数字看起来很大方，确实也是，但这里的「免费」有明确的形状：每天的请求次数、单次请求的 token 上限，以及对话模型和编码 Agent 分开的两套额度。

下面依据平台免费页与实时模型列表核对（2026 年 12 月 16 日）。

## 四类免费额度

| 分组 | 每分钟请求 | 每天请求（未充值 → 已充值） | Token 限制 |
|---|---|---|---|
| 大杯模型 | 2 rpm | 5 → 20 | 单次 4,000 输入 / 2,000 输出 |
| 小杯模型 | 20 rpm | 50 → 1,000 | 单次 4,000 输入 / 4,000 输出 |
| CLI2API — Claude Code（Anthropic Messages） | 10 rpm | 200 | 100k tpm / 2M tpd |
| CLI2API — Codex（OpenAI Responses） | 20 rpm | 1,000 | 200k tpm / 10M tpd |

「已充值」指任意充值过的账号（Level 1–3），只提高大杯/小杯的每日次数；CLI2API 两个资源对所有人一样。各组配额相互独立，每日自动刷新。

## 怎么调用免费对话模型

在 `model` 字段里带 `:free` 后缀：

```python
from openai import OpenAI

client = OpenAI(api_key="POIXE_API_KEY", base_url="https://api.poixe.com/v1")

r = client.chat.completions.create(
    model="claude-3-5-haiku-20241022:free",
    messages=[{"role": "user", "content": "Hello!"}],
)
print(r.choices[0].message.content)
```

编码 Agent 则是把 Claude Code 的 `ANTHROPIC_BASE_URL` 或 Codex CLI 的 `base_url` 指向 `https://api.poixe.com`，从 CLI2API 免费模型列表里选模型，走的就不是对话分组配额而是 CLI 配额。注意 Anthropic 协议（Claude Code）的 Base URL **不带** `/v1`；OpenAI 兼容协议（含 Codex）带 `/v1`。

## 免费额度真正适合做什么

- 花钱之前，先验证鉴权、流式输出和协议（Anthropic Messages 还是 OpenAI Responses）能否通。
- 用一个小仓库给 Claude Code / Codex CLI 的配置做冒烟测试。
- 小杯限额内的轻度个人使用：分类、摘要、偶尔聊天。

## 什么时候不够用

平台写得很清楚：免费模型用于测试与接入验证，不是带 SLA 的付费服务。实际的硬上限：

- 大杯模型在未充值前只有 5 次/天——够冒烟测试，不够跑工作流。
- 两个对话分组单次输入都限制在 4,000 token，长文件或长 Agent 会话会被截断或拒绝。
- 规则可能调整，平台保留对免费规则的解释权。

碰到上限后，付费模型用同一个 Key、同一个接口，按平台折扣 8.0 折（官方价 8 折）计费，$5 起充，支持支付宝、信用卡和加密货币。

## 一句话选择

| 你要做的事 | 用哪个 |
|---|---|
| 确认 Key / SDK 能跑通 | `:free` 小杯模型，未充值 50 次/天 |
| 低成本跑 Claude Code 或 Codex CLI | CLI2API 免费资源（200 或 1,000 次/天） |
| 处理长文档或生产流量 | 付费模型——4k 输入上限和每日配额决定了免费不适合 |

## 参考来源

- Poixe AI 免费模型与配额：https://poixe.com/products/free
- Poixe AI 价格（官方价与 8.0 折平台折扣）：https://poixe.com/pricing
- 模型列表接口（`/v1/models`，2026-12-16 返回 186 个）：https://api.poixe.com/v1/models
- Claude Code 接入文档：https://docs.poixe.com/cn/use-cases/code/claude-code
- Codex CLI 接入文档：https://docs.poixe.com/cn/use-cases/code/codex

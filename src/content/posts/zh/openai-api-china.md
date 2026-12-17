---
title: "OpenAI API 国内怎么用：官方支持地区、充值方式与中转接入（2026）"
pubDatetime: 2026-12-17T10:10:00Z
modDatetime: 2026-12-17T10:10:00Z
description: "OpenAI 官方的支持国家和地区页没有中国大陆，并写明从名单外访问可能导致账号被封或停用。本文整理国内开发者的实际做法：中转 base URL、支付宝和微信充值、8.0 折价格对比，以及一段可复制的接入配置。"
tags: [openai-api, api-gateway, china, 中转]
draft: false
ogImage: "../../../assets/images/blog/openai-api-china-cover.png"
---

![OpenAI 官方文档「Supported countries and territories」页面，2026-12-17 截取](../../../assets/images/blog/openai-api-china-cover.png)

*OpenAI 官方 API 文档，2026-12-17 截取。页面上写着：「在上述国家和地区之外访问或提供对我们服务的访问，可能导致你的账号被封禁或停用。」*

搜「OpenAI API 国内」，大部分结果直接甩一段代理配置。其实先该看的是政策页，因为它解释了为什么大家给的方案长得一模一样。

## OpenAI 官方页面到底写了什么

OpenAI 的 API 文档里有一页叫 **Supported countries and territories**，副标题是「目前支持访问我们 API 服务的国家和地区」。紧挨着就是那句警告：从名单外的地区访问、或让别人访问，账号可能被封禁或停用。

**2026-12-17** 核对时，名单里有新加坡、中国台湾、日本、韩国、印度、巴西，没有中国大陆，也没有香港。

所以国内开发者实际上就两条路：一个有支持地区身份背书的官方账号，或者一个 OpenAI 兼容、按美元计费的中转。如果账号的账单信息不在名单里，官方页面自己就写明了可能被封或停用——「挂个梯子就行」不是答案。

## 中转这条路具体长什么样

OpenAI 兼容的中转暴露的是同一套 `/v1/chat/completions` 和 `/v1/responses`，按 token 计费。Poixe AI 就是其中一家：同一个 OpenAI SDK，换个 `base_url`，模型名不带厂商前缀。

### Base URL 与 120 秒超时

| 用途 | Base URL |
|---|---|
| Chat Completions、Responses（OpenAI SDK、Codex CLI） | `https://api.poixe.com/v1` |
| Anthropic Messages（Claude Code） | `https://api.poixe.com`，不带 `/v1` |
| 主域名被国内运营商阻断时用的备用域名 | `https://de-fsn-std.api-px.com`、`https://nl-ams-cn.api-px.com` |
| 备用节点，没有 120 秒限制（约 600 秒） | `https://api-eu-central-1-dc8.poixe.com`、`https://api-eu-central-1-dc15.poixe.com` |

主域名走 Cloudflare CDN，有 **120 秒强制超时**。长推理或慢工具链请切到备用节点——那两个是裸金属直连、没有高可用，某个不通就手动换另一个。备用域名则是主域名被国内运营商阻断时的入口，功能和主域名完全一致。

### 一段能跑的 Python

```python
from openai import OpenAI

client = OpenAI(
    api_key="sk-...",                      # 在 poixe.com/token 创建
    base_url="https://api.poixe.com/v1",
)

resp = client.chat.completions.create(
    model="gpt-6.3-astra",
    messages=[{"role": "user", "content": "用五个字打个招呼"}],
)
print(resp.choices[0].message.content)
```

模型名对 `GET https://api.poixe.com/v1/models` 核对。2026-12-17 这次返回 **186 个 ID**，其中 `gpt-*` 和 `o*` 系列 **75 个**（`gpt-oss-20b`、`gpt-oss-120b` 两个是开源权重）。要写全整串，比如 `gpt-5.4-mini`，别写成 `openai/gpt-5.4-mini`。

### 怎么充值

这是被问得最多的一步。Poixe 的充值文档把充值分两条路：

![Poixe 文档 Billing Top-Up 页面的 Payment channels 章节](../../../assets/images/blog/openai-api-china-2.png)

*Poixe 充值文档，2026-12-17 截取：在线充值由 Stripe 提供支持，页面列出 Link、银行卡、ACH、支付宝、微信支付。*

| 方式 | 文档里写的（2026-12-17） |
|---|---|
| 在线充值 | 自助下单，由 Stripe 提供支付支持。页面说通常包括 Link、银行卡（Visa / Mastercard 等）、ACH 转账、支付宝、微信支付——最终以支付页展示为准。 |
| 人工充值 | 需要发票、合同、对公采购或大额充值，联系团队对接。 |

余额和充值都以 **美元（USD）** 记账，最低充值 **$5**。跟拿海外银行卡去开 OpenAI 账号相比，差别就在这一步：支付宝和微信在同一个流程里就能付。

## 价格：官方标价 vs 8.0 折

Poixe 每个付费模型按 **官方美元标价 × 0.8** 计费（就是价格页上的 8.0 折）。单位美元每百万 tokens，输入 / 输出：

| 模型 ID | OpenAI 官方价 | Poixe（8.0 折） |
|---|---:|---:|
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |
| `gpt-6.2-sol` | $2.00 / $10.00 | $1.60 / $8.00 |
| `gpt-6.1-sol` | $2.00 / $10.00 | $1.60 / $8.00 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gpt-5.4-mini` | $0.75 / $4.50 | $0.60 / $3.60 |
| `gpt-5.4-nano` | $0.20 / $1.25 | $0.16 / $1.00 |
| `gpt-5.3-codex` | $1.75 / $14.00 | $1.40 / $11.20 |

官方价来自 OpenAI API 定价页（标准档、短上下文），2026-12-17 读取。有一个坑要注意：`gpt-6.3-astra` 单次请求输入超过 272K tokens 后，官方价翻倍到 $16 / $60。10 万输入 + 1 万输出的请求，官方价 $1.20，8.0 折后 $0.96。

## 同一个 Key，不只用来调 OpenAI 模型

一个 token 同时支持 Chat Completions、Responses、Anthropic Messages 三种协议，模型目录跨厂商共用。Claude 那边怎么配写在[Claude API 国内怎么用](https://poixeai.github.io/blog/posts/zh/claude-api-china/)；URL 规则见 [Base URL 指南](https://poixeai.github.io/blog/posts/zh/poixe-base-url-guide/)。如果还在选平台，先跑一遍[这 8 个 curl 检查](https://poixeai.github.io/blog/posts/zh/api-relay-test-checklist/)再充值，成本最低。

## 切之前检查这 5 步

1. 在 poixe.com/token 建令牌，然后充值——最低 $5，余额按美元记。
2. OpenAI SDK 的 `base_url` 填 `https://api.poixe.com/v1`；Anthropic Messages 去掉 `/v1`。
3. 第一次真调之前，用 `GET /v1/models` 核对模型 ID（2026-12-17 共 186 个）。
4. 发一个小请求，再去控制台日志里看 usage 行，确认计费方式。
5. 跑超过两分钟的任务，改用备用节点，避开 Cloudflare 的 120 秒超时——超时会返回 HTML 错误页，不是 JSON。

## 参考来源

- OpenAI API 文档 — 支持国家和地区：https://platform.openai.com/docs/supported-countries （2026-12-17 截取）
- OpenAI API 定价：https://developers.openai.com/api/docs/pricing
- Poixe AI 文档 — Base URL（主域名、备用节点、备用域名、120 秒超时）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 文档 — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI 文档 — 账单充值（Stripe 支付方式、人工充值、美元记账）：https://docs.poixe.com/cn/docs/dashboard/top-up
- Poixe AI 价格页（8.0 折、$5 起充）：https://poixe.com/pricing
- 模型列表：https://api.poixe.com/v1/models （186 个模型，2026-12-17 核对）

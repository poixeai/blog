---
title: "Claude API 国内怎么用：接入、付款与 Claude Code 配置（2026）"
pubDatetime: 2026-12-16T18:05:00Z
modDatetime: 2026-12-16T18:05:00Z
description: "Anthropic 支持地区政策把中国大陆和香港列在名单之外，而且 Claude Code 与 API 都在管辖范围内。国内开发者实际怎么接：中转 Base URL、Stripe 充值（文档列了支付宝/微信）、官方价 8 折，以及 Claude Code 三行配置。"
tags: [claude-code, claude-api, api-gateway, china]
draft: false
ogImage: "../../../assets/images/blog/claude-api-china-cover.png"
---

![Anthropic 支持地区政策页面，生效日期 2026 年 11 月 12 日](../../../assets/images/blog/claude-api-china-cover.png)

*截图：Anthropic 支持地区政策页（2026-12-17 抓取）。页面按字母顺序列出支持的国家，中国大陆和香港都不在其中。*

国内开发者想直接用 Claude API，卡住你的往往不是网络报错，而是一份政策文件。Anthropic 的 **Supported Regions Policy（支持地区政策）** 写得很明确：Claude Code 和 API 都受国家名单约束，名单外的地区一律不支持：

> "Anthropic's products and services — including our apps (such as Claude.ai, Claude Code, and Cowork), our API and developer platform, and Claude models offered through cloud platforms and authorized resellers — are available only in the countries and regions listed below."
>
> "Any country or region not listed is unsupported."

政策生效日期是 **2026 年 11 月 12 日**。截至 2026 年 12 月 17 日，名单里有台湾、新加坡，但没有中国大陆和香港。那国内开发者实际怎么用 Claude 模型、又怎么付钱？下面按「怎么接、怎么付、怎么配」说清楚。

## 国内开发者实际走的路：Anthropic 兼容中转

**Anthropic 兼容的中转平台**——对外提供同一套 Messages API，按美元计价，可用支付宝、微信等国内常见方式充值。Poixe AI 就是这种：Anthropic 端点 `https://api.poixe.com`，同一个 Key 同时用于 OpenAI Chat Completions（`https://api.poixe.com/v1`）和 OpenAI Responses（Codex CLI）。模型目录返回 **186 个模型**，Claude 系列用的是连字符命名：

| 模型 ID | 官方价 输入 / 输出 | Poixe AI（8.0 折）输入 / 输出 |
|---|---|---|
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-sonnet-4-6 | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-opus-5 | $5.00 / $25.00 | $4.00 / $20.00 |

所有上架模型都按厂商官方美元价的 80% 计费（价格页上那个「8.0 折」），按请求计算后从预付余额里扣。具体 ID 用 `GET https://api.poixe.com/v1/models` 对一遍——`claude-sonnet-5-5` 和 `claude-sonnet-5` 是两个不同价位的模型。

## 付款：美元计价、Stripe 在线充值

充值以 **美元（USD）** 计价，**$5 起充**。Poixe 的账单文档写了两条路：

- **在线充值**：在账单页自助下单，支付由 **Stripe** 提供。文档说支付页「通常包含」Link、银行卡（Visa / Mastercard 等）、ACH 转账、**支付宝**、**微信支付**，实际支持哪些以支付页展示为准。
- **人工充值**：需要发票、合同、对公采购或大额充值，联系团队对接。

![Poixe AI 文档账单充值页的支付渠道说明](../../../assets/images/blog/claude-api-china-2.png)

*截图：Poixe AI 文档「账单充值」页的 Payment channels 一节（2026-12-17）。*

## Claude Code 三行配置

用官方安装脚本装好 Claude Code（`curl -fsSL https://claude.ai/install.sh | bash`，Windows 用文档里的 PowerShell / CMD 版本），然后用三个环境变量把它指到中转端点：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
claude
```

Anthropic 协议的客户端，Base URL **不能带 `/v1`**，这是最常见的配置错误。走 OpenAI 协议的客户端才用 `https://api.poixe.com/v1`。Windows 用 `setx` 写同样的三个值。如果你还没试过不登录 claude.ai 直接用 Claude Code，可以看[不订阅也能用 Claude Code](https://poixeai.github.io/blog/posts/zh/claude-code-without-subscription/)。

## 花钱之前先白嫖：CLI2API 免费额度

Poixe 给编程工具单独开了一个免费资源 **CLI2API**，Claude Code 桶免费账号和付费账号额度相同：

| 限制 | Claude Code（CLI2API） |
|---|---|
| 每日请求 | 200 |
| 每分钟请求 | 10 |
| 每日 token | 2,000,000 |
| 每分钟 token | 100,000 |
| 可用模型 | claude-sonnet-4-6、claude-haiku-4-5-20251001 |

这之外，**186 个模型里有 106 个**在免费清单里，带日配额（免费账号大杯 5 次/天，小杯 50 次/天）。先跑几轮真实编码会话，再决定要不要充值。

## 国内使用最常见的几个报错

- **120 秒被切断。** 主接口过 Cloudflare，有 120 秒强制超时。长任务改直连副接口 `https://api-eu-central-1-dc8.poixe.com` 或 `https://api-eu-central-1-dc15.poixe.com`，不经过 CDN，约 600 秒上限。已经扣费但被超时切断的响应，用 [Recoveries API](https://poixeai.github.io/blog/posts/zh/recoveries-api-recover-timed-out-response/) 取回。
- **400 "Conflicting API keys found across multiple auth headers"。** 平台认 `Authorization`、`x-api-key`、`x-goog-api-key` 三种鉴权头，只要其中两个的值不一样就拒绝请求（根本不会发到上游）。只留一个头，或者保证值完全相同。这不是 Key 失效。
- **403 "Token locked due to a potential leak"。** 平台检测到 Key 有泄漏风险会主动锁定，账号和余额不受影响；新建一个令牌、删掉旧的。
- **Claude Code 返回 404。** 检查 `ANTHROPIC_BASE_URL` 是不是多带了 `/v1`，以及 `ANTHROPIC_MODEL` 是否存在于 `/v1/models`。

完整状态码和返回体见 [Poixe API 报错与超时排查](https://poixeai.github.io/blog/posts/zh/poixe-api-errors-timeout-troubleshooting/)。

## 参考来源

- Anthropic 支持地区政策（2026-11-12 生效）：https://www.anthropic.com/supported-countries
- Anthropic Claude Code 安装文档：https://code.claude.com/docs/en/setup
- Poixe AI 文档——Claude Code、接口地址、账单充值、模型价格：https://docs.poixe.com
- Poixe AI 错误参考——多个鉴权头冲突、令牌被锁定：https://docs.poixe.com/cn/api-reference/introduction/errors/common/auth-header-conflict
- Poixe AI 价格页与模型列表（2026-12-17 快照）：https://poixe.com/pricing 、https://api.poixe.com/v1/models
- CLI2API 免费配额：https://backend.poixe.com/api/tool/cli2api_free_model_summaries

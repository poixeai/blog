---
title: "OpenRouter API Key 怎么获取和充值：5.5% 手续费、免费模型每日额度，以及 8 折平替（2026）"
pubDatetime: 2026-12-24T22:30:00Z
modDatetime: 2026-12-24T22:30:00Z
description: "2026 年 OpenRouter API Key 全流程：sk-or-v1- 格式与 Bearer 写法、刷卡充值 5.5% 手续费（$5 实付 $5.80）、免费模型 50 次/天（充 $10 后 1000 次/天）、6 种 401 报错对照，以及同样 token 在 Poixe AI 8 折上的价格。"
tags: [openrouter, api-key, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openrouter-api-key-cover.png"
---

![OpenRouter 定价页：Standard 套餐平台费 5.5%、Business 8%，Free 套餐 50 次/天](../../../assets/images/blog/openrouter-api-key-cover.png)

*OpenRouter 定价页（2026 年 12 月 25 日截图）：5.5% / 8% 的平台费和免费档 50 次/天，是决定真实成本的两个数字。*

OpenRouter 的 API Key 一分钟就能开好，麻烦的是后面：Key 的格式、在「充值时」而不是「调用时」收的手续费、免费模型的每日上限，以及六种听起来都像「Key 错了」的 401 报错。下面所有数字来自 OpenRouter 官方文档和定价页（**2026 年 12 月 25 日**核对）。

## 创建 Key，写对请求头

1. 在 openrouter.ai 注册，进入 **API keys** 页面（`openrouter.ai/keys`）。
2. 新建一个 Key，起个名字；建议顺手设一个**单个 Key 的额度上限**，免得 Key 泄露后整个余额被刷干。
3. 复制一次。格式是 `sk-or-v1-` 加 64 位小写十六进制，共 73 个字符。
4. 用 `Bearer` 方式发送，OpenAI 兼容的 base URL 是 `https://openrouter.ai/api/v1`：

```bash
export OPENROUTER_API_KEY="sk-or-v1-..."
curl https://openrouter.ai/api/v1/chat/completions \
  -H "Authorization: Bearer $OPENROUTER_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"anthropic/claude-sonnet-5.6","messages":[{"role":"user","content":"ping"}]}'
```

官方鉴权文档里有两个容易被忽略的细节：用 Anthropic SDK 的客户端可以把 Key 放到 `x-api-key`，但**一次请求只能放一个凭据**，两个都发会失败；另外 OpenRouter 的模型 ID 带厂商前缀（`anthropic/claude-sonnet-5.6`、`openai/gpt-6.3-astra`），而 Poixe AI 是裸 ID（`claude-sonnet-5-6`、`gpt-6.3-astra`），写配置前从 `GET /api/v1/models` 里原样复制，别猜点号和连字符。

## 手续费收在充值上，不在请求上

OpenRouter 的推理按厂商原价透传，平台的钱赚在你买额度的时候。2026 年 12 月 25 日定价页：

| | Free | Standard（按量付费） | Business |
|---|---|---|---|
| 平台费 | N/A | **5.5%**（银行卡，最低 $0.80）、加密货币 5% | **8%** |
| 模型 | 25+ 免费模型、4 家免费供应商 | 800+ | 800+ |
| 限流 | 50 次/天 | 透传上游 | 透传上游 |
| BYOK | 不支持 | 每月 $25,000 原价推理免手续费，超出后 5% | 同左 |

FAQ 给了算例：刷卡买 $5 额度，余额到账 $5.00，实际扣款 **$5.80**；用加密货币则扣 **$5.25**。手续费是加在额度之上的，不是从余额里扣。还有两个账单细节：未用完的额度，OpenRouter 保留一年后过期的权利；退款只在购买后 24 小时内可申请，平台费不退、加密货币永不退。支付方式有银行卡、USDC 和**支付宝**，但支付宝只在账单国家为美国、中国、香港、日本、新加坡、台湾等地且未开启「开发票」时出现。

## 免费模型：每天 50 次，充 $10 后 1000 次

这是定价页不会主动说的部分。免费模型就是模型 slug 加 `:free` 后缀——12 月 25 日模型 API 里查到 14 个，例如 `z-ai/glm-5.3:free`、`google/gemma-4-31b-it:free`；还有一个路由 ID `openrouter/free`，自动挑一个免费模型。

| 累计充值额度 | 每分钟请求 | 每日请求 |
|---|---|---|
| 不到 $10 | 20 | **50** |
| 至少 $10 | 20 | **1000** |

按限流文档，高上限实际在表格门槛往下一美元（约 **9 credits**）就生效，用来吸收取整和充值手续费。其余坑：失败的请求也计入每日次数；余额为负会直接封掉免费模型；如果把 `:free` 模型放进 fallback 数组，限流后会顺延到下一个模型，而那个通常是付费模型，**照样扣费**。另外免费流量和付费流量的数据策略是分开设置的，用完去隐私设置里看一眼。

## Key「不能用」时：6 种 401 对照

| 报错 | 含义 | 处理 |
|---|---|---|
| `Invalid API key: this is not an OpenRouter API key` | 传了 OpenAI / Anthropic 的 Key（`sk-` 开头而非 `sk-or-`） | 显式传 OpenRouter Key；SDK 会自动回退读 `OPENAI_API_KEY` |
| `No API key in the Authorization header` | 请求头是 `Bearer` 后接空值、`undefined` 或 `null` | 该进程里环境变量没设，export 后重启 |
| `Missing Authentication header` | 头格式错误，多了空格或引号 | 严格写 `Authorization: Bearer <key>` |
| `Malformed authentication credential` | 复制粘贴带进了不可见字符 | 回 Keys 页面重新复制 |
| `API key expired` | Key 过了有效期 | 新建一个 |
| 单独一行 `Invalid API key` 或 `User not found.` | Key 被删、被禁用，或用了 **management key** 调推理 | 管理 Key 不能跑 chat completions，得建普通 Key |

`402`（没余额）和 `429`（限流）的返回体我们在 [OpenRouter 402 / 429 报错](/blog/posts/zh/openrouter-402-429-errors/) 里拆过。

## 同样的 Key，在 Poixe AI 便宜 20%

「透传原价 + 5.5% 充值费」很适合拿来和一个直接打官方价折扣的网关对比。下面的数字来自 `api.poixe.com/v1/models`（2026 年 12 月 25 日 188 个模型 ID）、Poixe 的 `price_v2` 配置（平台档位 **0.8**，即官方价 8 折）和下图这页文档。

![Poixe 文档计费页：先算官方成本，再打平台折扣，$1 变成 $0.8 每百万 token](../../../assets/images/blog/openrouter-api-key-2.png)

*Poixe 的计费文档：先按官方价算出成本，再套平台折扣后从余额扣除。*

| 模型 | 官方价 | OpenRouter 实际（原价 + 5.5%） | Poixe AI（0.8 档） |
|---|---|---|---|
| Claude Sonnet 5.6 | $2 / $10 每百万 | $2.11 / $10.55 | **$1.60 / $8.00** |
| GPT-6.3 Astra | $8 / $40 每百万 | $8.44 / $42.20 | **$6.40 / $32.00** |

用 $100 的 Sonnet 5.6 token 算，OpenRouter 是 $105.50，Poixe 是 $80，差 $25.50，模型完全一样。其余差别：Poixe **$5 起充**（Stripe 结账，支持 Link、Visa/Mastercard、ACH、支付宝、微信支付；要开发票走人工充值），188 个模型里**约 106 个可免费调用**、带每日额度（免费页口径是 57%+），同一个 Key 同时支持 OpenAI Chat Completions、OpenAI Responses 和 Anthropic Messages——最后这条在把 Claude Code 指到 `https://api.poixe.com`（不带 `/v1`）时很关键。反过来，OpenRouter 的 800+ 模型、100+ 供应商、`:batch` 变体和供应商故障切换仍然更大；如果你要的模型只有 OpenRouter 才有，折扣也补不回缺失的接口。

## 参考来源

- OpenRouter API Key 与鉴权文档：https://openrouter.ai/docs/api-reference/authentication
- OpenRouter FAQ（5.5% / 5% 手续费、$5 实付 $5.80 算例、免费档、额度过期、退款、支付方式）：https://openrouter.ai/docs/faq
- OpenRouter 定价页及 markdown 版本（2026-12-25 快照）：https://openrouter.ai/pricing · https://openrouter.ai/pricing.md
- OpenRouter 限流文档（50 → 1000 次/天、20 rpm、9 credits 门槛）：https://openrouter.ai/docs/api_reference/limits
- OpenRouter 免费变体说明（fallback 到付费会扣费）：https://openrouter.ai/docs/guides/routing/model-variants/free
- OpenRouter 供应商日志策略（免费与付费分别设置）：https://openrouter.ai/docs/guides/privacy/provider-logging
- Poixe AI 模型列表（188 个 ID，2026-12-25）与价格配置（0.8 档）：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2
- Poixe AI 计费与充值文档：https://docs.poixe.com/en/docs/models-pricing/pricing · https://docs.poixe.com/en/docs/dashboard/top-up
- Poixe AI 免费模型：https://poixe.com/products/free

---
title: "ChatGPT API Key 怎么获取：6 步申请、5 美元首充与更便宜的中转（2026）"
pubDatetime: 2026-12-18T04:10:00Z
modDatetime: 2026-12-18T04:10:00Z
description: "ChatGPT Plus 里没有 API Key：Key 要在 OpenAI API 平台单独创建，首次需要手机号验证，充值最低 5 美元。本文按官方文档给出 6 步申请流程、预付账单的细节，以及把同一个模型按官方价 8 折接入的中转配置。"
tags: [openai-api, chatgpt, api-key, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/chatgpt-api-key-how-to-get-cover.png"
---

![OpenAI 开发者文档 Quickstart 页面「Create and export an API key」一节](../../../assets/images/blog/chatgpt-api-key-how-to-get-cover.png)

*OpenAI 开发者文档 Quickstart，截图于 2026-12-18：首次创建 API Key 需要一个受支持的手机号完成验证。来源：developers.openai.com。*

搜「ChatGPT API Key」，不少结果都在暗示开了 ChatGPT Plus 或 Pro 就自带一个 Key。并没有。ChatGPT 是聊天产品，API Key 由 OpenAI API 平台单独签发、从独立的预付余额扣费；订阅和 API 唯一沾边的地方，是符合条件的 Pro / Business 套餐每月附带 API 额度。下面按 OpenAI 官方文档（2026-12-18 核对）把流程走一遍。

## ChatGPT API Key 到底是什么

OpenAI API Key 是一串绑定到某个组织、某个项目的密钥。创建本身免费，每次请求按 token 从该项目的余额里扣钱。OpenAI 的 Business 帮助页写得很直接：ChatGPT Business「与 API 平台相互独立」「不包含 API 用量，API 用量单独计费」。Plus 和免费版同理。所以你需要两样东西：一个 Key，和一笔充好的余额。

## 获取步骤：6 步

1. **登录 platform.openai.com。** API 只在[受支持的国家和地区](https://developers.openai.com/api/docs/supported-countries)提供，其他地区请求会返回 403。
2. **打开 API Keys 页面**：platform.openai.com/api-keys，或者进入某个项目的 **API Keys** 标签页（Projects → 选项目 → API Keys）。
3. **创建新密钥（Create new secret key）。** 起名、选项目、选权限（All / Restricted / Read only），并设过期时间；项目支持的话，还可以给这个 Key 设一个月度硬性消费上限（美元）。
4. **当场复制密钥。** OpenAI 帮助页原话：「完整的密钥只在创建时显示一次。」丢了只能新建一个，再把旧的删掉。
5. **首次创建要验证手机号。** Quickstart 原文：「创建第一个 API Key，需要一个受支持的手机号做手机验证。」
6. **给组织充值。** 在 Billing 页添加付款方式并购买额度（最低 5 美元），如果套餐符合条件，也可以领取订阅附带的 API 额度。

用官方 Quickstart 里的模型跑通第一次调用：

```bash
export OPENAI_API_KEY="sk-..."
curl https://api.openai.com/v1/responses \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","input":"Say hi in one line."}'
```

## 5 美元首充与账单细节

OpenAI 预付费账单帮助页（2026-12-18 读取）：

| 项目 | 官方说明 |
|---|---|
| 创建 Key | 免费 |
| 首次充值最低额 | 5 美元（表单默认 10 美元） |
| 自动充值 | 设置流程中默认开启，单次最低 5 美元 |
| 额度有效期 | 购买后 1 年 |
| 退款 | 除法律/合同要求或获批的例外情形外不退 |
| 余额用尽 | 请求返回计费错误 `credit_balance_exhausted` |
| ChatGPT Plus / 免费版 | 不含 API 额度 |
| ChatGPT Pro $100 / $200 / $500 | 每月 $100 / $200 / $500 API 额度 |
| Business 席位 | Standard 每席 $20，Premium 每席 $100，工作区每月封顶 $500 |

订阅附带的 API 额度是另一套规则：订阅和 API 组织必须是同一人、同一邮箱；当月未用完的额度在计费周期结束时过期；而且只能花在 OpenAI，不能转给别的厂商。

## 同一批模型，换个更便宜的 Base URL

如果你所在地区给 OpenAI 付款不便（见[OpenAI API 国内怎么用](/blog/posts/zh/openai-api-china/)），或者只是想要更低的单价，中转站只需要改客户端里的一行地址，不用改代码。

Poixe AI 的计费方式是「官方 token 单价 × 平台折扣」，文档举的例子是 **8.0 折**。充值同样 5 美元起，结账走 Stripe，文档列出的支付方式通常包含 Link、银行卡、ACH、支付宝和微信支付（以支付页实际显示为准）。2026-12-18 实测 `/v1/models` 返回 185 个模型。

三步：注册账号 → 在 poixe.com/billing 充值 → 在 poixe.com/token 创建令牌（起名、设过期时间、给这个 Key 设美元额度，还能单独设速率和模型范围）。接口地址 `https://api.poixe.com/v1`（Anthropic Messages 协议用 `https://api.poixe.com`，不带 `/v1`）。

```bash
export POIXE_API_KEY="sk-..."
curl https://api.poixe.com/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"Hello!"}]}'
```

GPT-6 系列单价（美元 / 百万 token，官方价 vs Poixe 8 折后，2026-12-18 快照）：

| 模型 | 官方 输入 / 缓存 / 输出 | Poixe 输入 / 缓存 / 输出 |
|---|---|---|
| gpt-6.3-astra | $8 / $0.40 / $40 | $6.40 / $0.32 / $32 |
| gpt-6.2-sol | $2 / $0.10 / $10 | $1.60 / $0.08 / $8 |
| gpt-6.1-terra | $1 / $0.05 / $5 | $0.80 / $0.04 / $4 |
| gpt-6-luna | $0.10 / $0.01 / $0.50 | $0.08 / $0.008 / $0.40 |

## 第一天最容易遇到的报错

- **401 `invalid_api_key`**：Key 被删、过期，或者复制时带了空格。
- **403 country not supported**：账号或 IP 不在 OpenAI 支持列表内。
- **`credit_balance_exhausted`**：组织余额用完；在中转站对应的是账户余额或这个 Key 自己的额度耗尽。
- **429**：触发限速或配额用尽，等一会儿或提升使用等级。
- **model not found**：模型 ID 对这个 Key 或中转站不正确。用中转站时以它的 `/v1/models` 列表为准，例如 `gpt-6.3-astra`。

## 参考来源

- OpenAI 开发者文档 Quickstart：https://developers.openai.com/api/docs/quickstart
- 在哪里找到 OpenAI API Key：https://help.openai.com/en/articles/4936850-where-do-i-find-my-openai-api-key
- 管理 API 平台中的项目：https://help.openai.com/en/articles/9186755-managing-projects-in-the-api-platform
- 预付费 API 账单设置与管理：https://help.openai.com/en/articles/8264644-setting-up-and-managing-prepaid-api-billing
- 符合条件的 ChatGPT 订阅 API 额度：https://help.openai.com/en/articles/20001626-api-credits-benefit-for-eligible-chatgpt-subscriptions
- ChatGPT Business 概览（API 单独计费）：https://help.openai.com/en/articles/8792828-chatgpt-business-overview
- 受支持国家和地区：https://developers.openai.com/api/docs/supported-countries
- Poixe 文档：创建令牌 https://docs.poixe.com/cn/docs/dashboard/create-tokens.md · 账单充值 https://docs.poixe.com/cn/docs/dashboard/top-up.md · 模型价格 https://docs.poixe.com/cn/docs/models-pricing/pricing.md
- Poixe 模型列表与价格快照：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2（均为 2026-12-18）

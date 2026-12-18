---
title: "Gemini API Key 不能用怎么办：400 API_KEY_INVALID、403 与密钥被封排查（2026）"
pubDatetime: 2026-12-18T05:20:00Z
modDatetime: 2026-12-18T05:20:00Z
description: "Gemini API Key 不能用？先看报错原文：400 API_KEY_INVALID、403 PERMISSION_DENIED、新建 auth key 头一分钟 401、密钥被判定泄露，以及 GEMINI_API_KEY 和 GOOGLE_API_KEY 打架的坑，逐条给出修法，附中转 Key 排查清单。"
tags: [gemini, api-key, troubleshooting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-key-not-working-fix-cover.png"
---

![Google AI Studio 的「Using Gemini API keys」文档页](../../../assets/images/blog/gemini-api-key-not-working-fix-cover.png)

*Google AI Studio 的 API keys 文档页，2026-12-18 截图。2026 年 5 月 28 日起，AI Studio 新建的 key 一律是 auth key，无限制的旧标准 key 会被直接拒绝。*

Gemini 的 API Key 看着没问题、一调就 400 或 403，大多不是「过期了」。2026 年最常见的就三类：**无限制的标准 key**（Google 现在直接拒）、**刚建的 auth key**（要等一分钟才生效），以及**项目层面的封锁**（验证、账单、免费层资格）。下面这些报错原文都是 2026-12-18 实测的，按报错对号入座即可。

## 先用十条命令复现报错

Google 的 REST 接口要求把 key 放在 `x-goog-api-key` 请求头里，不是拼在 URL 上：

```bash
curl "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:generateContent" \
  -H "x-goog-api-key: $GEMINI_API_KEY" \
  -H 'Content-Type: application/json' \
  -X POST -d '{"contents":[{"parts":[{"text":"hi"}]}]}'
```

2026-12-18 实测的三种返回：

| 你发的内容 | HTTP | 返回什么 |
|---|---|---|
| 一个错的 key | 400 | `status: INVALID_ARGUMENT`，`reason: API_KEY_INVALID`，原文 "API key not valid. Please pass a valid API key." |
| 完全没带 key | 403 | `status: PERMISSION_DENIED`，`reason: ACCESS_DENIED`，"Permission denied on the service." |
| key 没错、项目被封 | 403 | `PERMISSION_DENIED`，"Your project has been denied access" |

只看状态码不够，要看 `error.details[].reason`：`API_KEY_INVALID` 是 key 的问题，`ACCESS_DENIED`、`FREE_TIER_VERIFICATION_REQUIRED` 是项目的问题。

## 原因一：用的是无限制的标准 key

Google AI Studio 的 key 文档写得很清楚：自 **2026-05-28** 起，AI Studio 里新建的 key 全是 **auth key**（绑定 service account、默认只允许 Generative Language API、对泄露 key 有快速封禁）；同时 Gemini API **会拒绝无限制的标准 key**，加了明确限制的标准 key 还能继续用。

更早的、长期没动过的无限制 key 从 **2026-05-07** 起被批量封禁，在 AI Studio 里带 **Blocked** 标签。修法：在 AI Studio 新建一把（新 key 自动是 auth key），或者打开旧 key 点 **Restrict to Gemini API only**。

## 原因二：刚建的 auth key 会 401 一分钟

auth key 不是立刻生效的。官方文档明确写了：新建的授权 key 最长要 **一分钟** 才激活，期间请求会返回 HTTP `401`（`UNAUTHENTICATED`）。先等一分钟重试，再去查别的。

## 原因三：环境变量被抢了

官方 SDK 读 `GEMINI_API_KEY` 或 `GOOGLE_API_KEY`，两个都设了的话 **`GOOGLE_API_KEY` 优先**。只有 `gemini-api` CLI 例外：它只读 `GEMINI_API_KEY`，忽略 `GOOGLE_API_KEY`。

这个优先级就是「新 key 不生效」的经典坑：`~/.bashrc` 或 `.env` 里留着旧的 `GOOGLE_API_KEY`，新配的 `GEMINI_API_KEY` 根本没被用上。先 `env | grep GOOGLE` 看一眼。

## 原因四：403 是项目的问题，不是 key

排错文档把几种 403 分得很细：

| AI Studio 里的项目状态 | 修法 |
|---|---|
| Verification needed / `FREE_TIER_VERIFICATION_REQUIRED` | 在 AI Studio 用手机设备验证账号，或者绑定账单直接用付费层 |
| Free tier unavailable | 在同一项目里重建 key 也没用——资格按项目判定。绑定 Cloud Billing 升级付费层 |
| Billing issue | 去 AI Studio 账单页修支付方式或欠款，结清后自动恢复 |
| Unavailable / 策略停用 | 查项目邮箱和 Cloud 控制台的停用通知 |

还有个坑：`GET /v1beta/models`（`models.list`）只校验 key 存不存在，返回 `200` 不代表你的项目能调 `generateContent` 或 Interactions API。

## 原因五：提示「Your API key was reported as leaked」

被判定泄露的 key 默认会被封，报错原文就是 `Your API key was reported as leaked. Please use another API key.`。新建一把、更新应用；如果有说不清的扣费，去提交账单工单。Google 的建议很直接：key 别写进客户端代码和公开仓库，要么放服务端，要么走代理/中转。

## 原因六：key 没问题，是请求写错了

- **429 有两种**：`rate_limit_exceeded` 是每分钟限流，`quota_exceeded` 是每日配额（太平洋时间零点重置）。只对 408、429、5xx 做指数退避加抖动，400、402、403 不要重试。Python SDK 默认已对瞬时错误重试最多 4 次，初始约 1 秒、上限 60 秒。
- **402 `payment_required`**：预付余额用完了，别重试，充值或开自动续费。
- **404 `model_not_found`**：模型名写错，或者把 beta 功能发到了 `/v1` 而不是 `/v1beta`。
- **`temperature`、`top_p`、`top_k` 报 400**：Gemini 3.5 Flash 到 Gemini 4 全系会静默忽略范围内的值，但超范围就返回 400；Interactions API 上 `top_k` 直接 400。删掉这几个参数即可。

## 如果是中转站的 Key 报错

中转会在上游报错之外再加一层自己的 key 错误。Poixe AI 在四种协议上统一接受三个鉴权头——`Authorization: Bearer <key>`、`x-api-key`、`x-goog-api-key`——但同一个请求里出现两个**值不同**的头，会返回 `400 Conflicting Auth Headers`，跟 key 本身有没有效无关。

![Poixe 文档：Conflicting Auth Headers 400 报错](../../../assets/images/blog/gemini-api-key-not-working-fix-2.png)

*Poixe 文档里的「鉴权头冲突」说明页，2026-12-18 截图。*

另外三种中转侧的情况（2026-12-18 实测或查文档）：

- OpenAI 兼容端点用错 key，返回的是 HTTP `400`、`"Incorrect API key provided."`、`source: system`，不是 401。
- Token 被判定有泄露风险会锁定，返回 `403`「Token locked due to a potential leak…」。只影响这一把 token，账户余额和其它 key 不受影响，新建一把替换即可。
- Gemini 协议也能走：`POST https://api.poixe.com/v1beta/models/<model>:generateContent`，带 `x-goog-api-key`；OpenAI 兼容的 Base URL 是 `https://api.poixe.com/v1`。

Poixe 目前 185 个模型、官方价 8.0 折、$5 起充，Gemini 4 系列价格如下：

| Gemini 模型 | 官方价（输入 / 输出，每百万 Token） | Poixe 8.0 折 |
|---|---|---|
| gemini-3.8-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| gemini-4-hydrogen | $1.50 / $7.50 | $1.20 / $6.00 |
| gemini-4-neon | $3 / $15 | $2.40 / $12.00 |
| gemini-4-argon | $4 / $20 | $3.20 / $16.00 |

如果同一把 key 在中转上报 400 "Incorrect API key"、在别处却正常，先查是不是多带了一个鉴权头——这是最常见的自己坑自己。

## 参考来源

- Using Gemini API keys（auth key、限制、环境变量）：https://aistudio.google.com/docs/api-key
- Gemini API 排错指南（项目 403、泄露 key、重试策略）：https://aistudio.google.com/docs/troubleshooting
- Gemini API 错误码（Interactions API）：https://aistudio.google.com/docs/api-errors
- Gemini API 参考（`x-goog-api-key` 鉴权）：https://ai.google.dev/api
- 对 generativelanguage.googleapis.com 与 api.poixe.com 的 curl 实测，2026-12-18
- Poixe 文档：鉴权头冲突、Token 锁定、Base URL、Gemini Content 协议：https://docs.poixe.com/en/api-reference/introduction/errors/common/auth-header-conflict · https://docs.poixe.com/en/api-reference/introduction/errors/common/token-locked · https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe 价格与模型列表：https://poixe.com/pricing · https://api.poixe.com/v1/models（2026-12-18）

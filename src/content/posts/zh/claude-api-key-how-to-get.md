---
title: "Claude API Key 怎么获取：Console 建 Key 六步、5 美元起充、三种 Key 与 Claude Code 认的环境变量（2026）"
pubDatetime: 2026-12-18T07:20:00Z
modDatetime: 2026-12-18T07:20:00Z
description: "Claude API Key 获取教程：platform.claude.com 控制台建 Key 的每一步、个人/服务账号/工作区三种 Key 的区别、3 小时到永不过期的有效期、预付 5 美元起充且没有免费额度、订阅赠送的额度为什么 Claude Code 用不了，以及国内没有外卡时的中转方案。"
tags: [claude, api-keys, claude-code, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-api-key-how-to-get-cover.png"
---

![Claude Platform 官方文档「Get your Claude API key」页面](../../../assets/images/blog/claude-api-key-how-to-get-cover.png)

*Claude Platform 官方文档的「Get your Claude API key」页，Console 三步流程。2026-12-18 截图。*

Claude API Key 在 `platform.claude.com` 的 Claude Console 里创建，不是在 claude.ai 聊天应用里，Claude Pro 订阅也不包含 API Key。建 Key 本身一分钟的事，真正卡人的是预付额度（最低 5 美元、没有免费额度）、创建时要选的 Key 类型与作用域，以及 Claude Code 到底读哪个环境变量。下面每一步都按 Anthropic 官方文档在 2026 年 12 月 18 日核对过。

## Claude API Key 是什么，不是什么

Anthropic 把 Key 分成两类：**Developer API Key** 用来调用 Claude，[Admin API Key](https://platform.claude.com/docs/en/manage-claude/admin-api-keys) 用来管理组织（不能调用模型）。这篇只说前者。

Console 和 Claude 聊天应用是两个产品：Key 在 Console 里，用量记在 Console 组织账上；Max、Team 这类订阅想用 API，只能去领每月赠送的 API credits，订阅本身不会变成 API 余额。

## Claude API Key 怎么获取：六步

1. 打开 [platform.claude.com](https://platform.claude.com/) 登录，没有账号就注册。
2. 进 API Keys 页面：`platform.claude.com/keys/api-keys`。
3. 点 **Create key**。如果弹窗先让你选连接方式，点 **Somewhere else**。
4. 填名字，选好 **Expires**（有效期）、**Linked account**（归属）、**Scope**（作用域）。
5. 复制 Key。完整 Key 只显示这一次，丢了只能删掉重建。

如果 **Create key** 按钮不见了或灰了：要么你的角色没权限，要么组织管理员在 Security 页面关了开关（`Allow creating new API keys`，默认工作区还有单独一个开关）。

谁能建哪种 Key：

| Key 类型 | 谁能创建 |
|---|---|
| 个人 Key，单个工作区 | 该工作区的 Workspace Developer / Limited Developer / Workspace Admin |
| 个人 Key，组织作用域 | 组织开发者（developer）和管理员 |
| 服务账号 Key | 只有组织管理员 |

## 三种 Key 怎么选

| 类型 | 代表谁 | 适合 | 什么时候失效 |
|---|---|---|---|
| 个人 Key（Personal） | 你本人，带你的角色 | 只在自己机器上跑的工具 | 你离开组织或被移除 |
| 服务账号 Key（Service account） | 一个服务账号 | 共享或无人值守的负载 | 服务账号被归档 |
| 工作区 Key（Workspace，旧版） | 不代表任何人 | 只给老集成用，新接入别选 | 工作区被归档 |

个人 Key 和服务账号 Key 的作用域要么是**单个工作区**，要么是**整个组织**。选组织作用域的话，每次请求都必须在 `anthropic-workspace-id` 请求头里写明工作区——多一个能写错的地方。

## 有效期：3 小时到永不过期

有效期在创建时选，之后改不了：预设 **3 小时、1 天、7 天、30 天**，自定义日期，或者 **Never**（放密钥管理器里自己轮换的那种）。如果组织设了最长有效期策略，控制台会把预设卡在那个上限以内，并且不提供 **Never**。Key 有效期在 3 天以上的，过期前 Anthropic 会给创建者发邮件。

过期之后再请求就是 **401 `authentication_error`**。过期的 Key 只能删除、不能恢复，别想着救活，直接建新的。

## Key 能用之前，先有预付额度

Claude API 是预付制。Anthropic 价格 FAQ 写得很直接：**没有免费额度、没有自助试用，新账号也不送 credits**。在 Billing 页（`platform.claude.com/settings/billing`）买额度，**最低 5 美元**起；可以开自动充值（Auto-reload），余额低于阈值时自动补到目标值。

刷卡特有四个规则要知道：

- 买的额度**购买后一年过期**，且**不退款**。
- 只对成功的调用计费；但一个本来会成功的请求，如果客户端中途断开或超时，照样扣钱。
- 余额归零后 API 直接拒绝，直到充值。
- 支付出问题返回 **402 `billing_error`**。

订阅赠送的 API 额度：Max **每月 100 美元**、Ultra **每月 200 美元**、Team **Standard 每席 20 美元、Premium 每席 100 美元**，全席位汇总，每月上限 **500 美元**。Free、Pro、Enterprise 不参加；新订阅要满 7 天才领得到；先用赠送额度再扣自购额度——但它**不能用在 Claude Code 和 Claude 应用里**。所以跑 Claude Code 还是得自己充。

## 拿到 Key 之后：环境变量和鉴权头

```bash
export ANTHROPIC_API_KEY="sk-ant-..."
```

官方 SDK 和 CLI 都会自动读 `ANTHROPIC_API_KEY`。直接发 HTTP 的话，用 `Authorization: Bearer ...`，或者旧写法 `x-api-key` 头——**两个只能发一个**。要换 API 地址，设 `ANTHROPIC_BASE_URL` 或传 `--base-url`；CLI 还支持用 `ANTHROPIC_AUTH_TOKEN` 传短期 token，并且环境里的 `ANTHROPIC_API_KEY` / `ANTHROPIC_AUTH_TOKEN` 优先级高于 profile，`ant auth status` 会打印当前生效的是哪个。

## 报 401 的时候查这几项

- **401 `authentication_error`** —— Key 格式不对、被撤销或已过期。确认 Key 所属的组织/工作区就是你计费的那个，且没过有效期。
- 提示余额不足 —— Key 没问题，是组织没额度了。
- **402 `billing_error`** —— 支付信息有问题。
- **Create key 点不了** —— 管理员在 Security 页关了开关。
- 明明刚 export 了 Key 还不生效 —— 查一下有没有旧的 `ANTHROPIC_AUTH_TOKEN` 或 CLI profile 在抢优先级。

## 国内没有外卡：中转方案

Anthropic Console 只收银行卡、Apple Pay、Google Pay，而且没有免费额度——这就是兼容 Anthropic 协议的中转站派上用场的地方。Poixe AI 原生支持 Messages 协议，同一把 Key 还能调 OpenAI、Anthropic、Gemini 三种协议的 185 个模型。

![Poixe 文档「创建令牌」页面](../../../assets/images/blog/claude-api-key-how-to-get-2.png)

*Poixe 文档的「创建令牌」页：名称、过期时间、美元额度，可选速率限制与模型限制。2026-12-18 截图。*

- 在 `poixe.com/token` 创建令牌：名称、过期时间、美元授权额度、生成数量，还可以给每个令牌单独限速、限定可用模型。
- Claude Code 配置：`ANTHROPIC_BASE_URL=https://api.poixe.com`，`ANTHROPIC_API_KEY=<你的令牌>`；直接发 HTTP 就是 `POST https://api.poixe.com/v1/messages`，带头 `anthropic-version` 和 `X-Api-Key`。
- OpenAI 兼容接口在 `https://api.poixe.com/v1` 下；充值走 Stripe，**5 美元起充**（银行卡、支付宝、微信、ACH，具体以支付页展示为准）。

Claude 在 Poixe 上的价格快照（美元 / 百万 Token，输入 / 输出，折前 → 8.0 折）：

| 模型 | 折前官方价 | Poixe 8 折后 |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** |
| `claude-sonnet-5-5` | $2 / $10 | **$1.60 / $8** |
| `claude-opus-5-5` | $4 / $20 | **$3.20 / $16** |
| `claude-fable-5-2` | $8 / $40 | **$6.40 / $32** |

## TL;DR

- 建 Key：`platform.claude.com` → `keys/api-keys` → Create key → 复制（只显示一次）。
- 没有免费额度；预付额度 **5 美元最低**，一年过期、不退款。
- Max/Ultra/Team 的每月额度**不能在 Claude Code 里用**。
- 环境变量 `ANTHROPIC_API_KEY`；换地址用 `ANTHROPIC_BASE_URL`；`Authorization` 和 `x-api-key` 二选一。
- Key 过期不可恢复，直接新建。

## 参考来源

- Claude Platform 文档，Get your Claude API key：https://platform.claude.com/docs/en/get-api-key
- Claude Platform 文档，Developer API keys（类型、有效期、权限、工作区请求头）：https://platform.claude.com/docs/en/manage-claude/api-keys
- Claude Platform 文档，Pricing FAQ（无免费额度、5 美元最低）：https://platform.claude.com/docs/en/about-claude/pricing
- Claude Platform 文档，API credits for Max, Ultra and Team plans：https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers
- Claude Platform 文档，Errors（401、402）：https://platform.claude.com/docs/en/api/errors
- Claude Platform 文档，CLI 鉴权（环境变量、profile、优先级）：https://platform.claude.com/docs/en/cli-sdks-libraries/cli/authentication
- Anthropic 帮助中心，How do I pay for my Claude API usage?（预付、自动充值、过期、退款）：https://support.claude.com/en/articles/8977456-how-do-i-pay-for-my-claude-api-usage
- Poixe AI 文档，创建令牌：https://docs.poixe.com/cn/docs/dashboard/create-tokens
- Poixe AI 文档，账单充值：https://docs.poixe.com/cn/docs/dashboard/top-up
- Poixe AI 文档，Claude Code：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 价格页（Claude 分页，2026-12-18 快照）：https://poixe.com/pricing 与 https://backend.poixe.com/api/tool/price_v2
- Poixe AI 模型列表：https://api.poixe.com/v1/models

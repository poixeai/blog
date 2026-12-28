---
title: "OpenAI API 免费额度 2026：新号没有免费 credits，$5 起充，还能白拿的 3 条路"
pubDatetime: 2026-12-28T06:40:00Z
modDatetime: 2026-12-28T06:40:00Z
description: "2026 年 12 月，OpenAI 新 API 账号没有注册赠送的免费 credits：预付制 $5 起充（默认 $10），auto-reload 默认打开，买的 credits 一年过期（日本 180 天）。真正算免费的是三条：ChatGPT Pro 每月送的 $100/$200/$500 API credits 与 Business 席位、共享 API 数据换的每日免费 token、以及免费的 moderation 接口。附 $5 在 OpenAI 与 Poixe AI 八折分别能买多少 token。"
tags: [openai-api, free-credits, api-pricing, chatgpt-pro, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/openai-api-free-credits-cover.png"
---

![OpenAI 开发者文档「API credits for ChatGPT subscribers」的 Credit amounts 表格，2026 年 12 月 28 日截取](../../../assets/images/blog/openai-api-free-credits-cover.png)

*OpenAI 开发者文档里给订阅用户发 API credits 的那一页，12 月 28 日截图。这张表就是全部福利：额度跟着套餐走，不跟你的项目走。*

「OpenAI API 有没有免费额度」一直是 API 类搜索里最热的问题之一。2026 年 12 月的答案很短：**新账号没有注册赠送的免费 credits，第一笔调用前就要预付充值。** 现在真正还能白拿的东西，比各类「免费 OpenAI API key」帖子写的要窄得多，但有三条路值得知道。下面的事实全部来自 OpenAI 自己的计费、速率限制和 credits 文档，核对时间 **2026 年 12 月 28 日**。

## 新注册的 OpenAI API 账号有免费 credits 吗？

没有。OpenAI 的预付计费帮助页写得很直白：新 API 账号使用预付计费（prepaid billing），先买 credits 再用 API，**最低充值 $5，默认金额 $10**。那个页面上还有两个默认项最容易让人多花钱：

- **Use auto-reload 在设置过程中是默认打开的。** 余额低于阈值就自动再买一笔。如果你只想花 $5，确认购买前先把它关掉。
- **买的 credits 一年后过期**（2026 年 11 月 13 日之后在日本购买的 credits 是 **180 天**），而且**不可退款**（除非法律、合同或获批的例外要求）。OpenAI 也明确说无法延长已购 credits 或 credit grants 的有效期。

很多人把 OpenAI 速率限制表里的「Free」那一行当成免费钱，其实它是速率档位：要求账号在受支持地区、**每月用量上限 $100**。文档里就写着 usage tiers 描述的是 rate limits。换句话说，Free 档是「你有余额之后，一个月最多能花到 $100」的天花板，不是账上的钱。共享数据那篇帮助页也把前提说清楚了：**「使用 OpenAI 模型和这些免费 token 都需要账户余额为正。」**

![OpenAI 用量档位表：Free（每月 $100 上限）、Build（累计充值 $5）、Launch（$100）、Grow（$500）](../../../assets/images/blog/openai-api-free-credits-2.png)

*OpenAI 的用量档位表，12 月 28 日截取。Build 档的门槛是累计充值 $5；档位改变的是速率限制，不是余额。*

## 还能白拿的 3 条路

| 路子 | 能拿到什么 | 谁符合 |
|---|---|---|
| ChatGPT Pro / Business 的 API credits | Pro 每月 $100、$200 或 $500；Business 每个付费 Standard 席位 $20、Premium 席位 $100，按 workspace 池化、每月上限 $500 | 付费 Pro 或 Business 订阅满 7 天，ChatGPT 与 API 账号用同一邮箱 |
| 共享 API 数据换每日 token | Build 档每天最多 25 万 + 250 万 token；Launch / Grow 档每天 100 万 + 1,000 万 token | OpenAI 标记为符合条件的组织，主动开启数据共享 |
| Moderation 接口 | 免费模型；Free 档 250 RPM、每天 5,000 次、10,000 TPM | 有任意 key 就行 |

几个容易踩的条件：订阅送 credits 这条路，你必须同时是 ChatGPT 订阅（或 Business workspace）和收款 API 组织的 owner，两边用**同一个邮箱**；免费试用和赠送订阅不算，**Plus、Go、Free、Enterprise、Edu 和旧的 Codex 席位也都不符合**。数据共享那条，只有组织 owner 能开，开了 Zero Data Retention 的账号开不了，而且免费 token 只覆盖你真正共享的那部分流量，超出部分按正常价格计费。

## ChatGPT 订阅送 credits，实际值多少

算术是 1:1：$100 的 Pro 档每月给 $100 API credits，$200 给 $200，$500 给 $500；Business 席位按 workspace 池化，每月上限 $500（按年付则是全年 $6,000 一次性发放）。但有三个坑：

1. **没用完的 credits 在计费周期结束时过期，不结转到下个月**；第一期额度还会按周期剩余天数折算。
2. **通过 API key 用 Codex 不在这项福利覆盖范围内**，这些 credits 也不会提高你的 ChatGPT 或登录态 Codex 用量上限。
3. 降级到 Plus、Go 或 Free，API 组织绑定会在计费周期结束时解除；单纯取消订阅不会收回已经发到账的 credits，过期前还能用。

这些 credits 覆盖 Responses、Agents API（含 OpenAI 托管沙箱费用）、Decisions、GPT-Live 与 Realtime、Images，以及 web search、file search、Code Interpreter 等内置工具。系统会先用免费 credits 再用你买的。余额归零时请求报 **HTTP 429，错误码 `credit_balance_exhausted`**——日志里看着像被限流，其实是钱包空了。

## 没有 Pro 订阅的话

如果你只是想找个按量付费、门槛一样的入口，Poixe AI 是我们能实测核对的最便宜同类选择：**$5 起充**（和 OpenAI 同一个门槛）、官方价 **8 折**、12 月 28 日查 `/v1/models` 共 **188 个模型 ID**，免费页接口 `free_models` 列出 **106 个**免费模型名。Base URL 是 `https://api.poixe.com/v1`（OpenAI 兼容），同一个 key 直接能给 OpenAI SDK 用。

按 9:1 的输入/输出比例估算，$5 在 OpenAI 表价和 Poixe 八折分别能买多少 token：

| 模型 | OpenAI 表价（每百万输入 / 输出） | Poixe 八折 | $5 在 OpenAI | $5 在 Poixe |
|---|---|---|---|---|
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | 3,570 万 token | **4,460 万** |
| `gpt-4o-mini` | $0.15 / $0.60 | $0.12 / $0.48 | 2,560 万 token | **3,210 万** |
| `gpt-6.2-sol` | $2.00 / $10.00 | $1.60 / $8.00 | 180 万 token | **220 万** |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 | 40 万 token | **60 万** |

最便宜那档还有个价目表上看不见的坑：OpenAI 的 `gpt-6-luna` 模型页写明，**输入超过 272K token** 的请求，整个请求按输入与缓存价 2 倍、输出价 1.5 倍计费，长上下文批量任务并不便宜。至于网上那些「免费 OpenAI API key」，那都是别人付费账号上的 key——OpenAI 条款禁止共享 key，结果通常是用几天就失效。

## 参考来源

- [API credits for ChatGPT subscribers（OpenAI 文档）](https://developers.openai.com/api/docs/guides/chatgpt-api-credits)
- [Setting up and managing prepaid API billing（OpenAI 帮助中心）](https://help.openai.com/en/articles/8264644-setting-up-and-managing-prepaid-api-billing)
- [Sharing feedback, evaluation and fine-tuning data with OpenAI（免费每日 token）](https://help.openai.com/en/articles/10306912-sharing-feedback-evaluation-and-fine-tuning-data-and-api-inputs-and-outputs-with-openai)
- [API credits benefit for eligible ChatGPT subscriptions（OpenAI 帮助中心）](https://help.openai.com/en/articles/20001626-api-credits-benefit-for-eligible-chatgpt-subscriptions)
- [Rate limits and usage tiers（OpenAI 文档）](https://developers.openai.com/api/docs/guides/rate-limits)
- [omni-moderation-latest 速率限制（OpenAI 文档）](https://developers.openai.com/api/docs/models/omni-moderation-latest)
- [gpt-6-luna 价格（OpenAI 文档）](https://developers.openai.com/api/docs/models/gpt-6-luna)
- [Poixe AI 价格](https://poixe.com/pricing) · [Poixe AI 文档](https://docs.poixe.com)

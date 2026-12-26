---
title: "Perplexity 给付费用户发了 10 万假日积分（约 1000 美元）：谁能领、能跑几个任务、1 月 2 日到期"
pubDatetime: 2026-12-26T08:30:00Z
modDatetime: 2026-12-26T08:30:00Z
description: "2026 年 12 月 24 日，Perplexity CEO Aravind Srinivas 在 X 宣布：给所有付费的 Mac App 和 CLI 用户发 10 万积分，半小时后补充 Windows App 用户也有。按官方 100 积分 = 1 美元折算约值 1000 美元的 Computer 用量，有效期到 2027 年 1 月 2 日 23:59（太平洋时间，北京时间 1 月 3 日 15:59）。附任务消耗表、套餐额度对比、扣减顺序、过期与自动充值规则。"
tags: [perplexity, free-credits, coding-agent, api-pricing, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/perplexity-holiday-credits-100000-cover.png"
---

![Perplexity 帮助中心 How credits work on Perplexity 页面，绿色提示框写着 Today, 100 credits equals $1](../../../assets/images/blog/perplexity-holiday-credits-100000-cover.png)

*Perplexity 帮助中心的积分说明页，截图于 2026-12-26。来源：perplexity.ai/help-center。*

事情的经过很短：**2026 年 12 月 24 日**，Perplexity CEO Aravind Srinivas 在 X 上发帖，说公司已经给**所有付费的 Perplexity Mac App 和 CLI 用户**发了 **10 万积分（100,000 credits）**，有效期到 **2027 年 1 月 2 日 23:59（太平洋时间）**。半小时后他补了一句：**Windows App 用户也有**。

按官方口径 **100 积分 = 1 美元**，这 10 万积分面值大约 **1000 美元**，只能在 Perplexity 的 Computer 里花。这批人基本都是最近一周才装上这个产品的：Perplexity for Engineering 12 月 17 日才在 Mac App 和 CLI 上线，Windows 版 12 月 22 日才补齐。

它不是现金，也不是 API 额度，这两点先记住。

## 关键信息与截止时间

| 项目 | 内容 |
|---|---|
| 宣布时间 | 2026-12-24 08:35（太平洋时间），X 账号 @AravSrinivas |
| 额度 | 100,000 积分 |
| 面值 | 约 1000 美元（官方换算 100 积分 = 1 美元） |
| 适用对象 | 付费的 Mac App、CLI（macOS/Linux）用户；CEO 追帖补充 Windows App 用户 |
| 截止 | 2027-01-02 23:59 PT，即北京时间 2027-01-03 15:59 |
| 在哪查 | Usage 页面的 Credits 一栏，或 CLI 里执行 `/usage` |

## 积分能花在哪

积分只被 **Perplexity Computer**（多步骤任务助手）消耗。Ask 搜索不扣积分；帮助中心写得很明确：只有在请求走 Computer 时才会出现积分提示，比如 Computer 任务或者 Comet Assistant 的 Work 模式。CLI 的编程会话属于 Computer 会话，所以这份假日额度对写代码的人是能直接用上的。

按 Perplexity 自己给的示例换算，10 万积分大约能干这些事：

| 任务类型 | 典型消耗（积分） | 10 万积分大约能跑 |
|---|---|---|
| 简单事实或定义 | 15–70 | 1400 次以上 |
| 多步骤研究报告 | 350–950 | 105–285 次 |
| 数据看板 | 2,400–9,800 | 10–41 次 |
| 整个应用或多日开发 | 15,000+ | 约 6 次 |

表格下面官方标注了：这些只是示例范围，不保证，实际消耗随任务复杂度变化。

![Perplexity 帮助中心 How much a task costs 表格，列出四类任务与典型积分范围](../../../assets/images/blog/perplexity-holiday-credits-100000-2.png)

*任务消耗示例表，截图于 2026-12-26。数字为 Perplexity 帮助中心自述。*

## 和套餐自带额度比有多大

| 套餐 | 每月积分 | 新用户一次性赠送 |
|---|---|---|
| Consumer Pro | 无月度积分，改送每周 Computer 用量（仅 Light 档可用） | 4,000，约 30 天过期 |
| Consumer Max | 10,000 / 月 | 35,000 |
| Enterprise Pro | 500 / 月 | 8,000 |
| Enterprise Max | 15,000 / 月 | 40,000 |

换句话说，这次送的 10 万积分，相当于把 Max 套餐**十个月**的自带额度放进一个九天窗口里。

## 会让人白丢额度的小字

- **不能变现。** 积分属于账号本人，不能转让、出售、退款，也不能换成现金，只能用于 Perplexity 内符合条件的功能。
- **Bonus 类积分在到期日的某个具体时刻失效**，不是当天结束。桌面浏览器打开 Usage 页面 → **More details** → **Expires on** 能看到日期，但不显示具体时间，所以别拖到最后一天。
- **扣减顺序**：付费 Consumer Pro 先扣每周自带的 Computer 用量，然后依次是 **Bonus**、月度 **Plan**、**Purchased**。Purchased 积分更耐用，但如果一年没用过 Computer 就会过期。
- **自动充值默认关闭。** 如果以前打开过，请注意触发线是 Pro 500 积分、Max 2,500 积分；不想假日额度用完后被自动扣款，现在去 Usage 页面关掉。
- **官方没有公布按档位的领取名单。** 公告只说「付费的 App 和 CLI 用户」，也没说新订阅能否拿到。想为了这 10 万积分去订阅的，先看自己账号的余额再决定。Enterprise 席位走的是另一套额度。

## 两个地方查余额

Usage 页面（`perplexity.ai/account/usage`）能看到 Bonus、Plan、Purchased 三种余额、过期日期和自动充值开关；CLI 里用 `/usage` 或 `perplexity computer usage`，数字一样。

## 如果你要的是 API 调用

这 10 万积分只在 Perplexity 里有意义。如果你真正需要的是按 token 调用那几款前沿模型（Claude、GPT、Gemini、DeepSeek 等），那是另一本账：**Poixe AI** 在 2026-12-26 的 `GET https://api.poixe.com/v1/models` 返回 **188 个模型 ID**，按官方标价 **0.8 折** 计费（同日 `price_v2` 查询），一把 key 通用 OpenAI、Anthropic、Gemini 三种协议的入口，OpenAI 兼容的 Base URL 是 `https://api.poixe.com/v1`。假日积分碰不到这本账，0.8 折也不会在 1 月 2 日过期。

## 参考来源

- [Aravind Srinivas 在 X，2026-12-24：给付费 Mac App 与 CLI 用户发 10 万积分](https://x.com/AravSrinivas/status/2136138812992725162)
- [Aravind Srinivas 在 X：「Available for Windows app users too!」](https://x.com/AravSrinivas/status/2136146558328643686)
- [Perplexity 帮助中心：How credits work on Perplexity](https://www.perplexity.ai/help-center/en/articles/13838041-how-credits-work-on-perplexity)（查于 2026-12-26）
- [Perplexity：Introducing Perplexity for Engineering（2026-12-17）](https://www.perplexity.ai/hub/blog/introducing-perplexity-for-engineering)
- [Perplexity 在 LinkedIn：Perplexity for Engineering is now on Windows（2026-12-22）](https://www.linkedin.com/posts/perplexity-ai_perplexity-for-engineering-is-now-on-windows-activity-7541209311478398976-Fgt0)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 `https://backend.poixe.com/api/tool/price_v2`（查于 2026-12-26），[Poixe 价格页](https://poixe.com/pricing)

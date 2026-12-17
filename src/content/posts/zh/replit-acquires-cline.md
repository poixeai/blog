---
title: "Replit 收购 Cline：ClinePass 和余额 2027 年 1 月 15 日停用，用自己的 API Key 继续跑 Cline"
pubDatetime: 2026-12-17T09:12:00Z
modDatetime: 2026-12-17T09:12:00Z
description: "2026 年 12 月 16 日 Replit 收购 Cline。Cline 继续以 Apache 2.0 开源，但新注册已关闭，Cline 余额和 ClinePass 将于 2027 年 1 月 15 日停用。附三个时间点、退款入口，以及把 Cline 换成自己 API Key 的三个配置项。"
tags: [cline, coding-agents, api-gateway, news]
draft: false
ogImage: "../../../assets/images/blog/replit-acquires-cline-cover.png"
---

![Cline 文档「Cline is joining Replit」页面的停用时间线](../../../assets/images/blog/replit-acquires-cline-cover.png)

*Cline 官方文档页，2026-12-17 抓取：2026 年 12 月 16 日关闭新注册，2027 年 1 月 15 日余额和 ClinePass 停用，2027 年 2 月 12 日前删除账号数据。来源：docs.cline.bot/joining-replit。*

**2026 年 12 月 16 日**，Replit 宣布收购开源编码 Agent 公司 Cline。Replit 称这是它第四次、也是规模最大的一次收购，Cline 全体团队立即加入，交易金额未披露。官方稿里给出的数字是：下载量超过 1500 万、日活跃用户超过 10 万，Samsung、SAP、Oracle 的工程团队都在用。

代码不会消失。Cline 继续以 Apache 2.0 开源，VS Code 插件、JetBrains 插件、CLI 和桌面端都在本地运行。**要消失的是它外面的付费服务**：Cline 账号、Cline 余额和 ClinePass。

## 什么时间变什么

Cline 文档把过渡拆成了三个时间点，这部分值得看两遍：

| 日期 | 会发生什么 |
|---|---|
| 2026-12-16 | 新账号注册关闭（老账号仍可登录）。不能再买 Cline 余额、开通 ClinePass 或创建组织；订阅自动续费和余额自动充值停止；Cline Cloud 任务弃用；未到期的 Cline Teams 自动退款。 |
| 2027-01-15 | Cline 余额和 ClinePass 停用。Cline 和 ClinePass 从各客户端的 provider 列表消失，用到它们的任务会中断并提示换 provider；登录和账号后台停止工作；Cline Desktop 的连接器（如 Gmail）停用。 |
| 2027-02-12 前 | 账号数据删除（法律等合规留存除外）。 |

Cline 公告里还有两个细节：余额和 ClinePass 可用到 2027 年 1 月 15 日；ClinePass 用户会拿到一张一个月免费 Replit Pro 优惠券。企业客户会被单独联系。退款走退款申请页，不要发邮件。

你的任务、历史、设置和已保存的 API Key 存在本机，不受影响。但**一定要把 Cline 更新到最新版**：新版会在界面里显示截止日期并帮你换 provider，旧版在 2027 年 1 月 15 日之后只会直接失败，连原因都不说。

## 1 月 15 日之后怎么办

Cline 文档给了三个替代内置账号的选项：OpenRouter、Vercel AI Gateway 和本地模型。换 provider 不会动你的任务历史、规则和 MCP 服务器。

![Cline 文档列出的 OpenRouter、Vercel AI Gateway 和本地模型三种选项](../../../assets/images/blog/replit-acquires-cline-2.png)

*同一页文档里的「Keep using Cline」表格：官方推荐的三个选项，并提醒换 provider 不影响任务历史、规则和 MCP 服务器。*

文档里其实还提了第四条路：手上有 Anthropic、OpenAI、Google Gemini「或其他厂商」的 Key，直接选对应 provider 粘贴就行。OpenAI 兼容的中转站就属于「其他」这一类，比如 Poixe AI。一个余额覆盖整个模型列表，每笔请求的实际扣费在控制台日志里看得到。

## 把 Cline 换到自己的 Key

Cline 的 **OpenAI Compatible** provider 只要三个字段，IDE 插件、CLI 和桌面端都一样：

| 字段 | 填什么 |
|---|---|
| Base URL | `https://api.poixe.com/v1` |
| API key | `poixe.com/token` 生成的 token |
| Model ID | `gpt-5.3-codex`、`claude-sonnet-5-5`、`gpt-5.1-codex-mini`、`gpt-5-nano` 等 |

模型 ID 要比平时更仔细：Cline 你填什么就发什么，先拿 `GET https://api.poixe.com/v1/models` 对一下（2026-12-17 实测 186 个 ID）。同一个 Key 支持 Chat Completions、Responses 和 Anthropic Messages，所有付费模型按 **8.0 折** 计费（官方美元标价 × 0.8），起充 $5。

迁移前可以用这几个折算后的单价做决定（每百万 tokens 输入 / 输出，2026-12-17 核对）：

- `gpt-5-nano` — $0.04 / $0.32
- `gpt-5.1-codex-mini` — $0.20 / $1.60
- `gpt-5.3-codex` — $1.40 / $11.20
- `claude-sonnet-5-5` — $1.60 / $8.00

对比一下，ClinePass 是 $9.99/月 的固定订阅（面向精选开源模型）。如果你的用量以零星小改为主，nano 或 codex-mini 档的 API Key 一个月远低于这个数；如果天天用旗舰模型长会话，那就未必了。

## 1 月 15 日前的小清单

1. 先把 Cline 更新到最新版，让客户端知道这次变动。
2. 把剩下的 Cline 余额用掉，或用不完就按文档去申请退款。
3. 配好下一个 provider：已有厂商的 Key、中转站的 Key，或者本地模型（Cline 文档说最小的推荐本地模型约需 10 GB 内存，最全能的那个约 23 GB）。
4. 1 月 15 日之后买不了余额了，临近截止别掐点。
5. Cline Teams 用户注意：在用的套餐已自动退款，但套餐本身能用到 2027 年 1 月 15 日。

开源仓库还在 github.com/cline/cline，Apache 2.0。Agent 活下来了，账号没有。

## 参考来源

- Replit 新闻稿 — Replit Acquires Cline（2026-12-16）：https://replit.com/news/replit-acquires-cline
- Cline 文档 — Cline is joining Replit（时间线、替代 provider、数据）：https://docs.cline.bot/joining-replit
- Cline 公告 — Cline is joining Replit（问答、退款、ClinePass 优惠券）：https://cline.bot/announcement
- Cline 文档 — OpenAI Compatible provider：https://docs.cline.bot/provider-config/openai-compatible
- Cline 文档 — ClinePass（$9.99/月，正在停用）：https://docs.cline.bot/getting-started/clinepass
- Poixe AI 文档 — Base URL：https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI 价格页（8.0 折）：https://poixe.com/pricing
- 模型列表：https://api.poixe.com/v1/models（186 个，2026-12-17 实测）

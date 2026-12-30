---
title: "Claude 拒退 10 万美元？Taelin 的帖子、Anthropic 退款规则原文，以及 10 万美元能买什么（2026 年 12 月）"
pubDatetime: 2026-12-30T14:50:00Z
modDatetime: 2026-12-30T14:50:00Z
description: "Victor Taelin 说 Anthropic 不肯退他买年度 Claude 套餐的 10 万美元，因为 Opus 5.6 之后他的研究提示词全被拒。他的帖子能证实什么、不能证实什么，Anthropic 帮助中心与消费者条款里的退款原文，预付费 API credits 一年过期，以及 10 万美元按官网价能买多少。"
tags: [anthropic, claude, refund-policy, news, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-refund-100k-cover.png"
---

![OfficeChai 2026 年 12 月 30 日的报道标题：Bend 语言作者 Victor Taelin 称 Anthropic 封了他的 AI 研究却拒退 10 万美元](../../../assets/images/blog/claude-refund-100k-cover.png)

*OfficeChai 12 月 30 日的报道，文中直接引用了 Taelin 的 X 帖子。截图于 2026-12-30。*

2026 年 12 月 30 日，Higher Order Company 创始人、Bend 编程语言作者 Victor Taelin 在 X 上发帖，说 Anthropic 拒绝退还他为了用 Claude 做 AI 研究付的 10 万美元：

> "So, Anthropic just refused to refund the $100k I paid to use Claude for my AI research. They decided to ban AI prompts *after* I subscribed. All my research prompts are refused now. So I paid $100k for a service they simply stopped providing, and they keep the money. WTF?"

这条帖子热度不低。30 日 22:20（北京时间）用 fxtwitter API 拉取时，发布约 14 小时的帖子显示 **40,250 个赞、2,303 次转发、2,663,988 次浏览**。他在后续回复里直接 @AnthropicAI 说："如果你们不想提供服务，能不能把钱退给我，我去付给愿意做的服务商？" 随后补了一句 "（或者继续提供服务，两种都行！）"。

更早的 **12 月 23 日**，他在回复 @yacineMTB 时已经写过："我在要求退我的 10 万美元年度套餐（$100k yearly plan）"。截至发稿，Anthropic 没有公开回应这条帖子。

## 能证实什么，不能证实什么

| 说法 | 依据 |
|---|---|
| 付了 10 万美元，退款被拒 | 他本人 30 日的主帖和 23 日的回复 |
| 这 10 万美元是年度套餐 | 他 23 日回复里的一句 "my $100k yearly plan" |
| 他给团队买了席位、大约一个月后限制生效、Anthropic 员工曾说他的工作不受影响、他买的是旗舰模型而非旧的回退模型 | 他后来的回复，由 i10X News 转述；我们没有看到原回复和退款邮件 |
| 这笔钱买的是订阅席位、API credits 还是企业合同 | 未公开。Digg 指出他没说明，被问到是 API key 还是订阅时也没有回答 |
| Anthropic 的回应 | 截至 12 月 30 日 14:20 UTC 没有公开回应 |

所以这是一位用户的账单纠纷个人叙述。下面这些政策事实，则全部来自 Anthropic 自己的页面。

## Anthropic 这个月改了什么

| 时间 | 事件 |
|---|---|
| 12 月 18 日 | 联合创始人 Sam McCandlish 宣布：**下一代 Opus 会封掉 LLM 预训练研究**——预训练数据、分词器、模型架构、优化器、scaling，所有模型规模 |
| 12 月 21 日 | Claude Opus 5.6 和 Sonnet 5.6 发布，预训练分类器同时上线。在 Anthropic 自家应用里，被拦的请求会提示并回退到旧模型（Opus 5.5）；API 开发者要自己开启回退。Anthropic 估计受影响会话**不到 0.1%**；Sonnet 5.6 不带这个预训练分类器 |
| 12 月 30 日 | Taelin 说退款被拒，帖子浏览过 260 万 |

Anthropic 说过这些拦截对所有用户默认生效，企业客户也无法通过合同条款、API 设置或 system prompt 关掉。

## Anthropic 的退款规则原文

Claude 帮助中心《Request a refund for a paid Claude plan》（12 月 22 日更新）开头就是这句：

> "Except as expressly provided in our Consumer Terms of Service, where required by law, or in cases of fraud, **all payments are non-refundable**."

剩下的内容是一串很窄的例外：

| 情形 | 政策原文怎么说 |
|---|---|
| 普通付费套餐 | 除消费者条款、当地法律或反欺诈规定另有要求外，不予退款 |
| 欧洲经济区 / 英国用户 | 购买后 14 天内可在 Settings 里申请退款，按使用量折算 |
| 从 Pro/Max/Ultra 原地升级到 Team | 个人订阅自动取消，未用完的计费周期按比例退款 |
| usage credits（套餐加购额度） | "Usage credit purchases are non-refundable, including when you cancel your subscription or delete your account"；只在升 Team、账号迁移、域名认领截止这类账号变动时退未用部分 |
| 预付费 API credits | 不退款，且购买一年后过期 |
| 在 App Store 付款 | 只能找 Apple，Anthropic 客服无法退 |
| 申请退款本身 | 不会取消订阅，两步要分开做 |

**Consumer Terms of Service**（2025 年 10 月 8 日生效，仍是官网现行版本）第 6 节写的是同一句话，还多了一句关键的话：取消订阅后"费用不退，但服务会用完你已经付过的那一期"。巴西、墨西哥、韩国、台湾用户依法享有 7 天无理由取消权。

![Anthropic Consumer Terms of Service 第 6 节：Except as expressly provided in these Terms or where required by law, all payments are non-refundable](../../../assets/images/blog/claude-refund-100k-2.png)

*Anthropic 消费者条款第 6 页，2026-12-30 查阅：all payments are non-refundable。*

## 10 万美元的算术

Taelin 没说这 10 万美元买的是什么，所以下面只是量级换算，不代表谁该退多少：

| 假设 | 折算结果 |
|---|---|
| 10 万美元平摊 12 个月 | 每月 8,333 美元；用了一个月还剩约 91,667 美元 |
| 按 Ultra 每月 200 美元 | 500 个席位月，约等于 41 个席位用一年 |
| 按 Team Premium 年付每席位每月 100 美元 | 1,000 个席位月，约等于 83 个席位用一年 |

这里的官网价取自 12 月 28 日 Anthropic 定价页。10 万美元的年度套餐是团队席位级的采购，不是一个人的订阅——所以退款争议的重点不是每月 20 美元，而是合同写了什么。

## 如果你通过 API 调 Claude

- **被拦的模型和它的回退目标都在 Poixe 上。** 12 月 30 日拉取的模型列表共 188 个 ID，其中既有 `claude-opus-5-6`，也有回退目标 `claude-opus-5-5`。两者官方标价都是每百万 token 输入 4 美元、输出 20 美元；Poixe 打 8 折后是**输入 $3.20、输出 $16、缓存读 $0.16**。`claude-sonnet-5-6` 是 $1.60 / $8。
- **被拒不是请求失败。** Anthropic API 会返回 HTTP 200 和 `stop_reason: "refusal"`，处理方式我们之前写过[《Claude Opus 5.6 Refusals》](https://poixeai.github.io/blog/posts/zh/claude-opus-5-6-refusals-mitnc/)一文。Anthropic 应用里的自动回退，和 API 上的 server-side fallback 不是同一个开关，后者是 beta，要主动开启。
- **预付费才是没有退路的那部分。** 按 Anthropic 的规则，预付费 credits 不退款且一年过期；消费者条款则说取消订阅钱不退。如果厂商能随时改变模型肯做哪些活，按月付或按量付是买方仅有的缓冲。
- **争议在条款，不在技术。** Opus 5.5 仍然能回答预训练问题；投诉的点是买的是旗舰套餐，结果这块活被交给旧模型或被拒。

## 参考来源

- Victor Taelin 在 X（2026-12-30）：https://x.com/VictorTaelin/status/2138069426578805175（互动数据经 api.fxtwitter.com 读取，2026-12-30 14:20 UTC）
- Victor Taelin 在 X（2026-12-23）：https://x.com/VictorTaelin/status/2135546279501410416
- Anthropic，*Expanding our safeguards on AI research*（2026-12-18）：https://www.anthropic.com/news/expanding-safeguards-ai-research
- Claude Help Center，*Request a refund for a paid Claude plan*（2026-12-22 更新）：https://support.claude.com/en/articles/12386328-request-a-refund-for-a-paid-claude-plan
- Claude Help Center，*How do I pay for my Claude API usage?*：https://support.claude.com/en/articles/8977456-how-do-i-pay-for-my-claude-api-usage
- Anthropic，*Consumer Terms of Service*（2025-10-08 生效）：https://www.anthropic.com/legal/consumer-terms
- OfficeChai，*Bend Creator Victor Taelin Says Anthropic Won't Refund $100,000…*（2026-12-30）：https://officechai.com/ai/bend-creator-victor-taelin-says-anthropic-wont-refund-100000-he-paid-for-claude-after-it-blocked-his-ai-research/
- i10X News，*Claude Refund Rules After Anthropic Blocks AI Research*（2026-12-30）：https://i10x.ai/news/claude-refund-rules-anthropic-ai-research-safeguards-taelin
- Poixe AI 模型列表与价格端点：https://api.poixe.com/v1/models、https://backend.poixe.com/api/tool/price_v2（2026-12-30 查询）

---
title: "OpenRouter 榜单 2026 年 12 月：DeepSeek V4.1 Flash 一周 110T tokens 登顶，《State of AI 2026》数据解读"
pubDatetime: 2026-12-21T15:15:00Z
modDatetime: 2026-12-21T15:15:00Z
description: "OpenRouter 实时排行榜（截至 2026-12-20）里 DeepSeek V4.1 Flash 1214 以每周 110.1T tokens 排第一，第二三名还是 DeepSeek。年度报告《State of AI 2026》的数据：全年 3.13 千万亿 tokens、79% 来自 agent、开源权重模型占 78% 流量但闭源模型仍拿走大部分花费，以及这些头部模型在 Poixe AI 上的 8 折价格。"
tags: [openrouter, llm-api, rankings, deepseek, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openrouter-rankings-state-of-ai-2026-cover.png"
---

![OpenRouter《State of AI 2026》报告封面：一项基于 3.1 千万亿 tokens 的研究](../../../assets/images/blog/openrouter-rankings-state-of-ai-2026-cover.png)

*OpenRouter《State of AI 2026》报告封面。报告覆盖 2025 年 12 月到 2026 年 11 月的 3.13 千万亿 tokens、2,090 亿次请求。图片：OpenRouter。*

OpenRouter 公开的两份数据回答的是两个问题。**排行榜页面**看的是「这周谁在吃 token」，**《State of AI 2026》报告**看的是全年：3.13 千万亿 tokens。合起来读结论很具体：便宜的中国开源权重模型拿走了量，钱的大头还在闭源模型那边。

## 本周 OpenRouter 榜单

经 OpenRouter 处理的每周 tokens，快照时间 **2026-12-21**（用量数据截至 2026 年 12 月 20 日）：

| 排名 | 模型 | 厂商 | 每周 tokens |
|---|---|---|---|
| 1 | DeepSeek V4.1 Flash 1214 | DeepSeek | **110.1T** |
| 2 | DeepSeek V4.1 Flash 1017 | DeepSeek | 50.7T |
| 3 | DeepSeek V4.1 Flash | DeepSeek | 11.6T |
| 4 | Muse Ember 1.1（免费） | Meta | 9.6T |
| 5 | GLM 5.3 Flash | 智谱 Z.ai | 9.2T |
| 6 | Claude Opus 5.5 | Anthropic | 8.9T |
| 7 | GPT-6 Luna | OpenAI | 8.4T |
| 8 | Hy4 flash | 腾讯 | 6.3T |
| 9 | Kimi K3.1 Pro | 月之暗面 | 4.8T |
| 10 | Jev 1.13 | Typesafe | 4.2T |

![OpenRouter AI Model Rankings 页面截图：Top Models 柱状图和 LLM Leaderboard，2026-12-21 抓取](../../../assets/images/blog/openrouter-rankings-state-of-ai-2026-2.png)

*OpenRouter 的 AI Model Rankings 页面，2026-12-21 抓取（用量截至 12 月 20 日）：DeepSeek V4.1 Flash 1214 为 110T tokens，上一版 1017 为 50.7T，Claude Opus 5.5 为 8.91T，GPT-6 Luna 为 8.42T。*

三个 DeepSeek Flash 条目加起来是**每周 172.4T tokens**，前十名合计 **223.8T**。比名次更值得看的是两个细节：12 月 14 日刚发布的 `1214` 快照，一周内就拿走了 DeepSeek Flash 流量的约三分之二（110.1 / 172.4 ≈ 64%）；而**一个免费的模型**（Muse Ember 1.1）就排在第 4——说明 token 榜里免费额度贡献的流量相当大。

## 《State of AI 2026》年度数字

| 指标 | 2025 年底 | 2026 年 11 月 |
|---|---|---|
| 每周 tokens | 5.4T（2025-12-01 那周） | 250T（最后一个完整周） |
| 全年 tokens | 127T（上一年） | 3.13 千万亿（25 倍） |
| 花费 | — | 9 倍 |
| 付费 token 均价 | — | 下降 84%（1 月 → 11 月下旬） |
| agent 密钥占 tokens | 19% | 79% |
| agent 密钥占花费 | 约 20% | 54% |
| 平均请求大小 | agent 是人类 11 倍 | 86,200 vs 约 3,500 tokens（24 倍） |
| agent 输入走缓存比例 | 55% | 91% |
| 开源权重模型占 tokens | 31% | 78%（11 月 23 日那周） |
| 推理服务商数量 | 78 | 131 |

里面三行就能解释这一年。**Agent 成了主要客户**：2 月 2 日那周，agent 密钥的 token 量首次超过人类，到 11 月占到 79% 的 tokens、54% 的花费，但只发出 21% 的请求。**开源权重拿量不拿钱**：11 月下旬占 78% 的 tokens，但 OpenRouter 说闭源模型仍拿走每一美元里的近四分之三。**价格崩了**：从 1 月初到 11 月下旬，付费 tokens 涨了 52 倍、付费花费只涨了 8.4 倍，平均每 token 价格降了 84%。

请求级的数据里藏着缓存这笔账。agent 单次请求的 token 量是人类的 24 倍，重复读上下文的成本最大——到 11 月，agent 输入 token 的 91% 由缓存提供，一年前是 55%。OpenRouter 给出的均值：未命中缓存的输入 token 成本约为缓存的 **8 倍**，输出 token 约为输入 token 的 **28 倍**。

## 花钱那一侧谁在领先

2026 年 10 月各模型厂商的 tokens 份额：DeepSeek 30.6%、其他 12.8%、Z.ai 10.6%、OpenAI 9.9%、Anthropic 7.3%、腾讯 6.1%、小米 6.0%、NVIDIA 4.4%、阶跃星辰 3.8%、Google 3.7%、MiniMax 3.1%、Meta 1.7%。

编程是闭源厂商还在守的那块地。Claude 在 **52 周里的 44 周**拿下编程花费第一，但份额一直在缩：1 月中 Opus 4.5 占编程花费的 74%，到 11 月 23 日那周榜首 Gemini 4 Neon 只剩 17%。对照 10 月 1 日到 11 月 30 日的「软件实现」任务（花费最大的一类）：DeepSeek V4.1 Flash 1017 拿走 33% 的 tokens，而 Claude Opus 5.5 只占 3.5% 的 tokens 却拿走 **27% 的花费**——这一行就是整份报告的缩影。

## 这些头部模型在 Poixe AI 上多少钱

Poixe AI 2026-12-21 价格快照，`default` 路由，美元/百万 tokens，list → 8 折后：

| OpenRouter 排名 | 模型 | Poixe ID | list 输入 / 输出 | Poixe 输入 / 输出 |
|---|---|---|---|---|
| 1 | DeepSeek V4.1 Flash 1214 | `deepseek-flash` | $0.2985 / $1.194 | $0.239 / $0.955 |
| 6 | Claude Opus 5.5 | `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |
| 7 | GPT-6 Luna | `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 |
| 9 | Kimi K3.1 Pro | 未上架（Poixe 是 `kimi-k3`） | — | `kimi-k3` 为 $2.35 / $11.77 |

榜单上其余条目，要么是同一个 DeepSeek 模型的早期快照（第 2、3 名），要么截至当晚不在 Poixe 的 **186 个模型 ID** 里：Muse Ember 1.1、GLM 5.3 Flash、Hy4 flash、Jev 1.13、Kimi K3.1 Pro。Poixe 的 `deepseek-flash` 别名跟的就是 DeepSeek 官方同名模型（V4.1 Flash 1214 用的 ID 就是 `deepseek-flash`），所以榜单第一和 Poixe 上这个别名是同一个模型。不过 OpenRouter 6 月的报告写最便宜的 V4 Flash 端点只要 **$0.09 输入 / $0.18 输出**，Poixe 的 $0.239 / $0.955 明显更贵——如果只调 V4 Flash，先比一下 DeepSeek 直连再判断中转是不是更便宜。Poixe 其余模型按官方 list 价 × 0.8 计费，186 个模型里约 106 个在免费池，最低 $5 起充。

## 看这些数字要注意

- OpenRouter 的数据只是单一平台的流量，不是整个市场，且为平台自报、无第三方审计。
- 「tokens」和「花费」是两套榜单，免费模型进前五会把 token 量抬高但不带来收入。
- agent / 人类是按 API key 做的七信号分类，人手动看着一个 agent key 也算 agent。
- 以上价格和排名都是 2026-12-21 的快照，每周都在变。

## 参考来源

- OpenRouter — LLM Rankings（实时榜，用量截至 2026-12-20）：https://openrouter.ai/rankings
- OpenRouter — State of AI 2026（Peter Walker），3.13 千万亿 tokens：https://openrouter.ai/state-of-ai/2026
- OpenRouter — DeepSeek V4 Is Earning Agentic Token Share（V4 采用曲线背景）：https://openrouter.ai/blog/insights/deepseek-v4-adoption/
- Poixe AI — 2026-12-21 查询的模型列表与 `price_v2` 快照：https://api.poixe.com/v1/models 、https://backend.poixe.com/api/tool/price_v2
- Poixe AI — 价格与模型命名文档：https://poixe.com/pricing 、https://docs.poixe.com/cn/api-reference/introduction/model-naming

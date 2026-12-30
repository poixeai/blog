---
title: "Suno API 价格（2026 年 12 月实测）：官方没有公开价目，第三方接口 $0.06 一次起，Lyria 4 $0.10 一首"
pubDatetime: 2026-12-30T23:12:00Z
modDatetime: 2026-12-30T23:12:00Z
description: "搜 Suno API 价格会看到 $0.06 到 $0.29 互相打架的数字：Suno 官方 suno.com/pricing 完全没有 API 这一栏，platform.suno.com 打开只有登录页。本文把官方订阅价、六家第三方 Suno API 每次请求的价格、以及官方可查的替代（Lyria 4 $0.10 一首、快乐虾米 2.0 ¥0.2 一首）列清楚。"
tags: [suno, music-generation, api-pricing, 中转]
draft: false
ogImage: "../../../assets/images/blog/suno-api-pricing-cover.png"
---

![Suno 定价页的 Free、Pro、Premier、Platinum 四档](../../../assets/images/blog/suno-api-pricing-cover.png)

*图：suno.com/pricing，截图时 Annual 处于选中状态（2026-12-31 实测）。四档订阅都不含 API 权限。*

搜「Suno API 价格」会看到一堆互相打架的数字，从 $0.06 到 $0.29 都有。原因很简单：**Suno 官方没有公布 API 价目表**。它的订阅页根本没有 API 这一栏，它的开发者平台打开只有登录页。网上流传的价格，全部来自第三方转卖商。

下面是 2026 年 12 月 31 日逐个核对后的口径。

## Suno 到底有没有官方 API？

有，但不是 OpenAI 那种自助开通。`platform.suno.com` 现在的标语就是「Make music with the Suno API —— 一句话生成原曲、翻唱、混搭，Suno 的音乐生成引擎包在一个 REST API 里」。不登录的话，你能读到的就只有这一句话。

![Suno Platform 登录页：用 Google 账号或邮箱验证码登录管理 API 账号](../../../assets/images/blog/suno-api-pricing-2.png)

*图：platform.suno.com（2026-12-31 实测），/docs、/pricing 等路径全部跳回这个登录页。*

我们 12 月 31 日实测了 `/`、`/docs`、`/pricing`、`/models`、`/api/overview`、`/llms.txt` 六个地址，返回的都是同一个登录页（Google 账号或邮箱验证码）。没有公开文档、没有公开模型清单、没有公开价格。12 月几家第三方指南还把它描述成「邀请制合作方测试」，现在的具体准入规则，不登录看不到；但可以确定的是：**买 Suno 订阅不会给你 API Key**。

## Suno 自己的订阅价（不是 API 价）

这些数字是真的、官网上能读到的，也是误传的主要来源——很多人把订阅套餐当成 API 价格。

| 套餐 | 月付 | 年付折后 | 每月积分 | 每月下载 | 商用授权 |
|---|---|---|---|---|---|
| Free | $0 | $0 | 每天 50 积分 | 无 | 无 |
| Pro | $10 | $8（$96/年） | 2,500 | 20 首 | 有 |
| Premier | $30 | $24（$288/年） | 10,000 | 60 首 | 有 |
| Platinum | $120 | $100（$1,200/年） | 15,000（+20,000 视觉积分） | 120 首 | 有 |

Suno 帮助中心口径是 Free 每天 50 积分大约做 10 首歌，也就是一首约 5 积分。用下载数一除，订阅的真实单曲成本就出来了：Pro 每月 20 首下载 ≈ **$0.50/首**，Premier 60 首也是 ≈ $0.50/首。而且每月积分当月清零，不能转为 API 额度，也不能从代码里调用。

## 第三方「Suno API」的实际收费

搜索结果里的数字基本都出自这部分。麻烦在于各家计费单位不一样：按完成请求、按生成次数、按返回曲目。下表全部是各家自己公布的价，2026-12-31 核对：

| 渠道 | 价格 | 计费单位 | 备注 |
|---|---|---|---|
| reAPI | $0.06 | 每次完成请求 | 返回 2 个 take；60 积分，1 积分=$0.001；19 个异步操作 |
| SunoAPI.com | $0.1111 | 每次请求 | $20 积分包 = 3,600 积分 = 180 次 |
| SunoAPI.com（月付） | $0.10 | 每次请求 | $20/月 = 4,000 积分；年付 $192 = $0.08/次 |
| BeatAPI | $0.10 | 每次调用 | suno-v6 / v6-mini / v6-wild 同价，1–2 首 |
| MusicAPI | $0.11–$0.30 | 每次生成 | 每次 15 积分，单价随档位变化 |
| Apiframe / EvoLink / Atlas Cloud / CometAPI | $0.11 / $0.118 / $0.132+ / $0.144 | 每次调用 | 出自 BeatAPI 的横向对比表 |

BeatAPI 把增值项也列了出来，这块最容易超预算：`replace_section` $0.042、双轨分离 $0.084、12 轨分离 $0.42、WAV 与歌词 $0.0033。reAPI 的 19 个操作单独定价（生成或 `suno-speech` 都是 $0.06，音效扣 13 积分约 $0.013）。最低的 $0.06 一次出两首，**折合每首 $0.03**——前提是两个 take 都能用。

## 官方能查价的替代品

如果你要的是一个价格公开、中间不隔转卖商的音乐模型，现在有两个：

- **Google Lyria 4**（`lyria-4`，Gemini API）：**$0.10 一首**，按请求计费，每次编辑也算一次请求；没有免费层。48 kHz 立体声，最长 5 分钟。
- **阿里快乐虾米 2.0（HappyShrimp）**：Qwen AI 平台 **¥0.2 一首**，带参考音频 ¥0.4，最长 10 分钟（2026-12-25 上线）。

这两家都有公开文档，不需要去信一个匿名「Suno API」转卖商的 SLA。

## 价格表里不会写的坑

1. **转卖渠道没有 Suno 的 SLA。** 转卖商自己也说明走的是非官方或测试通道，没有版权兜底。做原型可以，商用要自己权衡。
2. **按次 ≠ 按首。** 一次生成常返回 1–2 首，重抽算新的一次，分离和 WAV 还要单独计费。$0.06 看着便宜，套上 12 轨分离就不是这个价了。
3. **订阅积分不能变 API 积分。** 计费单位不同，过期规则也不同。
4. **全是异步接口。** 都是提交任务再轮询；重试和幂等键要提前设计，失败任务可能退款也可能只是占用额度。

## 能通过 Poixe 这类中转调用 Suno 吗？

2026 年 12 月 31 日实测：Poixe AI 的 `/v1/models` 返回 **188 个模型**，里面没有 Suno、Lyria、快乐虾米的任何 ID，所以音乐生成目前不在这个网关的清单里。它的官方价 8.0 折和免费额度覆盖的是文本、编程和图片；做音乐项目，生成部分得直接找 Google、阿里或者上面的转卖渠道，文本那部分（歌词、提示词、元数据）再走便宜的 key。

## 参考来源

- Suno 定价页 — https://suno.com/pricing（2026-12-31 核对）
- Suno Platform 登录页 — https://platform.suno.com（2026-12-31 实测）
- reAPI Suno API 定价 — https://reapi.ai/blog/suno-api-pricing（2026-11 更新）
- BeatAPI Suno API 定价 — https://beatapi.io/blog/suno-api-pricing（2026-12-23 更新）
- SunoAPI.com 定价 — https://sunoapi.com/pricing（2026-12-31 核对）
- MusicAPI Suno API 定价 — https://musicapi.ai/suno-api-pricing（2026-12-31 核对）
- Gemini API 定价（Lyria 4） — https://ai.google.dev/gemini-api/docs/pricing（2026-12-31 核对）
- Poixe AI 模型列表 — https://api.poixe.com/v1/models（188 个模型，2026-12-31）

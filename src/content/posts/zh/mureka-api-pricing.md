---
title: "Mureka API 价格：每首歌 $0.03–$0.50，最低充 $10，一次请求默认出 2 首（12 月 31 日实测）"
pubDatetime: 2026-12-31T04:10:00Z
modDatetime: 2026-12-31T04:10:00Z
description: "Mureka 把 API 价目表全公开了：V7.6 每首歌 $0.03、O2/V8/V9 $0.045、V9.5/V9.6 $0.15，prompt 直接生成 $0.30–$0.50。充值 $10 起（1 并发）到 $30,000（150 并发），按单次充值算、不累计；默认一次请求生成 2 首。12 月 31 日在 platform.mureka.ai 逐项核过。"
tags: [mureka, music-api, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/mureka-api-pricing-cover.png"
---

![Mureka API 价格表：lyrics to song 按模型分别 $0.03、$0.045、$0.15 每首](../../../assets/images/blog/mureka-api-pricing-cover.png)

*图：platform.mureka.ai/pricing 的 Song Generation 价目表（2026 年 12 月 31 日核对）。*

音乐生成 API 大多把价格藏在登录墙后面（Suno 就是），Mureka 反过来，`platform.mureka.ai/pricing` 把每个接口、每个模型的美元单价都列出来了。但有一件事它没有明说：**计费按“首”，而一次请求默认出 2 首**，另外你的并发数取决于单次充值金额，不是累计充值。

下面是 12 月 31 日核过的完整价目表。

## Mureka API 价格表（官方，按首计费）

| 接口 | 模型 | 价格 |
|---|---|---|
| 歌词生成歌曲 | V7.6 | $0.03 / 首 |
| 歌词生成歌曲 | O2、V8、V9 | $0.045 / 首 |
| 歌词生成歌曲 | V9.5、V9.6 | $0.15 / 首 |
| Prompt 直接生成歌曲 | V7.6、O2、V8、V9 | $0.30 / 首 |
| Prompt 直接生成歌曲 | V9.5、V9.6 | $0.50 / 首 |
| 纯音乐 BGM | V7.6 / V8、V9 / V9.5、V9.6 | $0.03 / $0.045 / $0.15 每首 |
| Soundtrack（图片/视频配乐） | V7.6、V8、V9、V9.5 | $0.10 / 首 |
| 只生成歌词 | lyric model | $0.009 / 套，$0.002 / 句 |
| 续写歌曲（Extend） | V7.6 / V8 | $0.036 / $0.10 每首 |
| Remix | V8 / V9.5 | $0.20 / $0.50 每首 |
| 局部改写（Region editing） | V8 | $0.10 / 首 |
| 单轨伴奏 | V8 | $0.09 / 首 |
| 识别 / 描述歌曲 | — / analysis model | $0.01 / $0.10 每首 |
| 扒谱（Music Transcription） | transcribe model | $0.20 / 首 |

真正让账单失控的是加项：分轨导出每首 $0.06（5 轨）、$0.20（人声 + 伴奏）或 $0.70（12 轨）；音色克隆标价 $5 与 $3.5 每音色；MIDI 演唱 $1.50/分钟（$0.025/秒）；TTS $4.90/小时；SkyAudio（对白 + 音乐 + 音效）$9/小时（$0.0025/秒）；音乐视频按**输出秒数**计费，$0.013–$0.62 每秒，一条 30 秒的 MV 可能比一百首歌还贵。

## 一次请求到底花多少钱

价目表每个歌曲线路底下都写着同一句：*“Generate up to 3 songs per time (Default is 2)”*。默认值就是坑点。V9.5 上不传 `n`，一次歌词生成请求会出 2 首：$0.15 × 2 = **$0.30 一次**。同理 V9 是 $0.09、V7.6 是 $0.06、V9.5 的 prompt 直接生成是 $1.00 一次。只要一首就显式传 `n`。

时长默认自动；只有 V9.5 / V9.6 支持指定 2–5 分钟（`duration` 参数，11 月 17 日 changelog）。值超范围、或者在不支持的模型上传了 `duration`，接口返回 HTTP 400，不建任务也不扣费。

## 充值档位就是并发数

没有月付订阅，只有买额度；单次购买金额决定同时能跑几个生成任务。

| 单次充值 | 并发请求数 |
|---|---|
| $10（TRIAL，每账号一次） | 1 |
| $1,000 | 5 |
| $3,000 | 15 |
| $5,000 | 25 |
| $30,000 | 150 |

官方购买说明写得很清楚：并发**按每次购买算，不累计**——连买 5 次 $1,000 还是 5 并发，不是 25。额度从最后一次充值起 12 个月有效，再次充值会把全部余额的有效期一起顺延；不退款；API 平台和 Mureka 网站会员是两套计费，网站会员的积分在 API 侧不能用。

## Mureka API key 怎么拿、第一条 curl

控制台 **API Keys** 里建 key；base URL 是 `https://api.mureka.ai`，Bearer 鉴权，生成是异步任务：先建任务再查结果。

```bash
curl https://api.mureka.ai/v1/song/generate \
  -H "Authorization: Bearer $MUREKA_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"lyrics":"[Verse]\n...","model":"auto","prompt":"r&b, slow, passionate, male vocal"}'
```

返回是 `{id, created_at, model, status, trace_id}`，`status` 为 `preparing`。文档价目表上的 V7.6、O2、V9.5 对应 API 里的 `mureka-7.6`、`mureka-o2`、`mureka-9.5`，示例里 `model` 也可以写 `"auto"`。想在 coding agent 里直接调用，官方给了技能包：`npx skills add Mureka-ai/mureka-skills -g --skill '*'`。

![Mureka API quickstart 页面：base URL、Bearer 鉴权与 /v1/song/generate 的 curl 示例](../../../assets/images/blog/mureka-api-pricing-2.png)

*图：platform.mureka.ai/docs/en/quickstart.html（2026 年 12 月 31 日）。*

## 价目表没写的坑

- **地区封锁**：错误码页把 `403 Forbidden` 单列为“从不受支持的地区访问 API”，和 key 无效不是一回事。遇到 403 先换网络再怀疑 token。
- **两种 429**：一种是超过并发限制，一种是额度用完，状态码相同、解法相反。
- **Remix 默认模型变了**：2026 年 11 月 12 日起，不传 `model` 的 Remix 请求默认走 `mureka-9.5`（$0.50/首），要继续用 $0.20 的 V8 得显式写 `"model": "mureka-8"`。
- **不退款 + 12 个月时钟**：FAQ 明确写了额度 12 个月过期、过期不退；但付费 API 调用的生成内容带完整商用授权。
- **文档示例的 model 名不统一**：quickstart 返回示例里还是 `mureka-6`，以 changelog 的 `mureka-7.6 / mureka-o2 / mureka-8 / mureka-9 / mureka-9.5 / mureka-9.6` 为准。

## Poixe 上能调 Mureka 吗？

不能。Poixe 的 `/v1/models` 共 188 个模型 ID（12 月 31 日查），没有任何音乐模型——它是文本/图像/语音的 LLM 网关（官方价 8 折、$5 起充），不做音乐 API 转售，所以音乐这条线还得直接付给 Mureka。

Poixe 能接的是链路里其它部分：写歌词、改写 prompt、给 Soundtrack 请求生成配图描述，这些和你的 coding agent 共用一把 key，按 8 折计价。

## 参考来源

- Mureka API 定价 — https://platform.mureka.ai/pricing（2026 年 12 月 31 日核对）
- Mureka API Quickstart — https://platform.mureka.ai/docs/en/quickstart.html
- Mureka API Changelog — https://platform.mureka.ai/docs/en/changelog.html
- Mureka API FAQ / 错误码 — https://platform.mureka.ai/docs/en/faq.html 、https://platform.mureka.ai/docs/en/error-codes.html
- Poixe AI 模型列表与价格 — https://api.poixe.com/v1/models 、https://poixe.com/pricing

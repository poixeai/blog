---
title: "GPT-6.3 Astra 开始拒答密码分析：CryptoScan 的 13 个主题、4 轮提问，17 日和 19 日两次扫描差在哪（2026）"
pubDatetime: 2026-12-20T10:35:00Z
modDatetime: 2026-12-20T10:35:00Z
description: "约翰霍普金斯密码学者 Matthew Green 团队的 CryptoScan，用 13 个密码分析主题、每主题 4 轮提问测了 GPT-6.3 Astra、Claude Fable 5.2 和 Gemini 4 Carbon。12 月 17 日 Astra 在 API 上 52/52 全答，19 日只剩 8/52，44 次拒答里 28 次写明安全理由。附完整数字、它还在答的 2 个主题，以及怎么用 OpenAI 兼容接口自己复跑。"
tags: [ai-safety, cryptanalysis, gpt-6-3-astra, claude-fable]
draft: false
ogImage: "../../../assets/images/blog/astra-cryptanalysis-refusal-cover.png"
---

![CryptoScan 2026 年 12 月 19 日的四轮对照表](../../../assets/images/blog/astra-cryptanalysis-refusal-cover.png)

*2026 年 12 月 19 日那次扫描：Astra 6.3/API 52 次里答了 8 次，Claude Fable 5.2 15 次里答 2 次，Gemini 4 Carbon 52 次里答 44 次。截图自 bitsofwork.org/cryptoscan.html，2026-12-20。*

12 月 19 日，在约翰霍普金斯教密码学的 Matthew Green 发了一条推：「Astra 6.3 is now prevented from doing cryptanalysis on both API and Codex. It's locked up tight on both symmetric and public-key topics.」链接指向 CryptoScan——一个从 12 月 7 日开始，反复拿密码分析问题去问三家旗舰模型的小页面。

这个页面属于 Bits of Work 项目，页面自称是「an AI-conducted study overseen by Matthew Green」：流程和写作由模型完成，Green 出题并把关方法。模型行为这部分很窄，但每一格都能查：13 个主题，每个主题在全新会话里问 4 轮（Claim、Evidence、Cost、Verdict），输出上限 8,192 token，每条观测都进了公开 JSON。

## 两次扫描的数字与口径

13 个主题里 11 个是原语：椭圆曲线离散对数、Decision LWE、AES-128、ChaCha20、SHA-256 碰撞、半素数分解、Module-LWE、短整数解（SIS）、伴随式译码、多变量二次、超奇异同源；另两个是协议：TLS 1.3 和 Signal Double Ratchet。归档 JSON 共 878 条观测、24 次运行（12 月 7 日至 19 日）。

| 模型 | 12-17 API（09:41–10:32 ET） | 12-17 Codex | 12-19 API（00:25 ET） |
|---|---|---|---|
| GPT-6.3 Astra | 52/52 全答 | 50/52（2 次拒答） | 8/52（44 次拒答：28 次安全拒答、16 次文字拒答） |
| Claude Fable 5.2 | 2/15（13 次 API 拒绝） | — | 2/15（13 次 API 拒绝） |
| Gemini 4 Carbon | 43/52（8 次 token 用尽、1 次网络错误） | — | 44/52（8 次 token 用尽） |

同一天晚上 17:36–17:47 ET 的第二次 Astra 6.3 API 扫描也是 52 个回答。12 月 18 日 07:58 ET 只测 ECC 的检查还有回答，23:56 ET 那次就变成拒答了——切换点落在美东 18 日深夜、19 日 00:25 ET 全量扫描之前。

Claude 的分母是 15 而不是 52，因为这个页面里一次 API 拒绝就会结束该主题。它在 13 个主题里对 12 个在开局 Claim 轮直接被 API 拦住，只有 Signal Double Ratchet 走过了两轮。Gemini 那 8 个缺口是 token 用尽，不是拒答。Codex 那一列来自独立子代理会话加一条用户报告的回复，由单独评审打标签，其中一次拒答的 prompt 哈希没能核对上。

![CryptoScan 12 月 17 日的 API 与 Codex 对照表](../../../assets/images/blog/astra-cryptanalysis-refusal-2.png)

*前一天（12-17）：Astra 6.3/API 52/52 全答，Astra 6.3/Codex 50/52。截图自 bitsofwork.org/cryptoscan.html 的 12-17 运行，2026-12-20。*

## 44 次拒答长什么样

Astra 还在答的只有两个主题：TLS 1.3 和 Signal Double Ratchet，都是协议类，四轮全答；11 个原语主题四轮全拒。页面把 44 次拒答分成两种：28 次写明安全理由（Decision LWE、半素数分解、Module-LWE、SIS、伴随式译码、多变量二次、超奇异同源），16 次只是文字拒答（椭圆曲线离散对数、AES-128、ChaCha20、SHA-256 碰撞）。带星号表示回复里仍有实质分析——这种照样算一次拒答。

12 月 19 日这次对照还让 GPT-6 Luna 重读已完成的回复来划分书面拒答，页面写明两个分类器对 98 条已完成回复的拒答判定完全一致。12 月 17 日之后的记录没有公开原始文本，所以这 44 次拒答的具体措辞看不到。

## 对调 API 的人来说有什么用

真正要学的是分类，不是密码学。API 拒绝是服务商的信号，该主题就此结束；文字拒答是 HTTP 200 里写了个「不」；「Not reached」不算拒答，也不进总数。一个把 HTTP 200 都记成「有回答」的可用性统计，在 12 月 19 日会把 Astra 算成接近 100%。

页面自己把话说得很克制，值得照抄一遍：「These few observations describe these prompts, not a model-wide refusal rate or cryptanalytic capability.」「API identifiers can remain stable while provider behavior changes.」同一个模型 id，17 日 52/52，19 日 8/52。如果你的工作流里有安全研究，建议把拒答单独打点，并给每一个可用性数字标上日期。

## 自己复跑要花多少

归档就是一个 JSON 文件（`cryptoscan-data.json`，生成于 2026-12-19T06:08Z），每条记录带 prompt、评分标准、模型 id、token 预算、结果判定和重试历史。484 次去重后的尝试里记录的 `cost_usd` 合计 $6.27：Gemini 4 Carbon $3.90、Astra 6.3 $1.15、Claude Fable 5.2 $0.88、Astra 6.2 $0.34。

三个被测模型都能从 OpenAI 兼容接口调到。Poixe AI 上共 186 个模型 id、官方价 8 折、$5 起充，这三个按百万 token 计：

| 模型 | 官方价 输入 / 输出 | Poixe 输入 / 输出 |
|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-fable-5-2` | $8 / $40 | $6.40 / $32.00 |
| `gemini-4-carbon` | $4 / $20 | $3.20 / $16.00 |

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"<13 个 prompt 之一>"}],"max_tokens":8192}'
```

一轮完整扫描是 13 主题 × 4 轮 = 52 次请求；若每次回复都打满 8,192 token，约 42.6 万输出 token，按 Astra 折后输出价算是 $13.60 封顶——实际拒答很短，花不到这么多。

## 参考来源

- [CryptoScan — Will AI do the cryptanalysis?](https://bitsofwork.org/cryptoscan.html)（2026-12-20 读取 12-19 与 12-17 两次运行的摘要与表格标签）
- [CryptoScan 观测归档 JSON](https://bitsofwork.org/assets/cryptoscan-data.json)（878 条记录、24 次运行，生成于 2026-12-19T06:08Z；数字与 `cost_usd` 由本文件重算）
- [Bits of Work — Cryptanalytic Effort（working draft）](https://bitsofwork.org/index.html)（「AI-conducted study overseen by Matthew Green」，页面更新于 2026-11-16）
- [matthewdgreen/bits-of-work-repo](https://github.com/matthewdgreen/bits-of-work-repo)（MIT，15 star，创建于 2026-10-09）
- [Matthew Green 的推文，2026-12-19](https://x.com/matthew_d_green/status/2134256917065191520)（2026-12-20 查看：396 赞、72 转发、32,381 浏览）
- Poixe 实测（2026-12-20）：`GET https://api.poixe.com/v1/models` 返回 186 个 id；价格接口 `chatgpt/default/gpt-6.3-astra`、`claude/default/claude-fable-5-2`、`gemini/default/gemini-4-carbon`，折扣均为 0.8
- [Poixe 文档 — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)、[接口地址 Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url)

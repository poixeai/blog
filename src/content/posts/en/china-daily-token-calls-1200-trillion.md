---
title: "China's daily token calls passed 1.2 quadrillion in November 2026: 2.4x June, 12,000x early 2024"
pubDatetime: 2026-12-27T10:40:00Z
modDatetime: 2026-12-27T10:40:00Z
description: "China's National Data Administration said average daily token (词元) calls exceeded 1.2 quadrillion at the end of November 2026 — up from 500 trillion in June and 100 billion in early 2024. The trajectory, what the 2027 national data work conference said about tokens, how the figure compares with Google's 3.2 quadrillion per month, and why token volume climbs faster than real usage."
tags: [china, token-consumption, ai-industry, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/china-daily-token-calls-1200-trillion-cover.jpg"
---

![新华社图表：截至 2026 年 11 月底，我国日均词元调用量已超过 1200 万亿](../../../assets/images/blog/china-daily-token-calls-1200-trillion-cover.jpg)

*Xinhua's graphic for the 26 December 2026 story: as of the end of November, China's average daily token (词元) calls had exceeded 1.2 quadrillion.*

At the 2027 national data work conference in Beijing on December 25, the head of China's National Data Administration (国家数据局), Liu Liehong, put a number on how much the country feeds its models. Xinhua reported it the next day: as of the end of November 2026, China's average daily token calls exceeded **1.2 quadrillion** (1200 万亿).

The same report gives two earlier points, which is what makes the number worth writing down:

| Date | Average daily token calls | Change since previous point |
| :--- | ---: | :--- |
| Early 2024 | 100 billion | — |
| June 2026 | 500 trillion | 5,000x |
| End of November 2026 | more than 1.2 quadrillion | 2.4x in about five months |

Two back-of-envelope readings of the last row: 2.4x in five months is roughly **19% compound growth per month**, and 1.2 quadrillion tokens a day works out to about **13.9 billion tokens per second**, or **438 quadrillion a year**.

![新华社图表全文：从 2024 年初的 1000 亿，到 2026 年 6 月的 500 万亿，再到 2026 年 11 月底的 1200 万亿](../../../assets/images/blog/china-daily-token-calls-1200-trillion-poster.jpg)

*The full Xinhua graphic: 100 billion in early 2024, 500 trillion in June 2026, "more than double" again within half a year.*

## What the meeting said about tokens

The number came out of Liu's report at the conference, and the framing around it is the interesting part. According to Xinhua, Liu described token services as a growing business in its own right — an industry chain around "the production, circulation and consumption of tokens" — and said China is cultivating a "new economic form represented by tokens" (以词元为表征的新经济形态). The NDA's own readout of the meeting designates 2027 as a "year of driving value release of data factors with intelligence" and lists nine work areas; the ones that touch AI are building industry-grade high-quality datasets, pilots in data annotation, the national integrated computing network, and drafting a 《国家数据基础设施建设行动计划》（National Data Infrastructure Construction Action Plan）.

Worth noting for anyone quoting this: the NDA readout itself does not contain the 1,200 trillion figure. The number appears in Xinhua's write-up of the conference, attributed to the agency.

## Three caveats before you cite it

- **No published definition.** Xinhua does not say what counts as a 词元调用: API calls only, or in-app usage too; whether reasoning and cached tokens are included; whether embeddings and image tokens count. Treat the figure as an order of magnitude, not a metered counter.
- **It is not comparable line-for-line with a vendor's number.** At Google I/O on 19 May 2026, Sundar Pichai said Google processes 3.2 quadrillion tokens a month across its surfaces — up from 480 trillion a year earlier and 9.7 trillion two years earlier. That is about 105 trillion a day for one company's global products; a national daily aggregate of 1.2 quadrillion would sit about 11x above it. Different scope, different month, different counting rules — the comparison shows scale, not a scoreboard.
- **Tokens are not revenue, and not users.** Nothing in the report breaks the number down by paid versus free usage, or by provider.

## Token counts grow faster than activity

Part of the six-month doubling is model behaviour, not just more people typing. Reasoning models write their thinking as output tokens, and agent loops multiply the turns. Artificial Analysis measures this directly: among open-weight models above 150B parameters, the median output is **134k tokens per Intelligence Index task**, and its newest 560B release logged 195k per task. When a single benchmark question can cost six figures in output tokens, total token volume can double while the number of real requests barely moves.

## If you are the one paying per token

For API buyers the practical takeaway is that per-million pricing and per-task cost have drifted apart, and only the second one lands on the invoice. If you want a single key to compare models, Poixe's OpenAI-compatible endpoint is `https://api.poixe.com/v1`; a check of `/v1/models` on 27 December 2026 returned 188 model IDs, and the pricing snapshot for the same day has 1,261 of 1,389 model entries at a `level_config` of 0.8 — 20% off list. Model list and prices: [poixe.com/pricing](https://poixe.com/pricing), [docs.poixe.com](https://docs.poixe.com).

## Sources

- Xinhua (新华网), [我国日均词元调用量超1200万亿](https://www.news.cn/20261226/a030ec1d4b564b7abfaa1958d5d424dc/c.html), 26 December 2026 (the 1,200 trillion figure, the early-2024 and June-2026 points, Liu Liehong's remarks, and the infographic used above).
- National Data Administration (国家数据局), [2027年全国数据工作会议在京召开](https://www.nda.gov.cn/sjj/swdt/xwfb/1225/20261225215628469257796_pc.html), 25 December 2026 (meeting readout and the nine 2027 work areas).
- Google Blog, [I/O 2026: Welcome to the agentic Gemini era](https://blog.google/intl/en-nz/company-news/sundar-pichai-io-2026), 19 May 2026 (3.2 quadrillion tokens per month; 480 trillion a year earlier; 9.7 trillion two years earlier).
- Artificial Analysis, [Ling 3.3 Flash](https://artificialanalysis.ai/models/ling-3-3-flash) (output tokens per Intelligence Index task; class median 134k), accessed 27 December 2026.
- Poixe AI: `GET https://api.poixe.com/v1/models` (188 model IDs) and `POST https://backend.poixe.com/api/tool/price_v2` (`level_config`), snapshot 27 December 2026.

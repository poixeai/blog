---
title: "Tencent Cloud retired Hunyuan hy3 at midnight: the 5 model IDs going offline, which ones auto-switch to hy4-flash, and the next three deadlines (December 2026)"
pubDatetime: 2026-12-30T00:10:00Z
modDatetime: 2026-12-30T00:10:00Z
description: "Tencent Cloud's TokenHub, ADP and CloudBase stopped serving Hunyuan hy3 and four other legacy model IDs at 00:00 Beijing time on December 30, 2026. Here is the full ID table, the exact conditions for the automatic switch to hy4-flash, the hunyuan-v3 provider that dies with it, and the three more retirements coming on January 3, 7 and 22."
tags: [hunyuan, tencent, model-deprecation, hy3, hy4-flash]
draft: false
ogImage: "../../../assets/images/blog/hy3-retirement-hy4-flash-migration-cover.png"
---

![Tencent CloudBase notice: legacy Hunyuan models retire at 00:00 on 30 December 2026](../../../assets/images/blog/hy3-retirement-hy4-flash-migration-cover.png)

*The CloudBase copy of the retirement notice (screenshot 30 December 2026): five model IDs, three migrate automatically, two do not.*

If your code still says `hy3`, it has been calling a retired endpoint since 00:00 Beijing time on December 30, 2026. Tencent Cloud's joint notice across TokenHub (大模型服务平台), ADP (智能体开发平台) and CloudBase (云开发) takes five legacy Hunyuan model IDs offline today, and only one of them gets a safety net. Here is the exact table, the fine print on the automatic switch, and the three more model retirements already scheduled for January.

## The five IDs going offline

The notice, published on November 30, 2026, lists the same five rows on TokenHub and CloudBase:

| Retired model ID | Replacement | Auto-switch |
|---|---|---|
| `hy3` | `hy4-flash` | Yes |
| `hunyuan-t1-vision-20250916` | `hy4` | No |
| `hy-vision-2.0-instruct` | `hy4` | No |
| `hy-role` | `hy4-flash` | No |
| `hunyuan-role-latest` | `hy4-flash` | No |

ADP only lists three rows — `hy3`, `hy-vision-2.0-instruct` and `hunyuan-role-latest` — with the same replacements. If you run on ADP, check that shorter list.

## What "auto-switch" actually covers

`hy3` is the only ID with a fallback, and even that fallback has conditions. From 00:00 on December 30, Tencent says it will move eligible callers to `hy4-flash` automatically:

- **Postpaid API users** only qualify if pay-as-you-go is already enabled for the new model (the notice points at its 启用管理 document for the switch).
- **Token Plan (individual) users** only qualify if the request is made with a Token Plan API key.
- **ADP** is a separate track: package users are switched by the system, while non-package users had to turn on the postpaid switch for the replacement models after December 9 in the billing resource list.

Everyone else gets a hard failure. The four vision/role IDs have no automatic path at all: after the deadline, requests to them just error.

And the automatic switch does less than people assume. The notice spells out six things it does not do: it does not rewrite the model string in your code, it does not fix parameter-level incompatibilities, it cannot make you eligible, it does not preserve your old price, it does not guarantee the same output quality, and it does not configure your timeouts — Tencent warns of "a few seconds" of request timeouts during the switch and tells you to set up timeout and retry logic yourself.

## The CloudBase-specific gotcha: the provider retires too

CloudBase users have one extra string to grep. The `hunyuan-v3` provider only supports `hy3`, so it retires together with the model at 00:00 on December 30. Code that calls `createModel("hunyuan-v3")` has to change the provider to `cloudbase` and set the model to the migration target, for example `hy4-flash`.

Also note what the switch target actually is now. On December 24 at 14:00 Beijing time, Tencent silently upgraded `hy4-flash` to Hy4.1 flash (separate notice, detail/2636) with no migration required. So the ID in your config may still read `hy4-flash` while the model behind it changed twice in a week — first from Hy4 flash to Hy4.1 flash, and now absorbing all the `hy3` traffic. It is the same ID and the same published price ($0.07 / $0.281 per million input/output), but not necessarily the same answers you tested against.

For international accounts, tencentcloud.com posted a narrower English notice (101632) covering only `hy3` on the international TokenHub and ADP.

## The next three deadlines, already on the calendar

The other three notices are not "later, maybe" — they are published, dated and sit on the same CloudBase announcement page:

| Deadline (Beijing time) | Retired IDs | Replacement | Auto-switch |
|---|---|---|---|
| 2027-01-03 00:00 | `step-5-preview` | `step-5` | Yes |
| 2027-01-07 00:00 | `kimi-k2.6`, `kimi-k2.7-code`, `kimi-k2.7-code-highspeed` | `kimi-k3` | Yes |
| 2027-01-22 00:00 | `deepseek-v4.1-flash`, `deepseek-v4.1-flash-1017` | `deepseek-v4.1-flash-1214` | Yes |

![CloudBase notice for the Kimi K2.6 / K2.7-Code retirement on 7 January 2027](../../../assets/images/blog/hy3-retirement-hy4-flash-migration-2.png)

*The Kimi notice is the one to read carefully: the auto-switch to `kimi-k3` will not touch your `thinking` parameter.*

The Kimi batch is where reading the notice pays off. `kimi-k3` controls deep thinking with a top-level `reasoning_effort`, which is not the same thing as the `thinking.type` field on the K2.x series — and the notice explicitly says the automatic switch will not modify your `thinking` parameter. Leaving it in place means a 4xx or silently ignored reasoning setting after the switch. The DeepSeek notice has the opposite kind of footnote: users who were previously auto-switched from `deepseek-v4-flash-0731` to `deepseek-v4.1-flash` will be moved again to `deepseek-v4.1-flash-1214`, no action needed.

## Prices, briefly

Hunyuan **Hy4** is still on its 50% launch discount through December 31 at 23:59:59 Beijing time ($0.834 / $2.501 per million input/output), and doubles on January 1. **Hy4 flash** (now Hy4.1 flash underneath) stays at $0.07 / $0.281 with a 1M context. If you are migrating off `hy3` and your volume is small, `hy4-flash` is by far the cheap seat; if you were on the vision or role models, you are moving up to `hy4`, which is roughly 12× the flash price.

## If you are calling through Poixe

Checked on December 30, 2026: Poixe's `/v1/models` returns 188 model IDs and contains no `hy3`, no `hy4` and no `hunyuan-*` ID at all; the pricing JSON has no Hunyuan vendor key either. So this particular retirement does not touch Poixe users, and there is nothing to edit in your Poixe config.

One thing worth flagging anyway: Poixe does carry Kimi IDs (`kimi-k2.6`, `kimi-k2.7-code`, `kimi-k2.7-code-highspeed`, `kimi-k3`), and Tencent Cloud's January 7 deadline is Tencent's own access-service schedule — it is not Moonshot's schedule for every channel. Model IDs also do not expire in sync across providers: `kimi-k3` is still listed and servable on Poixe at 8.0 折 ($2.352 / $11.768 per million) even though Kimi retired K3 from its own app and Kimi Code plan on December 18. Don't infer an ID's life span from one platform's notice.

## Checklist for today

1. Grep your code for all five retired strings plus `hunyuan-v3`, and for `createModel("hunyuan-v3")`.
2. If you relied on the `hy3` auto-switch, confirm the postpaid switch is on for `hy4-flash` (or that you're calling with a Token Plan key). If neither, you are already getting errors.
3. Add or verify timeout and retry policies — the notice itself warns of several seconds of timeouts during the switch window.
4. Re-run your eval prompts against `hy4-flash`, not just "does it return 200".
5. Calendar the January 3 / 7 / 22 dates, and change `thinking.type` to `reasoning_effort` ahead of the Kimi move.

## Sources

- Tencent Cloud notice (TokenHub + ADP + CloudBase, 5 legacy Hunyuan models, published 2026-11-30): https://cloud.tencent.com/announce/detail/2602
- Tencent CloudBase notice (same 5 rows + `hunyuan-v3` provider migration): https://docs.cloudbase.net/ai/announcement/hunyuan-legacy-models-offline
- Tencent Cloud notice, Hy4 flash silently upgraded to Hy4.1 flash at 14:00 on 2026-12-24: https://cloud.tencent.com/announce/detail/2636
- Tencent Cloud international notice (hy3 only): https://www.tencentcloud.com/announce/detail/101632
- CloudBase: Step-5-Preview offline 2027-01-03: https://docs.cloudbase.net/ai/announcement/step-5-preview-offline
- CloudBase: Kimi-K2.6 / Kimi-K2.7-Code offline 2027-01-07: https://docs.cloudbase.net/ai/announcement/kimi-k2.6-k2.7-offline
- CloudBase: DeepSeek-V4.1-Flash offline 2027-01-22: https://docs.cloudbase.net/ai/announcement/deepseek-v4.1-flash-offline
- Poixe AI model list and pricing checked 2026-12-30: https://api.poixe.com/v1/models , https://poixe.com/pricing
- Earlier Poixe Blog coverage of Hy4 / Hy4.1 flash pricing: https://poixeai.github.io/blog/posts/en/hunyuan-hy4-api-pricing/ , https://poixeai.github.io/blog/posts/en/hunyuan-hy4-1-flash/

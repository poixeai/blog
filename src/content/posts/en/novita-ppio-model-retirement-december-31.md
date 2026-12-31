---
title: "DeepSeek V4 Pro, Kimi K2 and GLM-4.6 IDs stop working at 10:00 UTC today: Novita and PPIO retire 25 open-weights models on December 31, 2026"
pubDatetime: 2026-12-31T00:20:00Z
modDatetime: 2026-12-31T00:20:00Z
description: "Novita retires 16 model IDs at 10:00 UTC and PPIO retires 20 at 18:00 Beijing time — the same minute — including deepseek/deepseek-v4-pro, the whole Kimi K2 line and eight GLM entries. Full migration table, what happens after the cutoff, and which of those IDs are still listed on Poixe AI."
tags: [model-retirement, novita, ppio, api]
draft: false
ogImage: "../../../assets/images/blog/novita-ppio-model-retirement-december-31-cover.png"
---

![Novita changelog: Dec 31, 2026 Model Deprecation Notice (Open-Source LLMs)](../../../assets/images/blog/novita-ppio-model-retirement-december-31-cover.png)

*Novita's changelog on 31 December 2026: ten open-source LLM and embedding IDs retire at 10:00 UTC, with a second notice covering six Kimi K2 IDs at the same time.*

Two inference providers are switching off the same open-weights models at the same moment today. **Novita AI** retires 16 model IDs at **10:00 UTC on 31 December 2026**; **PPIO** retires 20 at **18:00 Beijing time** — which is the same instant. Counted together, 25 unique IDs stop accepting requests, including `deepseek/deepseek-v4-pro`, the entire Kimi K2 line and six GLM entries.

If a cron job, an agent harness or a saved `config.json` still points at one of them, it breaks today.

| Provider | Notice | IDs | Cutoff |
|---|---|---|---|
| Novita AI | Open-source LLM notice (16 Dec) + Kimi K2 notice (8 Dec) | 10 + 6 = 16 | 31 Dec 2026, 10:00 UTC |
| PPIO | 关于部分 LLM 模型计划下线的通知 (16 Dec) | 14 + 6 = 20 | 31 Dec 2026, 18:00 Beijing |

![PPIO announcement: LLM model retirements on 31 December 2026 at 18:00 Beijing time](../../../assets/images/blog/novita-ppio-model-retirement-december-31-2.png)

*PPIO's announcement, posted 16 December 2026: 14 models come down on 31 December, 18:00 Beijing time, with a separate list covering the Kimi K2 family.*

## The migration table

| Family | Retired IDs | Replacement | Retired by |
|---|---|---|---|
| DeepSeek | `deepseek/deepseek-v4-pro` | `deepseek/deepseek-v4-pro-0813` | Novita, PPIO |
| Kimi K2 | `moonshotai/kimi-k2-instruct`, `kimi-k2-0905`, `kimi-k2-thinking`, `kimi-k2.5`, `kimi-k2.6`, `kimi-k2.7-code` | `moonshotai/kimi-k3.1-pro` | Novita, PPIO |
| GLM | `zai-org/glm-4.6`, `glm-4.5-air` | `zai-org/glm-5.4` | Novita, PPIO |
| GLM (PPIO only) | `zai-org/glm-4.7-flash` → `glm-5.3-flash`; `glm-4.5v`, `glm-4.7`, `glm-4.6v` → `glm-5.4` | as listed | PPIO |
| Qwen | `qwen/qwen3.7-max`, `qwen3.6-27b`, `qwen3.5-122b-a10b`, `qwen3.5-35b-a3b` | `qwen/qwen4-max` | PPIO |
| StepFun | `stepfun/step-5-preview` (both), `stepfun/step-3.7-flash` (Novita) | `stepfun/step-5` | Novita, PPIO |
| Tencent | `tencent/hy3` | `tencent/hy4` | Novita |
| No replacement | `qwen/qwen-mt-plus`, `inclusionai/ling-3.0-flash-sante`, `ling-3.0-flash-fin`, `baai/bge-m3`, `zai-org/autoglm-phone-9b-multilingual` | — | Novita and/or PPIO |

## What happens at the cutoff

Novita's notice is blunt: after the retirement time, API requests to these models return an error. PPIO says the same for its list — calls fail with an error code — and tells customers to contact their account manager or open a ticket if the change breaks production. That is the part people miss: the model does not fall back to a newer version by itself just because a replacement exists. The ID you send has to change.

## If your code talks to Poixe AI

Poixe publishes a different catalogue, so the Novita/PPIO clock does not automatically apply to it. We queried `https://api.poixe.com/v1/models` on 31 December 2026: 188 IDs total, and three of the affected names are still listed — `deepseek-v4-pro`, `kimi-k2.5`, `kimi-k2.6` — plus `kimi-k2.7-code` and `kimi-k2.7-code-highspeed`. There is also a newer Kimi, `kimi-k3`.

What Poixe does **not** list at all: any `glm-*` ID (no `glm-4.6`, no `glm-5.4`), `step-*`, `tencent/hy3` or `hy4`, and the Qwen3.5/3.6/3.7-max line. So the practical read:

- On Poixe, the DeepSeek and Kimi K2 IDs are not being pulled today, but plan the move anyway: `kimi-k3` is the natural successor for K2 work.
- If you use GLM-4.6, Step-5 or Qwen3.x through Novita or PPIO, the replacements above are not on Poixe either; you need another provider.

## Why the date lands on December 31

Both notices were published weeks ahead — Novita's Kimi notice on 8 December and its LLM notice on 16 December; PPIO's announcement is dated 16 December 2026. Open-weights providers carry many versions of the same family, and the end of the year is the cheapest time to prune: the old IDs keep the same API surface, cost real routing maintenance, and confuse pickers. Novita had already retired `inclusionai/ling-3.0-flash-vl` on 22 December, 16:00 UTC, with no replacement.

## A three-minute check before the next deploy

```bash
grep -rnE "kimi-k2|glm-4\.|glm-4\.6|qwen3\.[567]|step-3\.7|step-5-preview|tencent/hy3|bge-m3" \
  ~/.config ~/projects --include="*.json" --include="*.yaml" --include="*.env" 2>/dev/null
```

Then, for each hit: switch to the replacement listed above if it exists, or delete the model from the picker so no one selects it by accident. The `baai/bge-m3` embedding retirement is the quiet one — embeddings rarely sit in the same config as chat models, so grep for it separately or the RAG pipeline is the thing that breaks.

## Sources

- Novita AI changelog, Dec 31, 2026 Model Deprecation Notice (Open-Source LLMs): https://docs.novita.ai/changelog/16-12-26
- Novita AI changelog, Dec 31, 2026 Model Deprecation Notice (Kimi K2): https://docs.novita.ai/changelog/08-12-26
- PPIO announcement, 关于部分 LLM 模型计划下线的通知 (2026-12-16): https://ppio.com/docs/announcement/announcement
- Poixe AI model list (188 IDs, queried 31 December 2026): https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing

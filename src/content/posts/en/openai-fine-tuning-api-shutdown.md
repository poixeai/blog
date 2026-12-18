---
title: "OpenAI's fine-tuning API shut down on December 15: what now returns 410, and the January 14, 2027 deadline (2026)"
pubDatetime: 2026-12-18T00:05:00Z
modDatetime: 2026-12-18T00:05:00Z
description: "The self-serve fine-tuning API and the Fine-tuning tab in the dashboard closed on December 15, 2026, 22 days ahead of the announced January 6 cutoff. Four endpoint groups now return 410, job history is gone, and existing fine-tuned models follow their base model — gpt-4o and gpt-4.1 fine-tunes end January 14, 2027."
tags: [openai, fine-tuning, api-deprecation, migration]
draft: false
ogImage: "../../../assets/images/blog/openai-fine-tuning-api-shutdown-cover.png"
---

![OpenAI Developers, Supervised fine-tuning page with the shutdown banner](../../../assets/images/blog/openai-fine-tuning-api-shutdown-cover.png)

*OpenAI Developers, Supervised fine-tuning page (captured 2026-12-18): "The self-serve fine-tuning API and dashboard shut down on December 15, 2026. You can continue to use existing fine-tuned models for inference until their base models shut down."*

If your code creates training jobs through OpenAI's `/v1/fine_tuning` endpoints, it has been failing since **December 15, 2026**. That is the day OpenAI closed the self-serve fine-tuning API and removed the **Fine-tuning** tab from the Platform dashboard — 22 days earlier than the original January 6, 2027 cutoff for new jobs. The endpoints now return **HTTP 410**.

Fine-tunes you already trained are not switched off on that date. They keep answering requests until the **base model** underneath them is retired, and for the most common bases that date is **January 14, 2027**.

## What stopped on December 15

OpenAI's deprecations page lists four endpoint groups under `/v1/fine_tuning` that now return 410, plus the dashboard tab:

| Endpoint | What you can no longer do |
|---|---|
| `/jobs` and its subpaths | Create jobs, look up past jobs, list events and checkpoints by job ID |
| `/checkpoints/{fine_tuned_model_checkpoint}/permissions` | List, grant or revoke checkpoint access across projects through the API |
| `/alpha/graders/run` and `/alpha/graders/validate` | Run or validate standalone fine-tuning graders |
| `/model_limits` | Read training limits |

Job history is **no longer available** — not through the API, not in the dashboard. If you saved file IDs somewhere, OpenAI says you can still download training, validation and result files you have permission to keep through the Files API. If you did not save them, job-to-file relationships are effectively gone.

## What still answers: existing fine-tuned models

Inference on already fine-tuned models continues through the **Responses** and **Chat Completions** APIs. List what your project can still access with `GET /v1/models` and look for IDs with the `ft:` prefix:

```bash
curl -s https://api.openai.com/v1/models \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  | jq -r '.data[].id' | grep '^ft:'
```

Use the full `ft:` ID as the `model` field, exactly as before. The expiry is tied to the base model recorded in the fine-tune ID (for example, `ft:gpt-4o-mini-2024-07-18:...` sits on `gpt-4o-mini`):

| Base model | Shutdown date | Replacement OpenAI lists |
|---|---|---|
| `gpt-4o`, `gpt-4o-mini`, `gpt-4.1`, `gpt-4.1-mini` | January 14, 2027 | `gpt-6-luna` |
| `gpt-4.1-nano`, `o4-mini` | Already shut down October 23, 2026 | `gpt-5.6-luna` / `gpt-5.6-terra` |

Fine-tuned versions follow the shutdown schedule of their base model — so a `ft:gpt-4o-mini` deployment stops the same day `gpt-4o-mini` does. Existing checkpoint permissions were left in place; to revoke a project's checkpoint access after the shutdown, an organization owner has to contact OpenAI Support with the org ID, checkpoint model ID, owning project ID and the project losing access.

## How the platform wound down

This was a staged closure, not a single date:

| Date | What changed |
|---|---|
| May 7, 2026 | Organizations that had never run a fine-tuning job could no longer create one |
| July 2, 2026 | Organizations with no inference on a fine-tuned model in the past 60 days could no longer create training jobs |
| November 30, 2026 | The Evals API, Datasets, prompt optimizer and graders for eval workflows shut down |
| December 15, 2026 | Self-serve fine-tuning API and dashboard tab shut down; four endpoint groups return 410; job history gone |
| January 14, 2027 | `gpt-4o`, `gpt-4o-mini`, `gpt-4.1`, `gpt-4.1-mini` and their fine-tunes shut down |

OpenAI's archived fine-tuning workflow only ever listed `gpt-4.1-2025-04-14` and `gpt-4.1-mini-2025-04-14` as the supported bases — both retire on January 14, 2027.

## What to do if your app calls the fine-tuning API

1. **Inventory.** Run the `GET /v1/models` command above and write down every `ft:` ID you use in production, plus the base model in its name. If you depend on a `gpt-4o` or `gpt-4.1` fine-tune, you have until January 14, 2027.
2. **Find the callers.** Search your code, CI jobs and scheduled tasks for `fine_tuning` and for the old dashboard links. A nightly retraining job will now fail with 410 every night.
3. **Save what exists.** Job history is gone, but checkpoint model IDs, file IDs and any saved outputs are still useful for auditing which dataset produced which model.
4. **Pick a replacement and test it.** A fine-tune cannot be recreated on OpenAI as a new self-serve job. Realistic options are better prompts and few-shot examples, strict output schemas, or an open-weight model you can fine-tune elsewhere.

## What replaces a fine-tune in practice

Most fine-tunes were used to lock in a format or a decision that prompting could not reliably enforce. OpenAI's own docs point in two directions first: evals before you switch, and testing the replacement on typical production inputs and adversarial prompts.

In practice the migration is usually one of these:

- **Prompt plus few-shot examples** — cheapest, no training pipeline, and it works on every model behind one API.
- **Structured outputs** — `json_schema` in the Responses API (and on Claude and Gemini) gets most of the "always returns the right shape" value of format fine-tuning. We covered the field rules and the 400 errors that come with it in a separate post.
- **Open-weight models** — DeepSeek V4, Qwen3 Coder and similar are available through a single relay key alongside OpenAI, Claude and Gemini models, and if you truly need your own weights you can fine-tune and host them yourself.

Nothing ends on December 15 for your existing custom models; the hard stop is the day their base model goes away. That is the date to mark on a calendar.

## Sources

- OpenAI API — Deprecations, "Update to OpenAI's self-serve fine-tuning" (shutdown date, 410 endpoints, timeline): https://developers.openai.com/api/docs/deprecations#update-to-openais-self-serve-fine-tuning
- OpenAI API — Supervised fine-tuning guide (using existing fine-tuned models, checkpoint access, base model dates): https://developers.openai.com/api/docs/guides/supervised-fine-tuning
- OpenAI API — Deprecation table for the GPT-4 series (`gpt-4o`, `gpt-4.1`, January 14, 2027, replacement `gpt-6-luna`): https://developers.openai.com/api/docs/deprecations#2026-10-14-gpt-4-series-model-deprecations
- OpenAI API — List models endpoint: https://developers.openai.com/api/reference/resources/models/methods/list
- Poixe AI model list (checked 2026-12-18): https://api.poixe.com/v1/models

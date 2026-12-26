---
title: "OpenRouter's 3D Generation API (alpha): text or image in, a .glb mesh out for $1.40 a job (December 2026)"
pubDatetime: 2026-12-26T09:20:00Z
modDatetime: 2026-12-26T09:20:00Z
description: "On 24 December 2026 OpenRouter opened an alpha 3D Generation API at /api/alpha/3d, starting with Tencent's HY 3D 3.6 (tencent/hy-3d-3.6). Price per job, the submit-poll-download flow, realistic wait times, and the limits that come with the alpha label."
tags: [openrouter, 3d, api-gateway, tencent]
draft: false
ogImage: "../../../assets/images/blog/openrouter-3d-generation-api-cover.png"
---

![OpenRouter's 3D Generation (Alpha) documentation card](../../../assets/images/blog/openrouter-3d-generation-api-cover.png)

*OpenRouter's documentation card for the alpha 3D endpoint. Image: OpenRouter.*

OpenRouter's catalogue used to end at text, images, audio and video. On 24 December 2026 it added a fourth kind of asset: 3D. The **3D Generation API** is live in alpha at `https://openrouter.ai/api/alpha/3d`, with a single launch model, Tencent's **HY 3D 3.6** (`tencent/hy-3d-3.6`), and a flat price per job — **$1.40** for a text-to-3D generation, **$1.30** for image-to-3D.

The pitch is convenience: the same key and the same billing account you already use for chat and image models now returns a textured `.glb` mesh. The catch is that an alpha endpoint is a promise with an asterisk, and the job is measured in minutes, not seconds.

![OpenRouter docs: the 3D model table and HY 3D 3.6 input spec](../../../assets/images/blog/openrouter-3d-generation-api-2.png)

*One model, one endpoint: the current 3D table and HY 3D 3.6 limits from OpenRouter's docs, captured 26 December 2026. Image: OpenRouter.*

## What you send and what you get back

| Item | Value |
|---|---|
| Endpoint | `POST https://openrouter.ai/api/alpha/3d` |
| Text input | `prompt` up to 1,024 characters |
| Image input | PNG or JPEG via public HTTPS URL or base64, up to 4 MB, 128–5,000 px each side |
| Extra views | up to three (`back_view`, `left_view`, `right_view`) next to `image_url` |
| Controls | `enable_pbr: true` for PBR materials; `face_count` from 3,000 to 1,500,000 |
| Output | `.glb` (default; the model metadata also lists `obj`) |
| Default mesh | OpenRouter describes HY 3D 3.6 as targeting 2 million faces and 4K textures |
| Price | $1.40 text-to-3D, $1.30 image-to-3D per generation |

Tencent's own material for HY 3D 3.6 said the face count had been raised to 2 million and textures up to 8K, and that the model is available on Tencent Cloud's TokenHub as well as inside Tencent's own design tools. On OpenRouter you are renting it through Tencent Cloud at a per-job price.

## How a job actually runs

3D generation is asynchronous: submit, poll, download. The docs recommend polling every 5 to 10 seconds, and they are blunt that a generation **usually takes 4 to 8 minutes**. When the provider is busy a job can sit in `queued` (`queued_at_provider`) for several minutes before work even starts.

The minimum that works from a shell:

```bash
JOB=$(curl -fsS -X POST https://openrouter.ai/api/alpha/3d \
  -H "Authorization: Bearer $OPENROUTER_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"tencent/hy-3d-3.6","prompt":"A low-poly ceramic teacup on a wooden saucer","output_format":"glb"}')

POLL_URL=$(echo "$JOB" | jq -er '.polling_url')
curl -fsS "$POLL_URL" -H "Authorization: Bearer $OPENROUTER_API_KEY"
```

When the job reaches `completed`, the response carries `unsigned_urls`, `expires_at` and `usage.cost`. Fetching that URL with your key returns a `302` to a short-lived signed link; you download from the signed link **without** the `Authorization` header. Generated files stay available for 24 hours, after which the job answers `410`.

| Job state | Meaning |
|---|---|
| `queued` | accepted, waiting at OpenRouter or the upstream provider |
| `in_progress` | generating, or the file is being stored |
| `completed` | artifact ready, URLs included |
| `failed` | terminal; the docs say an unfinished job is not charged |
| `expired` | retention window passed, no download |

There is a 30-minute deadline per job. A job that misses it is marked `failed` and, per the docs, is not charged.

## What "alpha" costs you in practice

- **One model only.** More were promised at launch, none named. No published quality benchmark either.
- **Global data region only.** A key restricted to another region gets HTTP `403`.
- **No enterprise features.** BYOK, Zero Data Retention, HIPAA and credit pools are not supported during alpha.
- **Schemas can move.** Paths, parameters, models and pricing may change without notice.
- **No cross-provider fallback.** The job runs where it was dispatched; if it fails upstream, the API returns `502`.

For budgeting, the flat price is easy to sketch: 10 meshes is $14, 100 is $140, 1,000 is $1,400 — before any surcharge for extra viewpoints, which the model-discovery response returns separately.

## The honest comparison

If you need a hero prop for a landing page once a week, $1.40 and a six-minute wait is a fine deal. If you are building a pipeline that reacts to a request in real time, this is batch work: design the queue around minutes, not seconds, and cache the `.glb` rather than regenerating it.

And if your flow is mostly text and images with an occasional 3D step, note that you will be carrying a second key. Poixe's `/v1/models` listed 188 text and image models on 26 December 2026 and none of them generate meshes — so a 3D asset today means OpenRouter (or Tencent Cloud directly), while chat, coding and image work can stay on one platform. If meshes ever show up in the model list, the same `model` field pattern would make this a single-key job.

## Sources

- [OpenRouter docs: 3D Generation (Alpha)](https://openrouter.ai/docs/guides/overview/multimodal/3d-generation) — endpoint, inputs, request parameters, polling, errors, alpha limitations (captured 26 December 2026)
- [OpenRouter model page: Tencent HY 3D 3.6](https://openrouter.ai/tencent/hy-3d-3.6) — $1.40 per generation, tencent/hy-3d-3.6
- [OpenRouter on X, 24 December 2026](https://x.com/OpenRouter/status/2136135092003361019) — launch of the alpha 3D Generation API
- [Tencent: Hy3D 3.6 launch](https://www.tencent.com/tencent-launches-hy3d-3-6-to-advance-professional-3d-asset-generation/) — face count and texture specifications
- `https://api.poixe.com/v1/models` — queried 26 December 2026: 188 models, no 3D generation entries

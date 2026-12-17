---
title: "Google's Lyria 4 writes a song plan first, then edits one section at a time: $0.10 a song"
pubDatetime: 2026-12-17T06:22:00Z
modDatetime: 2026-12-17T06:22:00Z
description: "Lyria 4, Google's new music model, plans a timestamped song structure before generating, takes your own recordings as references, and edits stems, sections or genre without regenerating the track. Priced at $0.10 per song on the Gemini API."
tags: [lyria, google, music-generation, model-release]
draft: false
ogImage: "../../../assets/images/blog/lyria-4-cover.png"
---

![Google Lyria 4 announcement card](../../../assets/images/blog/lyria-4-cover.png)

*Image: Google's official Lyria 4 announcement artwork (blog.google, 2026-12-15).*

Google announced **Lyria 4** on December 15, 2026, and the pitch is editing rather than one-shot generation. Earlier music models took a prompt, returned a clip, and made you start over if a verse was wrong. Lyria 4 first writes a structured, timestamped **song plan** — sections, BPM, instruments, transitions, lyrics — then generates against that plan, so you can change one section, one stem or even the genre without losing the rest of the track.

It is rolling out in Google Flow Music, the Gemini API (model ID `lyria-4`), Google AI Studio, the Gemini app for eligible Google AI Ultra subscribers, and YouTube Dream Track; Gemini for business has it in private preview.

## A song plan before the first note

Lyria 4 analyses audio into timestamped sections and identifies instruments, transitions, tempo, styling and lyrics. Before generating audio it lays out an outline covering intro, build-up, verse, chorus, bridge and outro for tracks from **45 seconds up to five minutes** — the model card notes a default output ceiling of about three minutes.

![Lyria 4 Song Plan example for "Cool Right Down" — 48 seconds, 92 BPM, with timestamped Verse 1, Pre-Chorus and Chorus sections and lyrics](../../../assets/images/blog/lyria-4-2.webp)

*Image: Google's official Song Plan example — a 48-second, 92 BPM track split into timestamped sections with arrangement cues and lyrics (blog.google).*

That plan is the part that matters for anyone who has fought an AI music tool: because the structure is explicit, you can steer it conversationally and revise a single section, instrument or lyric after listening.

## Your recordings as the starting point

Instead of a text prompt, Lyria 4 can build around audio you upload: a drum loop, a guitar riff, a synth line, a vocal take, a hummed melody, or a 5-to-20-second style clip. You can layer instruments around a single stem, generate a full arrangement anchored to one clip, or turn a hummed melody into a new instrument.

On the Gemini API, instrumental uploads are supported and **vocal uploads are not permitted** — the blog's footnotes say vocal, humming and voice uploads vary by product and region. That is a real limitation if you wanted to upload your own singing; Flow Music is the place where vocal references work.

## Editing: section, stem, genre, language

- **In-painting** — select a time window and rewrite its lyrics or reshape the instrumental passage while the rest of the track stays untouched.
- **Stem editing** — extract, swap or re-orchestrate individual instruments around the vocal or melody, or make a cover that keeps the vocal and replaces the backing.
- **Genre flip** — move an entire track into a new style (Google's example: Island Pop to R&B) while keeping melody and vocal intact.
- **Lyric translation** — translate a chorus or whole song across English, Spanish, French, Italian, Portuguese and Japanese, keeping the singer's timbre, melody and rhythmic cadence.
- **48 kHz stereo** output, with tracks extendable from a 15-second motif to a full arrangement.

## What it costs

Google's Gemini API pricing page lists **Lyria 4 (Full Song) at $0.10 per song**, billed per request including every editing turn. Blocked requests are not billed, and there is no free tier for this model.

| Model | Price | Free tier |
|---|---|---|
| Lyria 4 (Full Song) | $0.10 per song, per request | Not available |
| Lyria 3.5 (Full Song) | $0.08 per song | Not available |
| Lyria 3 Clip Preview (30s) | $0.04 per song | Not available |
| Lyria 3 Pro Preview (Full Song) | $0.08 per song | Not available |

Because each editing turn is a separate request, the bill tracks how many rounds you iterate: ten edits on one track is roughly a dollar. Compare that with the time cost of regenerating five-minute takes from scratch, and the per-request model is the point.

## Safety and limits Google admits

Every generated or edited track carries an imperceptible **SynthID** audio watermark, checkable in the Gemini app or at the SynthID detector. Prompts that name an artist are treated as broad inspiration rather than imitation, and on the API, prompts referencing certain artists or songs are blocked. Lyria 4 was trained on audio YouTube and Google say they have rights to use, and Google lists what still needs work: very short tweaks inside a dense mix, fine-grained mixing adjustments, complex time-signature shifts, and lyric pronunciation in some languages. Inputs are text and audio only.

## Can you call Lyria 4 through a relay like Poixe AI?

Checked on **December 17, 2026**: Poixe AI's `/v1/models` returned 186 models and none of them was a Lyria ID, so Lyria 4 is not reachable through that gateway today. To use it you need a Gemini API key from Google AI Studio and the `lyria-4` model, billed at the $0.10-per-song rate above. For text and coding models on the same key, Poixe AI's 8.0 折 discount and 106 free models are the cheaper route — but music generation is currently an AI Studio-only purchase.

## Sources

- Google blog: Lyria 4 — https://blog.google/innovation-and-ai/models-and-research/google-deepmind/lyria-4/ (2026-12-15)
- Lyria 4 in Google Flow Music — https://blog.google/innovation-and-ai/models-and-research/google-labs/introducing-lyria-4/
- Gemini API pricing — https://ai.google.dev/gemini-api/docs/pricing (checked 2026-12-17)
- Lyria 4 model page — https://deepmind.google/models/lyria/
- Lyria 4 model card — https://deepmind.google/models/model-cards/lyria-4/
- Poixe AI model list — https://api.poixe.com/v1/models (186 models, 2026-12-17)

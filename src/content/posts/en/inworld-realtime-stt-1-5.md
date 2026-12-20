---
title: "Inworld Realtime STT-1.5 at $0.10 an hour: what changes for voice agents, and the real cost per call (2026)"
pubDatetime: 2026-12-20T07:12:00Z
modDatetime: 2026-12-20T07:12:00Z
description: "Inworld's Realtime STT-1.5 (Dec 17, 2026) cuts conversational English WER 34% and costs $0.10 per audio hour on every plan. SAVA turn detection, the API, and a voice-agent cost table."
tags: [inworld, speech-to-text, voice-agents, pricing, news]
draft: false
ogImage: "../../../assets/images/blog/inworld-realtime-stt-1-5-cover.png"
---

![Inworld blog launch post: Introducing Realtime STT-1.5, 34% lower WER, $0.10 an hour, key results 1.5x, 48%, $0.10](../../../assets/images/blog/inworld-realtime-stt-1-5-cover.png)

*Inworld's launch post, 17 Dec 2026 (captured 2026-12-20): one price on every plan, including pay-as-you-go.*

Inworld released Realtime STT-1.5 on December 17, 2026 — its speech-to-text model for live voice agents. The headline is price: **$0.10 per hour of audio on every plan**, On-Demand included, so $1 transcribes 10 hours. Streaming, file and async transcription share the same model ID and the same rate. The previous `inworld/inworld-stt-1` stays available.

That number matters because speech recognition is now the cheap part of a voice agent. The model call is where the bill grows. Below: what actually changed in STT-1.5, how to switch, and a per-call cost table that pairs Inworld's STT with LLMs from an API relay such as Poixe AI.

## What changed

The model adds SAVA, Inworld's open-source speech and turn-detection model, and four request-level features: turn-taking, Voice Profile, speaker labels and word timestamps. The accuracy claims are Inworld's own internal streaming comparison (nine English test sets plus FLEURS in 30 languages, five runs each; public leaderboard results promised later):

| Metric | Previous STT-1 | Realtime STT-1.5 | Change |
|---|---|---|---|
| Conversational English WER | 3.85% | 2.53% | −34% |
| Mandarin CER (FLEURS) | 5.73% | 5.18% | −10% |
| Cantonese CER (FLEURS) | 9.00% | 4.95% | −45% |
| Italian WER (FLEURS) | 3.44% | 2.49% | −28% |
| Spanish WER (FLEURS) | 3.32% | 3.10% | −7% |

Error rates fell in 28 languages, Inworld says, with the biggest gains in Macedonian, Cantonese, Polish, Filipino and Malay. It transcribes 30 languages; a language hint is optional, and Chinese can come back in Traditional characters for `zh-TW`, `zh-HK` and `zh-Hant`.

The reliability numbers target a classic voice-agent bug — the detector either misses a short "no" or invents words from background noise. On 400 clips with no speech at all, STT-1.5 returned words on 6%, against 26% for Whisper large-v3 and 33% for its turbo version. On pure silence it returned 0% versus 50% for both Whisper variants.

## SAVA and turn detection

SAVA is published on GitHub (`inworld-ai/sava`, Apache-2.0, 25.5M parameters, 71 stars on 2026-12-20) and installs as `inworld-sava`. It returns two probabilities every 40 ms — speech, and end-of-turn — and replaces the old voice-activity detector. On AMI meeting recordings (726 turn ends, 8,054 pauses), SAVA closes 48% of turn ends within 500 ms at its default, where a silence timer that cuts off just as many pauses catches under 5%. A 1.6-second safety fallback ends the turn if SAVA stays unsure. You can raise the confidence threshold, shorten the silence limits, or turn detection off and send `endTurn` yourself for push-to-talk.

That "wait for the actual end of the turn" behavior is the difference between an agent that interrupts a caller mid-correction and one that waits. For a phone bot, this is worth more than a point of WER.

## Features on the same request

- **Key terms**: up to 100 prompts for product names and jargon; a bias, not a fixed list.
- **Speaker diarization**: set `enableSpeakerDiarization` together with `includeWordTimestamps`; still labeled Experimental.
- **Word timestamps**: start and end per word, within 30 ms on 20-minute calls; free.
- **Voice Profile**: emotion, vocal style, age, gender and accent labels across 18 languages.
- **Sync, streaming and async**: sync REST files up to ~16 MB; WebSocket streaming for live audio (LINEAR16, 16 kHz, 16-bit mono recommended); async jobs up to six hours.

Diarization and Voice Profile are separate per-second add-ons on top of the $0.10 base rate, so an hour with them costs more than $0.10. Check the pricing page before budgeting them.

## Switching is one line

![Inworld STT docs: Your first request, with the Python request to api.inworld.ai/stt/v1/transcribe using model inworld/inworld-stt-1.5](../../../assets/images/blog/inworld-realtime-stt-1-5-2.png)

*Inworld STT docs (captured 2026-12-20): the sync endpoint takes base64 audio and the model ID.*

Existing users change the model ID and nothing else:

```python
response = requests.post(
    "https://api.inworld.ai/stt/v1/transcribe",
    headers={
        "Authorization": f"Basic {os.getenv('INWORLD_API_KEY')}",
        "Content-Type": "application/json",
    },
    json={
        "transcribeConfig": {
            "modelId": "inworld/inworld-stt-1.5",
            "language": "en",
            "audioEncoding": "LINEAR16",
        },
        "audioData": {"content": audio_content},
    },
)
```

The same ID works on `POST /stt/v1/transcribe`, the WebSocket `/stt/v1/transcribe:streamBidirectional`, and async transcription. On-Demand accounts get free STT minutes for testing, though Inworld's own pages disagree on the number: the billing docs say up to 400 minutes, the pricing FAQ says 600. Treat the console as the source of truth.

## What a voice agent costs

Here is a rough model for a 3-minute call with 10 turns, each turn sending 1,500 input tokens and receiving 300 output tokens (15k in / 3k out per call). STT is $0.10/h → $0.005 per call. LLM prices are Poixe AI's 8折 list rates (USD per 1M tokens, snapshot 2026-12-20):

| LLM | Poixe in / out | LLM per call | STT + LLM per call | Per 1,000 calls |
|---|---|---|---|---|
| `claude-haiku-5-5` | 0.08 / 0.40 | $0.0024 | $0.0074 | $7.40 |
| `deepseek-v4-flash` | 0.24 / 0.96 | $0.0065 | $0.0115 | $11.50 |
| `gemini-3.8-flash` | 0.60 / 3.00 | $0.0180 | $0.0230 | $23.00 |
| `claude-sonnet-5-5` | 1.60 / 8.00 | $0.0480 | $0.0530 | $53.00 |
| `claude-opus-5-5` | 3.20 / 16.00 | $0.0960 | $0.1010 | $101.00 |

The takeaway flips the usual assumption: at these token counts the $0.10/hour STT line is the bigger cost on the cheapest models ($0.005 vs $0.0024 per call on haiku-5-5), and only on Sonnet or Opus does the LLM take over. TTS is billed separately by characters, and prompt caching on repeated system prompts cuts input cost further. Inworld also runs its own LLM Inference (at cost, from $0.07 per 1M input tokens) and a Realtime API that bundles STT, LLM and TTS in one WebSocket; the numbers above assume you keep the LLM on a separate relay so you can switch models per task.

If the LLM stays on Poixe, the base URL is `https://api.poixe.com/v1` (186 models, list price × 0.8, $5 minimum top-up), and the Anthropic-compatible base is `https://api.poixe.com` without `/v1`. Poixe does not offer STT today, so the split stack is the practical setup: Inworld for ears, a relay for the brain.

## Sources

- Inworld: [Introducing Realtime STT-1.5](https://inworld.ai/blog/introducing-realtime-stt-1-5) (17 Dec 2026), [STT overview](https://docs.inworld.ai/stt/overview), [STT release notes](https://docs.inworld.ai/release-notes/stt), [STT billing](https://docs.inworld.ai/portal/billing), [pricing](https://inworld.ai/pricing)
- GitHub: [inworld-ai/sava](https://github.com/inworld-ai/sava) (Apache-2.0, queried 2026-12-20)
- Poixe AI: [docs](https://docs.poixe.com/), [pricing](https://poixe.com/pricing), `GET https://api.poixe.com/v1/models` and price data (2026-12-20)

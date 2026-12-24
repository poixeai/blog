---
title: "OpenAI adds sound generation to ChatGPT and Codex: effects, ambience and music from a prompt (December 2026)"
pubDatetime: 2026-12-24T09:20:00Z
modDatetime: 2026-12-24T09:20:00Z
description: "On 23 December 2026 OpenAI rolled a dedicated sound-generation model into ChatGPT and Codex: stereo sound effects, ambience, instrumental music and scripted speech, layered and timed from a text prompt. Paid plans only, Work with higher reasoning required, and no API access yet. Here is what it does, what testers measured, and the limits that will annoy you."
tags: [openai, chatgpt, codex, sound-generation, api]
draft: false
ogImage: "../../../assets/images/blog/openai-sound-generation-chatgpt-codex-cover.jpg"
---

![Long-exposure laser traces of two sound frequencies forming Lissajous figures](../../../assets/images/blog/openai-sound-generation-chatgpt-codex-cover.jpg)

*Two laser colours tracing standing-wave patterns on a vibrating mirror — cymatics, the visual counterpart of what a sound model has to imagine. Photo: Amanda.yuu, CC BY 4.0, via Wikimedia Commons (Wiki Science Competition 2019).*

OpenAI's **23 December 2026** ChatGPT release notes added a deceptively short bullet: "Add sound to your projects in ChatGPT and Codex." Under it is a model built specifically for audio generation, not a text model asked to describe noises. It writes **high-fidelity stereo sound effects, background ambience, instrumental music and scripted speech** into your project, and it takes direction on *when* each sound should land.

The example OpenAI puts in the help centre is the whole pitch: *"Add quiet rain throughout the scene and a clap of thunder when the sky lights up."* Then you adjust in the same way you'd edit a request: *"Make the rain quieter and delay the thunder by two seconds."*

## What it actually generates

| Output type | Supported | Notes |
|---|---|---|
| Sound effects | Yes | Layered into an existing project or a new one |
| Ambience | Yes | Continuous beds — rain, room tone, crowd |
| Instrumental music | Yes | Describe instruments, mood and timing |
| Scripted speech | Yes | Synthetic voices, written from a script |
| Standalone songs / lyrics / singing | No | Not supported |
| Artist-style imitation | No | You specify style by description, not by name |
| Voice cloning | No | Synthetic voices only |
| Audio input, reference clips, editing uploads, noise removal | No | Text in, new audio out — nothing else |

That last row is the one people miss. This is not an audio editor. You cannot upload a rough recording, ask it to clean the hum, or use a clip as a style reference. It only takes text and returns new audio.

## Where you can use it, and what it costs you

- **Plans:** all paid ChatGPT plans, on web and desktop, rolled out globally and enabled by default for eligible accounts. No free tier.
- **In ChatGPT:** you need **Work** with higher reasoning switched on. It is not available in Instant.
- **Quota:** generations draw on your plan's usage limits. OpenAI has not published a separate per-clip allowance, so the honest answer to "how many clips do I get" is "nobody outside OpenAI knows yet".
- **In Codex:** ask for sound inside a project. In the CLI the capability arrives as a plugin called Sound; testers report calling it directly with `$audiogen:generate-audio`.

OpenAI pairs it with its reasoning models, and says it works especially well with **GPT-6.3 Astra**, which can look at a scene, listen to the result, sync sound to visual cues and then revise individual effects. The release notes make the same point: sound generation is available across reasoning models, but the model that can *see* the video is the one that can time a thunderclap to a flash of lightning.

## What independent testing found

A hands-on review published on 24 December (Sulat) reported a few numbers worth knowing before you plan a project around this:

- **Clips run up to about three minutes** each in the reviewer's tests — the public help page doesn't document a maximum length.
- **Cue timing is tight.** In nine timed cues across three clips, every sound started within roughly 0.2 seconds of the requested timestamp, six of them within a sixth of a second.
- **Revisions are cheaper than regenerations.** Asking for "softer rain plus one new thunder" regenerated the thunder track and remixed the rest in about 50 seconds.
- **Every clip carries a SynthID watermark** from Google DeepMind, and the reviewer notes OpenAI's Sound System Card says it gets harder to detect in very short clips or mixed audio.

Treat the timing and duration numbers as one tester's results, not specifications. OpenAI's own safety figures (a combined input/output classifier block rate of 98.7% on its synthetic evaluation set) come from OpenAI's system card and haven't been independently reproduced.

## The catch: there is no API

OpenAI's help page states it plainly: **this sound generation capability isn't currently available through the API**. There is no published model ID, no per-token price, no `/v1/audio/sound` endpoint. If you're building a product, the only way in today is a human (or an agent) driving ChatGPT or Codex on a paid plan.

Nothing on the relay side fills the gap yet either: Poixe's `/v1/models` listed 188 model IDs on 24 December 2026 and none of them is a sound-generation model. When OpenAI does publish one, the usual pattern applies — the ID shows up in `/v1/models`, and a single key on `https://api.poixe.com/v1` reaches it next to the text models. For today's browser or app prototypes, the pragmatic split is: generate sound in ChatGPT/Codex, hard-code the assets, and run the rest of the product through an API.

If you need audio from an API right now, it's a different market: speech-to-text and TTS models such as Mistral's Voxtral family have public pricing (see our [Voxtral 3.1 pricing breakdown](/blog/posts/en/voxtral-3-1-api-pricing/)), and they do transcription or voice — not sound design. None of them replaces what OpenAI shipped here.

## Worth trying, hard to build on

For creators, this is a real time-saver: effects and ambience for a game, a video or an animated scene without hunting through sample packs — and with timing that finally responds to "clap of thunder when the sky lights up". For developers, it's a demo, not infrastructure. Until OpenAI puts a model ID and a price on it, the sound layer of your app is stuck behind a chat window.

**Bottom line:** the capability is genuine and the controls are unusually verb-specific (layering, cue timing, selective regeneration). The limits are equally specific — no API, no free plan, no songs, no voice cloning, no audio input, and a hard dependence on higher reasoning quotas.

## Sources

- OpenAI Help Center, ChatGPT release notes, 23 December 2026: https://help.openai.com/en/articles/6825453-chatgpt-release-notes
- OpenAI Help Center, "Generating sound in ChatGPT and Codex": https://help.openai.com/en/articles/20001764-generating-sound-in-chatgpt-and-codex
- OpenAI Developer Community announcement, 24 December 2026: https://community.openai.com/t/sound-generation-in-chatgpt-and-codex/1447015
- Sulat, "ChatGPT and Codex sound generation, tested", 24 December 2026: https://news.sulat.com/2026/12/24/chatgpt-codex-sound-generation/
- Poixe AI model list (188 IDs, checked 2026-12-24): https://api.poixe.com/v1/models
- Cover photo: "Visualization of Sound Waves - 7 of 10" by Amanda.yuu, CC BY 4.0, Wikimedia Commons: https://commons.wikimedia.org/wiki/File:Visualization_of_Sound_Waves_-_7_of_10.jpg

---
title: "Claude Opus 5.6 found a 1968 nuclear test flash in an Apollo 8 photo — 58 years later"
pubDatetime: 2026-12-28T03:25:00Z
modDatetime: 2026-12-28T03:25:00Z
description: "Anthropic researcher Nitarshan Rajkumar asked Claude Opus 5.6 for space photos of nuclear tests. It surfaced three Apollo 8 frames from 27 December 1968 that appear to show China's CHIC-8 hydrogen bomb flash over Lop Nur. How independent checks with Codex, film-scan analysis and two outside experts support the find — and what is still unproven."
tags: [claude-opus-5-6, ai-discovery, space, nasa]
draft: false
ogImage: "../../../assets/images/blog/apollo-8-nuclear-flash-cover.jpg"
---

![Nitarshan Rajkumar's comparison of Apollo 8 frames AS08-16-2650, 2651 and 2652 showing a bright spot fading over western China](../../../assets/images/blog/apollo-8-nuclear-flash-cover.jpg)

*The comparison posted by Nitarshan Rajkumar on 22 December 2026: three consecutive Apollo 8 frames, with the flash marked on the first. Source: Rajkumar on X; NASA/JSC frames AS08-16-2650–2652.*

Three days after Apollo 8 took Earthrise, the crew photographed a Chinese hydrogen bomb test without knowing it — at least, that is the reading now backed by Claude Opus 5.6, several independent measurements, and two outside experts quoted by The New York Times.

## What happened

On 22 December 2026, Anthropic researcher Nitarshan Rajkumar posted on X that he had asked **Claude Opus 5.6** to find photographs of nuclear tests taken from space. The model pointed him to three consecutive Apollo 8 frames — [AS08-16-2650](https://eol.jsc.nasa.gov/SearchPhotos/photo.pl?mission=AS08&roll=16&frame=2650), 2651 and 2652 — shot on **27 December 1968** during the crew's return from the Moon. In the first frame a small bright point sits over western China. It is fainter in the second and almost gone in the third. The Times reported the find on 24 December.

The timing lines up with a real event. China detonated a roughly three-megaton hydrogen bomb, CHIC-8, above the Lop Nur test site on 27 December 1968; seismic data recorded in Kazakhstan puts it at **07:30:08 UTC**. The test itself was never secret — the Times front page of 28 December 1968 carried the Apollo 8 return and the Chinese test side by side, and U.S. officials said then there was no reason to think the two were connected.

## How it was checked

Rajkumar did not publish it alone. He showed the frames to Jeffrey Lewis, a Stanford nuclear-policy scholar who formerly worked at Anthropic, who said the test fits the time and direction of the photos and called it "the ultimate needle in a haystack."

Ankit Panda of the Carnegie Endowment ran a separate reconstruction with OpenAI's Codex, using the position of five Australian salt lakes visible in the frame. His estimate: frame 2650 was exposed about **9 seconds after the blast, give or take 90 seconds**. A three-megaton fireball would stay extremely bright for roughly 14 seconds, and Panda puts Apollo 8 about **104,000 km** from Lop Nur at the time.

Two independent analysts went to the film scans:

| Check | Result | Who |
|---|---|---|
| Location of the flash | 40.65°N, 90.1°E ± ~20 km; 40.8°N, 89.9°E | Viktor Bulybenko; Rupert Deese |
| Distance to spacecraft | ~99,300 km | Bulybenko |
| Timing of frame 2650 | 3–8 seconds after the burst | Bulybenko |
| Brightness | about magnitude −12, slightly dimmer than a full Moon | Bulybenko |
| Why it is not a film defect | frame 2651 had the longer exposure — Earth got brighter while the dot got fainter | Bulybenko |

Bulybenko also points out a brown patch showing up at the same spot roughly half an hour later, which both analysts read as the bomb's cloud; frames from about 42 minutes earlier show nothing there, though he notes those frames are dark and hazy.

![NASA/JSC Apollo 8 frame AS08-16-2650, a half-lit Earth against black space](../../../assets/images/blog/apollo-8-nuclear-flash-2.jpg)

*The raw scan of AS08-16-2650 from NASA's Earth Observation Lab. The flash is a tiny point near the limb — on this film scan, you have to know where to look. Source: NASA/JSC.*

## What is still unproven

The identification is strong but not a proof. Not every expert is convinced: some have suggested the glow could be a lens reflection or a result of light spread in the optics, and the magnified crops are only a few pixels wide. Bulybenko's own write-up is careful about error bars on the coordinates and timing. If the identification holds, it would be the only publicly known photograph of an atmospheric nuclear explosion taken from space — which is exactly why it deserves the scrutiny.

What makes the story interesting for API users is the pattern, not the bomb: a long, messy search across public image archives, a handful of candidate frames, and then a chain of independent verifications. Rajkumar's own summary is modest — "Opus 5.6 could find it when asked for space photos of nuclear tests" — and the model's answer was a lead, not a conclusion.

## Calling the same model

`claude-opus-5-6` is on Poixe AI's model list (checked 28 December 2026): list price $4 input / $20 output per million tokens, or **$3.20 / $16.00** at Poixe's 0.8 multiplier, with the Anthropic-compatible endpoint at `https://api.poixe.com`. It costs more than a Flash model, and a needle-in-a-haystack lookup like this one is still a human-directed workflow — but the price of a clever question is now the cheap part.

## Sources

- Nitarshan Rajkumar on X, 22 December 2026: https://x.com/nitarshan/status/2135440252584055211
- The New York Times, 24 December 2026: https://www.nytimes.com/2026/12/24/science/a-new-ai-find-in-a-1968-photo-from-space-the-flash-of-a-nuclear-test.html
- The Next Web summary: https://thenextweb.com/news/apollo-8-photo-chinese-nuclear-test-1968-claude-opus
- Ankit Panda's verification: https://panda.substack.com/p/verifying-if-apollo-8s-crew-saw-chinas
- Viktor Bulybenko's measurements: https://github.com/vbklgd/apollo8-chinese-nuclear-test
- Rupert Deese's analysis: https://rh.deese.org/posts/apollo-8-flash/
- NASA/JSC Apollo 8 frames: https://eol.jsc.nasa.gov/SearchPhotos/photo.pl?mission=AS08&roll=16&frame=2650
- Poixe AI model list and pricing: `https://api.poixe.com/v1/models`, `https://backend.poixe.com/api/tool/price_v2` (queried 28 December 2026)

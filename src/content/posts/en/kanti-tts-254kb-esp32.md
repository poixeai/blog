---
title: "Kanti TTS: a 254 KB neural voice that runs on an ESP32, no GPU and no cloud (2026)"
pubDatetime: 2026-12-29T20:12:00Z
modDatetime: 2026-12-29T20:12:00Z
description: "Kanti Tiny is English text-to-speech in 259,878 bytes — voice, C99 engine, dictionary and rules — with 556k parameters, about 0.5 MB of working memory and 24 kHz output. Measured: 0.50x real time on an ESP32-P4, 6.0x on an ESP32-C3. Build commands, the board table, and the ways it still sounds wrong."
tags: [tts, open-source, on-device, esp32, edge]
draft: false
ogImage: "../../../assets/images/blog/kanti-tts-254kb-esp32-cover.png"
---

![Kanti AI homepage: "Neural speech for firmware", Kanti Tiny 254 KB engine included, with a chip you tap to play a 24 kHz sample](../../../assets/images/blog/kanti-tts-254kb-esp32-cover.png)

*Kanti AI homepage (captured 2026-12-30): "Neural speech for firmware." — Kanti Tiny is 254 KB with the engine included; the chip on the page plays a 3.8-second sample.*

Neural text-to-speech usually arrives as a 100 MB checkpoint plus an inference runtime, and then you look for a server to put it on. Kanti TTS goes the other way: **259,878 bytes**, engine included, plain C99, no dynamic allocation, 24 kHz mono output, and it runs on a microcontroller.

The project went up on [Show HN](https://news.ycombinator.com/item?id=51104266) on 2026-12-29 (181 points, 69 comments when we checked on 2026-12-30) with a [GitHub repo](https://github.com/kantiai/kanti-tts) created on 12-27 — 12 commits, 122 stars, 9 forks, Apache-2.0, and 98.3% C. It is a small, strange, genuinely useful piece of work: the kind of thing that makes you reconsider how much a voice model actually needs.

## What is inside the 254 KB

| | Kanti Tiny | Kanti Small |
|---|---|---|
| Size | 254 KB (259,878 bytes) — voice, engine code, dictionary and rules | 5.4 MB (5,678,184 bytes) — voice, dictionary and rules, engine code not counted |
| Voice weights | 189,893 bytes, packed at 3 to 8 bits | — |
| Parameters | 556,153 | — |
| Sound | 24 kHz, mono, 16-bit | 24 kHz |
| Working memory | about 0.5 MB | — |
| Made for | ESP32-S3 with PSRAM class chips | ESP32-S3 with 8 MB PSRAM |
| Licence | Apache-2.0 | Open weights promised "in the coming days" |

There is no espeak-ng and no ONNX Runtime inside: words become sounds through a dictionary and rules that are counted in those 254 KB, which is why the footprint is a sixth of a megabyte rather than a directory of shared libraries. The project started as an experiment on whether a tiny neural voice could work on an ESP-8266, and the site still has a film of that board speaking with their earlier 16 kHz voice. The training data is about 11 hours of speech they generated with Ming-3.0-tts-0.5B (MIT), then filtered and aligned themselves, with Kokoro 82M helping time the clips. The pronunciation dictionary comes from the CMU Pronouncing Dictionary.

## Does it actually run on a board

The project's [board table](https://github.com/kantiai/kanti-tts/blob/main/docs/BOARDS.md) is refreshingly honest about what is measured and what is an estimate — numbers are "seconds of work for each second of speech", so below 1 means faster than playback:

| Board | Fits | RAM | Work per second of speech |
|---|---|---|---|
| ESP32-P4 with PSRAM | Yes | 531,696 B | 0.50, measured |
| ESP32-S3 N16R8 | Yes | 535,872 B | 0.56 to 0.97, estimated |
| ESP32-S3 N8R2 | Yes | 535,872 B | 0.60 to 1.09, estimated |
| Teensy 4.1 | Yes | 518,384 B | 1.4 to 7.2, estimated |
| ESP32-C3 | Yes | 293,580 B | 6.0, measured |
| ESP32 with PSRAM (WROVER) | Yes | 518,400 B | 5.0 to 23, estimated |
| Raspberry Pi Pico 2 (Arm cores) | Yes | 518,384 B | 7.9 to 33, estimated |

Only two rows are real silicone: an Olimex ESP32-P4-PC (50 of 50 sentences, every sample right) and an ESP32-C3 (9 of 9 runs right). The ESP32-C3 row is the honest one for makers — it works, but the chip needs about six seconds of work for each second of speech, so a "your coffee is ready" clip takes a while. Boards where it does not fit at all, per the same table: ESP32 without PSRAM, ESP32-C6, ESP8266, Raspberry Pi Pico 1, STM32F407, nRF52840 and Arduino Uno R4 Minima.

![GitHub repository kantiai/kanti-tts: 122 stars, Apache-2.0, C 98.3%, 12 commits, README "English text to speech in 254 KB, engine included. Plain C99."](../../../assets/images/blog/kanti-tts-254kb-esp32-2.png)

*github.com/kantiai/kanti-tts (captured 2026-12-30): 122 stars, Apache-2.0, 12 commits, 98.3% C.*

## How to hear it in two minutes

No board needed. The homepage and the Hugging Face Space run the same C engine through WebAssembly in the browser, and the desktop build is three commands:

```sh
git clone https://github.com/kantiai/kanti-tts
cd kanti-tts
make kanti
./kanti "Your coffee is ready." kanti.wav
make test
```

`make test` compares 50 sentences against reference output and should print `50 of 50 sentences match, sample for sample`; the same 50 sentences matched sample-for-sample in Chromium and WebKit. There are `pip install kanti-tts` and `npm install kanti-tts` packages, and the firmware for the ESP32-C3 is in `firmware/esp32-c3`. The film on the site cuts out the waiting, so 6x real time does not feel like 6x.

## Where it sounds wrong

Read the limits before you plan a product around it:

- **English, one voice, one speaking style.** Nothing else.
- **Rare words fail often.** About 1 in 5 rare words and more than 1 in 3 rare names came out wrong in the vendor's tests; the fix is respelling the word.
- **Some yes/no questions do not rise at the end.** Prosody is a rule system here, not a learned model of a sentence's meaning.
- **Long text is read in pieces of up to 256 sounds**, so paragraphs are chained clips.
- The vendor asks that you not use it to make people believe a person said something they did not.

That profile fits devices with a small vocabulary: alarms, timers, intercoms, appliances, toys, wearables — the list on the model card. They need clear speech for common phrases, not a narrator for arbitrary prose. For arbitrary text, multiple languages or natural emotion you still want a cloud TTS model or a hosted API; for "leave the switch in the off position until all the cables are plugged in safely", a 254 KB model that runs offline is hard to argue with.

One note for this blog's readers: Poixe AI does not list a TTS model in `/v1/models` as of 2026-12-30 (188 IDs, none tagged tts/speech/voice), so this is not a cheap alternative to a Poixe line — it is a different slot entirely. Your LLM and agent calls go to `https://api.poixe.com/v1` at 20% off list; your doorbell's voice lives on the doorbell.

## Sources

- Kanti AI, [kantiai.com](https://kantiai.com/) and the [Show HN thread](https://news.ycombinator.com/item?id=51104266) (2026-12-29; 181 points, 69 comments on 2026-12-30)
- [Hugging Face model card, kantiml/kanti-tiny](https://huggingface.co/kantiml/kanti-tiny) — sizes, parameters, limits, licence, training notes
- [github.com/kantiai/kanti-tts](https://github.com/kantiai/kanti-tts) and [docs/BOARDS.md](https://github.com/kantiai/kanti-tts/blob/main/docs/BOARDS.md) — build steps, measured vs estimated board speeds
- Poixe AI `https://api.poixe.com/v1/models` snapshot, 2026-12-30

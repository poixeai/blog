---
title: "Sabi's Nimbus-1: a chip that reads EEG through hair, and the AI-assisted design cycle that fell from 9 months to 4"
pubDatetime: 2026-12-31T08:30:00Z
modDatetime: 2026-12-31T08:30:00Z
description: "Sabi published the research blog for Nimbus-1, a non-contact EEG sensor ASIC: 0.5 pF input capacitance (40x lower than TI's ADS1299), ~750 nVrms noise, and 71-93% signal retention across a 1-5 mm air gap in the company's model. Nimbus-1 took nine months from spec to GDS with AI tools; Nimbus-2 took about four months."
tags: [eeg, bci, ai-chip-design, sabi]
draft: false
ogImage: "../../../assets/images/blog/sabi-nimbus-1-eeg-chip-cover.jpg"
---

![Sabi's Nimbus-1 research blog cover: a thin-line sketch of a face inside a soft red and blue halo, with the sabi wordmark in the corner](../../../assets/images/blog/sabi-nimbus-1-eeg-chip-cover.jpg)

*Sabi's cover image for the Nimbus-1 research post. Image: Sabi.*

On 30 December (UTC), Sabi published a long research post about **Nimbus-1**, the first chip in a planned three-chip family for its brain-reading cap. Most of it is an engineering argument: why an unprecedentedly low input capacitance turns "read EEG through hair" from a physics problem into a solved one. The last section is a different kind of claim — the second chip took less than half the time, and AI tools were a large part of why.

## The short version

- **Nimbus-1** is a sensor ASIC built for capacitive, non-contact EEG: it picks up brain signals through hair across a small air gap, with no gel and no scalp contact.
- Headline specs: **0.5 pF input capacitance** (more than 40x lower than the TI ADS1299's 20 pF), about **750 nVrms** full-signal-chain noise at 2–70 Hz with zero gap, and about **5.5 µVrms** measured with 5 mm of air in between.
- In Sabi's model, a 3 cm plate 1–5 mm off the scalp keeps **71–93%** of the scalp signal; a 20 pF input keeps **6–24%** under the same model.
- Sabi says it went from specification to GDS layout in **nine months** and got working first-pass silicon. **Nimbus-2 took about four months** and is on its way to tapeout.
- Nothing has been recorded from a human head yet: no in-vivo EEG-through-hair measurement, no decoding accuracy.

## Why a dedicated chip matters

Standard EEG uses wet electrodes with conductive gel and, often, a shaved scalp. Consumer "dry" headsets press prongs through hair, and most of them still use the same acquisition chip Texas Instruments released in 2012, the ADS1299. Sabi's argument is that the limiting factor is a capacitor: the plate and the scalp form a tiny capacitor in series with the amplifier input, and if the amplifier's input capacitance is much larger than the coupling capacitance, most of the voltage drops before the signal is ever amplified.

| | Nimbus-1 | TI ADS1299 (2012) |
|---|---|---|
| Input capacitance | 0.5 pF | 20 pF |
| Signal kept at a 1–5 mm air gap (3 cm plate) | 71–93% (modeled) | 6–24% at a 20 pF input (same model) |
| Noise | ~750 nVrms at 2–70 Hz, zero gap; ~5.5 µVrms at 5 mm air gap | 0.14 µVrms with inputs shorted, 65 Hz bandwidth — not a matched test |
| Interface | SPI, daisy-chain up to 256 chips | SPI, 8 channels |
| Bandwidth | 70 Hz programmable, up to 8 kHz | not listed here |

The table needs one caveat in bold: the TI noise figure is a different measurement (inputs shorted, 65 Hz bandwidth) and cannot be lined up against Sabi's 2–70 Hz number. Sabi's own 5 mm figure is about seven times its zero-gap figure, which is the honest cost of reading across air.

![Chart from Sabi's Nimbus-1 post: signal reaching the amplifier by air gap, 0.5 pF input keeps 93/81/71% at 1/3/5 mm while a 20 pF input keeps 24/9/6%](../../../assets/images/blog/sabi-nimbus-1-eeg-chip-2.png)

*Sabi's own model, as published: parallel-plate coupling through air, input resistance taken as high. The post calls air the worst case, since hair, sweat and oils have a higher dielectric constant than air. Image: Sabi.*

Sabi also lists what is on the chip: an on-chip driven-right-leg circuit with patient-protection and stabilization circuitry, a dual 1.8 V / 3.3 V supply, and programmable digitization bandwidth from 70 Hz up to 8 kHz. The company calls Nimbus-1 "the only commercially known EEG acquisition ASIC designed from the ground up for non-contact sensing" — a phrase worth reading as a company claim, not a third-party verdict. The comparison it picks is a chip from 2012.

## Where the AI came in

Analog chip design is slow for structural reasons: sizing the circuit, re-simulating across process, voltage and temperature, then laying it out, verifying, extracting parasitics, and going back to the schematic whenever layout changes the result. Sabi says **AI tools did real work in that loop** — writing and checking RTL, automating the simulation runs behind noise and corner sign-off, and iterating floorplans and layout checks — while engineers set the specifications and judged the trade-offs. The post does not name which tools.

Two numbers make the case concrete. Nimbus-1 took **nine months** from specification to GDS, on a small in-house team, and its first tapeout worked. Nimbus-2 took **about four months** to the same milestone. For scale, Sabi cites a 2024 Wilson Research Group survey figure: only 14% of chip projects reached first-pass success. The mechanism it describes for the speedup is compounding — each tapeout leaves testbenches, scripts and measured silicon for the next design, and the models keep improving.

It is not the first company to put a nine-month number next to AI-assisted chip design. OpenAI said in June that its Jalapeño inference chip went from design to production in nine months with its own models accelerating the work. What is different here is the domain — a sub-microvolt analog front end rather than a logic-heavy accelerator — and that the second generation was faster than the first.

## What is still missing

- **No human data.** The 71–93% retention number is a calculation from a parallel-plate model, not a recording from a head. Sabi says the real number has to come from experiments.
- **Nimbus-2 is going into tapeout, not back from the fab.** Only Nimbus-1 exists as working silicon.
- **The high sensor count is a roadmap item.** A 19-sensor prototype on a standard 10–20 montage will be shown at CES 2027; an internal version with "a much higher sensor count" is targeted for Q1 2027. The 70,000–100,000 sensor array belongs to Nimbus-3 and a new circuit IP the post does not detail.
- **Decoding is a separate promise.** Sabi's site describes mapping brain signals to thoughts with a "Brain Foundation Model". This post does not publish accuracy, latency or a word error rate for any of that.

## What to watch

CES 2027 in January is the first promised public demo, and Nimbus-2's measured silicon is the next real datapoint. Until a recording from an actual scalp across hair shows up, the Nimbus-1 story is best read as a well-argued analog design result — one that happens to also make a clear case for how AI is changing the schedule of chip teams, not just their headcount.

## Sources

- [Sabi Research: "Sabi's Nimbus-1 Chip" (December 2026)](https://sabi.com/blog/nimbus-1)
- [Sabi: product page, "Just Think" (cap, custom ASIC sensors, Brain Foundation Model)](https://sabi.com/)
- [Infer, 30 December 2026: "Sabi says its Nimbus-1 chip can read brainwaves through hair without touching the scalp"](https://inferpress.com/p/sabi-nimbus-1)
- [Sulat, 31 December 2026: "Sabi used AI to help design its brain-reading chips"](https://news.sulat.com/2026/12/31/sabi-nimbus-chip)
- [XenoSpectrum, December 2026: "Sabi Unveils Nimbus-1" (measured vs. modeled figures)](https://xenospectrum.com/en/sabi-nimbus1-noncontact-eeg-chip)
- [Texas Instruments: ADS1299 datasheet](https://www.ti.com/lit/ds/symlink/ads1299.pdf)
- [Siemens Verification Horizons, 2025: "Why first-silicon success is getting harder for system companies" (cites the 2024 Wilson Research Group study)](https://blogs.sw.siemens.com/verificationhorizons/2025/09/03/why-first-silicon-success-is-getting-harder-for-system-companies)
- [Rahul Chhabra on X, 30 December 2026: announcing the Nimbus-1 research post](https://x.com/rahulchhabra07/status/2138334363813364153)
- [Poixe AI Blog, 29 December 2026: OpenAI's Jalapeño chip specs (for the nine-month comparison)](https://poixeai.github.io/blog/posts/en/openai-jalapeno-chip-external-sales/)

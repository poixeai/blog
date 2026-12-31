---
title: "California's AI Transparency Act switches on January 1, 2027: watermark rules for model download sites, provenance checks on big platforms, $5,000 a day"
pubDatetime: 2026-12-31T10:10:00Z
modDatetime: 2026-12-31T10:10:00Z
description: "AB 853 makes two duties operative on January 1, 2027: large platforms must read and show provenance data, and anyone hosting downloads of model weights or source code must not knowingly offer a GenAI system that does not embed disclosures. SB 1000 already dropped the 1M-user threshold. What the text says, what it misses, and who it actually reaches."
tags: [ai-policy, california, watermarking, image-generation]
draft: false
ogImage: "../../../assets/images/blog/california-ai-transparency-act-january-2027-cover.jpg"
---

![California State Capitol, Sacramento](../../../assets/images/blog/california-ai-transparency-act-january-2027-cover.jpg)

*California State Capitol, Sacramento. Photo: Quintin Soloviev, CC BY 4.0, via Wikimedia Commons.*

On January 1, 2027, two new duties inside California's AI Transparency Act become operative. They were written in AB 853, signed on October 13, 2025 (Chapter 674), and the deadline got attention again this week when a post about it climbed Hacker News on December 31.

The short version: **big platforms have to read provenance marks, and download sites must stop knowingly offering AI models that don't embed disclosures.** Here is what the bill text actually says, who is caught, who isn't, and what the people who wrote the surrounding law admit about watermarking.

## What becomes operative on January 1, 2027

AB 853 adds two sections to the Business and Professions Code:

**§22757.3.1 — large online platforms.** A "large online platform" is a public-facing social media platform, file-sharing platform, mass messaging platform or standalone search engine that distributes other people's content and had more than 2,000,000 unique monthly users in the preceding 12 months. From January 1, it must:

- detect whether provenance data "compliant with widely adopted specifications adopted by an established standards-setting body" is embedded in content distributed on it;
- show a user interface disclosing whether that provenance data exists, which GenAI system or device created the content, and whether digital signatures are present;
- let users inspect the provenance data directly, download a copy with the data attached, or follow a link to it;
- not knowingly strip provenance data or digital signatures, "to the extent technically feasible."

**§22757.3.2 — GenAI system hosting platforms.** A "GenAI hosting platform" is an internet website or application that makes available for download the source code or model weights of a generative AI system by a resident of the state, "regardless of whether the terms of that use include compensation." From January 1:

> "A GenAI system hosting platform shall not knowingly make available a GenAI system that does not place disclosures pursuant to Section 22757.3."

That is the clause people read as reaching Hugging Face, GitHub, and any model hub or LoRA site: the covered provider whose model you repost has to be one that embeds disclosures.

## Who is a "covered provider" after SB 1000

SB 1000 (Chapter 861, approved September 30, 2026) amended the same chapter and took effect immediately as an urgency statute. It changed the definition that the hosting rule points back to. Under AB 853, a covered provider was someone producing a GenAI system with more than 1,000,000 monthly visitors or users. SB 1000 deleted the threshold:

> "'Covered provider' means a person that creates, codes, or otherwise produces a generative artificial intelligence system that is publicly accessible within the geographic boundaries of the state."

So the duty to embed a latent disclosure — "to the extent it is technically feasible" — now attaches to anyone who produces a GenAI system Californians can reach, down to a single person. §22757.3 requires the disclosure to carry the provider's name, the system's name and version, the time and date, a unique identifier, and whether the content was created or altered (from January 1, 2029, also whether the system is primarily assistive technology). It must be permanent or "extraordinarily difficult to remove or tamper with," compatible with the provider's verification tool, and compliant or interoperable with widely recognized industry standards.

SB 1000 also renamed the "AI detection tool" a "disclosure verification tool" and kept the requirement that it be invokable through an API, accept an uploaded file or a URL, and not demand personal information beyond what is necessary. A covered provider may point users at a compliant third-party tool instead.

![AB 853, Chapter 674, page 4](../../../assets/images/blog/california-ai-transparency-act-january-2027-2.png)

*AB 853 (Chapter 674), page 4: §22757.3.2 and "This section shall become operative on January 1, 2027," followed by the $5,000-per-violation penalty in §22757.4.*

## Penalties, and the 72/96-hour chain

§22757.4 sets a civil penalty of **$5,000 per violation**, and "each day that a covered provider, large online platform, or capture device manufacturer is in violation ... shall be deemed a discrete violation." Prevailing plaintiffs recover attorneys' fees. SB 1000 added §22757.4.1: **$50,000 per violation** for falsely representing that a GenAI system is designed primarily as assistive technology — a section that repeals itself on January 1, 2029.

SB 1000 also wired a licensing chain into §22757.3: a provider that licenses its system must notify the licensee of the obligations; if it knows a licensee has modified the system out of compliance, it must terminate the authorization or notify the licensee within 72 hours, and the licensee has 96 hours to fix it or stop distributing it and report back; no report means the provider reports the licensee to the Attorney General.

## Does this hit an API reseller?

Read the definitions carefully. A GenAI hosting platform is defined by **making source code or model weights available for download** — not by selling inference. An API relay that forwards requests to someone else's model is not a hosting platform and is not the "person that creates, codes, or otherwise produces" the GenAI system, so neither duty lands on it directly.

What an API user gets instead comes from the vendor. Google's Gemini API image-generation docs say plainly, as of 2026-12-31, "All generated images include a SynthID watermark" — a latent, pixel-level mark rather than C2PA metadata, which is exactly the kind of durable disclosure §22757.3 describes. If you resell or remix those images, your own disclosure duties depend on whether you are producing a system or just distributing output.

## What the legislature's own analysts admit

Watermarking is a policy bet, not a solved problem. The Assembly privacy committee's analysis of SB 1000 (June 16, 2026) said "as a technology, watermarking is in its infancy," that marks "can be stripped from content relatively easily by common screenshotting tools," and that a real photo run through an AI system can come out falsely marked as fake. Senator Josh Becker, who carried the bill, said some methods "aren't yet robust enough to withstand adversarial exploitation." The law's escape hatch — compliance "to the extent it is technically feasible" — is never defined, which leaves the word to a court.

## Timeline

| Date | What happens |
|---|---|
| October 13, 2025 | AB 853 signed (Chapter 674); CATA operation pushed to August 2, 2026 |
| September 30, 2026 | SB 1000 signed (Chapter 861), urgency: 1M-user threshold deleted, verification-tool rename |
| January 1, 2027 | §22757.3.1 and §22757.3.2 operative: platform provenance checks, hosting-platform duty |
| January 1, 2028 | Capture devices (cameras, phones, recorders) first sold on or after this date must offer and default to latent disclosures |
| January 1, 2029 | Assistive-technology carve-out ends; §22757.4.1 ($50,000 penalty) repeals |

## What to do before the deadline

- If you publish image, audio or video outputs, keep the provenance metadata intact. Re-encoding to a profile that drops C2PA or EXIF is the cheapest way to lose compliance evidence.
- If you host model weights, start inventorying what you mirror and whether the producer embeds disclosures — the law punishes "knowingly," so a documented audit is the defence.
- If you build editing tools, do not strip provenance data as a default; for platforms over the user threshold, that is the prohibited act.

## Sources

- California AB 853 (Wicks), Chapter 674, approved October 13, 2025 — text as chaptered: https://leginfo.legislature.ca.gov/faces/billTextClient.xhtml?bill_id=202520260AB853
- California SB 1000 (Becker), Chapter 861, approved September 30, 2026 — text as chaptered: https://leginfo.legislature.ca.gov/faces/billTextClient.xhtml?bill_id=202520260SB1000
- Reclaim The Net, "California Outlaws Free AI Tools That Won't Secretly Tag Your Pictures" (December 2026), including the Assembly privacy committee analysis quotes: https://reclaimthenet.org/california-outlaws-ai-tools-without-image-tagging
- Google, Gemini API image generation docs — "All generated images include a SynthID watermark": https://ai.google.dev/gemini-api/docs/image-generation
- Wikimedia Commons, File:California State Capitol building.jpg — Quintin Soloviev, CC BY 4.0: https://commons.wikimedia.org/wiki/File:California_State_Capitol_building.jpg

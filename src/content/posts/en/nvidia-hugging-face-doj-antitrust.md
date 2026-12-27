---
title: "NVIDIA's Hugging Face deal: four Senate Democrats ask the DOJ to block it — what the December 20 letter says (2026)"
pubDatetime: 2026-12-27T15:05:00Z
modDatetime: 2026-12-27T15:05:00Z
description: "Warren, Schumer, Cantwell and Schiff sent a December 20 letter asking the DOJ Antitrust Division to scrutinize NVIDIA's $12.93 billion purchase of Hugging Face and block it if it breaks antitrust law. The letter's argument, the numbers behind it ($12,930,300,000, 18M developers, ~90% GPU share), and what NVIDIA and Hugging Face say back."
tags: [policy, antitrust, hugging-face, nvidia, open-weights]
draft: false
ogImage: "../../../assets/images/blog/nvidia-hugging-face-doj-antitrust-cover.jpg"
---

![NVIDIA's blog post announcing the Hugging Face acquisition for $12,930,300,000](../../../assets/images/blog/nvidia-hugging-face-doj-antitrust-cover.jpg)

*NVIDIA's announcement post, written by Jensen Huang on September 3, 2026. Captured 2026-12-27.*

Four senior Senate Democrats want the Department of Justice to stop NVIDIA from buying Hugging Face. In a letter dated **December 20, 2026** and released by Senator Elizabeth Warren's office on **December 21**, Elizabeth Warren, Chuck Schumer, Maria Cantwell and Adam Schiff ask the Antitrust Division to "closely scrutinize this deal for anticompetitive harms to businesses and consumers and block this deal should it be found to violate antitrust law."

It is a letter, not a lawsuit, and it does not change the deal today. What makes it worth reading is who signed it: all four take senior roles when Democrats take the Senate majority in January — Warren chairs Banking, Cantwell chairs Commerce, Schumer becomes majority leader, and Schiff sits on Judiciary. In other words, these are the four people who will be writing the oversight letters for the next two years.

## The deal, in one table

| Item | Detail |
|---|---|
| Announced | September 3, 2026, in a blog post by Jensen Huang |
| Price | $12,930,300,000 |
| Structure | About $11.9B to Hugging Face stockholders, plus up to about $1B in retention equity for employees joining NVIDIA |
| Expected close | First half of 2027, subject to regulatory approval |
| Reviews so far | DOJ inquiries reported by Reuters on October 28; European Commission said December 21 it will review the deal |
| What the letter asks | DOJ to scrutinize, and to block the deal if it finds antitrust violations |

## What the letter actually argues

The core claim is vertical integration. NVIDIA already holds "roughly 90% of the market for high-end data center GPUs," the letter says, and Hugging Face is "the AI industry's primary platform for developing and distributing open-source and open-weight AI models, datasets, and applications." Put the two together and, in the senators' words: "NVIDIA would become both the owner of the AI marketplace and one of its sellers."

![The December 20, 2026 Senate letter to the DOJ Antitrust Division, page 1](../../../assets/images/blog/nvidia-hugging-face-doj-antitrust-2.jpg)

*Page 1 of the letter to Associate Attorney General Stanley E. Woodward, Jr., dated December 20, 2026. The signatories are Warren, Charles E. Schumer, Maria Cantwell and Adam B. Schiff.*

Four specific harms follow in the text:

- **Placement and defaults.** NVIDIA could give models that run best on its chips higher placement in search and recommendations, or make its GPUs the default option on a model page.
- **Switching costs, not just availability.** The letter asks DOJ to investigate "increased switching costs and technical and economic barriers to using NVIDIA alternatives, not merely whether alternatives are still technically offered on the platform."
- **Safety.** Deeper "financial entanglements" with the rest of the industry could "discourage companies from holding one another accountable for safety failures."
- **National security.** The senators cite reporting that Huang was targeted by a suspected Chinese intelligence operation, plus NVIDIA's lobbying to sell advanced chips to China, as reasons not to concentrate that much leverage in one company.

## The pushback

NVIDIA committed in September that "Hugging Face will remain an open platform for the entire AI ecosystem" and that "NVIDIA compute will not be required to build on or deploy through Hugging Face." Huang also said the platform will keep supporting multi-cloud and multi-accelerator development, which is the sentence the company's lawyers will point at first.

Hugging Face chief executive Clément Delangue called the senators' push "a mistake" and argued that undermining the platform's neutrality would damage the business NVIDIA is buying. Andreessen Horowitz general partner Martin Casado and several open-source developers criticised the letter too. The counter-argument, laid out on X by Lorand Laskai, is that a voluntary neutrality pledge is not binding, and that NVIDIA has bought companies before — OctoAI, Cumulus, Bright Computing, Mellanox — and then reorganized the portfolio.

Meanwhile the reviews the letter is asking for already exist in half-built form. Reuters reported on October 28 that the DOJ was making inquiries about the purchase, including NVIDIA's acquisitions, investments and customer pressure. Bloomberg reported in September that the department was also looking at whether NVIDIA's $20 billion licensing arrangement with Groq was structured to avoid antitrust review.

## If you just call models

None of this changes an API request this week. The part that could change, slowly, is distribution: if Hugging Face's catalog or its inference partners start steering by hardware, the "download the weights" path that open-model users rely on gets less neutral. Weights you have already downloaded stay yours, and the licenses (MIT, Apache 2.0, custom) do not change because of an ownership transfer.

Calling the same models through a gateway is unaffected either way. On [Poixe AI](https://poixe.com/pricing), `/v1/models` listed 188 model IDs on December 27, 2026, including `deepseek-v4-flash`, `deepseek-v4-pro`, `qwen3-coder-480b-a35b-instruct` and `kimi-k3`, billed at 80% of list price, with top-ups from $5. The base URL for OpenAI-compatible and Responses calls is `https://api.poixe.com/v1`; Anthropic Messages takes `https://api.poixe.com` with no `/v1`. That is also the cheapest way to try a new open-weight release before deciding whether you want the checkpoint on your own disk.

## Sources

- Warren Senate office press release, December 21, 2026 (linked letter text): https://www.warren.senate.gov/newsroom/press-releases/warren-schumer-cantwell-schiff-call-on-doj-to-scrutinize-nvidias-acquisition-of-hugging-face-and-block-transaction-if-it-finds-violations-of-antitrust-law/
- Letter to Associate Attorney General Stanley E. Woodward, Jr., dated December 20, 2026 (PDF, 7 pages): https://www.warren.senate.gov/wp-content/uploads/2026/12/2026.12.20-Letter-to-DOJ-re-NVIDIAs-Acquisition-of-Hugging-Face.pdf
- Commerce Committee Democrats release of the same letter: https://www.commerce.senate.gov/press/dem/release/cantwell-warren-schumer-schiff-call-on-doj-to-scrutinize-nvidias-acquisition-of-hugging-face-block-transaction-if-it-finds-violations-of-antitrust-law/
- Jensen Huang, "NVIDIA to Acquire Hugging Face," NVIDIA Blog, September 3, 2026: https://blogs.nvidia.com/blog/nvidia-to-acquire-hugging-face
- Reuters, "US DOJ is inquiring about Nvidia's purchase of Hugging Face" (October 28, 2026): https://www.reuters.com/world/us-doj-is-inquiring-about-nvidias-purchase-hugging-face-sources-say-2026-10-28/
- Wall Street Journal, "EU Officials Set to Review Nvidia's $13 Billion Hugging Face Deal" (December 21, 2026): https://www.wsj.com/business/eu-officials-set-to-review-nvidias-13-billion-hugging-face-deal-bb7b204c
- PYMNTS/Reuters summary of the DOJ inquiry and the Groq review: https://www.pymnts.com/cpi-posts/nvidias-12-9-billion-hugging-face-deal-draws-justice-department-questions/
- Dealroom, "Senators urge DOJ to scrutinise Nvidia's $13B Hugging Face deal" (Delangue and Laskai reactions, deal terms, third-party): https://dealroom.co/news/184224-senators-urge-doj-to-scrutinise-nvidia-s-13b-hugging-face-deal/
- The Verge, "Top Democrats warn Nvidia's Hugging Face deal could consolidate its power" (third-party): https://www.theverge.com/policy/1060563/top-democrats-warn-nvidias-hugging-face-deal-could-consolidate-its-power
- Poixe AI `/v1/models` (188 IDs, 2026-12-27) and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing

---
title: "TRACE Act (H.R. 11301): ID checks before you download Qwen or DeepSeek — what the bill actually says (December 2026)"
pubDatetime: 2026-12-27T14:30:00Z
modDatetime: 2026-12-27T14:30:00Z
description: "H.R. 11301, introduced December 9 by Reps. Gottheimer and Moolenaar, would make platforms like Hugging Face and GitHub collect a name, country, verified email and phone number from anyone downloading a covered model, and a government ID from uploaders. Fines: up to $50,000 per platform violation and $10,000 for knowingly false information. It is not law, and the size threshold is not even in the text."
tags: [policy, open-weights, trace-act, ai-policy]
draft: false
ogImage: "../../../assets/images/blog/trace-act-hr-11301-open-weights-id-check-cover.png"
---

![Excerpt of H.R. 11301 as introduced: TRACE Act, December 9, 2026, with the list of information downloaders would have to give](../../../assets/images/blog/trace-act-hr-11301-open-weights-id-check-cover.png)

*H.R. 11301 as introduced in the House, captured from GovInfo on 2026-12-27. Section 2(a) lists what a "downloader of a covered model" would have to hand over before the download.*

A House bill called the **TRACE Act (H.R. 11301)** has been sitting in the Committee on Energy and Commerce since December 9, and on December 27 a clip of Yann LeCun calling it "the death of open AI" made the rounds again. LeCun's version is blunt: huge fines for downloading Chinese models that are "essentially open," and liability for whoever distributes an open model that causes harm somewhere in the world.

The actual bill text is narrower than that, and duller. Here is what it says, with the section numbers, plus the second draft everyone is arguing about in the same breath.

## What the bill does

| Question | Answer in the text |
|---|---|
| Status | Introduced 12/09/2026 by Rep. Josh Gottheimer (D-NJ-5), for himself and Rep. John Moolenaar (R-MI). Referred to Energy and Commerce. Not law; no committee action found as of 12/27 |
| Who has to collect | "Covered platforms": any online service that hosts or distributes a covered model for download and is based in the US or serves US users (Sec. 2(f)(6)). The sponsors named Hugging Face and GitHub; the text names no platform |
| When | Commerce (via OICTS) must require the collection not later than 1 year after enactment (Sec. 2(a)) |
| Downloader gives | Name, country, affiliation, verified email and phone number, payment information if applicable (Sec. 2(a)(1)) |
| Uploader gives | Individual: a government ID. Organization: formation documents, EIN if applicable, and the identity of each beneficial owner (Sec. 2(a)(2)) |
| Fine | Platform: up to $50,000 per violation. User who knowingly gives false information: up to $10,000 per violation (Sec. 2(d)) |

The bill text never says "China". It says "foreign entity of concern" and cross-references 42 U.S.C. §18741(a), where the term points to "covered nation" as defined in 10 U.S.C. §2533c(d) — renumbered §4872 — which lists North Korea, China, Russia and Iran. So the countries arrive by reference, not by name.

## Which models count

A "covered model" is a foundation model, AI agent or tool **from a foreign entity of concern, or derived from one** (Sec. 2(f)(5)(A)). "Derived from" explicitly includes anything made by **fine-tuning, distilling, merging, quantizing** or otherwise modifying the weights (Sec. 2(f)(8)). A GGUF copy of Qwen uploaded by someone in Ohio is inside the definition.

For a foundation model there is a third condition, and this is the part that makes the scope unknowable today: it must be above a **parameter threshold the Secretary of Commerce has not set yet** (due within one year of enactment, updated at least annually), or be designated by the Secretary at any time, or be declared by the uploader as trained, tuned or marketed for a "covered use" — an offensive cyber operation or a chemical, biological, radiological or nuclear weapon (Sec. 2(c), 2(f)(5)(B)). Agents and tools need only the foreign-origin test.

"Download" means any transfer of a covered model's weights or files to a user, "including through a website, command-line tool, or application programming interface" (Sec. 2(f)(9)). That clause is about shipping someone the weights over an API, not about inference requests.

## The records, briefly

Registration information includes the date, time, IP address and the identity of the model downloaded, kept until two years after the user's account was last accessed (Sec. 2(b)(6), 2(f)(13)). Platforms may use it only to comply, may not sell it or use it for ads or training, may disclose it only to Commerce or law enforcement with a warrant, court order or subpoena, and must report a breach within 30 days (Sec. 2(b)).

The bill also blocks some of the obvious overreach: it does not authorise denying access to a compliant user, does not require registration for anything that is not a covered model, and does not require pre-approval before a model goes up (Sec. 2(e)). Platforms get a safe harbour if they keep a compliant programme and act within 10 business days of a report (Sec. 2(d)(3)).

## The other bill in the room

LeCun said "bills", plural. The other one is the **SAFE AI Act**, a discussion draft released December 2 by Reps. Sara Jacobs (CA-51), Celeste Maloy (UT-02) and Don Beyer (VA-08) — 100-plus pages, not introduced, with action expected in the next Congress. It applies to models trained with at least 10^26 compute operations by developers that spent $100 million on AI training in the previous 12 months, says a model produced by "fine-tuning, distillation, quantization, pruning, or merging" of a frontier model is itself a frontier model, and under Sec. 802 makes developers liable for reasonably foreseeable third-party injuries "regardless of the degree of care exercised."

## Why it is loud today

A clip posted on December 27 by @rohanpaul_ai (476 likes, 57.9K views that evening) carries LeCun's quote; Crypto Briefing dates the panel, at the Collège des Bernardins, to December 18. The same day, the Open Intelligence Foundation's open letter opposing the bill — "Knowledge is not contraband. Code is expression." — counts signing from Andrew Ng and Jeff Dean (he said he signed on December 16) through Clem Delangue, Percy Liang, Ion Stoica, Sebastian Raschka, Martin Casado, DHH and Chip Huyen. The letter asks Congress to reject the TRACE Act as written and cites Lamont v. Postmaster General and Bernstein v. U.S. Department of State on receiving foreign knowledge and code as speech. Neither Hugging Face nor GitHub has said anything public about the bill that we could find.

## If you only call models over an API

Nothing changes this week: a bill in committee has no effect, and no registration exists. If it does pass in something like this shape, the burden lands on people who pull or publish weights. Calling a model through a gateway stays a normal inference request. On [Poixe AI](https://poixe.com/pricing) on December 27, 2026, `/v1/models` listed 188 IDs, including `deepseek-v4-flash`, `deepseek-v4-pro`, `qwen3-coder-480b-a35b-instruct` and `kimi-k3`, at list price 80%, top-ups from $5, base URL `https://api.poixe.com/v1` — which is also the cheap way to test a model before deciding whether you want its weights on your own disk.

![The Open Intelligence Foundation's open letter to Congress, captured 2026-12-27, naming the TRACE Act (H.R. 11301)](../../../assets/images/blog/trace-act-hr-11301-open-weights-id-check-2.png)

*The Open Intelligence Foundation's letter, captured 2026-12-27. Signatures are still being added on the page.*

## Sources

- H.R. 11301, TRACE Act, as introduced (GovInfo, December 9, 2026): https://www.govinfo.gov/content/pkg/BILLS-119hr11301ih/html/BILLS-119hr11301ih.htm
- Congress.gov, H.R. 11301 — sponsor, committee, status "Introduced": https://www.congress.gov/bill/119th-congress/house-bill/11301
- 42 U.S.C. §18741(a) (definition of "foreign entity of concern"): https://www.law.cornell.edu/uscode/text/42/18741
- 10 U.S.C. §4872 (covered nation list, formerly §2533c): https://www.law.cornell.edu/uscode/text/10/4872
- Open Intelligence Foundation, "Protect Open Models. Protect Free Speech. Protect American Innovation.": https://openintelligence.foundation/protect-open-models/
- Rohan Paul on X, December 27, 2026 (LeCun clip): https://x.com/rohanpaul_ai/status/2136997996319703265
- Reps. Jacobs, Maloy, Beyer, SAFE AI Act discussion draft, December 2, 2026: https://sarajacobs.house.gov/news/press-releases/reps-sara-jacobs-celeste-maloy-don-beyer-release-discussion-draft-text-of-bold-bipartisan-ai-safety-legislation · draft PDF: https://sarajacobs.house.gov/imo/media/doc/safe_ai_act.pdf
- LLM Threats, section-by-section reading of H.R. 11301 (third-party): https://llmthreats.com/guides/trace-act-explained-open-model-hosting
- Crypto Briefing, on LeCun's remarks and the December 18 panel (third-party): https://cryptobriefing.com/lecun-proposed-us-bills-chinese-ai-models/
- Poixe AI `/v1/models` (188 IDs, December 27, 2026) and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing

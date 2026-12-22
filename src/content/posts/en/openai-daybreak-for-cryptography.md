---
title: "Daybreak for Cryptography: OpenAI's trusted-access pilot is an interest form, not a program yet (December 2026)"
pubDatetime: 2026-12-22T10:45:00Z
modDatetime: 2026-12-22T10:45:00Z
description: "On 21 December 2026 OpenAI's cyber safety lead Fouad Matin announced Daybreak for Cryptography, and Sam Altman quote-posted it hours later (4,760 likes). The Alpha interest form says timing, eligibility, models and access are all undecided. Ten days earlier 338 cryptography researchers signed a letter asking for this — and the same day Anthropic's Opus 5.6 launch said it would redirect most cryptography research to Opus 5.5."
tags: [openai, anthropic, cryptography, ai-safety]
draft: false
ogImage: "../../../assets/images/blog/daybreak-cryptography-cover.png"
---

![A Statement from Cryptography Researchers, 11 December 2026](../../../assets/images/blog/daybreak-cryptography-cover.png)

*The open letter from cryptography researchers, signed on 11 December 2026. The page listed 338 signatures when checked on 22 December. Screenshot of cryptography-letter.ai.*

Search "Daybreak for Cryptography" today and you get two posts on X and a Google Form. That is the whole program as of 22 December 2026: no opening date, no model list, no eligibility rules. It is a door being sketched, not opened — but it is the first time OpenAI has said publicly that its cryptography safeguards are blocking the researchers it depends on.

## What was announced, and by whom

At 20:54 UTC on 21 December, Fouad Matin — OpenAI's cyber preparedness and safety lead — posted:

> "We trust modern cryptography in large part because independent researchers have spent decades on exploratory research. Safeguards can sometimes get in the way of that work. We're working on a trusted access pilot: Daybreak for Cryptography"

The post linked to a Google Form titled **Daybreak for Cryptography (Alpha Interest Form)**. It had 422 likes and about 285,000 views when checked on 22 December.

At 01:02 UTC on 22 December, Sam Altman quote-posted it: "AI can help make the internet much more secure than it is today, and we want to work with the cryptography community to do that." That post carried 4,760 likes, 334,000 views and 632 replies at the same check.

The pilot also appears as a single paragraph near the end of OpenAI's 21 December release for GPT-6.2 Cyber. After noting "significant advances in model capabilities in cryptography and cryptanalysis domains", it says the added safeguards "can also get in the way of legitimate research, including in areas of mathematics", and that OpenAI plans to "iteratively extend trusted access through a pilot program, Daybreak for Cryptography".

## What the form actually says

The form is public but asks you to sign in with Google. Its own text sets the expectations low:

- "We're planning to extend Daybreak to support research in cryptography."
- "We haven't yet decided when the program will open, who will be eligible, which models will be available, or how access will work."
- "Submitting this form registers your interest and does not guarantee access."
- "Don't include private keys, confidential data, or details of undisclosed vulnerabilities."

What it asks for: a ChatGPT email, whether you have "completed Daybreak verification and set up a hardware security key" on that account, your primary role, the research you would like to pursue, and public links to papers, preprints, code or audits. That is an identity questionnaire for a high-assurance program, not an access grant.

## Five dates that got here

| Date (2026) | What happened |
|---|---|
| 2 Dec | NSA advises organisations to move immediately to post-quantum cryptography |
| 5 Dec | OpenAI and Anthropic joint statement: researchers at both labs "separately found weaknesses in some of the cryptography that protects the internet" while testing unreleased models; both tightening safeguards and moving their own systems to post-quantum migration in the first half of 2027 |
| 8 Dec | Anthropic updates its Usage Policy to prohibit Claude from developing "novel or improved methods to break widely used cryptography"; live on Opus 5.5, Fable 5.2 and Mythos 5.2, expected to affect under 0.006% of sessions on Opus |
| 11 Dec | "A Statement from Cryptography Researchers" goes up; 338 signatures by 22 December, including Turing Award laureate Martin Hellman, Dan Boneh, Nadia Heninger and Matthew Green. It asks both labs for access to state-of-the-art models "under narrow safeguards against misuse" |
| 21 Dec | OpenAI ships GPT-6.2 Cyber and names the cryptography pilot; Anthropic ships Opus 5.6 and Sonnet 5.6 with classifiers that redirect "most research on cryptography, number theory, complexity theory, and quantum algorithms" to the 5.5 models |

The letter's argument is asymmetry: attackers can reach for other models to hunt the same flaws, so restrictions that slow defenders help attackers. Ten days after the letter, OpenAI's answer was to vet the person; Anthropic's, published the same day, was to limit the subject.

![Anthropic's Opus 5.6 launch page, section 'Cryptography and advanced mathematics'](../../../assets/images/blog/daybreak-cryptography-2.png)

*Anthropic's launch post for Opus 5.6: classifiers redirect "most research on cryptography, number theory, complexity theory, and quantum algorithms" to Opus 5.5 and Sonnet 5.5. Screenshot of anthropic.com, 2026-12-22.*

## The same problem, two different doors

| | OpenAI | Anthropic |
|---|---|---|
| Who gets relaxed rules | Vetted individual researchers (planned) | No one outside a small internal team that consults closely with the US government |
| Mechanism | Daybreak trusted-access pilot plus an interest form | Classifiers redirect queries to Opus 5.5 / Sonnet 5.5 |
| Status on 22 Dec | Timing, eligibility, models and access "not yet decided" | Live since the 21 December launch |
| Disclosure | Not addressed in the form | Long-term framework for staged disclosure, "additional details soon" |

The trade-off each lab is taking: vetting individuals does not scale, and hands a small group findings the rest of the field cannot check. Blocking the subject protects against misuse, but slows the open scrutiny that made modern cryptography trustworthy — and does nothing about a researcher who reaches for a less restricted model. Anthropic itself says the safeguards are deliberately conservative: "We would rather start too strict, and narrow the safeguards as we reduce false positives over time."

## What to watch

- **Eligibility.** The form asks whether you are "an individual security researcher"; whether independent academics qualify, or only people already inside Daybreak's organisational perimeter, is the first open question.
- **Model roster.** Access to a deliberately older model would not answer the letter's request for state-of-the-art systems.
- **Disclosure rules.** What participants may publish, and when.
- **Anthropic's framework.** It is the only one of the two that has committed to a timeline shape at all.

## If you are only calling the API

For ordinary coding and analysis nothing changes: both labs say these classifiers target cryptanalysis research, and Anthropic says Opus 5.5 and Sonnet 5.5 stay available with their existing classifiers. The redirect is opt-in on the API — Anthropic's launch post says it happens automatically in its apps and "can be enabled by developers using our API" through fallback models.

On Poixe AI both models were listed in `/v1/models` on 22 December (188 model IDs that morning). You switch by the `model` field: `claude-opus-5-6` at $4/$20 per million tokens, $3.20/$16 at the 8 折 rate, cache reads $0.16; `claude-sonnet-5-6` at $2/$10, $1.60/$8, cache reads $0.08.

## Sources

- [Fouad Matin on X — Daybreak for Cryptography announcement](https://x.com/fouadmatin/status/2135116661737111860) (21 Dec 2026, 20:54 UTC; 422 likes, ~285k views on 22 Dec)
- [Sam Altman on X — quote-post](https://x.com/sama/status/2135179055028662577) (22 Dec 2026, 01:02 UTC; 4,760 likes, 334k views, 632 replies on 22 Dec)
- [Daybreak for Cryptography (Alpha Interest Form)](https://forms.gle/KViPhe8JE5qEN6C17) (read 2026-12-22)
- [OpenAI — Introducing GPT-6.2 Cyber and cyber-critical models in Daybreak](https://openai.com/index/introducing-gpt-6-2-cyber/) (21 Dec 2026)
- [OpenAI and Anthropic — Joint statement on recent advances in cryptography](https://openai.com/index/joint-statement-recent-advances-cryptography/) (5 Dec 2026)
- [Anthropic — Updates to our Usage Policy and cyber safeguards for cryptanalysis](https://claude.com/changelog/cyber-safeguards-cryptanalysis) (8 Dec 2026)
- [A Statement from Cryptography Researchers](https://cryptography-letter.ai/) (11 Dec 2026; 338 signatures counted 22 Dec)
- [Anthropic — Introducing Claude Opus 5.6 and Claude Sonnet 5.6](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6) (21 Dec 2026, "Cryptography and advanced mathematics")
- [Anthropic docs — fallback models](https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback/reference/fallback-models)
- Poixe AI: `GET https://api.poixe.com/v1/models` (188 IDs, 2026-12-22), `price_v2` `claude/default/claude-opus-5-6` and `claude-sonnet-5-6` (level_config 0.8)
- Earlier posts: [GPT-6.3 Astra stopped answering cryptanalysis prompts](https://poixeai.github.io/blog/posts/en/astra-cryptanalysis-refusal/) (20 Dec 2026)

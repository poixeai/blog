---
title: "Google says an attacker copied code from Gemini 4 Hydrogen and Carbon over Christmas (December 2026)"
pubDatetime: 2026-12-29T17:25:00Z
modDatetime: 2026-12-29T17:25:00Z
description: "On December 29, 2026 Google published a five-paragraph post and Alphabet filed a Form 8-K Item 1.05: an attacker used a vulnerability involving an employee credential on December 24-25 to copy code from versions of Gemini 4 Hydrogen and Gemini 4 Carbon. Here is what the two documents say, what they leave out, and what it means if you call those models through an API."
tags: [gemini, security, google, news]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-code-theft-cover.png"
---

![Google's security post "Unauthorized exfiltration from a testing environment", dated Dec 29, 2026](../../../assets/images/blog/gemini-4-code-theft-cover.png)

*Google's own disclosure, published December 29, 2026 by Heather Adkins (VP, Security Engineering) and Chris Betz (CISO, Google Cloud). Source: blog.google.*

Two documents landed on December 29, 2026, saying the same thing in different registers: a short post on Google's blog, and an entry under Item 1.05 — "Material Cybersecurity Incidents" — in Alphabet's Form 8-K. On December 24 and 25, someone got into a Google cloud testing environment that hosts Gemini models and copied code from versions of two of them.

The two models named are **Gemini 4 Hydrogen** and **Gemini 4 Carbon** — not experimental builds, but, in Google's phrase, "widely available" models that the company sells through its API.

## What the filing says

| Item | Alphabet's 8-K, Item 1.05 |
|---|---|
| When | December 24 and 25, 2026 |
| Where | A standalone cloud testing environment hosting Gemini models |
| How | "The attacker exploited a vulnerability involving an employee credential" |
| What was copied | "Copies of code from versions of two widely available AI models — Gemini 4 Hydrogen and Gemini 4 Carbon" |
| What Google did | Security teams blocked the attacker's access to the testing environment |
| Who | Not named; Google says it is working with law enforcement |
| Filed | December 29, 2026 (signed by Kent Walker, Corporate Secretary) |

The blog post adds three negatives: "There are no signs of model tampering, insider involvement, or unauthorized access to customer, user, or training data." It also says Google has "seen no indication that the perpetrator accessed our other models — including our unreleased, next-generation offerings" and that its products and operations continue to operate normally.

![SEC Form 8-K, Item 1.05, Alphabet Inc., filed December 29, 2026](../../../assets/images/blog/gemini-4-code-theft-2.png)

*The 8-K text, captured 2026-12-30. Source: sec.gov (Alphabet Inc., accession 0001652044-26-000091).*

## What neither document says

The disclosure is short enough that the gaps are easy to list:

- **How much code, and which code.** Neither document gives a volume, a component list, or whether the copies include source, deployment code, configuration, or the trained weights. The word "weights" does not appear in the blog post or the 8-K.
- **How the credential leaked.** "A vulnerability involving an employee credential" is the whole description — no detail on whether it was a stolen token, an unpatched endpoint, or a misconfigured test identity.
- **Who did it.** No attribution and no timeline for the law-enforcement work.
- **The scope.** Reuters reported the story on December 29 and noted that Google "did not detail the scope of the theft" and did not immediately answer questions about the breach.

The one hint of scale is a sentence in the blog post: the breach came amid "a number of attempts to access, distill, or exfiltrate code of AI models from Google and other AI companies."

## The two models involved

Carbon was announced on October 28, 2026, initially for cybersecurity defenders, and became broadly available to consumers on November 10; Hydrogen shipped on November 12 and has since been succeeded at the top of the stack by Helium. Both are sold through paid APIs — Google's price list puts Carbon at $4 input / $20 output per million tokens and Hydrogen at $1.50 / $7.50.

That is the part that makes this a business story rather than an internal IT incident: the code copied came from models that outside developers pay per token to call.

## How Google frames the wider problem

The last two paragraphs of the post are unusual in a breach disclosure. Google says it "combine[s] automated detection, anti-distillation sampling, and rapid account enforcement with the layered controls of Google's Secure AI Framework (SAIF)" and then calls for "collective defense" across the industry — sharing threat intelligence, "coordinating with partners," and "helping to raise the bar." In plain terms: Google is describing a standing campaign of attempts to extract model code, not a one-off break-in.

"Distill" is the load-bearing word there. It is the industry term for using another company's model as a teacher — generating prompts and outputs from it to train your own — which is why a security post about a break-in ends up talking about account enforcement.

## What it means if you call these models

The intrusion was into a testing environment, not the serving path that answers API requests, and Google has not asked anyone to rotate keys, change passwords, or stop calling the API. If you call Gemini 4 Carbon or Hydrogen through a relay such as Poixe AI, this disclosure does not change anything you do:

- Poixe AI's model list (188 IDs on 2026-12-30) still includes `gemini-4-carbon`, `gemini-4-hydrogen` and `gemini-helium`; there is no `gemini-4-pro`.
- Pricing is official list × 0.8: Carbon at $3.20 input / $0.16 cached input / $16 output per million tokens, Hydrogen at $1.20 / $0.06 / $6.
- The relay's own key hygiene is a separate topic — if your concern is a leaked key rather than a leaked model, the failure you will see is a plain 403 and the fix is a rotation, covered in [Gemini API key reported as leaked](https://poixeai.github.io/blog/posts/en/gemini-api-key-leaked/).

What would change the picture is an update that includes the weights, or one that names an information leak on a system connected to the production serving path. Alphabet would file an amended 8-K (an 8-K/A) for that.

## Three things worth watching

1. **A follow-up filing.** If Google later quantifies the scope, the SEC route is an amended 8-K. Nothing in the December 29 filing says the scope was undetermined.
2. **Whether other labs disclose similar attempts.** Google's post explicitly says the attempts extended to "other AI companies," which makes a matching disclosure from another vendor the most likely next piece of news in this thread.
3. **Whether anti-distillation shows up in product policy.** The phrase "anti-distillation sampling" is a technical control Google has previously talked about; a breach disclosure that repeats it is a signal about how 2027 API terms and abuse rules get written.

## Sources

- Google, "Unauthorized exfiltration from a testing environment," December 29, 2026: https://blog.google/innovation-and-ai/technology/safety-security/unauthorized-exfiltration-testing-environment/
- Alphabet Inc., Form 8-K, Item 1.05, filed December 29, 2026: https://www.sec.gov/Archives/edgar/data/1652044/000165204426000091/goog-20261224.htm
- Reuters via Channel NewsAsia, "Google says attacker stole code of two Gemini AI models in data breach," December 29, 2026: https://www.channelnewsasia.com/business/google-says-attacker-stole-code-two-gemini-ai-models-in-data-breach-6741601
- 9to5Google, Gemini 4 Carbon announcement (October 28, 2026): https://9to5google.com/2026/10/28/gemini-4-carbon-announcement/
- 9to5Google, Gemini 4 Carbon consumer rollout (November 10, 2026): https://9to5google.com/2026/11/10/gemini-app-4-carbon/
- 9to5Google, Gemini 4 Hydrogen launch (November 12, 2026): https://9to5google.com/2026/11/12/gemini-4-hydrogen-launch/
- Google, Gemini API pricing: https://ai.google.dev/gemini-api/docs/pricing
- Poixe AI model list and pricing (`GET https://api.poixe.com/v1/models`, `backend.poixe.com/api/tool/price_v2`, checked 2026-12-30): https://api.poixe.com/v1/models and https://poixe.com/pricing

---
title: "Coevolution: a $50M thought-reading cap, a 27B 'brain-steered' model whose card never mentions brains, and Silicon Valley's plan to outrun the handover (December 2026)"
pubDatetime: 2026-12-27T08:35:00Z
modDatetime: 2026-12-27T08:35:00Z
description: "The Atlantic's December feature on 'the handover' pushed a Silicon Valley camp called Coevolution into the timeline: ex-OpenAI researcher Vie McCoy wants humans upgraded with neurotech, and Sabi's $50M cap is the showcase. What Sabi has actually published (no accuracy, no price), what its open-weight Sabi-Noema 1.5 is (a Qwen3.8-27B finetune with zero mentions of brain signals), and how to run it."
tags: [coevolution, bci, neurotech, open-weights, sabi]
draft: false
ogImage: "../../../assets/images/blog/sabi-coevolution-bci-cover.jpg"
---

![Sabi brand banner: a man in a beige knit cap with the overlay text 'Sabi' and 'Just think.'](../../../assets/images/blog/sabi-coevolution-bci-cover.jpg)

*Sabi's own homepage banner (sabi.com): the cap, and the tagline "Just think." — the product is still a waitlist.*

On 27 December a post from @kimmonismus (416 likes) pointed at a new word in Silicon Valley: **Coevolution**. The Atlantic's December feature, *"Silicon Valley Is Debating Whether AI Should Rule Us"*, describes a camp that rejects "the handover" — the idea, in the words of OpenAI's head of strategic futures Dean Ball, that "the forfeiture of human primacy over world affairs is inevitable" — and wants to upgrade humans instead of surrendering.

The showcase company in that article is **Sabi**, a Palo Alto startup with a brain-sensing cap. Its marketing says "Just think." Its model card, on the other hand, says nothing about thinking at all. Both halves of that gap are worth reading closely.

## What "Coevolution" is

The movement's name comes from the first Coevolution Conference in San Francisco, 4–6 December 2026, co-organised by **Vie McCoy**, who announced a resignation from a research role at OpenAI on 4 December with the line "I suspect we are on track for permanent human disempowerment" and the phrase "p(zoo) rather than p(doom)". Inside BCI reported that the conference sold out and that interest in it was "part of what inspired me to leave OpenAI".

McCoy's argument, as quoted by The Atlantic: "If we are going to advance frontier-model intelligence, we should also advance human intelligence." The conference had a neurotech track titled "Can neurotech enable us to advance human cognition to remain on the frontier?" with speakers from Merge Labs, Neuralink, Sabi, Conduit, Alljoined and Nectome.

The honest caveat is Inside BCI's own: McCoy "offers no evidence yet that neurotechnology can make healthy people smarter."

## What Sabi has actually put on the record

| Claim | Where it comes from | Independent check |
|---|---|---|
| $50M seed, led by Khosla Ventures; Accel, DST Global, Initialized, Collaborative Fund, Ascend, Kevin Weil | Sabi press release, 9 Oct 2026 | Forbes reported a **$600M** valuation, sourced to "a person familiar" |
| Cap lined with up to 100,000 sensors, each 1–5 mm, custom EEG chip reading through hair across up to a 5 mm gap | Sabi press release + Forbes | Company claim; chip ">50× as power-efficient as the TI ADS1299" is an *internal* benchmark |
| >100,000 hours of labelled neural recordings, "largest disclosed dataset of its kind" | Sabi press release | Claim; Frontier Files estimates ~1,000 h per volunteer if the ~100-person cohort from April reporting is right |
| Lab prototype transcribes thoughts at up to 77% accuracy (wired helmet, participants trained >2 weeks, 10,000 images) | CEO Rahul Chhabra to Forbes, Oct 2026 | Not reproduced; no error rate, calibration time or price published |
| First speed target ~30 words per minute | WIRED/eWeek April 2026, relayed | Frontier Files: about half of an implanted speech BCI in 2023, a fifth of normal speech |
| Early prototype to demo at CES 2027 | Press releases (Oct 9, Dec 11, Dec 15: AMD Ryzen AI, Qualcomm Snapdragon AR1+) | No ship date; sabi.com today is sensors copy plus a waitlist |

The skeptical voice comes from the company's own coverage: University of Chicago neurologist Nicholas Hatsopoulos told Forbes that signals coming through skull and scalp are lower quality, and that decoding thought this way "seems like a long stretch". Frontier Files grades "non-invasive EEG can decode imagined speech accurately enough for everyday typing" as **unproven**, and notes that two months after the seed round the site still showed only a waitlist.

![Sabi cap product image: a soft knit cap open to show a grid of gold sensor contacts on the inner band](../../../assets/images/blog/sabi-noema-cap-sensors.jpg)

*Sabi's cap image from sabi.com: the inside band is a grid of sensor contacts. The company calls them 1–5 mm EEG sensors that read through hair; the product has not shipped.*

## The open-weight model: 27B, Apache-2.0, and no mention of brains

On 11 December Sabi's AMD release said the team was releasing **Sabi-Noema 1.5**, "an open-weights 27B LLM … designed to be steered with brain signals", alongside a method it calls reinforcement learning with neural feedback. The model is real and public: [`sabicap/sabi-noema-1.5`](https://huggingface.co/sabicap/sabi-noema-1.5), Apache 2.0, uploaded 20 November 2026, 418 likes and 3,053 downloads on the main repo plus 53,429 on the GGUF repo when checked on 27 December.

Read the model card and the brain story disappears. It is a finetune of **Qwen3.8-27B** with a second routed pass through the middle layers (LoopRes, R=2), sold as "a token-efficient, factual, steerable companion for complex agentic and coding work". Searching the card for brain, neural or EEG returns nothing. The advertised benchmarks are coding and tool-use scores:

| Benchmark | Sabi-Noema 1.5 | Qwen3.8-27B | GPT-6 Luna | Claude Haiku 5.5 |
|---|---|---|---|---|
| Terminal-Bench 2.1 | 78.7 | 73.0 | 71.9 | 70.8 |
| DeepSWE | 50.4 | 42.5 | **62.0** | 51.3 |
| SWE-bench Multilingual | 77.3 | 70.0 | 70.7 | 79.0 |
| GPQA-Diamond | **90.9** | 90.4 | 89.4 | 89.4 |
| τ²-bench | **92.1** | 83.8 | 73.0 | 86.0 |
| MCPMark (55 local tasks) | 76.4 | 74.1 | 72.7 | 67.3 |
| Nous "propaganda" eval, flagged % ↓ | 0.07 | 20.6 | 0.02 | 0.00 |

So the "brain-steered" claim and the shipped artifact are two different things: the open release is a strong small coding model with an interesting base-model swap, and the neurotech link is a research direction the card does not document.

## If you want to run it

- BF16 is 55 GB; GGUF Q4_K_M is 16 GB, Q8_0 is 27 GB, and both ship a setup script.
- **The gotcha:** stock vLLM, SGLang and llama.cpp run each stored layer once and silently skip the second LoopRes pass. The card says to install its `vllm-loopres` plugin or apply the SGLang/llama.cpp patch, and to keep `loopres_adapter/` next to the weights — otherwise you are benchmarking half a model.
- Optional DFlash2 speculative decoding: the card reports 2.95× faster single-request decoding on one B200 (BF16, 7 draft tokens) and 2.10× throughput at concurrency 16. On AMD Strix Halo it claims 12–13 tok/s native, 36–40 with DFlash2.

If what you actually need is an open-weight 27B-class model behind a key, without patching a runtime, the hosted route is the fast route: Poixe's `https://api.poixe.com/v1/models` listed 188 model IDs on 27 December, priced at list × 0.8 with a $5 minimum top-up, OpenAI-compatible on `/v1/chat/completions`.

## What is still unproven

- No independent decoding accuracy, word error rate, calibration time or price for the cap.
- No public demo outside Sabi's own materials yet; CES in January 2027 is the first promised prototype showing.
- Whether "brain-steered" survives contact with a real evaluation: today the claim lives in a press release, not in the model card or a paper we could find.

## Sources

- [The Atlantic, December 2026: "Silicon Valley Is Debating Whether AI Should Rule Us"](https://www.theatlantic.com/technology/2026/12/ai-handover-coevolution/689797/)
- [OpenAI: "The Silent Consensus" (Dean Ball)](https://openai.com/index/the-silent-consensus/)
- [Inside BCI, 9 December 2026: "OpenAI researcher Vie McCoy quits to make humans smarter with neurotechnology"](https://insidebci.com/news/2026-12-09-vie-mccoy-quits-openai-coevolution-neurotech-human-uplift-coevcon)
- [Sabi press release via GlobeNewswire, 9 October 2026: "$50 Million Seed Round Led by Khosla Ventures"](https://www.globenewswire.com/news-release/2026/10/09/3378310/0/en/sabi-raises-50-million-seed-round-led-by-khosla-ventures-to-put-a-brain-ai-interface-inside-a-baseball-cap.html)
- [Forbes, 9 October 2026: "Vinod Khosla Backs An AI Startup Building A Mind-Reading Baseball Cap"](https://www.forbes.com/sites/rashishrivastava/2026/10/09/vinod-khosla-backs-an-ai-startup-building-a-mind-reading-baseball-cap/)
- [GlobeNewswire, 11 December 2026: Sabi and AMD on-device Brain-AI interface, Sabi-Noema 1.5](https://finance.yahoo.com/technology/ai/articles/sabi-builds-device-ai-models-163000819.html)
- [GlobeNewswire, 15 December 2026: Sabi and Qualcomm Snapdragon START](https://globenewswire.com/news-release/2026/12/15/3422214/0/en/sabi-is-building-consumer-bci-in-a-cap-leveraging-qualcomm-s-snapdragon-start.html)
- [Frontier Files, File 014 "Sabi, the record" (rev. 11 December 2026)](https://thefrontierfiles.com/files/014-sabi/record)
- [Hugging Face: sabicap/sabi-noema-1.5 model card](https://huggingface.co/sabicap/sabi-noema-1.5)
- [sabi.com](https://sabi.com/) and `https://api.poixe.com/v1/models`, both checked 27 December 2026

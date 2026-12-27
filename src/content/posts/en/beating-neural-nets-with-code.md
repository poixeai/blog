---
title: "Beating Neural Nets With Code: GPT-6.3 Astra wrote a 237-line ImageNet classifier that beats AlexNet (66.0% top-1)"
pubDatetime: 2026-12-27T06:40:00Z
modDatetime: 2026-12-27T06:40:00Z
description: "OpenAI researcher Jiayi Weng asked GPT-6.3 Astra to write an ImageNet classifier with no neural networks and no gradient descent. It hit 66.0% top-1, ahead of AlexNet's 56.5%, in 237 lines of Python. Here is what it computes, where it still loses to CNNs, and how to rerun it."
tags: [ai-research, openai, gpt-6-3-astra, image-classification]
draft: false
ogImage: "../../../assets/images/blog/beating-neural-nets-with-code-cover.jpg"
---

![Cover illustration from the post: a smiling piece of code punches AlexNet and kicks Deep RL](../../../assets/images/blog/beating-neural-nets-with-code-cover.jpg)

*Illustration from the author's post. Source: trinkle23897.github.io/beating-neural-nets.*

Six months ago, OpenAI research engineer Jiayi Weng (翁家翌) wrote in [Learning Beyond Gradients](https://trinkle23897.github.io/learning-beyond-gradients/#en) that he "cannot imagine an agent writing pure Python code, without a neural network, to solve ImageNet." On December 24 he published [Beating Neural Nets with Code](https://trinkle23897.github.io/beating-neural-nets/) with the follow-up line: "Six months later, 6.3 Astra wrote it."

GPT-6.3 Astra (at its max setting) wrote a classifier that scores **66.0% top-1 on ImageNet-1K without a neural network or gradient descent anywhere** — not in training, not at inference. TorchVision's AlexNet gets 56.5%. ResNet-18 gets 69.8%. The training code, prompts and weights are in the [GitHub repo](https://github.com/Trinkle23897/beating-neural-nets).

## What he actually asked for

Two fresh sessions — one with GPT-6.2 Astra, one with GPT-6.3 Astra — were told to start from scratch on ImageNet-1K and maximize top-1 accuracy, with neural nets, pretrained features and gradient descent banned even during training. The algorithm choice was left to the model. Both sessions independently picked the same recipe: **Fisher vectors** to extract features, **ridge regression** to classify.

That is the same feature family the ISI team used to finish second behind AlexNet in the 2012 ImageNet challenge. Weng's framing: swap the classifier and stage a rematch.

Two rounds of selection followed, four fresh sessions per round compared on 16,000 development images. The round-two winner was retrained on the full training set and scored 66.0% top-1 / 83.9% top-5 on the official validation set.

![The ImageNet-1K comparison table from the post: AlexNet 56.5%, HL (6.2 Astra) 59.3%, HL (6.3 Astra) 66.0%, ResNet-18 69.8%](../../../assets/images/blog/beating-neural-nets-with-code-2.png)

*The comparison table from the post. "HL" is Heuristic Learning — the author's label for code policies written and revised by a model. Screenshot captured 2026-12-27.*

| ImageNet-1K | Top-1 | Top-5 | Weights (MiB) | H200 single-image p95 (ms) |
| --- | --- | --- | --- | --- |
| AlexNet · TorchVision | 56.5% | 79.1% | 233.09 | 17.38 |
| HL (GPT-6.2 Astra) | 59.3% | 79.5% | 62.28 | 21.54 |
| HL (GPT-6.3 Astra) | **66.0%** | 83.9% | 62.18 | 20.77 |
| ResNet-18 · TorchVision | 69.8% | 89.1% | 44.66 | 20.98 |

## What 237 lines of Python compute

The inference program is 237 lines of Python. To recognize a Persian cat it resizes the photo to nine scales, derives color and edge-direction descriptors, then measures how patches differ from **992 common patterns** learned from the training set. That turns one photo into a 239,072-number Fisher vector.

Classification is a closed-form solve, not an optimization loop: one ridge-regression step gives the weights for all 1,000 classes at once. Then GPT-6.3 added a second-stage heuristic of its own: it takes the top 25 candidate classes, looks at the 512 classes that co-score highest with each candidate on training data, and asks whether the pattern looks more like a true cat or a past false alarm. (For Persian cat, the top four "neighbors" were Angora rabbit, Pomeranian, Pekingese and hamster — the first actual cat appeared at number five.) After re-scoring, it picks the top five of 1,000.

## Where the code still loses

Weng tested the same recipe against CNNs trained from scratch on four more vision tasks. Fisher + ridge lost every one:

| Task | Metric | Fisher + ridge | CNN |
| --- | --- | --- | --- |
| Fashion-MNIST | Accuracy | 93.61% | 94.77% |
| Omniglot (20-way one-shot) | Accuracy | 90.00% | 93.25% |
| CamVid (unseen video) | mIoU | 45.1 | 55.2 |
| NYU Depth V2 | RMSE (m, lower is better) | 0.83 | 0.71 |

On the control benchmarks the picture is mixed in a more interesting way. GPT-6.3 Astra also wrote heuristic policies for **104 Atari games and 11 MuJoCo tasks** in EnvPool. Against Weng's own best heuristics from six months ago (57 Atari games), the new ones won 53, tied 2, lost 2 — Montezuma's Revenge went from 400 to an average of 389,348. Against a strong neural baseline, it's a different story: versus the Agent57 mean across 57 games, the code policies went **19 wins, 1 tie, 37 losses**. On MuJoCo, mean return across 11 tasks gave **7 wins, 1 tie, 3 losses** against the strongest network per task.

## Go: 2,000 lines, 75% against Pachi 500

The Go experiment is the one worth reading twice. First, GPT-6.3 Astra played 19×19 Go directly against Pachi 500: 32 games, 6 wins. Then it wrote a player from scratch — MCTS plus self-play, no neural net, about **2,000 lines of C++** with a **34.9 MiB** learned file. It played 36,000 self-play games, and the selected version beat Pachi 500 in **384 of 512 games (75.0%)**, GNU Go 10 in 279/512 (54.5%), and KataGo S65M at one visit in 64/512 (12.5%).

Spending the same model on improving a policy instead of picking moves: about 920 Elo playing directly, about 1,290 Elo for the program it wrote, per the author's performance-rating estimate against three engines.

## What to be skeptical about

- **It's one person's blog, not a paper.** No peer review, no third-party replication. The post carries a disclaimer that the views are the author's, not his employer's.
- **The author says he barely tuned it.** "I didn't spend much time tuning all the details. I think HL can do a lot better."
- **The learning is still ML.** Fisher vectors, k-means dictionaries and ridge regression are classical methods; what changed is that a language model designed the pipeline and wrote the code.
- **Read the columns carefully.** On Atari the three columns in the post use different preprocessing and opening conditions, and the "wins" against his earlier heuristics are not wins against neural nets.

## Rerun it yourself

The repo ships prompts, per-task recipes, checkpoints for the ImageNet policies, and verification scripts (`python3 beyond-imagenet/verify.py` needs only NumPy). The weights are small — 62 MiB for the classifier, 34.9 MiB for the Go player. As of 2026-12-27 the repo had 26 stars.

If you want to rerun the generation side rather than the evaluation, both models in the post are reachable through an OpenAI-compatible endpoint: Poixe's `/v1/models` lists `gpt-6.3-astra` and `gpt-6.2-astra` by those exact IDs (188 model IDs in total on 2026-12-27). The platform lists both at **$8 per 1M input tokens / $40 per 1M output tokens** (cached input $0.40), and bills the official price times a platform discount, per Poixe's pricing doc — at 20% off that's $6.40 / $32.00. The same key also covers the rest of the catalogue at `https://api.poixe.com/v1`.

## Sources

- [Beating Neural Nets with Code — Jiayi Weng's post](https://trinkle23897.github.io/beating-neural-nets/) (published 2026-12-24)
- [Learning Beyond Gradients — the earlier post](https://trinkle23897.github.io/learning-beyond-gradients/#en)
- [GitHub: Trinkle23897/beating-neural-nets](https://github.com/Trinkle23897/beating-neural-nets) (stars: 26, queried 2026-12-27 via the GitHub API)
- [EnvPool PR #462 — 104 Atari heuristic policies](https://github.com/sail-sg/envpool/pull/462) and [PR #461 — 11 MuJoCo tasks](https://github.com/sail-sg/envpool/pull/461)
- [Poixe API models list](https://api.poixe.com/v1/models) and [Poixe pricing docs](https://docs.poixe.com/cn/docs/models-pricing/pricing.md) (prices read from the price API and docs on 2026-12-27)

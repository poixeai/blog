---
title: "GPT-Ada helped physicists produce two preprints: an M-theory de Sitter model and a real-time Standard Model lattice (December 2026)"
pubDatetime: 2026-12-22T02:12:00Z
modDatetime: 2026-12-22T02:12:00Z
description: "OpenAI published on 21 December 2026 that GPT-Ada, the gated Voyager model, helped physicists write two preprints: a metastable de Sitter model in M-theory with Lambda/M4^2 ~ 7x10^-35 (arXiv:2612.30255, 111 pages) and a Hamiltonian lattice formulation of chiral gauge theories. What the papers claim, what is not peer reviewed, and which models you can call instead."
tags: [openai, gpt-ada, voyager, science, research]
draft: false
ogImage: "../../../assets/images/blog/gpt-ada-physics-cover.jpg"
---

![OpenAI graphic: GPT-Ada helps physicists make progress on decades-old problems](../../../assets/images/blog/gpt-ada-physics-cover.jpg)

*OpenAI's cover graphic for the 21 December 2026 post. Image: OpenAI.*

On **21 December 2026**, OpenAI published a science post saying that **GPT-Ada** — the first model in its invitation-only **Voyager** program — helped physicists produce two preprints. One is a de Sitter model in M-theory, the other a way to simulate chiral gauge theories on a lattice with continuous time. Neither is peer reviewed, and GPT-Ada itself has no public API or price.

## Preprint 1: the simplest de Sitter model in M-theory so far

[arXiv:2612.30255](https://arxiv.org/abs/2612.30255), *A Frontier de Sitter model in M theory*, by G. Bruno De Luca, Eva Silverstein and Gonzalo Torroba, was submitted on **18 December 2026**. It is 111 pages, with numerics and a Lean verification available at [github.com/gbdl/ds-frontier](https://github.com/gbdl/ds-frontier).

The setup: since 1998 astronomers have known cosmic expansion is accelerating, and finding a stable, accelerating solution inside M-theory — extra dimensions held small while three expand — has been an open problem for nearly three decades. The paper assembles known ingredients: negative tension from OM5 planes almost cancels the positive energy of a negatively curved twisted torus and the flux the localised charge requires, then additional flux, negative Casimir energy and E8 wall magnetic energy settle the remainder. Under standard effective-field-theory power counting, the authors report a **metastable de Sitter minimum at large radius with Λ/M₄² ≃ 7 × 10⁻³⁵**, and a Hessian stability bound in the Kaluza–Klein directions through 0.12/ℓ₁₁.

Read the abstract for what the AI actually did: the model was "developed with a frontier OpenAI model", which put together contributions from multiple groups "in a novel way by AI"; the same abstract credits "the mathematically rigorous AI model" with eliciting rigorous reasoning used to simplify the stability analysis. The authors also say they provide by-hand estimates to check the result.

![arXiv abstract page for A Frontier de Sitter model in M theory](../../../assets/images/blog/gpt-ada-physics-2.png)

*The arXiv record: submitted 18 December 2026, 111 pages, code linked. Captured 22 December 2026.*

## Preprint 2: a lattice where time stays continuous

The second paper is by Nathaniel Craig (UC Santa Barbara): *A Hamiltonian formulation of chiral lattice gauge theories* (hosted as a PDF on OpenAI's CDN). The Standard Model is hard to put on a lattice because left- and right-handed particles are treated differently by the weak force, and the simplest lattice rules introduce unwanted partner particles. There are two kinds of lattice: a four-dimensional grid, which OpenAI likens to a photograph, and a spatial grid with continuous time, which it likens to a movie. In November 2026 Craig and GPT-6 Astra worked on the photograph; the new preprint builds the movie and is described as a proof of principle that carefully designed interactions keep unwanted partners out at low energies.

## What is verified and what is not

- **Status:** both are preprints on arXiv or OpenAI's site, not journal-published, and there is no independent replication yet.
- **Who ran the claims:** the announcement is OpenAI's own post, describing work it organised and hosted; the papers carry AI-use disclosures. Treat the framing as the company's own.
- **Scope:** the de Sitter result holds "under the stated assumptions on local source matching and M-theory EFT power counting", per the abstract. It is a simpler model, not a model of our universe.
- **Access:** GPT-Ada is gated to Voyager partners; OpenAI says approved customers use it in Codex and via its API, with no public pricing.

## If you want to try similar work with an API today

The public frontier models are a couple of weeks behind the gated one and you can call them from a single key. On Poixe AI (`https://api.poixe.com/v1`), prices per 1M tokens at official × 0.8 on 22 December 2026:

| Model | Official in / out | Poixe in / out |
|---|---|---|
| gpt-6.3-astra | $8 / $40 | $6.40 / $32.00 |
| gpt-6.2-sol | $2 / $10 | $1.60 / $8.00 |
| claude-opus-5-5 | $4 / $20 | $3.20 / $16.00 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6.00 |

The model list showed 186 IDs that day, and top-ups start at $5.

## Sources

- [OpenAI: GPT-Ada helps physicists make progress on decades-old problems (21 Dec 2026)](https://openai.com/index/gpt-ada-physics)
- [arXiv:2612.30255 — A Frontier de Sitter model in M theory (submitted 18 Dec 2026)](https://arxiv.org/abs/2612.30255)
- [Code for arXiv:2612.30255](https://github.com/gbdl/ds-frontier)
- [Nathaniel Craig: A Hamiltonian formulation of chiral lattice gauge theories (PDF)](https://cdn.openai.com/pdf/e30847dd-30ae-4b10-94c2-d0797c97be47/hamiltonian-formulation-of-chiral-lattice-gauge-theories.pdf)
- [OpenAI: A step toward defining the Standard Model on a lattice (November 2026)](https://openai.com/index/step-toward-defining-the-standard-model/)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (queried 22 December 2026)

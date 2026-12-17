---
title: "Anthropic's Claude Conjectures: hundreds of AI-found biology leads, $120,000 per conjecture"
pubDatetime: 2026-12-17T20:10:00Z
modDatetime: 2026-12-17T20:10:00Z
description: "On December 17, 2026 Anthropic published Claude Conjectures: several hundred biology leads found by Claude agent teams, with up to $100 million in grants — $120,000 cash plus $100,000 in Claude credits per accepted project."
tags: [anthropic, claude, ai-for-science, news]
draft: false
ogImage: "../../../assets/images/blog/claude-conjectures-cover.jpg"
---

![Claude Conjectures — Anthropic's open catalog of biology leads found with Claude](../../../assets/images/blog/claude-conjectures-cover.jpg)

*Anthropic's Claude Conjectures announcement, published December 17, 2026.*

For the past two months, Anthropic's molecular biology team has been running teams of Claude agents over publicly available genomics data. The output, published December 17, 2026: tens of thousands of candidate discoveries, a curated open catalog of several hundred called **Claude Conjectures**, and a grant program of up to **$100 million** for scientists who want to test the leads. A technical paper with the first lab results went up the same day.

## What a conjecture is

Anthropic defines the term precisely: a statement supported by strong evidence but not yet confirmed by experiment — more developed than a hypothesis, and refined by human scientists before publication. Each entry in the catalog states a specific claim, lays out the evidence, explains why it could matter, and suggests further experiments. Some will turn out to be false and others may already be known; Anthropic's own scientists said they would normally be lucky to come up with a handful of comparably strong ideas in a year.

## How the agent teams worked

- Thousands of Claude agents were run across public genome and protein-structure data, usually with only high-level guidance: look for anything novel, unusual or unprecedented that would change the understanding of biology or give a lead on a new tool.
- The agents organised themselves — some coordinating the work, others brought in briefly for specialist jobs — and many of the searches are reportedly still running.
- One key method is "genome gazing": giving Claude up to 64,000 letters of raw DNA from public databases and asking it to find noteworthy patterns without specialist software. From sequence alone, recent models are often able to infer protein structure and sometimes function.
- Leads went through a gauntlet: other agents critiqued them, checked them against the published literature with citations, tried to reproduce the analysis and graded how important each would be if true, then posted them to a forum the science team monitors. Human scientists pushed back until a lead became a conjecture.
- Two tools came out of this. `mgdb`, the team's protein and DNA database, is being made available as a public connector for Claude, and `VIA-align` is an open-source protein shape-alignment tool that Claude helped design — matching the accuracy of slow tools at close to the speed of fast ones.

## What's in the catalog

The catalog covers bacteria, archaea, viruses, fungi, plants and animals. A sample of the claims:

| Lead | Why it matters |
|---|---|
| Genetic codes read eight letters at a time (also 4 and 16) | Challenges biology's three-letters-at-a-time rule |
| A previously overlooked gene active in the human brain | A rare kind of find |
| Roughly 60 candidate "nature's gene editors" | Some bacteria may edit DNA in a way resembling base editing |
| A form of RNA splicing in human cells | Could help explain some post-viral autoimmune disease |
| A new family of shark olfactory receptors | May explain sharks' keen sense of smell |
| Hummingbirds may lack killer T cells | Unexpected in a land vertebrate |
| Bread moulds inheriting a shattered giant-virus genome | Hundreds of DNA rings passed on without the viral shell |

## Four leads already tested in Anthropic's lab

Anthropic reports preliminary lab evidence supporting four conjectures: a new family of RNA-guided DNA-cutting enzymes it named FRIDGE; the likely role of a bacterial enzyme that has puzzled scientists for 50 years; a DNA-cutting enzyme in corals; and what may be the first described "self-splicing" proteins in animals. The evidence is in the technical paper posted the same day.

## The grants: $120,000 cash plus $100,000 in Claude credits

- **Award:** each accepted project gets $120,000 in cash, including up to $20,000 for indirect costs, plus $100,000 in Claude credits through Anthropic's AI for Science program.
- **Who can apply:** researchers affiliated with an academic or nonprofit institution that approves the application, with access to Claude through Claude Enterprise or a Team plan (including the Claude Team plan for scientists).
- **Terms:** one grant per conjecture; labs can apply for more than one; the application form sits beside each conjecture on the catalog website; there is no fixed deadline, and review starts in the first week of January.
- **More funding:** grantees who share progress publicly within six months — a paper, preprint or dataset — can apply for additional funding. Labs design and run their own experiments and own the results.
- **Also open:** Anthropic is reopening its guest investigators program, where researchers spend 8–12 weeks working with its scientists and Claude, and pointing biologists to its Life Sciences Verification Program, which gives verified organisations access to Claude Mythos, Opus and Sonnet with safeguards adapted for biological research.

## What to keep in mind

The catalog is a starting point, not a set of findings: "conjecture" is the right word, and the experiments still have to be designed and run by humans with the relevant expertise. Outside biologists quoted in the post are positive but measured, from Stanford's Michael Fischbach ("scientists now have a new partner capable of generating ideas worth working on") to Johns Hopkins' Stephen Fried. The model's speed is not the bottleneck in this pilot — the review queue starts in January.

## Sources

- [Introducing Claude Conjectures — Anthropic](https://www.anthropic.com/conjectures) (December 17, 2026)
- [Anthropic News](https://www.anthropic.com/news)
- [Anthropic AI for Science](https://www.anthropic.com/research)
- [Poixe AI pricing](https://poixe.com/pricing)
